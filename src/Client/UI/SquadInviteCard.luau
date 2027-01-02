--!strict
-- Thẻ lời mời vào tổ đội (phiếu GĐ3.2; bản vẽ GĐ3.1-2 khung 2, 3, 6): giữa mép trên, dưới khung chat của Roblox,
-- hiện dù người được mời đang đứng ở đâu trong căn cứ.
--   * Ảnh đại diện, "Minh_92 mời bạn vào tổ đội", một dòng nói điều sẽ xảy ra (ra bãi xe; hay được chuyển sang căn cứ
--     của người mời), vạch thời gian chạy hết thì lời mời tự hủy (30 giây, D-101).
--   * Nút Nhận lời (xanh lá, phím Y) và Từ chối (phím N). Điện thoại: chạm nút, không có chữ phím.
--   * Rộng 430 (điện thoại 400, TẠM theo khung 6), đệm 12 14.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local SquadConfig = require(ReplicatedStorage.Shared.Config.Squad)
local SquadPanel = require(ReplicatedStorage.Shared.View.SquadPanel)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local ChatSpace = require(script.Parent.ChatSpace)
local InputMode = require(script.Parent.InputMode)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local SquadBits = require(script.Parent.SquadBits)
local Tokens = require(script.Parent.Kit.Tokens)

local UserInputService = game:GetService("UserInputService")
local ACTION = "GameSquadInvite"
local TOP = 16 -- px từ mép trên khi không có khung chat
local BELOW_CHAT = 8

export type InviteCard = {
	-- Hiện lời mời (nil = ẩn). `answer(accept)` gọi khi bấm nút hay phím.
	show: (invite: Types.SquadInviteView?, answer: (accept: boolean) -> ()) -> (),
}

local SquadInviteCard = {}

function SquadInviteCard.create(): InviteCard
	local gui = Instance.new("ScreenGui")
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Name = "SquadInviteCard"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 25 -- trên bảng điều khiển và danh sách mời
	gui.Enabled = false
	local uiScale = Scale.attach(gui)

	local root = Instance.new("Frame")
	root.Name = "InviteCard"
	root.AnchorPoint = Vector2.new(0.5, 0)
	root.BackgroundTransparency = 1
	root.AutomaticSize = Enum.AutomaticSize.Y
	root.Active = true
	root.Parent = gui

	local current: Types.SquadInviteView? = nil
	local onAnswer: ((boolean) -> ())? = nil
	local fill: Frame? = nil
	local body: Frame? = nil
	local ticker: RBXScriptConnection? = nil

	local function answer(accept: boolean)
		local callback = onAnswer
		if current and callback then
			callback(accept)
		end
	end

	local function place()
		local scale = math.max(uiScale.Scale, 0.01)
		local chat = ChatSpace.bottomIn(gui) / scale
		local top = if chat > 0 then chat + BELOW_CHAT else TOP
		local hud = gui.Parent and gui.Parent:FindFirstChild("SettingsHud")
		local button = hud and hud:FindFirstChild("SettingsBtn")
		if
			button
			and button:IsA("GuiButton")
			and button.Visible
			and button.AbsolutePosition.X < root.AbsolutePosition.X + root.AbsoluteSize.X
		then
			top = math.max(
				top,
				(button.AbsolutePosition.Y + button.AbsoluteSize.Y - gui.AbsolutePosition.Y) / scale + BELOW_CHAT
			)
		end
		local limit = (gui.AbsoluteSize.Y - root.AbsoluteSize.Y) / scale - BELOW_CHAT
		root.Position = UDim2.new(0.5, 0, 0, math.clamp(top, 0, math.max(0, limit)))
	end

	local function build()
		local old = body
		if old then
			old:Destroy()
		end
		local oldShell = root:FindFirstChild("Shell")
		if oldShell then
			oldShell:Destroy()
		end
		local invite = current
		if invite == nil then
			return
		end
		local phone = InputMode.touchOnly()
		root.Size = UDim2.fromOffset(if phone then 400 else 430, 0)

		local made = Instance.new("Frame")
		made.Name = "Body"
		made.Size = UDim2.fromScale(1, 0)
		made.AutomaticSize = Enum.AutomaticSize.Y
		made.ZIndex = 1
		made.BackgroundTransparency = 1
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 14 + Tokens.size.stroke)
		pad.PaddingRight = UDim.new(0, 14 + Tokens.size.stroke)
		pad.PaddingTop = UDim.new(0, 18)
		pad.PaddingBottom = UDim.new(0, 12 + Tokens.size.stroke)
		pad.Parent = made
		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Padding = UDim.new(0, 18)
		layout.Parent = made

		local top = SquadBits.box({ name = "Top", parent = made, order = 1, list = "h", gap = 10 })
		local topList = top:FindFirstChildOfClass("UIListLayout") :: UIListLayout
		topList.VerticalAlignment = Enum.VerticalAlignment.Top
		SquadBits.avatar(top, invite.from, invite.fromName, 30, 1)
		local words = SquadBits.box({ name = "Words", parent = top, order = 2, list = "v", gap = 2 })
		words.Size = UDim2.fromScale(0, 0)
		local flex = Instance.new("UIFlexItem")
		flex.FlexMode = Enum.UIFlexMode.Fill
		flex.Parent = words
		SquadBits.text({
			name = "Title",
			color = SquadBits.WHITE,
			text = Text.get("squad.invite_from", { name = invite.fromName }),
			px = 17,
			weight = 800,
			wrap = true,
			order = 1,
			parent = words,
		})
		local fromBase = invite.fromBase
		local detail = if fromBase
			then Text.get(
				"squad.invite_move",
				{ name = invite.fromName, base = Text.get("squad.base_name", { n = fromBase }) }
			)
			else Text.get("squad.invite_same")
		SquadBits.text({
			name = "Detail",
			text = detail,
			px = 13,
			color = SquadBits.WHITE,
			wrap = true,
			order = 2,
			parent = words,
		})

		-- Vạch thời gian (.tbar): rãnh màu viền 25%, phần còn lại màu viền.
		local track = SquadBits.box({
			name = "Timer",
			parent = made,
			order = 2,
			color = SquadBits.OUTLINE,
			transparency = 0.75,
			radius = 3,
			height = 6,
		})
		track.ClipsDescendants = true
		local bar = Instance.new("Frame")
		bar.Name = "Fill"
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = SquadBits.OUTLINE
		bar.Size = UDim2.fromScale(1, 1)
		bar.Parent = track
		fill = bar

		local buttons = SquadBits.box({ name = "Buttons", parent = made, order = 3, list = "h", gap = 8 })
		for index, choice in { true, false } do
			local button = SquadBits.button({
				name = if choice then "Accept" else "Decline",
				text = Text.get(if choice then "squad.accept" else "squad.decline"),
				variant = if choice then "primary" else "neutral",
				height = 44,
				px = 17,
				radius = 12,
				lip = 4,
				stroke = 3,
				width = UDim.new(0, 0),
				keyName = if phone then nil elseif choice then "Y" else "N",
				order = index,
				parent = buttons,
			})
			local grow = Instance.new("UIFlexItem")
			grow.FlexMode = Enum.UIFlexMode.Fill
			grow.Parent = button.instance
			button.activated:Connect(function()
				answer(choice)
			end)
		end

		made.Parent = root
		Panel.shell(root, made, top)
		body = made
	end

	local function tick()
		local invite, bar = current, fill
		if invite == nil or bar == nil then
			return
		end
		local left = SquadPanel.inviteLeft(invite.expiresAt, workspace:GetServerTimeNow(), SquadConfig.inviteSeconds)
		bar.Size = UDim2.fromScale(left, 1)
		place()
	end

	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")
	Text.onLanguageChanged(function()
		if current then
			build()
		end
	end)
	InputMode.onChanged(function()
		if current then
			build()
		end
	end)

	return {
		show = function(invite: Types.SquadInviteView?, callback: (boolean) -> ())
			current = invite
			onAnswer = callback
			if invite == nil then
				gui.Enabled = false
				ContextActionService:UnbindAction(ACTION)
				if ticker then
					ticker:Disconnect()
					ticker = nil
				end
				return
			end
			build()
			gui.Enabled = true
			ContextActionService:BindActionAtPriority(
				ACTION,
				function(_: string, state: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
					if state ~= Enum.UserInputState.Begin or UserInputService:GetFocusedTextBox() then
						return Enum.ContextActionResult.Pass
					end
					answer(input.KeyCode == Enum.KeyCode.Y)
					return Enum.ContextActionResult.Sink
				end,
				false,
				Enum.ContextActionPriority.High.Value + 5,
				Enum.KeyCode.Y,
				Enum.KeyCode.N
			)
			if ticker == nil then
				ticker = RunService.Heartbeat:Connect(tick)
			end
			tick()
		end,
	}
end

return SquadInviteCard
