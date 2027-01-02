--!strict
-- Danh sách mời vào tổ đội (phiếu GĐ3.2; bản vẽ GĐ3.1-2 khung 1, 5 và "Phóng to: danh sách mời"): mở bằng nút Mời ở
-- chỗ trống của bảng điều khiển, đè lên cột Tổ đội. Hai thẻ Bạn bè và Cùng căn cứ; mỗi dòng tên, đang ở đâu, nút
-- Mời. Mời rồi thì nút thành "Đã mời · 24 s" (đếm ở máy này). Người trong trận, không mở game, đã có tổ đội: mờ,
-- không có nút.
--   * Rộng 380 (điện thoại 330), đệm 14 (8 10). Nội dung tính ở Shared/View/SquadPanel.inviteList (có test).

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SquadPanel = require(ReplicatedStorage.Shared.View.SquadPanel)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local InputMode = require(script.Parent.InputMode)
local Panel = require(script.Parent.Kit.Panel)
local RedButton = require(script.Parent.RedButton)
local Scale = require(script.Parent.Kit.Scale)
local SquadBits = require(script.Parent.SquadBits)
local Tokens = require(script.Parent.Kit.Tokens)

export type Handlers = {
	invite: (userId: number) -> (),
	closed: () -> (),
}

export type InviteList = {
	open: (handlers: Handlers) -> (),
	close: () -> (),
	isOpen: () -> boolean,
	-- Danh sách mới từ server (nil chưa có). Gọi lại mỗi giây để đếm giây "Đã mời".
	render: (targets: { Types.InviteTarget }?, sentUntil: { [number]: number }, now: number) -> (),
}

local EDGE = 6 -- px chừa tới mép vùng an toàn
local ROWS_PAD_TOP = 1
local ROWS_PAD_BOTTOM = 4

local SquadInviteList = {}

function SquadInviteList.create(): InviteList
	local gui = Instance.new("ScreenGui")
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Name = "SquadInviteList"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	-- Vùng an toàn: không nằm dưới thanh trên và các nút của Roblox (chạy thử 23/12: nút ✕ trên điện thoại nằm trong
	-- dải thanh Roblox, không bấm được). Đặt sau IgnoreGuiInset vì IgnoreGuiInset đổi luôn ScreenInsets.
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 21 -- trên bảng điều khiển
	gui.Enabled = false
	Scale.attach(gui)

	local root = Instance.new("Frame")
	root.Name = "InviteList"
	root.BackgroundTransparency = 1
	root.AutomaticSize = Enum.AutomaticSize.Y
	root.Active = true
	root.Parent = gui
	-- Màn điện thoại thấp: cả khung thu lại cho vừa như bảng điều khiển. place() đặt chỗ đứng sau dòng này.
	SquadBits.fitToScreen(gui, root, EDGE)

	local handlers: Handlers? = nil
	local tab: SquadPanel.InviteTab = "friends"
	local tabChosen = false -- người chơi đã tự bấm thẻ; chưa thì không có bạn bè nào sẽ mở thẻ Cùng căn cứ
	local lastTargets: { Types.InviteTarget }? = nil
	local lastSent: { [number]: number } = {}
	local lastNow = 0
	local body: Frame? = nil
	local keptHead: Frame? = nil
	local keptPhone = false

	local function close()
		if not gui.Enabled then
			return
		end
		gui.Enabled = false
		local h = handlers
		handlers = nil
		if h then
			h.closed()
		end
	end

	local countdowns: { [number]: SquadBits.SquadButton } = {} -- nút "Đã mời · 24 s" theo người, đổi chữ tại chỗ
	local rowsFrame: ScrollingFrame? = nil
	local shownTab: SquadPanel.InviteTab? = nil
	local fitRows: (() -> ())? = nil -- tính lại chiều cao khung cuộn của lần dựng gần nhất

	local shown = "" -- nội dung đang vẽ; giống hệt thì không dựng lại (nút Mời, ✕ không bị thay giữa cú bấm)

	-- Đè lên cột Tổ đội của bảng điều khiển: bên phải giữa màn (bảng PC rộng 1120, điện thoại 756). Vùng an toàn hẹp
	-- hơn bảng thì kéo vào cho mép phải còn trong màn (chạy thử 23/12: màn 780x360 cắt mất nửa nút ✕).
	local function place()
		local kit = gui:FindFirstChildOfClass("UIScale")
		local kitScale = if kit then math.max(kit.Scale, 0.01) else 1
		local half = gui.AbsoluteSize.X / kitScale / 2
		local right = if InputMode.touchOnly() then 372 else 556
		root.AnchorPoint = Vector2.new(1, 0.5)
		root.Position = UDim2.new(0.5, if half > 0 then math.min(right, half - EDGE) else right, 0.5, 0)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		place()
		local fit = fitRows
		if fit then
			fit()
		end
	end)

	local function build()
		local phone = InputMode.touchOnly()
		local width = if phone then 330 else 380
		if not tabChosen then
			local friends, here = 0, 0
			local known: { Types.InviteTarget } = lastTargets or {}
			for _, target in known do
				friends += if target.friend then 1 else 0
				here += if target.where == "here" then 1 else 0
			end
			tab = if friends == 0 and here > 0 then "base" else "friends"
		end
		local list = SquadPanel.inviteList(lastTargets or {}, tab, lastNow, lastSent, Text.get)
		-- Giây đếm "Đã mời" không tính vào nội dung: chỉ đổi chữ của nút đó. Dựng lại mỗi giây thì danh sách nhảy về
		-- đầu và nút Mời mất cú bấm.
		local rowSigns: { any } = {}
		for _, row in list.rows do
			table.insert(rowSigns, { id = row.userId, name = row.name, where = row.where, state = row.state })
		end
		local sign = HttpService:JSONEncode(
			{ rows = rowSigns, friends = list.friends, base = list.base, tab = tab, phone = phone } :: { [string]: any }
		)
		if body and sign == shown then
			for _, row in list.rows do
				local button = countdowns[row.userId]
				if button and row.invited then
					button.setText(row.invited)
				end
			end
			return
		end
		shown = sign
		table.clear(countdowns)
		local scrolled = if rowsFrame and shownTab == tab then rowsFrame.CanvasPosition else Vector2.zero
		shownTab = tab
		local old = body
		if old then
			local kept = keptHead
			if kept then
				kept.Parent = nil
			end
			old:Destroy()
		end
		place()
		root.Size = UDim2.fromOffset(width, 0)

		local made = Instance.new("Frame")
		made.Name = "Body"
		made.Size = UDim2.fromScale(1, 0)
		made.AutomaticSize = Enum.AutomaticSize.Y
		made.ZIndex = 1
		made.BackgroundTransparency = 1
		local pad = Instance.new("UIPadding")
		local padX = UDim.new(0, (if phone then 10 else 14) + Tokens.size.stroke)
		local padY = UDim.new(0, (if phone then 8 else 14) + Tokens.size.stroke)
		pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = padX, padX, padY, padY
		pad.Parent = made
		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Padding = UDim.new(0, if phone then 6 else 8)
		layout.Parent = made

		-- Dòng đầu (tên, nút ✕) giữ nguyên qua các lần dựng lại mỗi giây: dựng lại nút giữa lúc bấm và lúc thả thì mất
		-- cú bấm (chạy thử hai người 23/12: 3 lần bấm ✕ mới đóng được một). Chỉ dựng mới khi đổi máy hay ngôn ngữ.
		local head = keptHead
		if head == nil or keptPhone ~= phone then
			if head then
				head:Destroy()
			end
			local fresh = SquadBits.box({ name = "Head", parent = nil, order = 1, list = "h", gap = 8 })
			local headList = fresh:FindFirstChildOfClass("UIListLayout") :: UIListLayout
			headList.HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween
			SquadBits.text({
				name = "Title",
				color = SquadBits.WHITE,
				text = Text.get("squad.invite_title"),
				px = if phone then 15 else 19,
				weight = 800,
				order = 1,
				parent = fresh,
			})
			local closeButton = RedButton.create("Close", if phone then 30 else 34, nil, fresh)
			closeButton.instance.LayoutOrder = 2
			closeButton.onClick(close)
			SquadBits.hitArea(closeButton.instance, 44, close).Name = "CloseHit"
			head = fresh
			keptHead = fresh
			keptPhone = phone
		end
		(head :: Frame).Parent = made

		-- Hai thẻ (.tabs): thẻ đang mở nền trắng, thẻ kia nền tối 10%.
		local tabs = SquadBits.box({ name = "Tabs", parent = made, order = 2, list = "h", gap = 6 })
		local tabsList = tabs:FindFirstChildOfClass("UIListLayout") :: UIListLayout
		tabsList.Wraps = true
		local tabNames: { SquadPanel.InviteTab } = { "friends", "base" }
		for index, name: SquadPanel.InviteTab in tabNames do
			local on = name == tab
			local button = Instance.new("TextButton")
			button.Name = `Tab_{name}`
			button.Text = ""
			button.AutoButtonColor = false
			button.LayoutOrder = index
			button.BorderSizePixel = 0
			button.Size = UDim2.fromOffset(0, if phone then 32 else 38)
			button.AutomaticSize = Enum.AutomaticSize.X
			button.BackgroundColor3 = if on then SquadBits.WHITE else Color3.new(0, 0, 0)
			button.BackgroundTransparency = if on then 0 else 0.9
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 10)
			corner.Parent = button
			local rim = Instance.new("UIStroke")
			rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner
			rim.Color = SquadBits.OUTLINE
			rim.Thickness = if phone then 2 else 3
			rim.Parent = button
			local tabPad = Instance.new("UIPadding")
			tabPad.PaddingLeft = UDim.new(0, 12)
			tabPad.PaddingRight = UDim.new(0, 12)
			tabPad.Parent = button
			local label = SquadBits.text({
				name = "Label",
				text = if name == "friends" then list.friends else list.base,
				px = if phone then 12 else 14,
				weight = 800,
				color = if on then SquadBits.TEXT else SquadBits.DIM,
				parent = button,
			})
			label.AutomaticSize = Enum.AutomaticSize.X
			label.Size = UDim2.fromScale(0, 1)
			button.Activated:Connect(function()
				tabChosen = true
				if tab ~= name then
					tab = name
					build()
				end
			end)
			button.Parent = tabs
		end

		-- Dòng người trong khung cuộn: danh sách dài (nhiều bạn bè) không tràn màn điện thoại.
		local rows = Instance.new("ScrollingFrame")
		rows.Name = "Rows"
		rows.LayoutOrder = 3
		rows.BackgroundTransparency = 1
		rows.BorderSizePixel = 0
		rows.Size = UDim2.fromScale(1, 0)
		rows.CanvasSize = UDim2.fromScale(0, 0)
		rows.AutomaticCanvasSize = Enum.AutomaticSize.Y
		rows.ScrollingDirection = Enum.ScrollingDirection.Y
		rows.ScrollBarThickness = 4
		rows.ScrollBarImageColor3 = SquadBits.OUTLINE
		local rowsList = Instance.new("UIListLayout")
		rowsList.SortOrder = Enum.SortOrder.LayoutOrder
		rowsList.Padding = UDim.new(0, if phone then 4 else 6)
		rowsList.Parent = rows
		local rowsPad = Instance.new("UIPadding")
		rowsPad.PaddingRight = UDim.new(0, 6) -- chỗ cho thanh cuộn
		rowsPad.PaddingTop = UDim.new(0, ROWS_PAD_TOP)
		rowsPad.PaddingBottom = UDim.new(0, ROWS_PAD_BOTTOM) -- dòng chữ cuối không sát mép (chạy thử 23/12: bị cắt)
		rowsPad.Parent = rows
		rows.Parent = made
		-- Khung cuộn cao vừa nội dung, tối đa phần màn còn lại. Tự tính vì AutomaticSize của ScrollingFrame không theo
		-- UISizeConstraint (chạy thử 23/12: 14 người thì khung cao 374, tràn đáy màn điện thoại).
		local function fit()
			local kit = gui:FindFirstChildOfClass("UIScale")
			local kitScale = if kit then math.max(kit.Scale, 0.01) else 1
			local limit = math.max(120, gui.AbsoluteSize.Y / kitScale - (if phone then 190 else 260))
			local scale = root.AbsoluteSize.X / width -- gồm cả phần fitToScreen thu nhỏ
			if scale <= 0 then
				return
			end
			-- Làm tròn lên: thiếu nửa px là thanh cuộn hiện dù không có gì để cuộn.
			local content = math.ceil(rowsList.AbsoluteContentSize.Y / scale) + ROWS_PAD_TOP + ROWS_PAD_BOTTOM + 1
			rows.Size = UDim2.new(1, 0, 0, math.min(content, limit))
		end
		local restored = scrolled == Vector2.zero
		rowsList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			fit()
			if not restored then
				restored = true
				rows.CanvasPosition = scrolled -- lần đầu có chiều cao thật: về lại chỗ đang cuộn
			end
		end)
		fitRows = fit
		if #list.rows == 0 then
			SquadBits.text({
				name = "Empty",
				text = Text.get("squad.list_empty"),
				px = if phone then 11 else 13,
				color = SquadBits.DIM,
				wrap = true,
				parent = rows,
			})
		end
		for index, row in list.rows do
			local off = row.state == "off"
			local card = SquadBits.box({
				name = "Row",
				parent = rows,
				order = index,
				color = SquadBits.WHITE,
				transparency = if off then 0.5 else 0,
				stroke = SquadBits.OUTLINE,
				strokeWidth = if phone then 2 else 3,
				strokeTransparency = if off then 0.5 else 0,
				radius = if phone then 9 else 12,
				padX = if phone then 6 else 8,
				padY = if phone then 3 else 6,
				list = "h",
				gap = 8,
			})
			local minSize = Instance.new("UISizeConstraint")
			minSize.MinSize = Vector2.new(0, if phone then 40 else 46)
			minSize.Parent = card
			local avatar = SquadBits.avatar(card, row.userId, row.name, if phone then 24 else 30, 1)
			avatar.BackgroundTransparency = if off then 0.5 else 0
			local info = SquadBits.box({ name = "Info", parent = card, order = 2, list = "v", gap = 1 })
			info.Size = UDim2.fromScale(0, 0)
			local flex = Instance.new("UIFlexItem")
			flex.FlexMode = Enum.UIFlexMode.Fill
			flex.Parent = info
			local name = SquadBits.text({
				name = "Name",
				text = row.name,
				px = if phone then 12 else 15,
				weight = 800,
				order = 1,
				parent = info,
			})
			name.AutomaticSize = Enum.AutomaticSize.Y
			name.Size = UDim2.fromScale(1, 0)
			name.TextWrapped = true
			local where = SquadBits.text({
				name = "Where",
				text = row.where,
				px = if phone then 9 else 11,
				color = SquadBits.DIM,
				wrap = true,
				order = 2,
				parent = info,
			})
			if off then
				name.TextTransparency = 0.5
				where.TextTransparency = 0.5
			end
			if row.state == "invite" then
				local button = SquadBits.button({
					name = "Invite",
					text = Text.get("squad.invite"),
					variant = "secondary",
					height = if phone then 32 else 28,
					px = if phone then 11 else 12,
					radius = 9,
					order = 3,
					parent = card,
				})
				local userId = row.userId
				button.activated:Connect(function()
					local h = handlers
					if h then
						h.invite(userId)
					end
				end)
			elseif row.state == "invited" and row.invited then
				countdowns[row.userId] = SquadBits.button({
					name = "Invited",
					text = row.invited,
					variant = "disabled",
					height = if phone then 32 else 28,
					px = if phone then 11 else 12,
					radius = 9,
					order = 3,
					parent = card,
				})
			end
		end

		pad.PaddingTop = UDim.new(0, 18)
		layout.Padding = UDim.new(0, 18)
		made.Parent = root
		Panel.shell(root, made, head :: Frame)
		body = made
		rowsFrame = rows
		fit()
		rows.CanvasPosition = scrolled -- dựng lại vì có người đổi trạng thái: giữ chỗ đang cuộn
	end

	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")
	Text.onLanguageChanged(function()
		local kept = keptHead
		keptHead = nil
		if kept then
			kept:Destroy()
		end
		shown = ""
		if gui.Enabled then
			build()
		end
	end)

	return {
		open = function(h: Handlers)
			handlers = h
			if not gui.Enabled then
				tab = "friends"
				tabChosen = false
				gui.Enabled = true
				build()
			end
		end,
		close = close,
		isOpen = function(): boolean
			return gui.Enabled
		end,
		render = function(targets: { Types.InviteTarget }?, sentUntil: { [number]: number }, now: number)
			lastTargets = targets
			lastSent = sentUntil
			lastNow = now
			if gui.Enabled then
				build()
			end
		end,
	}
end

return SquadInviteList
