-- Offline QA only. Install as a temporary StarterPlayerScripts LocalScript in the isolated Raid copy.
-- Run once with desktop input and once with Studio touch simulation. Observe workspace.Report.
assert(
	game:GetService("RunService"):IsStudio()
		and game.PlaceId == 0
		and workspace:GetAttribute("StudioTestNoSave")
		and not workspace:GetAttribute("StudioUseRealData")
		and workspace:GetAttribute("QAOffline") == 4,
	"Offline no-save Raid fixture required"
)
local p = game.Players.LocalPlayer
local deadline = os.clock() + 30
repeat
	task.wait(0.2)
until os.clock() > deadline
	or (p.Character and p.Character:FindFirstChild("HeldItem") and p.Character.HeldItem:GetAttribute("Gun"))
assert(p.Character and p.Character:FindFirstChild("HeldItem"), "No starting gun")
task.wait(3)
local sh = game.ReplicatedStorage.Shared
local c = p.Character
local sp = require(sh.Models.Spawner)
local gm = require(sh.Models.GunModels)
local gc = require(sh.Models.GunClip)
local act = require(sh.Util.InputActions)
local list = {}
for _, g in require(sh.Config.Guns).byItem do
	table.insert(list, g)
end
table.sort(list)
local cam = workspace.CurrentCamera

if c:FindFirstChild("HeldItem") then
	c.HeldItem:Destroy()
	task.wait(0.25)
end
local rs = game:GetService("RunService")
local function run(g)
	local clip = gm.library(g).clips.inspect
	local sec = gc.seconds(clip)
	local m = assert(gm.build(g))
	m.Name = "HeldItem"
	m:SetAttribute("ItemId", "wpn_" .. g)
	assert(sp.attach(m, c), "No grip")
	local main = m:FindFirstChild("GunGrip", true).Part1
	task.wait(1.55)
	local prev = act.isAvailable("inspect")
	act.setAvailable("inspect", true)
	assert(act.trigger("inspect", "begin"), "Inspect unavailable")
	local t = os.clock()

	local n, miss, off, colors, jump = 0, 0, 0, 0, 0
	local last
	workspace:SetAttribute("Shot", g)
	repeat
		rs.RenderStepped:Wait()
		local a = cam:FindFirstChild("GunInspectArms")
		local dt = os.clock() - t
		if not a and dt > 0.25 then
			break
		end
		if a and dt > 0.35 and dt < sec - 0.35 then
			n += 1
			local pos = cam:WorldToViewportPoint(main.Position)
			local vis = true
			local size = cam.ViewportSize
			local slope = math.tan(math.rad(cam.FieldOfView * 0.5))
			for _, part in m:GetChildren() do
				if part:IsA("BasePart") and part.Transparency < 1 then
					local cf = cam.CFrame:ToObjectSpace(part.CFrame)
					local h = part.Size * 0.5
					for _, s in { 1, -1 } do
						for _, v in { 1, -1 } do
							for _, w in { 1, -1 } do
								local point = cf * Vector3.new(s * h.X, v * h.Y, w * h.Z)
								if
									math.abs(point.Y) > -point.Z * slope
									or math.abs(point.X) > -point.Z * slope * size.X / size.Y
								then
									vis = false
								end
							end
						end
					end
				end
			end
			if not vis then
				miss += 1
			end
			if last then
				jump = math.max(jump, (pos - last).Magnitude / cam.ViewportSize.Y)
			end
			last = pos
			for _, side in { "Right", "Left" } do
				local arm = a[side .. "Hand"]
				local fore = a[side .. "LowerArm"]
				local upper = a[side .. "UpperArm"]
				local grip = arm[side .. "GripAttachment"]
				local wrist, elbow = side .. "WristRigAttachment", side .. "ElbowRigAttachment"
				assert((arm[wrist].WorldPosition - fore[wrist].WorldPosition).Magnitude <= 0.001, "Wrist gap")
				assert((fore[elbow].WorldPosition - upper[elbow].WorldPosition).Magnitude <= 0.001, "Elbow gap")
				for _, segment in { arm, fore, upper } do
					assert(
						not segment.CanCollide and not segment.CanQuery and not segment.CanTouch and segment.Anchored,
						"Physical camera arm"
					)
				end
				local hand = c:FindFirstChild(side .. "Hand") or c[side .. " Arm"]
				if arm.Color ~= hand.Color or hand.LocalTransparencyModifier < 0.99 then
					colors += 1
				end
				local tip = grip.WorldPosition
				local _, ok = cam:WorldToViewportPoint(tip)
				if not ok then
					off += 1
				end
			end
		end
	until dt > sec + 1
	workspace:SetAttribute("Shot", nil)
	local elapsed = os.clock() - t
	task.wait(0.1)
	act.setAvailable("inspect", prev)
	local clear = not cam:FindFirstChild("GunInspectArms")
		and (c:FindFirstChild("RightHand") or c["Right Arm"]).LocalTransparencyModifier < 1
		and (c:FindFirstChild("LeftHand") or c["Left Arm"]).LocalTransparencyModifier < 1
	m:Destroy()
	task.wait(0.15)
	local pass = clear and math.abs(elapsed - sec) < 0.2 and n > 0 and miss == 0 and colors == 0
	return (if pass then "PASS " else "FAIL ")
		.. string.format(
			"%s %.1f/%.1f %d %d %d %d %.3f %s",
			g,
			elapsed,
			sec,
			n,
			miss,
			off,
			colors,
			jump,
			tostring(clear)
		)
end
workspace:SetAttribute("Report", "")
workspace:SetAttribute("Device", tostring(cam.ViewportSize) .. tostring(game.UserInputService.TouchEnabled))
task.spawn(function()
	for _, g in list do
		local ok, msg = pcall(run, g)
		workspace:SetAttribute("Report", workspace:GetAttribute("Report") .. tostring(msg) .. "\n")
		if not ok then
			break
		end
	end
	workspace:SetAttribute("Shot", "done")
end)
