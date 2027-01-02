--!strict
-- Local 16B overlay for the Base build. Never runs on a Roblox server.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local serde = require("@lune/serde")
local path = "build/Base16B-16.04/"
local data = serde.decode("json", fs.readFile("build/Base16B/scene.json"))
local game = r.deserializePlace(fs.readFile(path .. "Seed.rbxl"))
local world = game:GetService("Workspace")
assert(
	not world:FindFirstChild("BaseMap") and game:GetService("ReplicatedStorage").PlaceRole.Value == "base",
	"Need fresh Base seed"
)
local F, V, RGB = r.CFrame.new, r.Vector3.new, r.Color3.fromRGB
local function yaw(a)
	return r.CFrame.Angles(0, a, 0)
end
local function make(kind, name, parent)
	local o = r.Instance.new(kind)
	o.Name = name
	o.Parent = parent
	return o
end
local function block(parent, name, cf, size, solid, color)
	local p = make("Part", name, parent)
	p.CFrame = cf
	p.Size = size
	p.Anchored = true
	p.CanCollide = solid
	p.CanQuery = solid
	p.CanTouch = false
	p.CastShadow = false
	if color then
		p.Color = color
	else
		p.Transparency = 1
	end
	return p
end
local root = make("Folder", "BaseMap", world)
root:SetAttribute("Revision", "16B")
root:SetAttribute("Source", "04W")
local models = make("Folder", "Locations", root)
local ground = make("Folder", "Surface", root)
local props = make("Folder", "Environment", root)
local physical = make("Folder", "Collision", root)
local fixtures = make("Folder", "Lighting", root)
local utility = make("Folder", "Utility", root)
local markers = make("Folder", "Interaction", root)
local places, shifts, templates = {}, {}, {}
for j, row in data.layout do
	local model = make("Model", string.format("%03d_%s", j - 1, row.model), models)
	model:SetAttribute("PlanId", row.id)
	model:SetAttribute("Asset", row.model)
	model.WorldPivot = F(tonumber(row.X), 0, tonumber(row.Z)) * yaw(-math.rad(tonumber(row.yaw)))
	places[j - 1] = model
end
for _, slot in data.slots do
	shifts[slot[1]] = slot[4]
end
local function move(i)
	return F(0, 0, shifts[i] or 0)
end
local function mesh(k, row, parent, cf)
	local part = make("MeshPart", k, parent)
	part.MeshId = "rbxasset://CuaHam16B/" .. k .. ".mesh"
	part.Size = V(row[6], row[7], row[8])
	part.InitialSize = part.Size
	part.CFrame = cf * F(row[3], row[4], row[5])
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.DoubleSided = true
	part.CastShadow = not string.match(k, "^U")
	part.Color = RGB(255, 255, 255)
	return part
end
for _, row in data.visual do
	local k, i = row[1], row[2]
	if k:match("^SPole") or k:match("^WCrop") then
		templates[k] = row
	else
		mesh(k, row, places[i] or (if k:match("^U") then ground else props), move(i))
	end
end
-- Positions in the planner use the centre of the visible bounds, not the V3 joint.
-- Tower bounds in the original GLB: X [-9.59,8], Z [-10.4,2.82].
local ladders, seams = 0, 0
for j, row in data.layout do
	local model = places[j - 1]
	if row.model == "tower" or row.model == "gate" then
		local pivot = F(tonumber(row.X), 0, tonumber(row.Z)) * yaw(-math.rad(tonumber(row.yaw)))
		if row.model == "tower" then
			local bay = pivot * F(0.795, 0, 3.79)
			-- Only the static rails and rungs. Leave both side passages open.
			block(model, "StaticLadder", bay * F(0, 7.95, -8.9975), V(2.9, 15.9, 0.365), true)
			ladders += 1
		else
			-- A recessed steel strip closes the 0.02 stud light leak between the leaves.
			block(model, "GateBacking", pivot * F(0, 6, -0.59), V(0.18, 12, 0.5), true, RGB(54, 57, 59))
			seams += 1
		end
	end
end
assert(ladders == 12 and seams == 1, "Unexpected perimeter layout")
root:SetAttribute("RimRevision", "16.03")
local disabled = {}
for _, k in data.disabled do
	disabled[k] = true
end
for i, row in data.boxes do
	local x, y, z, w, h, l, angle = table.unpack(row)
	if not disabled["C" .. i] and not (math.abs(x) < 40 and math.abs(z - 65) < 40) then
		block(physical, "C" .. i, F(x, y, z) * r.CFrame.Angles(angle, 0, 0), V(w, h, l), true)
	end
end
block(ground, "Underlay", F(0, -1.03, 0), V(1400, 2, 1000), true)
for _, row in data.roads do
	local x, z, w, h, l = table.unpack(row)
	block(ground, "Road", F(x, h / 2 - 0.035, z), V(w, h + 0.07, l or 2), true)
end
local shadePosts = 0
local function contact(row)
	local k, x, y, z, w, h, l, angle, pitch, alpha = table.unpack(row)
	local i = tonumber(k:match("^Outside(%d+)$"))
	if
		k == "Rail"
		and math.abs(math.abs(x) - 24.14) < 0.02
		and math.abs(z + 45.65) < 0.02
		and math.abs(l - 19.45) < 0.02
	then
		return
	end
	if k == "Trunk" then
		for _, m in data.moves do
			if math.abs(x - m[1]) < 0.01 and math.abs(z - m[2]) < 0.01 then
				x, z = m[3], m[4]
			end
		end
	end
	local p = block(
		places[i] or physical,
		k,
		move(i) * F(x, y, z) * r.CFrame.Angles(pitch or 0, angle or 0, 0),
		V(w, h, l),
		true
	)
	-- A thin post should stop the character without pulling the shoulder camera forward.
	if i and places[i] and data.layout[i + 1].model == "unit_rest_shade" and w < 0.51 and l < 0.51 and h > 9 then
		p:AddTag("Cover")
		shadePosts += 1
	end
	if k == "Glass" then
		p.Transparency = alpha
		p.Color = RGB(157, 206, 203)
		p.Material = r.Enum.Material.Glass
	end
end
for _, row in data.extras do
	if row[1] ~= "Outside254" then
		contact(row)
	end
end
for _, row in data.plaza do
	contact(row)
end
assert(shadePosts == 40, "Expected four camera-safe posts on each of ten shades")
block(physical, "Rail", F(0, 17.08, -55.38), V(48, 3.2, 0.26), true)
-- Ba tường tầng trệt của hai buồng thang hai đầu hầm: hình có, khối va chạm gốc chỉ từ y 15 trở lên.
-- Đo trong Studio 01/01/2027: mặt trong |x| 189,6, z -73,7 và -51,3; mặt ngoài 190, -74,5 và -50,5.
local seal = RGB(146, 143, 158) -- khớp tường kề dưới đèn hầm, đo trong game 02/01/2027
for name, s in { East = 1, West = -1 } do
	block(physical, "StairEnd" .. name, F(s * 189.8, 7.5, -62.5), V(0.4, 15, 24), true)
	block(physical, "StairNorth" .. name, F(s * 180.5, 7.5, -74.1), V(19, 15, 0.8), true)
	block(physical, "StairSouth" .. name, F(s * 180.5, 7.5, -50.9), V(19, 15, 0.8), true)
	-- Khe rộng 1,45 giữa mép nam bậc thang và tường: khối vô hình, mặt bắc trùng mép bậc. Đo 02/01/2027.
	block(physical, "StairGap" .. name, F(s * 177, 7.74, -52.025), V(12, 14.52, 1.45), true)
	-- Ba tường này hở một dải ngang y 14,24 đến 14,76 nhìn ra ngoài: thanh bít lùi 0,05 sau mặt tường.
	block(props, "StairSealSouth" .. name, F(s * 180.3, 14.5, -50.9), V(18.5, 0.62, 0.7), false, seal)
	block(props, "StairSealNorth" .. name, F(s * 180.3, 14.5, -74.1), V(18.5, 0.62, 0.7), false, seal)
	block(props, "StairSealEnd" .. name, F(s * 189.82, 14.5, -62.5), V(0.34, 0.62, 23.8), false, seal)
end
local function light(anchor, range, power)
	local lamp = make("PointLight", "Practical", anchor)
	lamp.Range = range
	lamp.Brightness = power
	lamp.Color = anchor.Color
end
local tones = { warm = RGB(255, 219, 171), day = RGB(255, 239, 214), gold = RGB(255, 188, 105) }
local copies = {}
local function service(row, lamp)
	local k, x, y, z, w, h, l, a, e, power, tone = table.unpack(row)
	local cf = F(x, y, z) * yaw(a)
	if math.abs(x) < 40 and math.abs(z - 65) < 40 then
		cf = F(0, 0, 15) * cf
	else
		for _, slot in data.slots do
			if x >= slot[5] - 0.35 and x <= slot[7] + 0.35 and z >= slot[6] - 0.35 and z <= slot[8] + 0.35 then
				cf = move(slot[1]) * cf
				break
			end
		end
	end
	if not lamp and e then
		cf = cf * r.CFrame.Angles(e, 0, 0)
	end
	local color = if lamp then tones[tone] elseif k == "Dark" then RGB(10, 8, 12) else nil
	local p = block(fixtures, k, cf, V(w, h, l), not lamp, color)
	if lamp then
		if k == "Fill" then
			p.Transparency = 1
		else
			p.Material = r.Enum.Material.Neon
		end
		if k == "Bulb" then
			p.Shape = r.Enum.PartType.Ball
		end
		if k == "Jar" then
			p.Shape = r.Enum.PartType.Cylinder
			p.Size = V(h, w, l)
			p.CFrame = cf * r.CFrame.Angles(0, 0, math.pi / 2)
		end
		local factor = if z < 0 and math.abs(x) < 194
			then (if y > 15 then 0.22 else 0.43)
			elseif x > -152 and x < -50 and z > 90 and z < 179 then 0.28
			else 0.6
		if e > 0 then
			light(p, e, power * factor)
		end
	elseif k == "Dark" then
		p.CastShadow = true
	end
	table.insert(copies, p)
end
for _, row in data.solids do
	service(row, false)
end
for _, row in data.lamps do
	service(row, true)
end
local function frame(row)
	return F(row[1], 0, row[2]) * yaw(row[3])
end
for j, row in data.additions do
	local dst = places[j + 259]
	local from, to = frame(row.old), frame(row.at)
	local function copy(p)
		local part = p:Clone()
		part.CFrame = to * from:ToObjectSpace(p.CFrame)
		part.Parent = dst
	end
	for _, p in places[row.source]:GetChildren() do
		copy(p)
	end
	for _, p in copies do
		local v = from:PointToObjectSpace(p.CFrame.Position)
		if math.abs(v.X) < row.box[1] / 2 + 0.18 and math.abs(v.Z) < row.box[2] / 2 + 0.18 then
			copy(p)
		end
	end
end
for j, row in data.beds do
	local k = "WCrop" .. (j % 2)
	mesh(k, templates[k], places[row[1]], F(row[2], 0, row[3]) * yaw(row[4]))
end
local pins = {}
local function terminal(p, pt)
	local a = make("Attachment", "Terminal", p)
	a.CFrame = F(p.CFrame:PointToObjectSpace(pt)) * r.CFrame.Angles(0, 0, -math.pi / 2)
	return a
end
local function wire(a, b, width, sag)
	local line = make("Beam", "Wire", a)
	line.Attachment0 = a
	line.Attachment1 = b
	line.Width0 = width
	line.Width1 = width
	line.Segments = 14
	line.FaceCamera = true
	line.LightInfluence = 0.7
	line.Color = r.ColorSequence.new(RGB(37, 36, 43))
	line.Transparency = r.NumberSequence.new(0)
	line.CurveSize0 = sag * 4 / 3
	line.CurveSize1 = -sag * 4 / 3
end
for j, row in data.poles do
	local angle = 0
	for _, line in data.lines do
		if line[1] == j - 1 or line[2] == j - 1 then
			local n = data.poles[line[1] + line[2] - j + 2]
			angle = math.atan2(n[1] - row[1], n[2] - row[2])
			break
		end
	end
	local cf = F(row[1], 0, row[2]) * yaw(angle)
	local m = make("Model", "Pole" .. j, utility)
	local cross
	for k, tmpl in templates do
		if k:match("^SPole") then
			local p = mesh(k, tmpl, m, cf)
			if k == "SPoleCrossarm" then
				cross = p
			end
		end
	end
	local lens = block(m, "Lens", cf * F(0, 18.39, 3.1), V(1.18, 0.62, 1.18), false, RGB(255, 203, 127))
	lens.Shape = r.Enum.PartType.Ball
	lens.Material = r.Enum.Material.Neon
	light(lens, 23, 1.6)
	block(m, "Post", cf * F(0, 9.5, 0), V(1.55, 19, 1.55), true)
	pins[j] = {}
	for t = -1, 1 do
		pins[j][t + 2] = terminal(cross, cf * V(t * 2.7, 24, 0))
	end
end
local function point(pin)
	return (pin.Parent.CFrame * pin.CFrame).Position
end
for _, line in data.lines do
	local a, b = pins[line[1] + 1], pins[line[2] + 1]
	local rev = (point(a[1]) - point(b[1])).Magnitude > (point(a[1]) - point(b[3])).Magnitude
	for j = 1, 3 do
		wire(a[j], b[if rev then 4 - j else j], 0.135, 1.5)
	end
end
local function drop(host, j, x, y, z, buried)
	if buried then
		return
	end
	if host == 275 then
		z -= 6
	end
	local top = math.max(y + 1.6, 9.5)
	local base = places[host] or utility
	block(base, "Riser", F(x, (y + top - 0.25) / 2, z), V(0.23, top - y + 0.25, 0.23), false, RGB(59, 67, 80))
	local head = block(base, "Service", F(x, top, z), V(0.55, 0.62, 0.55), false, RGB(225, 200, 158))
	wire(terminal(head, V(x, top, z)), pins[j + 1][2], 0.108, 0.82)
end
for _, row in data.drops do
	drop(table.unpack(row))
end
for j, row in data.additions do
	if row.tap then
		drop(j + 259, table.unpack(row.tap))
	end
end
for _, loc in places do
	assert(loc:FindFirstChildWhichIsA("MeshPart"), loc.Name)
end
print("16B", #root:GetDescendants(), #models:GetChildren(), #ground:GetChildren())
-- Use the same marker contract and localization keys as the original Base.
local function marker(name, cf, size, tag)
	local p = block(markers, name, cf, size or V(0.5, 0.5, 0.5), false)
	if tag then
		p:AddTag(tag)
	end
	return p
end
local function spawnMarker(kind, x, z, dx, dz)
	local pos = V(x, 0.35, z)
	local p = marker("Spawn_" .. kind, r.CFrame.lookAt(pos, pos + V(dx, 0, dz)), V(2, 0.1, 2), "BaseSpawn")
	p:SetAttribute("SpawnKind", kind)
end
spawnMarker("carpark", 89, 292, -1, 0)
spawnMarker("starter", -18, 82, 0, -1)
marker("Lift", F(0, 3, -85.6) * yaw(math.pi), V(8, 6, 0.3), "BaseElevator")
marker("LobbyExit", F(0, 0.45, -79) * yaw(math.pi), V(2, 0.1, 2), "BaseLobbyExit")
marker("RoomRow", F(0, 400, 0), nil, "BaseRoomRow")
local gate = marker("Convoy", F(103, 2, 288))
local prompt = make("ProximityPrompt", "EnterRaid", gate)
prompt:AddTag("RaidGate")
prompt.AutoLocalize = false
prompt.ActionText = ""
prompt.ObjectText = ""
prompt.RequiresLineOfSight = false
prompt.KeyboardKeyCode = r.Enum.KeyCode.F
prompt.MaxActivationDistance = 10
local zones = {
	{ "carpark", 134, 304, 154, 83 },
	{ "traders", 233, 147, 310, 166 },
	{ "quests", 0, 80, 64, 62 },
	{ "elevator", 0, -80, 30, 24 },
	{ "medical", -48, -82, 48, 36 },
	{ "tavern", -92, 141, 70, 82 },
	{ "range", 390, -120, 121, 277 },
}
for _, a in zones do
	local id, x, z, w, l = table.unpack(a)
	local p = marker(id, F(x, 10, z), V(w, 24, l), "BaseZone")
	p:SetAttribute("ZoneId", id)
	p:SetAttribute("NameKey", "base.zone." .. id)
	if id == "range" then
		p:AddTag("ShootingRange")
	end
end
for j, z in { -49, -59, -89, -119, -139, -189, -239 } do
	local p = marker("Target" .. j, F(326 + 16 * j, 4.6, z + 0.15), V(3, 5.55, 0.28), "RangeTarget")
	p.CanQuery = true
end
local npcs = {
	{ "starter", -18, 72 },
	{ "quest_board", 17, 72 },
	{ "healer", -43, -75 },
	{ "medic_trader", -62, -75 },
	{ "tavern_keeper", -100, 136 },
	{ "trade_table", -88, 158 },
	{ "weapons", 255, 135 },
	{ "misc", 289, 137 },
	{ "materials", 323, 157 },
	{ "supplies", 171, 157 },
	{ "gear", 255, 157 },
	{ "buyer", 205, 157 },
	{ "event", -196.4, 49 },
}
for _, a in npcs do
	local id, x, z = table.unpack(a)
	local p = marker("Npc_" .. id, F(x, if id == "event" then 3.9 else 2.7, z), V(1, 3, 1), "BaseLabel")
	p:SetAttribute("NpcId", id)
	p:SetAttribute("NameKey", "npc." .. id)
	p:SetAttribute("LabelKind", "npc")
	if id == "starter" then
		p:AddTag("StarterNpc")
	end
end
-- Chỗ đứng của NPC và bốn quầy chợ đã chốt (D-213, D-211).
assert(require("./npc_places").apply(r :: any, root) == 8, "Stall swap did not run")
local clean = r.serializePlace(game)
fs.writeFile(path .. "ExtractionGame-Base.rbxl", clean)
-- Only the local test file contains the probes and disabled store calls.
world:SetAttribute("StudioTestNoSave", true)
world:SetAttribute("StudioUseRealData", false)
local blocked = 0
for _, o in game:GetDescendants() do
	if o:IsA("LuaSourceContainer") then
		local code, n = o.Source:gsub("DataStoreService:GetDataStore%(", "blockedStore(")
		if n > 0 then
			o.Source = "local function blockedStore(...) error('403 local test only') end\n" .. code
			blocked += 1
			print("QA", o.Name, n)
		end
	end
end
assert(blocked == 4, "Check DataStore guards")
local test = make("StringValue", "Measure16B", game:GetService("ReplicatedStorage"))
test.Value = serde.encode("json", { trips = data.trips, routes = data.routes })
fs.writeFile(path .. "QA16B-Local.rbxl", r.serializePlace(game))
print("Base bytes", #clean)
