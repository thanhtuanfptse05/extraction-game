-- Run as a temporary Play client LocalScript in the offline QS9 fitting room.
-- Only the review camera and dummies in this Play session are affected.
assert(
	game:GetService("RunService"):IsStudio()
		and game.PlaceId == 0
		and workspace:GetAttribute("StudioTestNoSave")
		and workspace:GetAttribute("DesertFitFull"),
	"Use the local fitting room in Play"
)
assert(not workspace:FindFirstChild("MaterialProofs"), "Material comparison already active")
local player = game.Players.LocalPlayer
local service = game:GetService("AssetService")
local root = Instance.new("Folder")
root.Name = "MaterialProofs"
root.Parent = workspace
local center = Vector3.new(81, 191, 291)
local function plate(size, off, colour)
	local b = Instance.new("Part")
	b.Size = size
	b.CFrame = CFrame.new(center + off)
	b.Material = Enum.Material.SmoothPlastic
	b.Color = colour
	b.Anchored = true
	b.CanCollide = false
	b.CastShadow = false
	b.Parent = root
end
plate(Vector3.new(0.5, 43, 78), Vector3.new(-10, 0, 0), Color3.fromRGB(119, 129, 145))
local maps = {}
for _, style in { "A", "B", "C" } do
	maps[style] = {}
	for _, size in { 512, 1024 } do
		local function image(kind)
			local uri = "rbxasset://DesertR15/QS9Samples/" .. style .. "-" .. size .. "-" .. kind .. ".png"
			return Content.fromObject(assert(service:CreateEditableImageAsync(Content.fromUri(uri))))
		end
		local surface = service:CreateSurfaceAppearanceAsync({
			ColorMap = image("color"),
			RoughnessMap = image("rough"),
			MetalnessMap = image("metal"),
		})
		surface.Name = "FieldFinish"
		maps[style][size] = surface
	end
end
local posed = {}
for _, id in { 4, 6, 10, 12 } do
	posed[id] = {}
	for i, style in { "A", "B", "C" } do
		local m = workspace.Desert_R15["R15_" .. id]:Clone()
		for _, o in m:GetDescendants() do
			local size = o:GetAttribute("FieldSize")
			if size then
				local old = o:FindFirstChildOfClass("SurfaceAppearance")
				if old then
					old:Destroy()
				end
				maps[style][size]:Clone().Parent = o
			end
			if o:IsA("BasePart") then
				o.Anchored = true
				o.CanCollide = false
				o.LocalTransparencyModifier = 0
			end
		end
		if style == "C" then
			local ink = Instance.new("Highlight")
			ink.OutlineColor = Color3.fromRGB(17, 18, 35)
			ink.FillTransparency = 1
			ink.DepthMode = Enum.HighlightDepthMode.Occluded
			ink.Parent = m["GT" .. id]
			ink:Clone().Parent = m["MU" .. id]
		end
		m.Name = style .. id
		m.Parent = root
		posed[id][i] = m
	end
end
local layout = Instance.new("ScreenGui")
layout.Name = "ReviewMaterials"
layout.IgnoreGuiInset = true
layout.Parent = player.PlayerGui
for _, g in player.PlayerGui:GetChildren() do
	if g:IsA("ScreenGui") and g ~= layout then
		g.Enabled = false
	end
end
for i, label in { "A    SƠN LÌ", "B    KIM LOẠI XƯỚC", "C    HOẠT HÌNH" } do
	local text = Instance.new("TextLabel")
	text.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
	text.BackgroundTransparency = 0.04
	text.TextColor3 = Color3.fromRGB(245, 245, 245)
	text.Font = Enum.Font.GothamBold
	text.TextSize = 17
	text.Text = label
	text.Size = UDim2.new(0.325, 0, 0, 46)
	text.AnchorPoint = Vector2.new(0.5, 1)
	text.Position = UDim2.fromScale((i - 0.5) / 3, 0.97)
	text.BorderSizePixel = 0
	text.Parent = layout
end
root:SetAttribute("Kit", 4)
root:SetAttribute("Yaw", 0)
game:GetService("RunService"):BindToRenderStep("SwatchCamera", Enum.RenderPriority.Last.Value + 12, function()
	local c = workspace.CurrentCamera
	c.FieldOfView = 10
	local aim = center + Vector3.new(0, 0.827, 0)
	local width = 14.32
	local z = width * c.ViewportSize.Y / c.ViewportSize.X * 0.5 / math.tan(math.rad(5))
	c.CFrame = CFrame.lookAt(aim + Vector3.new(z, 0.52, 0), aim)
	c.Focus = CFrame.new(aim)
	for id, set in posed do
		local top = if id == root:GetAttribute("Kit") then 0 else -32
		for i, m in set do
			local p = center + Vector3.new(0, top, (2 - i) * width / 3)
			local toCamera = math.atan((p.Z - center.Z) / z)
			m:PivotTo(CFrame.new(p) * CFrame.Angles(0, -math.pi / 2 + root:GetAttribute("Yaw") + toCamera, 0))
		end
	end
end)
script:SetAttribute("result", "ready")
