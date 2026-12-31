-- Studio Play, client command bar in a local no-save test place.
assert(
	game:GetService("RunService"):IsStudio()
		and game.PlaceId == 0
		and workspace:GetAttribute("StudioTestNoSave")
		and not workspace:GetAttribute("StudioUseRealData"),
	"Offline test place required"
)
local p = game.Players.LocalPlayer
local models = { (assert(p.Character, "Wait for character")) }
for _, key in { "R6", "Block", "Thin", "Wide" } do
	local d = Instance.new("HumanoidDescription")
	d.LeftArmColor = Color3.fromRGB(167, 111, 69)
	d.RightArmColor = d.LeftArmColor
	if key == "Thin" then
		d.WidthScale = 0.65
		d.DepthScale = 0.65
		d.HeightScale = 1.18
		d.BodyTypeScale = 1
		d.ProportionScale = 1
	end
	if key == "Wide" then
		d.WidthScale = 1.6
		d.DepthScale = 1.4
		d.HeightScale = 0.72
	end
	local m = game.Players:CreateHumanoidModelFromDescriptionAsync(
		d,
		if key == "R6" then Enum.HumanoidRigType.R6 else Enum.HumanoidRigType.R15
	)
	m.Name = "Fit" .. key
	table.insert(models, m)
end

local c = p.PlayerScripts.Client
local rig = require(c.InspectRig)
local hands = require(c.InspectHands)

local count, gap, bend, tip, turn = 0, 0, 0, -100, 0
local function check(arm, last)
	local palm = arm.palm
	local part = arm.upper or palm
	local top = part.CFrame * Vector3.new(0, part.Size.Y / 2, 0)
	tip = math.max(tip, top.Y - top.Z * math.tan(math.rad(24)))
	if arm.lower then
		gap = math.max(
			gap,
			(palm.CFrame * arm.wrist - arm.lower.CFrame * arm.lowerWrist).Magnitude,
			(arm.lower.CFrame * arm.elbow - arm.upper.CFrame * arm.upperElbow).Magnitude
		)
		local _, angle = palm.CFrame:ToObjectSpace(arm.lower.CFrame):ToAxisAngle()
		bend = math.max(bend, math.deg(angle))
	end
	if last then
		local _, delta = last:ToObjectSpace(palm.CFrame):ToAxisAngle()
		turn = math.max(turn, math.deg(delta))
	end
	return palm.CFrame
end
for code in require(game.ReplicatedStorage.Shared.Config.InspectTimes) do
	local s = rig.new()
	rig.load(s, code)
	for _, m in models do
		local v = Instance.new("Model")
		local h = assert(hands.new(m, v))
		local lastR, lastL
		for _, sample in s.samples do
			hands.pose(h, sample.camera:Inverse(), sample.poses[s.count - 1], sample.poses[s.count], s.handles == true)
			lastR = check(h.right, lastR)
			lastL = check(h.left, lastL)
			count += 1
		end
		hands.release(h)
		v:Destroy()
	end
	rig.destroy(s)
	task.wait(0.05)
end
for i = 2, #models do
	models[i]:Destroy()
end
assert(gap < 0.0001 and bend < 20 and turn < 20 and tip < 0, "Disjointed hand, abrupt rotation or exposed arm end")
return { count = count, gap = gap, bend = bend, tip = tip, turn = turn }
