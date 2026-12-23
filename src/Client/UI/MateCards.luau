--!strict
-- Thẻ đồng đội trong trận (bản vẽ GĐ3.1-3 mục 1, D-025). PC: góc trên trái, báo ngắn nằm ngay dưới các thẻ
-- (MateController đặt Toast.setTop). Điện thoại: cạnh nút balo góc trên trái của cụm cảm ứng.
--   * Còn sống: hình đại diện tròn xanh lam có chữ cái, tên, thanh máu đỏ.
--   * Gục: thẻ đỏ, chữ đỏ "Gục · 42 s" thay thanh máu.
--   * Chết hay đã rút: thẻ xám, chữ xám "Đã chết", "Đã rút".
-- Thẻ rộng theo chữ (AutomaticSize) để chữ dịch dài không bị cắt.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MateView = require(ReplicatedStorage.Shared.Util.MateView)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local TouchConfig = require(ReplicatedStorage.Shared.Config.Touch)
local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local InputMode = require(script.Parent.InputMode)
local Bar = require(script.Parent.Kit.Bar)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local Theme = require(script.Parent.Theme)
local Tokens = require(script.Parent.Kit.Tokens)

export type Entry = {
	userId: number,
	name: string,
	card: MateView.Card,
	health: number, -- 0..1
}

export type MateCards = {
	render: (entries: { Entry }) -> (),
	-- Đáy thẻ cuối (px ở UIScale 1, tính từ mép trên vùng an toàn); 0 khi không có thẻ hay ở điện thoại.
	bottom: () -> number,
	destroy: () -> (),
}

type Look = { height: number, avatar: number, bar: number, barHeight: number, gap: number, text: string }

local PC: Look = { height = 38, avatar = 24, bar = 84, barHeight = 12, gap = 6, text = "small" }
local PHONE: Look = { height = 32, avatar = 20, bar = 64, barHeight = 10, gap = 4, text = "tiny" }
local TOP = 16 -- cùng hàng với báo ngắn PC (Config/Hud.toast.top)

local MATE = Color3.fromHex("#3B82F6")
local DOWN_TOP, DOWN_BOTTOM = "#FFE4E0", "#FFC9C2"
local GONE_TOP, GONE_BOTTOM = "#E8EAEE", "#CBD0D8"
local CARD_TOP, CARD_BOTTOM = "#FFFFFF", "#EEF1F6"
local INK = Color3.fromHex(Tokens.color.frameText)
local DIM = Color3.fromHex(Tokens.color.frameTextDim)

type Card = {
	frame: Frame,
	gradient: UIGradient,
	stroke: UIStroke,
	initial: TextLabel,
	name: Label.Label,
	bar: Bar.Bar,
	note: Label.Label,
}

local MateCards = {}

function MateCards.create(parent: Instance): MateCards
	local touch = InputMode.touchOnly()
	local look = if touch then PHONE else PC

	local gui = Instance.new("ScreenGui")
	gui.Name = "MateCards"
	gui.ResetOnSpawn = false
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 11
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local list = Instance.new("Frame")
	list.Name = "List"
	list.BackgroundTransparency = 1
	list.Size = UDim2.fromOffset(0, 0)
	list.AutomaticSize = Enum.AutomaticSize.XY
	list.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, look.gap)
	layout.Parent = list

	if touch then
		-- Cùng hệ tọa độ với cụm cảm ứng (TouchController): vùng an toàn dưới thanh của Roblox, cùng tỉ lệ.
		gui.IgnoreGuiInset = false
		gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
		local scale = Instance.new("UIScale")
		scale.Parent = gui
		local function follow()
			local touchGui = parent:FindFirstChild("Touch")
			local source = touchGui and touchGui:FindFirstChildOfClass("UIScale")
			if source then
				scale.Scale = source.Scale
				source:GetPropertyChangedSignal("Scale"):Connect(function()
					scale.Scale = source.Scale
				end)
				return true
			end
			return false
		end
		if not follow() then
			task.spawn(function()
				local touchGui = parent:WaitForChild("Touch", 10)
				if touchGui then
					touchGui:WaitForChild("UIScale", 10)
					follow()
				end
			end)
		end
		-- Bên phải vòng của nút balo, cách 8; giữa thẻ ngang tâm nút.
		local spot = TouchConfig.spots.bag
		local ringHalf = TouchConfig.ring.bag / 2
		list.AnchorPoint = Vector2.new(0, 0.5)
		list.Position = UDim2.fromOffset(spot.x + spot.size / 2 + ringHalf + 8, spot.y + spot.size / 2)
	else
		gui.IgnoreGuiInset = true
		gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- dưới thanh của Roblox; đặt sau IgnoreGuiInset
		Scale.attach(gui)
		list.Position = UDim2.fromOffset(Hud.toast.left, TOP)
	end

	local cards: { Card } = {}
	local shown = 0

	local function build(index: number): Card
		local frame = Instance.new("Frame")
		frame.Name = "Mate" .. index
		frame.LayoutOrder = index
		frame.Size = UDim2.fromOffset(0, look.height)
		frame.AutomaticSize = Enum.AutomaticSize.X
		local gradient = Panel.decorate(frame, look.height / 2, CARD_TOP, CARD_BOTTOM)
		local stroke = frame:FindFirstChildOfClass("UIStroke") :: UIStroke
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 6)
		padding.PaddingRight = UDim.new(0, 12)
		padding.Parent = frame
		local row = Instance.new("UIListLayout")
		row.FillDirection = Enum.FillDirection.Horizontal
		row.VerticalAlignment = Enum.VerticalAlignment.Center
		row.SortOrder = Enum.SortOrder.LayoutOrder
		row.Padding = UDim.new(0, 8)
		row.Parent = frame

		local avatar = Instance.new("TextLabel")
		avatar.Name = "Avatar"
		avatar.LayoutOrder = 1
		avatar.Size = UDim2.fromOffset(look.avatar, look.avatar)
		avatar.BackgroundColor3 = MATE
		avatar.TextColor3 = Color3.new(1, 1, 1)
		avatar.FontFace = Label.font("tiny", true)
		avatar.TextSize = math.floor(look.avatar * 0.55)
		avatar.Parent = frame
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0.5, 0)
		round.Parent = avatar
		local ring = Instance.new("UIStroke")
		ring.Color = Color3.new(1, 1, 1)
		ring.Thickness = 2
		ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ring.Parent = avatar

		local name = Label.create({
			name = "Name",
			style = look.text :: any,
			bold = true,
			color = INK,
			parent = frame,
		})
		name.instance.LayoutOrder = 2
		name.instance.AutomaticSize = Enum.AutomaticSize.X
		name.instance.Size = UDim2.fromOffset(0, look.height - 8)

		local bar = Bar.create({
			name = "Health",
			color = Theme.red,
			width = look.bar,
			height = look.barHeight,
			layoutOrder = 3,
			parent = frame,
		})

		local note = Label.create({
			name = "Note",
			style = look.text :: any,
			bold = true,
			color = Theme.red,
			parent = frame,
		})
		note.instance.LayoutOrder = 4
		note.instance.AutomaticSize = Enum.AutomaticSize.X
		note.instance.Size = UDim2.fromOffset(0, look.height - 8)

		frame.Parent = list
		return {
			frame = frame,
			gradient = gradient,
			stroke = stroke,
			initial = avatar,
			name = name,
			bar = bar,
			note = note,
		}
	end

	local function paint(card: Card, entry: Entry)
		local tone = entry.card.tone
		local top, bottom = CARD_TOP, CARD_BOTTOM
		if tone == "down" then
			top, bottom = DOWN_TOP, DOWN_BOTTOM
		elseif tone == "gone" then
			top, bottom = GONE_TOP, GONE_BOTTOM
		end
		card.gradient.Color = ColorSequence.new(Color3.fromHex(top), Color3.fromHex(bottom))
		card.stroke.Color = if tone == "down" then Theme.red else Color3.fromHex(Tokens.color.outline)
		card.initial.Text = MateView.initial(entry.name) -- i18n-ignore: chữ cái đầu của tên người chơi
		card.initial.BackgroundColor3 = if tone == "gone" then DIM else MATE
		card.name.setValue(entry.name)
		card.name.setColor(if tone == "gone" then DIM else INK)
		card.bar.instance.Visible = tone == "alive"
		card.bar.set(entry.health)
		local key = entry.card.key
		card.note.instance.Visible = key ~= nil
		if key then
			card.note.setValue(Text.get(key, entry.card.args))
			card.note.setColor(if tone == "down" then Theme.red else DIM)
		end
	end

	gui.Parent = parent

	return {
		render = function(entries: { Entry })
			for index, entry in entries do
				local card = cards[index] or build(index)
				cards[index] = card
				card.frame.Visible = true
				paint(card, entry)
			end
			for index = #entries + 1, #cards do
				cards[index].frame.Visible = false
			end
			shown = #entries
		end,
		bottom = function(): number
			if touch or shown == 0 then
				return 0
			end
			return TOP + shown * look.height + (shown - 1) * look.gap
		end,
		destroy = function()
			gui:Destroy()
		end,
	}
end

return MateCards
