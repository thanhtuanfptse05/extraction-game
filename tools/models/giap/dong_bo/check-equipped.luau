-- Client LocalScript for a single equipped trial weapon in offline QS9 Base.
-- Sample the middle of the clip. Camera entry and exit take 0.3 s each.
-- An outside pivot is diagnostic. Every visible component centre is measured too.
assert(
	game:GetService("RunService"):IsStudio()
		and game.PlaceId == 0
		and workspace:GetAttribute("StudioTestNoSave")
		and workspace:GetAttribute("DesertFitFull"),
	"Local fitting room required"
)
local c = game.Players.LocalPlayer.Character
local cam = workspace.CurrentCamera
local rs = game:GetService("RunService")
local sh = game.ReplicatedStorage.Shared
local gm, gc, act = require(sh.Models.GunModels), require(sh.Models.GunClip), require(sh.Util.InputActions)

local function helmet()
	return c.DesertPreview["MU" .. c:GetAttribute("DesertHelmet")].Than
end
local function run()
	local gun = c:WaitForChild("HeldItem", 8)
	assert(gun and gun:GetAttribute("Gun"), "no gun")
	assert(workspace:GetAttribute("FieldReady"), "material unavailable")
	for _, part in c.DesertPreview:GetDescendants() do
		if part:IsA("MeshPart") then
			assert(part:FindFirstChild("FieldFinish"), "missing finish on " .. part.Name)
		end
	end
	local g = gun:GetAttribute("Gun")
	local sec = gc.seconds(gm.library(g).clips.inspect)
	local main = gun:FindFirstChild("GunGrip", true).Part1
	assert(act.trigger("inspect", "begin"), "unavailable")
	local off, bodyOff, empty, history = 0, 0, 0, {}
	local t = os.clock()
	local f, miss, gap, skin = 0, 0, 0, 0
	repeat
		rs.RenderStepped:Wait()
		local a = cam:FindFirstChild("GunInspectArms")
		local elapsed = os.clock() - t
		if not a and elapsed > 0.25 then
			break
		end
		if a and elapsed > 0.35 and elapsed < sec - 0.35 then
			f += 1
			for _, obj in c.DesertPreview:GetDescendants() do
				if obj:IsA("MeshPart") then
					assert(obj.LocalTransparencyModifier > 0.98, "visible " .. obj.Name)
				end
			end
			local shirt = c:FindFirstChildOfClass("Shirt")
			if shirt and shirt.ShirtTemplate ~= "" then
				assert(a:FindFirstChildOfClass("Shirt") and a.Humanoid.RigType == Enum.HumanoidRigType.R15, "bad shirt")
			end
			local _, inside = cam:WorldToViewportPoint(main.Position)
			if not inside then
				miss += 1
			end
			local n, bad = 0, 0
			for _, part in gun:GetDescendants() do
				if part:IsA("BasePart") and part.Transparency < 1 and part.LocalTransparencyModifier < 1 then
					local _, ok = cam:WorldToViewportPoint(part.Position)
					if not ok then
						bad += 1
					end
					n += 1
				end
			end
			if bad > 0 then
				off += 1
			end
			if n == 0 or n == bad then
				empty += 1
			end
			if bad > n / 2 then
				bodyOff += 1
			end
			if f % 45 == 1 then
				table.insert(
					history,
					string.format(
						"%.1f %d/%d %.1f %.1f",
						elapsed,
						bad,
						n,
						cam.FieldOfView,
						cam.CFrame:PointToObjectSpace(main.Position).Z
					)
				)
			end
			for _, s in { "Left", "Right" } do
				local h, l, u = a[s .. "Hand"], a[s .. "LowerArm"], a[s .. "UpperArm"]
				if
					h.Color ~= c[s .. "Hand"].Color
					or c[s .. "Hand"].LocalTransparencyModifier < 0.99
					or helmet().LocalTransparencyModifier < 0.99
				then
					skin += 1
				end
				local wrist, elbow = s .. "WristRigAttachment", s .. "ElbowRigAttachment"
				if
					(h[wrist].WorldPosition - l[wrist].WorldPosition).Magnitude > 0.001
					or (u[elbow].WorldPosition - l[elbow].WorldPosition).Magnitude > 0.001
				then
					gap += 1
				end
			end
		end
	until os.clock() - t > sec + 1
	local elapsed = os.clock() - t
	task.wait(0.2)
	local clean = not cam:FindFirstChild("GunInspectArms")
		and c.Head.LocalTransparencyModifier < 1
		and helmet().LocalTransparencyModifier < 1
	script:SetAttribute("samples", table.concat(history, " | "))
	local pass = off + empty == 0 and clean and math.abs(elapsed - sec) < 0.2 and f > 0 and gap + skin + miss == 0
	return string.format(
		"%s %s %d %.2f/%.2f gap%d skin%d miss%d clean%s off%d bodyOff%d empty%d",
		pass and "PASS" or "FAIL",
		g,
		f,
		elapsed,
		sec,
		gap,
		skin,
		miss,
		tostring(clean),
		off,
		bodyOff,
		empty
	)
end
local ok, msg = pcall(run)
script:SetAttribute("result", if ok then tostring(msg) else "ERROR " .. tostring(msg))
