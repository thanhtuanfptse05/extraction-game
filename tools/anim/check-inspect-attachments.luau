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
local gl = require(sh.Models.GunLoadout)
local function choices(g)
	local parts = gm.parts(g)
	local wanted = {}
	for _, slot in parts.order do
		local opts = parts.slots[slot].options
		wanted[slot] = opts[#opts]
		for _, choice in { "giam_thanh", "ong_dai", "trong", "ray" } do
			if table.find(opts, choice) then
				wanted[slot] = choice
				break
			end
		end
	end
	return gl.clean(parts, wanted)
end
local list = {}
for _, g in require(sh.Config.Guns).byItem do
	table.insert(list, g)
end
table.sort(list)
local motion = require(p.PlayerScripts.Client.Gun.GunMotion)
local total, props = 0, 0
local checked, cases, opts, missing = 0, 0, 0, 0
local issues = {}
for _, g in list do
	local parts = gm.parts(g)
	local configs = {}
	local function add(v)
		local key = gl.encode(parts, v)
		configs[key] = v
	end
	add(choices(g))
	for _, name in parts.order do
		for _, opt in parts.slots[name].options do
			local v = choices(g)
			v[name] = opt
			opts += 1
			add(v)
		end
	end
	for key, wanted in configs do
		cases += 1
		local m = assert(gm.build(g, wanted), "no model")
		assert(m:GetAttribute("Loadout") == key, "wrong loadout")
		for _, v in gm.placed(g, wanted) do
			if not m:FindFirstChild(v.name) then
				missing += 1
				table.insert(issues, g .. " missing " .. v.name)
			end
		end
		local gun = motion.new(m)
		local gc = require(sh.Models.GunClip)
		local hl
		for _, tr in gun.library.clips.inspect.body do
			if tr[1] == "HL" then
				hl = tr
			end
		end
		local cl = gun.library.clips.inspect
		local folder = Instance.new("Folder")
		local main = m.PrimaryPart
		local high = 0
		for f = 0, cl.n - 1 do
			motion.apply(gun, cl, f, CFrame.identity, folder, true)
			motion.alignInspect(gun, main)
			total += 1
			if g == "aug" and (f < 149 or f > 276) then
				assert(m["dan_" .. wanted.dan].Transparency < 1, "Hidden AUG magazine")
			end
			for track, v in gun.loose do
				props += 1
				if
					wanted.dan
					and v.instance.Name == "dan_" .. wanted.dan
					and f >= track[2] + 5
					and f <= track[3] - 5
				then
					local hand = motion.magazineContact(gun, gm.poseCFrame(gc.sample(gun.library, hl, f), 1), f)
					local h = v.instance.Size * 0.5
					local pos = v.relative:PointToObjectSpace(hand.Position)
					local gap = (pos - pos:Max(-h):Min(h)).Magnitude
					assert(gap < 0.151, g .. " " .. wanted.dan .. " gap " .. gap)
				end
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
		if high >= 0.25 then
			table.insert(issues, g .. key .. " " .. high)
		end
		motion.destroy(gun)
		m:Destroy()
		folder:Destroy()
		if cases % 3 == 0 then
			task.wait()
		end
	end
end
assert(checked > 0, "No transitions measured")
assert(missing == 0 and #issues == 0, table.concat(issues, ", "))
return {
	issues = issues,
	cases = cases,
	options = opts,
	missing = missing,
	frames = total,
	props = props,
	boundaries = checked,
}
