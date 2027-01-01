-- LocalScript in PlayerGui, offline Base, after equipping M4A1. Leave the player still in open ground.
local player = game:GetService("Players").LocalPlayer
local actor = player.Character
local camera = workspace.CurrentCamera
local input = require(game.ReplicatedStorage.Shared.Util.InputActions)
local http = game:GetService("HttpService")
local results = {}
local wall = Instance.new("Part")
wall.Name = "FittingRoomWallTest"
wall.Size = Vector3.new(9, 10, 0.2)
wall.Anchored = true
wall.CanCollide = false
wall.CanTouch = false
wall.CanQuery = true
wall.CastShadow = false

local function visibility(label, distance, expected)
	local d = (camera.CFrame.Position - camera.Focus.Position).Magnitude
	local n = 0
	local worst = math.abs(actor.Head.LocalTransparencyModifier - expected)
	for _, part in actor.DesertPreview:GetDescendants() do
		if part:IsA("MeshPart") then
			n += 1
			worst = math.max(worst, math.abs(part.LocalTransparencyModifier - expected))
		end
	end
	table.insert(results, {
		label,
		math.round(d * 100) / 100,
		math.round(camera.FieldOfView),
		n,
		math.round(actor.Head.LocalTransparencyModifier * 100) / 100,
		math.round(worst * 100) / 100,
	})
	script:SetAttribute("Rows", http:JSONEncode(results))
	assert(n >= 4 and worst < 0.02, label .. " incorrect visibility")
	assert(not distance or math.abs(d - distance) < 0.02, label .. " incorrect distance")
end

local function check()
	assert(
		game:GetService("RunService"):IsStudio()
			and game.PlaceId == 0
			and game.GameId == 0
			and workspace:GetAttribute("StudioTestNoSave")
			and workspace:GetAttribute("StudioUseRealData") == false
			and workspace:GetAttribute("FieldReady")
			and workspace:GetAttribute("DesertFitFull")
			and actor.HeldItem:GetAttribute("Gun") == "m4a1",
		"Use a loaded offline fitting room with M4A1"
	)
	local start = camera.Focus.Position
	local rotation = camera.CFrame.Rotation
	local initialFov = camera.FieldOfView
	visibility("open", 4, 0)
	for _, sample in { { 2.3, 0 }, { 1.57, 0.5 }, { 0.85, 1 }, { 0.5, 1 } } do
		-- Half the wall thickness plus the camera's clearance.
		wall.CFrame = CFrame.new(start - rotation.LookVector * (sample[1] + 0.6)) * rotation
		wall.Parent = workspace:FindFirstChild("Map") or workspace
		task.wait(0.4)
		visibility("wall", sample[1], sample[2])
	end
	assert(input.trigger("aim", "begin"), "aim unavailable")
	task.wait(0.6)
	visibility("aim", nil, 1)
	assert(camera.FieldOfView < initialFov - 1, "not aiming")
	input.trigger("aim", "end")
	task.wait(0.6)
	visibility("release", 0.5, 1)
	assert(input.trigger("inspect", "begin"), "inspect unavailable")
	task.wait(1)
	assert(camera:FindFirstChild("GunInspectArms"), "missing arms")
	wall.Parent = nil
	task.wait(0.4)
	visibility("inspect", nil, 1)
	local limit = os.clock() + 16
	while camera:FindFirstChild("GunInspectArms") and os.clock() < limit do
		task.wait(0.1)
	end
	assert(not camera:FindFirstChild("GunInspectArms"), "inspect timeout")
	task.wait(0.5)
	visibility("back", 4, 0)
	assert(math.abs(camera.FieldOfView - initialFov) < 0.1, "field of view not restored")
	return "PASS"
end

local ok, result = pcall(check)
wall:Destroy()
if not ok and input.isHolding("aim") then
	input.trigger("aim", "end")
end
script:SetAttribute("Result", tostring(result))
