--!strict
-- Hàng icon trạng thái xấu (bản vẽ docs/design/GD1/GD1.6-3a-hud-pc.png ô 1, 2; GD1.6-3b-hud-trang-thai.png ô 1, 5).
--   * Ô trắng bo góc, viền màu viền của bộ khung mẫu C; xếp theo thứ tự dính, không có trạng thái thì hàng
--     không chiếm chỗ.
--   * Icon mới có viền đỏ nhạt trong newHighlight giây (không nháy).
--   * Choáng có vòng quét và số giây còn lại ở góc (tự đếm lùi trên máy người chơi).
--   * Ở căn cứ: icon xám, có dấu tạm dừng.
-- Icon là ảnh khi Config/StatusFx có mã ảnh đã tải lên; chưa có thì dùng ký tự emoji tạm (không phải chữ cần dịch).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Fx = require(ReplicatedStorage.Shared.Config.StatusFx)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Tokens = require(script.Parent.Kit.Tokens)

export type Icons = {
	instance: Frame,
	set: (ids: { string }, stunLeft: number?, paused: boolean) -> (),
}

local StatusIcons = {}

local OUTLINE = Color3.fromHex(Tokens.color.outline)
local WHITE = Color3.fromHex(Tokens.color.white)
local ACCENT = Color3.fromHex(Tokens.color.accent)
local PAUSED_BG = Color3.fromRGB(150, 156, 168)

local function makeIcon(id: string, size: number): (Frame, UIStroke, GuiObject, Frame, TextLabel, Frame)
	local box = Instance.new("Frame")
	box.Name = id
	box.Size = UDim2.fromOffset(size, size)
	box.BackgroundColor3 = WHITE
	box.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, math.floor(size * 0.25))
	corner.Parent = box
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = Tokens.size.stroke
	stroke.Color = OUTLINE
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = box

	local glyph: GuiObject
	local image = Fx.icons[id]
	if image and image.asset then
		local picture = Instance.new("ImageLabel")
		picture.ScaleType = Enum.ScaleType.Fit
		picture.Image = image.asset
		picture.BackgroundTransparency = 1
		glyph = picture
	else
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Text = if image then image.glyph else "?" -- i18n-ignore: icon emoji tạm, không phải chữ
		label.TextScaled = true
		label.Font = Enum.Font.BuilderSansBold
		glyph = label
	end
	glyph.Name = "Glyph"
	glyph.AnchorPoint = Vector2.new(0.5, 0.5)
	glyph.Position = UDim2.fromScale(0.5, 0.5)
	glyph.Size = UDim2.fromScale(0.72, 0.72)
	glyph.Parent = box

	-- Vòng quét của choáng: khung xoay chứa một vạch từ tâm lên mép.
	local sweep = Instance.new("Frame")
	sweep.Name = "Sweep"
	sweep.BackgroundTransparency = 1
	sweep.Size = UDim2.fromScale(1, 1)
	sweep.Visible = false
	sweep.Parent = box
	local hand = Instance.new("Frame")
	hand.Name = "Hand"
	hand.AnchorPoint = Vector2.new(0.5, 1)
	hand.Position = UDim2.fromScale(0.5, 0.5)
	hand.Size = UDim2.new(0, 3, 0.5, -2)
	hand.BackgroundColor3 = Color3.fromRGB(122, 92, 220)
	hand.BackgroundTransparency = 0.25
	hand.BorderSizePixel = 0
	hand.Parent = sweep

	-- Số giây còn lại ở góc dưới phải (choáng).
	local badge = Instance.new("TextLabel")
	badge.Name = "Seconds"
	badge.AnchorPoint = Vector2.new(0.5, 0.5)
	badge.Position = UDim2.new(1, -2, 1, -2)
	badge.Size = UDim2.fromOffset(math.floor(size * 0.45), math.floor(size * 0.45))
	badge.BackgroundColor3 = OUTLINE
	badge.TextColor3 = WHITE
	badge.TextScaled = true
	badge.FontFace = Font.new(Tokens.font.family, Enum.FontWeight.ExtraBold)
	badge.Visible = false
	badge.ZIndex = 3
	badge.Parent = box
	local badgeCorner = Instance.new("UICorner")
	badgeCorner.CornerRadius = UDim.new(0.5, 0)
	badgeCorner.Parent = badge

	-- Dấu tạm dừng (căn cứ): hai vạch trong chấm tối ở góc trên phải.
	local pause = Instance.new("Frame")
	pause.Name = "Pause"
	pause.AnchorPoint = Vector2.new(0.5, 0.5)
	pause.Position = UDim2.new(1, -2, 0, 2)
	pause.Size = UDim2.fromOffset(math.floor(size * 0.42), math.floor(size * 0.42))
	pause.BackgroundColor3 = OUTLINE
	pause.Visible = false
	pause.ZIndex = 3
	pause.Parent = box
	local pauseCorner = Instance.new("UICorner")
	pauseCorner.CornerRadius = UDim.new(0.5, 0)
	pauseCorner.Parent = pause
	for i, x in { 0.36, 0.64 } do
		local bar = Instance.new("Frame")
		bar.Name = `Bar{i}`
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale(x, 0.5)
		bar.Size = UDim2.fromScale(0.16, 0.5)
		bar.BackgroundColor3 = WHITE
		bar.BorderSizePixel = 0
		bar.ZIndex = 4
		bar.Parent = pause
	end

	return box, stroke, glyph, sweep, badge, pause
end

type Slot = {
	box: Frame,
	stroke: UIStroke,
	glyph: GuiObject,
	sweep: Frame,
	badge: TextLabel,
	pause: Frame,
	since: number,
}

-- `size`: cạnh ô (40 trên PC, 34 trên điện thoại); `perRow`: số ô một hàng (nil là không giới hạn).
function StatusIcons.create(parent: Instance, size: number, perRow: number?): Icons
	local row = Instance.new("Frame")
	row.Name = "StatusIcons"
	row.BackgroundTransparency = 1
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.Size = UDim2.fromOffset(0, 0)
	row.Visible = false
	row.Parent = parent
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(size, size)
	grid.CellPadding = UDim2.fromOffset(8, 8)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.FillDirectionMaxCells = perRow or 0
	grid.Parent = row

	local slots: { [string]: Slot } = {}
	local order = 0
	local stunUntil = 0
	local stunTotal = 1
	local isPaused = false
	local pausedStun: number? = nil

	local function style(slot: Slot, now: number)
		local fresh = not isPaused and now - slot.since < Fx.newHighlight
		slot.stroke.Color = if fresh then ACCENT else OUTLINE
		slot.box.BackgroundColor3 = if isPaused then PAUSED_BG else WHITE
		if slot.glyph:IsA("ImageLabel") then
			slot.glyph.ImageTransparency = if isPaused then 0.45 else 0
		elseif slot.glyph:IsA("TextLabel") then
			slot.glyph.TextTransparency = if isPaused then 0.45 else 0
		end
		slot.pause.Visible = isPaused
	end

	local function updateStun(now: number)
		local slot = slots.stun
		if slot == nil then
			return
		end
		local left = if isPaused then (pausedStun or 0) else math.max(0, stunUntil - now)
		slot.badge.Visible = left > 0
		slot.badge.Text = Text.number(math.ceil(left))
		slot.sweep.Visible = left > 0
		slot.sweep.Rotation = (1 - left / math.max(stunTotal, 0.01)) * 360
	end

	local stepped = RunService.RenderStepped:Connect(function()
		if not row.Visible then
			return
		end
		local now = os.clock()
		for _, slot in slots do
			style(slot, now)
		end
		updateStun(now)
	end)
	row.Destroying:Connect(function()
		stepped:Disconnect()
	end)

	return {
		instance = row,
		set = function(ids: { string }, stunLeft: number?, paused: boolean)
			local now = os.clock()
			isPaused = paused
			local keep: { [string]: boolean } = {}
			for _, id in ids do
				keep[id] = true
				if slots[id] == nil then
					order += 1
					local box, stroke, glyph, sweep, badge, pause = makeIcon(id, size)
					box.LayoutOrder = order
					box.Parent = row
					slots[id] = {
						box = box,
						stroke = stroke,
						glyph = glyph,
						sweep = sweep,
						badge = badge,
						pause = pause,
						since = now,
					}
				end
			end
			for id, slot in slots do
				if not keep[id] then
					slot.box:Destroy()
					slots[id] = nil
				end
			end
			if stunLeft and stunLeft > 0 then
				if paused then
					pausedStun = stunLeft
				else
					-- Dính lại choáng thì đếm lại từ đầu.
					stunUntil = now + stunLeft
					stunTotal = math.max(stunLeft, 0.01)
					if slots.stun then
						slots.stun.since = now
					end
				end
			end
			row.Visible = next(slots) ~= nil
			for _, slot in slots do
				style(slot, now)
			end
			updateStun(now)
		end,
	}
end

return StatusIcons
