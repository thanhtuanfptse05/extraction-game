-- Run in Studio Play as client in an offline Raid test after models have loaded.
-- Only compare a loose part to its mounted pose when visibility actually switches.
-- Continuous belts and magazines returning from offscreen are not mount transitions.
assert(
	game:GetService("RunService"):IsStudio()
		and game.PlaceId == 0
		and workspace:GetAttribute("StudioTestNoSave")
		and not workspace:GetAttribute("StudioUseRealData"),
	"Offline QA required"
)
local p = game.Players.LocalPlayer
local sh = game.ReplicatedStorage.Shared
local gm = require(sh.Models.GunModels)
local list = {}
for _, g in require(sh.Config.Guns).byItem do
	table.insert(list, g)
end
table.sort(list)
local motion = require(p.PlayerScripts.Client.Gun.GunMotion)
local total, props = 0, 0
local checked = 0
for _, g in list do
	local m = gm.build(g)
	local gun = motion.new(m)
	local cl = gun.library.clips.inspect
	local folder = Instance.new("Folder")
	local main = m.PrimaryPart
	local high = 0
	for f = 0, cl.n - 1 do
		motion.apply(gun, cl, f, CFrame.identity, folder, true)
		motion.alignInspect(gun, main)
		total += 1
		for track, v in gun.loose do
			props += 1
			local mag = v.instance
			assert(mag.Position.Magnitude < 60, g)
			if type(track[1]) == "string" and f > 0 and (f == track[2] or f == track[3]) then
				local boundary = false
				for _, entry in cl.hidden do
					if entry[1] == track[1] then
						for j = 2, #entry, 2 do
							if
								(f == track[2] and f == entry[j])
								or (f == track[3] and f == entry[j + 1] and f < cl.n - 1)
							then
								boundary = true
							end
						end
					end
				end
				if not boundary then
					continue
				end
				checked += 1
				local piece = gun.pieces[motion.nameOf(gun, track[1])]
				local actual = piece.motor.C0 * piece.motor.Transform * piece.motor.C1:Inverse()
				local err = (main.CFrame:ToObjectSpace(mag.CFrame).Position - actual.Position).Magnitude
				high = math.max(high, err)
			end
		end
	end
	assert(high < 0.25, string.format("%s jumps %.3f studs", g, high))
	motion.destroy(gun)
	m:Destroy()
	folder:Destroy()
	task.wait()
end
assert(checked > 0, "No transitions measured")
return { frames = total, props = props, boundaries = checked }
