-- Run in a fresh LocalScript in PlayerGui after equipping the preview M4A1.
local player = game:GetService("Players").LocalPlayer
local actor = player.Character
local input = require(game.ReplicatedStorage.Shared.Util.InputActions)
local tryOn = game.ReplicatedStorage.DesertFit.TryOn
local camera = workspace.CurrentCamera
local step = game:GetService("RunService")

-- Rows hold the starting ID, wrong parts before and during aim, new ID, total parts,
-- parts incorrectly visible after switching, and parts still hidden after releasing aim.
local function sample(id, hidden)
	local n, bad = 0, 0
	local gear = actor.DesertPreview
	for _, p in gear:GetDescendants() do
		if p:IsA("MeshPart") then
			n += 1
			local visible = p.LocalTransparencyModifier
			if (hidden and visible < 0.99) or (not hidden and visible > 0.01) then
				bad += 1
			end
			assert(p:FindFirstChild("FieldFinish"), "finish absent")
		end
	end
	assert(gear:FindFirstChild("GT" .. id) and gear:FindFirstChild("MU" .. id), "wrong preview")
	local expected = 0
	for _, prefix in { "GT", "MU" } do
		for _, part in game.ReplicatedStorage.DesertFit[prefix .. id]:GetDescendants() do
			if part:IsA("MeshPart") then
				expected += 1
			end
		end
	end
	assert(n == expected and expected > 0, "missing part")
	assert(
		(if hidden then actor.Head.LocalTransparencyModifier > 0.99 else actor.Head.LocalTransparencyModifier < 0.01),
		"head state"
	)
	return n, bad
end

local function check()
	assert(
		step:IsStudio()
			and game.PlaceId == 0
			and game.GameId == 0
			and workspace:GetAttribute("StudioTestNoSave")
			and workspace:GetAttribute("StudioUseRealData") == false
			and workspace:GetAttribute("FieldReady")
			and workspace:GetAttribute("DesertFitFull")
			and actor.HeldItem:GetAttribute("Gun") == "m4a1",
		"Use a fully loaded offline fitting room with M4A1"
	)
	local start = actor:GetAttribute("DesertArmor")
	assert(start and start > 0 and actor:GetAttribute("DesertHelmet") == start, "Select a matching kit first")
	local rows = {}
	local idleFov = camera.FieldOfView
	for i = 0, 11 do
		local current = (start - 1 + i) % 12 + 1
		local nextId = current % 12 + 1
		local _, before = sample(current, false)
		assert(input.trigger("aim", "begin"), "aim unavailable")
		task.wait(0.53)
		local adsFov = camera.FieldOfView
		assert(adsFov < idleFov - 1, "wait for gun draw")
		local _, ads = sample(current, true)
		tryOn:FireServer("Equals")
		local t = os.clock()
		repeat
			step.RenderStepped:Wait()
		until actor:GetAttribute("DesertArmor") == nextId or os.clock() - t > 2
		task.wait(0.24)
		assert(math.abs(camera.FieldOfView - adsFov) < 0.1, "lost aim")
		local n, swap = sample(nextId, true)
		assert(input.trigger("aim", "end"), "failed to release aim")
		task.wait(0.5)
		assert(math.abs(camera.FieldOfView - idleFov) < 0.1, "failed to leave aim")
		local _, back = sample(nextId, false)
		table.insert(rows, { current, before, ads, nextId, n, swap, back })
		script:SetAttribute("Rows", game:GetService("HttpService"):JSONEncode(rows))
	end
	for _, row in rows do
		if row[2] + row[3] + row[6] + row[7] > 0 then
			return "FAIL visibility"
		end
	end
	return "PASS"
end

local ok, result = pcall(check)
if not ok and input.isHolding("aim") then
	input.trigger("aim", "end")
end
script:SetAttribute("Result", tostring(result))
