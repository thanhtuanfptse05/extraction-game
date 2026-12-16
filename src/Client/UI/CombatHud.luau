--!strict
-- Tâm ngắm động (giữa màn hình) và ô vũ khí, số đạn (góc dưới phải). Màn 1 của docs/design/ui-chang-a.png.
--   * Tâm ngắm: bốn vạch, khoảng hở bằng đúng độ lệch hiện tại của súng (to khi chạy, nhỏ khi ngắm).
--   * Trúng thì vạch đỏ lóe lên; trúng đầu hoặc hạ gục thì to hơn.
--   * Ô vũ khí: tên vũ khí, đạn trong băng / đạn trong balo; đang thay đạn có thanh tiến trình.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Combat)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Theme = require(script.Parent.Theme)

export type WeaponView = {
	item: string?,
	mag: number?,
	reserve: number?,
	reloadEnds: number?,
	reloadTotal: number?,
}

export type Hud = {
	gui: ScreenGui,
	setSpread: (degrees: number, visible: boolean) -> (),
	flashHit: (headshot: boolean, killed: boolean) -> (),
	setWeapon: (WeaponView) -> (),
	tick: () -> (),
}

local CombatHud = {}

local TICK_LENGTH = 8
local TICK_WIDTH = 2

function CombatHud.create(parent: Instance): Hud
	local gui = Instance.new("ScreenGui")
	gui.Name = "CombatHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 10

	local scale = Instance.new("UIScale")
	scale.Parent = gui
	local function rescale()
		local camera = workspace.CurrentCamera
		local height = if camera then camera.ViewportSize.Y else 900
		scale.Scale = math.clamp(height / 900, 0.8, 1.5)
	end
	rescale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end

	-- Tâm ngắm
	local cross = Instance.new("Frame")
	cross.Name = "Crosshair"
	cross.AnchorPoint = Vector2.new(0.5, 0.5)
	cross.Position = UDim2.fromScale(0.5, 0.5)
	cross.Size = UDim2.fromOffset(0, 0)
	cross.BackgroundTransparency = 1
	cross.Parent = gui
	local ticks: { Frame } = {}
	local directions = { Vector2.new(0, -1), Vector2.new(0, 1), Vector2.new(-1, 0), Vector2.new(1, 0) }
	for i, dir in directions do
		local tick = Instance.new("Frame")
		tick.Name = `Tick{i}`
		tick.AnchorPoint = Vector2.new(0.5, 0.5)
		tick.BorderSizePixel = 0
		tick.BackgroundColor3 = Theme.text
		tick.Size = if dir.X == 0
			then UDim2.fromOffset(TICK_WIDTH, TICK_LENGTH)
			else UDim2.fromOffset(TICK_LENGTH, TICK_WIDTH)
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1
		stroke.Transparency = 0.6
		stroke.Parent = tick
		tick.Parent = cross
		ticks[i] = tick
	end
	local dot = Instance.new("Frame")
	dot.Name = "Dot"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Size = UDim2.fromOffset(2, 2)
	dot.BorderSizePixel = 0
	dot.BackgroundColor3 = Theme.text
	dot.Parent = cross

	local hitUntil = 0
	local hitBig = false

	local function setSpread(degrees: number, visible: boolean)
		cross.Visible = visible
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end
		-- Khoảng hở (pixel, trước UIScale) ứng đúng với góc lệch trên màn hình.
		local half = math.tan(math.rad(camera.FieldOfView / 2))
		local pixels = math.tan(math.rad(degrees)) / half * (camera.ViewportSize.Y / 2) / scale.Scale
		local gap = math.max(Config.crosshairMinGap, pixels)
		local hit = os.clock() < hitUntil
		for i, dir in directions do
			local tick = ticks[i]
			tick.Position = UDim2.fromOffset(dir.X * (gap + TICK_LENGTH / 2), dir.Y * (gap + TICK_LENGTH / 2))
			tick.BackgroundColor3 = if hit then Theme.red else Theme.text
		end
		dot.BackgroundColor3 = if hit then Theme.red else Theme.text
		dot.Size = if hit and hitBig then UDim2.fromOffset(5, 5) else UDim2.fromOffset(2, 2)
	end

	-- Ô vũ khí góc dưới phải
	local panel = Theme.panelFrame("Weapon")
	panel.AnchorPoint = Vector2.new(1, 1)
	panel.Position = UDim2.new(1, -14, 1, -34) -- chừa chỗ cho dòng số phiên bản bên dưới
	panel.Size = UDim2.fromOffset(120, 0)
	panel.AutomaticSize = Enum.AutomaticSize.XY
	panel.Parent = gui
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = panel
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.HorizontalAlignment = Enum.HorizontalAlignment.Right
	list.Padding = UDim.new(0, 2)
	list.Parent = panel

	local nameLabel = Theme.label("Name", 12, true)
	nameLabel.LayoutOrder = 1
	nameLabel.AutomaticSize = Enum.AutomaticSize.XY
	nameLabel.Size = UDim2.fromOffset(0, 14)
	nameLabel.TextWrapped = false
	nameLabel.TextXAlignment = Enum.TextXAlignment.Right
	nameLabel.Parent = panel

	local ammoRow = Instance.new("Frame")
	ammoRow.Name = "Ammo"
	ammoRow.LayoutOrder = 2
	ammoRow.BackgroundTransparency = 1
	ammoRow.AutomaticSize = Enum.AutomaticSize.XY
	ammoRow.Size = UDim2.fromOffset(0, 0)
	ammoRow.Parent = panel
	local rowList = Instance.new("UIListLayout")
	rowList.FillDirection = Enum.FillDirection.Horizontal
	rowList.VerticalAlignment = Enum.VerticalAlignment.Bottom
	rowList.SortOrder = Enum.SortOrder.LayoutOrder
	rowList.Padding = UDim.new(0, 4)
	rowList.Parent = ammoRow
	local magLabel = Theme.label("Mag", 30)
	magLabel.LayoutOrder = 1
	magLabel.AutomaticSize = Enum.AutomaticSize.XY
	magLabel.Size = UDim2.fromOffset(0, 0)
	magLabel.TextWrapped = false
	magLabel.Parent = ammoRow
	local reserveLabel = Theme.label("Reserve", 16, true)
	reserveLabel.LayoutOrder = 2
	reserveLabel.AutomaticSize = Enum.AutomaticSize.XY
	reserveLabel.Size = UDim2.fromOffset(0, 0)
	reserveLabel.TextWrapped = false
	reserveLabel.Parent = ammoRow

	local reloadTrack, reloadFill = Theme.bar("Reload", 4, Theme.orange)
	reloadTrack.LayoutOrder = 3
	reloadTrack.Size = UDim2.fromOffset(110, 4)
	reloadTrack.Visible = false
	reloadTrack.Parent = panel

	local view: WeaponView = {}

	local function render()
		local def = if view.item then Items.byId[view.item] else nil
		local reloading = view.reloadEnds ~= nil and os.clock() < (view.reloadEnds :: number)
		if reloading then
			nameLabel.Text = Text.get("hud.reloading")
			nameLabel.TextColor3 = Theme.orange
		else
			nameLabel.Text = if def then Text.get(def.nameKey) else Text.get("hud.no_weapon")
			nameLabel.TextColor3 = Theme.textDim
		end
		local isGun = view.mag ~= nil
		ammoRow.Visible = isGun
		if isGun then
			local mag = view.mag :: number
			magLabel.Text = Text.number(mag)
			magLabel.TextColor3 = if mag <= 0 then Theme.red else Theme.text
			reserveLabel.Text = Text.get("hud.ammo_reserve", { count = Text.number(view.reserve or 0) })
		end
		reloadTrack.Visible = reloading
		if reloading then
			local total = view.reloadTotal or 1
			local left = (view.reloadEnds :: number) - os.clock()
			reloadFill.Size = UDim2.fromScale(math.clamp(1 - left / total, 0, 1), 1)
		end
	end

	Text.onLanguageChanged(render)
	gui.Parent = parent
	render()

	return {
		gui = gui,
		setSpread = setSpread,
		flashHit = function(headshot: boolean, killed: boolean)
			hitUntil = os.clock() + (if killed then 0.3 else 0.12)
			hitBig = headshot or killed
		end,
		setWeapon = function(newView: WeaponView)
			view = newView
			render()
		end,
		tick = function()
			if view.reloadEnds ~= nil then
				render()
			end
		end,
	}
end

return CombatHud
