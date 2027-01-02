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

local count, tip, turn = 0, -100, 0
local function check(arm, last)
	local hand, forearm = arm.hand, arm.forearm
	for _, part in { hand, forearm } do
		assert(part:IsA("Part") and part.Shape == Enum.PartType.Block, "Unexpected arm geometry")
	end
	assert(hand.Size == Vector3.new(0.64, 0.3, 0.64), "Unexpected hand size")
	local top = forearm.CFrame * Vector3.new(0, -forearm.Size.Y / 2, 0)
	tip = math.max(tip, top.Y - top.Z * math.tan(math.rad(24)))
	if last then
		local _, delta = last:ToObjectSpace(hand.CFrame):ToAxisAngle()
		turn = math.max(turn, math.deg(delta))
	end
	return hand.CFrame
end
for code in require(game.ReplicatedStorage.Shared.Config.InspectTimes) do
	local s = rig.new()
	rig.load(s, code)
	local reference = {}
	for j, m in models do
		local v = Instance.new("Model")
		local h = assert(hands.new(m, v))
		local lastR, lastL
		assert(#v:GetChildren() == 4, "Extra arm pieces")
		for i, sample in s.samples do
			hands.pose(
				h,
				sample.camera:Inverse(),
				sample.poses[s.count - 1],
				sample.poses[s.count],
				code,
				(i - 1) / 15,
				rig.FOV
			)
			lastR = check(h.right, lastR)
			lastL = check(h.left, lastL)
			if j == 1 then
				reference[i] = { lastR, lastL }
			else
				assert(reference[i][1] == lastR and reference[i][2] == lastL, "Skin-dependent arm pose")
			end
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
assert(count == 9835 and turn < 20 and tip < 0, "Missing samples, abrupt rotation or exposed arm end")
return { count = count, tip = tip, turn = turn }
