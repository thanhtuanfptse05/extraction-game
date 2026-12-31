--!strict
-- Đồng hồ rút ở giữa phía trên (màn 1 của docs/design/ui-chang-a.png): viền xanh lá,
-- chữ "Đang rút" và số giây còn lại có một chữ số thập phân. Chỉ hiện khi đứng trong vòng rút.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Text = require(ReplicatedStorage.Shared.Util.Text)
local Theme = require(script.Parent.Theme)

export type Hud = {
	-- `left` = số giây còn lại, nil = ẩn
	setExtract: (left: number?) -> (),
}

local RaidHud = {}

function RaidHud.create(parent: Instance): Hud
	local gui = Instance.new("ScreenGui")
	gui.Name = "RaidHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 12
	local scale = Instance.new("UIScale")
	scale.Parent = gui
	local panel = Theme.panelFrame("Extract")
	local function rescale()
		local camera = workspace.CurrentCamera
		local height = if camera then camera.ViewportSize.Y else 900
		scale.Scale = math.clamp(height / 900, 0.8, 1.5)
		-- Top buttons use unscaled offsets and end at 42 px.
		panel.Position = UDim2.new(0.5, 0, 0, math.ceil(50 / scale.Scale))
	end
	rescale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end

	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Size = UDim2.fromOffset(0, 0)
	panel.AutomaticSize = Enum.AutomaticSize.XY
	panel.Visible = false
	panel.Parent = gui
	local stroke = panel:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = Theme.green
		stroke.Transparency = 0
		stroke.Thickness = 2
	end
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 6)
	padding.PaddingBottom = UDim.new(0, 6)
	padding.PaddingLeft = UDim.new(0, 22)
	padding.PaddingRight = UDim.new(0, 22)
	padding.Parent = panel
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Padding = UDim.new(0, 0)
	list.Parent = panel

	local title = Theme.label("Title", 19)
	title.LayoutOrder = 1
	title.TextColor3 = Theme.green
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.TextWrapped = false
	title.AutomaticSize = Enum.AutomaticSize.X
	title.Size = UDim2.fromOffset(0, 25)
	title.Parent = panel

	local seconds = Theme.label("Seconds", 30)
	seconds.LayoutOrder = 2
	seconds.TextXAlignment = Enum.TextXAlignment.Center
	seconds.TextWrapped = false
	seconds.AutomaticSize = Enum.AutomaticSize.X
	seconds.Size = UDim2.fromOffset(0, 36)
	seconds.Parent = panel

	local current: number? = nil
	local function render()
		local left = current
		panel.Visible = left ~= nil
		if left then
			title.Text = Text.get("raid.extracting")
			seconds.Text = Text.fixed(math.max(0, left), 1)
		end
	end
	Text.onLanguageChanged(render)
	gui.Parent = parent

	return {
		setExtract = function(left: number?)
			current = left
			render()
		end,
	}
end

return RaidHud
