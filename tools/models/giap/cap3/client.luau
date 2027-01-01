-- Local QA shortcuts. P cycles front, three-quarter, back, and the original camera.
local run = game:GetService("RunService")
if not run:IsStudio() or not workspace:GetAttribute("DesertFitQA") then
	return
end
local input = game:GetService("UserInputService")
local player = game:GetService("Players").LocalPlayer
local remote = game:GetService("ReplicatedStorage"):WaitForChild("DesertFit"):WaitForChild("TryOn")

local index = 0
local angles = { 0, 0.71, math.pi }
local original
local hudState = {}
local hide = {
	BaseHud = true,
	Dock = true,
	CombatHud = true,
	QuestTrackerHud = true,
	Minimap = true,
	StatusHud = true,
	ProgressHud = true,
	VersionLabel = true,
	SettingsHud = true,
	SquadChip = true,
	RoomHud = true,
	MailboxBadgeHud = true,
	PvpHud = true,
}
local function isolate(enabled)
	if enabled then
		for _, gui in player.PlayerGui:GetChildren() do
			if hide[gui.Name] and gui:IsA("ScreenGui") and gui.Enabled then
				hudState[gui] = true
				gui.Enabled = false
			end
		end
	else
		for gui in hudState do
			if gui.Parent then
				gui.Enabled = true
			end
		end
		table.clear(hudState)
	end
end
local function frame()
	local c = player.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local cam = workspace.CurrentCamera
	-- Inspect owns the camera until the weapon and the temporary arms leave.
	if not cam or cam:FindFirstChild("GunInspectArms") then
		return
	end
	local at = root.Position + Vector3.new(0, 0.916, 0)
	local dir = CFrame.Angles(0, angles[index], 0):VectorToWorldSpace(root.CFrame.LookVector)
	cam.CFrame = CFrame.lookAt(at + dir * 9.75 + Vector3.new(0, 0.46, 0), at)
	cam.Focus = CFrame.new(at)
	cam.FieldOfView = math.max(31, math.deg(2 * math.atan(2.8 * cam.ViewportSize.Y / (9.75 * cam.ViewportSize.X))))
end
input.InputBegan:Connect(function(io, done)
	if done or input:GetFocusedTextBox() then
		return
	end
	local key = io.KeyCode.Name
	if
		key == "LeftBracket"
		or key == "RightBracket"
		or key == "BackSlash"
		or key == "U"
		or (workspace:GetAttribute("DesertFitFull") and (key == "Minus" or key == "Equals" or key == "G"))
	then
		remote:FireServer(key)
	elseif key == "P" then
		index = (index + 1) % 4
		if index == 1 then
			original = workspace.CurrentCamera.FieldOfView
			isolate(true)
			run:BindToRenderStep("DesertFitCamera", Enum.RenderPriority.Last.Value, frame)
		elseif index == 0 then
			run:UnbindFromRenderStep("DesertFitCamera")
			workspace.CurrentCamera.FieldOfView = original
			isolate(false)
		end
	end
end)

-- Do this on the preview client. EditableImage content cannot replicate.
-- TextureID remains visible in Edit and if the client's image budget is full.
local function applyFinish()
	if not workspace:GetAttribute("DesertFitFull") or game.PlaceId ~= 0 then
		return
	end
	local service = game:GetService("AssetService")
	local maps = {}
	for _, size in { 512, 1024 } do
		local function image(kind)
			local uri = "rbxasset://DesertR15/"
				.. workspace:GetAttribute("DesertFitQA")
				.. "/field-"
				.. size
				.. "-"
				.. kind
				.. ".png"
			local obj = service:CreateEditableImageAsync(Content.fromUri(uri))
			assert(obj, "Local armour atlas")
			return Content.fromObject(obj)
		end
		local ok, s = pcall(function()
			return service:CreateSurfaceAppearanceAsync({
				ColorMap = image("color"),
				RoughnessMap = image("rough"),
				MetalnessMap = image("metal"),
			})
		end)
		if ok then
			s.Name = "FieldFinish"
			maps[size] = s
		else
			warn("Local armour texture fallback", size, s)
		end
	end
	local function apply(obj)
		if not obj:IsA("MeshPart") or obj:FindFirstChild("FieldFinish") then
			return
		end
		local size = obj:GetAttribute("FieldSize")
		if size and maps[size] then
			maps[size]:Clone().Parent = obj
		end
	end
	workspace.DescendantAdded:Connect(apply)
	local function scan(root)
		if root then
			for _, obj in root:GetDescendants() do
				apply(obj)
			end
		end
	end
	scan(workspace:FindFirstChild("Desert_R15"))
	for _, p in game:GetService("Players"):GetPlayers() do
		scan(p.Character)
	end
	workspace:SetAttribute("FieldReady", maps[512] ~= nil and maps[1024] ~= nil)
end
task.spawn(applyFinish)
