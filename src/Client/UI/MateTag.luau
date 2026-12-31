--!strict
-- Tên và thanh máu trên đầu đồng đội (bản vẽ GĐ3.1-3 mục 2): chữ xanh lam, thanh máu đỏ ngắn. BillboardGui để
-- AlwaysOnTop = false nên bị vật cản che thì ẩn, như nhìn bằng mắt. Xa quá Config/Downed.mateTagDistance thì ẩn.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Downed)
local Label = require(script.Parent.Kit.Label)
local Theme = require(script.Parent.Theme)

export type MateTag = {
	set: (name: string, health: number, visible: boolean) -> (),
	destroy: () -> (),
}

local NAME = Color3.fromHex("#8EC5FF")
local OUTLINE = Color3.fromHex("#1B2340")

local MateTag = {}

function MateTag.create(parent: Instance, adornee: BasePart): MateTag
	local gui = Instance.new("BillboardGui")
	gui.Name = "MateTag"
	gui.AutoLocalize = false -- tên người chơi, không dịch
	gui.Adornee = adornee
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.Size = UDim2.fromOffset(140, 34)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 2.2, 0)
	gui.MaxDistance = Config.mateTagDistance
	gui.ResetOnSpawn = false

	local name = Instance.new("TextLabel")
	name.Name = "Name"
	name.BackgroundTransparency = 1
	name.Size = UDim2.new(1, 0, 0, 20)
	name.FontFace = Label.font("small", true)
	name.TextSize = 16
	name.TextColor3 = NAME
	name.BackgroundColor3 = Theme.panel
	name.BackgroundTransparency = 0.18
	name.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 5)
	corner.Parent = name
	name.Parent = gui

	local track = Instance.new("Frame")
	track.Name = "Health"
	track.AnchorPoint = Vector2.new(0.5, 0)
	track.Position = UDim2.new(0.5, 0, 0, 23)
	track.Size = UDim2.fromOffset(64, 7)
	track.BackgroundColor3 = OUTLINE
	track.BackgroundTransparency = 0.2
	track.BorderSizePixel = 0
	track.Parent = gui
	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(0.5, 0)
	trackCorner.Parent = track
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Theme.red
	fill.BorderSizePixel = 0
	fill.Parent = track
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0.5, 0)
	fillCorner.Parent = fill

	gui.Parent = parent

	return {
		set = function(text: string, health: number, visible: boolean)
			gui.Enabled = visible
			name.Text = text -- i18n-ignore: tên người chơi
			local value = math.clamp(health, 0, 1)
			fill.Size = UDim2.fromScale(value, 1)
			fill.Visible = value > 0
		end,
		destroy = function()
			gui:Destroy()
		end,
	}
end

return MateTag
