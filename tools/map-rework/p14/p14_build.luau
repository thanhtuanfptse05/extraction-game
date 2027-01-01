-- Dung diem mau P14 (Xuong may) theo bo cuc da duyet. SINH TU DONG tu p14-bo-cuc-moi.json, khong sua tay.
-- Chay trong Studio o che do Edit (thanh lenh hoac MCP). Khong publish. Moi thay doi nam trong mot ChangeHistory, hoan tac duoc.
-- MODE: "survey" chi doc va in; "build" go P14 cu (cat vao ServerStorage.P14_Cu) roi dat mon moi; "undo" tra lai nhu truoc.
local MODE = "survey"
local PLACES = { [136080559577270] = true } -- chi place Marlow Lake
local ZONE = { x0 = 3090, x1 = 3300, z0 = 115, z1 = 310 }
local OLD_VISUALS =
	{ "MP14Room06X000", "MP14Upper06X000", "MP14Roof06X000", "MP14YardX000", "MP14YardX001", "MP14YardX002" }
-- Gia tri thuoc tinh Asset cua khoi va cham CU duoc giu lai (duong, dat, nuoc, da bien). Dien sau khi xem ket qua survey.
local KEEP_ASSET = { "Bank", "Rock" }
-- Ten nhom khoi va cham cay (thuoc tinh Asset) de trong lai cay kieu moi o ngoai cac san. Dien sau survey.
local TREE_ASSET = { "Trunk" }
-- O cay cu (luoi gop) phai go vi cay cua no dung trong san moi. Cay cua o do nam ngoai san duoc trong lai kieu moi.
local OLD_GROVES = { "GroveCell109" }
-- Da bien cu duoc giu (KEEP_ASSET) nhung mat hinh vi hinh nam trong luoi gop da cat: dat da kieu moi vao dung cho, chi hinh.
local ROCK_AT = {
	{ 3249.8, 126.6 },
	{ 3140.2, 143.3 },
	{ 3141.6, 140.2 },
	{ 3237, 115 },
	{ 3250, 123 },
	{ 3264, 278 },
	{ 3273, 274 },
	{ 3277, 270 },
	{ 3293, 270 },
	{ 3297, 259 },
}
-- Khoi than cay mang POI P14 nhung hinh thuoc o cay khac van con: khong trong lai o day.
local SKIP_TREE_AT = { { 3091, 147 }, { 3122, 147 }, { 3116, 140 }, { 3092, 223 } }
local STYLE = "faceted-clay-daylight@0.2.0"
local PADS = {
	{ { 3156, 124 }, { 3288, 124 }, { 3288, 178 }, { 3240, 180 }, { 3160, 181 } },
	{ { 3204, 196 }, { 3292, 192 }, { 3292, 262 }, { 3204, 262 } },
	{ { 3100, 198 }, { 3174, 198 }, { 3174, 290 }, { 3100, 290 } },
	{ { 3126, 132 }, { 3160, 132 }, { 3160, 181 }, { 3126, 181 } },
}
local ITEMS = {
	{ "fpost", 3164, 128, 0, 0, "A" },
	{ "fpost", 3164, 176, 0, 0, "A" },
	{ "fpost", 3236, 128, 0, 0, "A" },
	{ "fpost", 3236, 176, 0, 0, "A" },
	{ "fwall_solid", 3170, 128, 0, 0, "A" },
	{ "fwall_solid", 3170, 176, 180, 0, "A" },
	{ "fwall_solid", 3182, 128, 0, 0, "A" },
	{ "fwall_door", 3182, 176, 180, 0, "A" },
	{ "fwall_window", 3194, 128, 0, 0, "A" },
	{ "fwall_window", 3194, 176, 180, 0, "A" },
	{ "fwall_door", 3206, 128, 0, 0, "A" },
	{ "fwall_window", 3206, 176, 180, 0, "A" },
	{ "fwall_solid", 3218, 128, 0, 0, "A" },
	{ "fwall_door", 3218, 176, 180, 0, "A" },
	{ "fwall_solid", 3230, 128, 0, 0, "A" },
	{ "fwall_solid", 3230, 176, 180, 0, "A" },
	{ "fwall_solid", 3164, 134, 90, 0, "A" },
	{ "fwall_solid", 3236, 134, 270, 0, "A" },
	{ "fwall_window", 3164, 146, 90, 0, "A" },
	{ "fwall_window", 3236, 146, 270, 0, "A" },
	{ "fwall_door", 3164, 158, 90, 0, "A" },
	{ "fwall_door", 3236, 158, 270, 0, "A" },
	{ "fwall_solid", 3164, 170, 90, 0, "A" },
	{ "fwall_solid", 3236, 170, 270, 0, "A" },
	{ "ffloor", 3176, 140, 0, 0, "A" },
	{ "ffloor", 3176, 164, 0, 0, "A" },
	{ "ffloor", 3200, 140, 0, 0, "A" },
	{ "ffloor", 3200, 164, 0, 0, "A" },
	{ "ffloor", 3224, 140, 0, 0, "A" },
	{ "ffloor", 3224, 164, 0, 0, "A" },
	{ "saw_roof", 3200, 176, 0, 20.2, "A" },
	{ "saw_roof", 3200, 164, 0, 20.2, "A" },
	{ "saw_roof", 3200, 152, 0, 20.2, "A" },
	{ "saw_roof", 3200, 140, 0, 20.2, "A" },
	{ "truss", 3176, 152, 0, 20, "A" },
	{ "truss", 3188, 152, 0, 20, "A" },
	{ "truss", 3200, 152, 0, 20, "A" },
	{ "truss", 3212, 152, 0, 20, "A" },
	{ "truss", 3224, 152, 0, 20, "A" },
	{ "wall_lam_solid", 3168, 144, 180, 0, "A" },
	{ "wall_lam_solid", 3176, 144, 180, 0, "A" },
	{ "wall_lam_door", 3184, 144, 180, 0, "A" },
	{ "wall_lam_door", 3188, 132, 270, 0, "A" },
	{ "wall_lam_solid", 3188, 140, 270, 0, "A" },
	{ "post_lam", 3188, 144, 0, 0, "A" },
	{ "wall_kem_window", 3216, 144, 180, 0, "A" },
	{ "wall_kem_door", 3224, 144, 180, 0, "A" },
	{ "wall_kem_window", 3232, 144, 180, 0, "A" },
	{ "wall_kem_solid", 3212, 132, 90, 0, "A" },
	{ "wall_kem_door", 3212, 140, 90, 0, "A" },
	{ "post_kem", 3212, 144, 0, 0, "A" },
	{ "shelf_goods", 3171, 130.1, 0, 0, "A" },
	{ "shelf_goods", 3179, 130.1, 0, 0, "A" },
	{ "loot_cabinet", 3166.7, 134.2, 90, 0, "A" },
	{ "crates", 3168, 140.6, 0, 0, "A" },
	{ "loot_chest", 3178, 141.6, 180, 0, "A" },
	{ "shelf_books", 3219, 130.1, 0, 0, "A" },
	{ "shelf_books", 3227, 130.1, 0, 0, "A" },
	{ "table", 3229, 135.6, 0, 0, "A" },
	{ "chair", 3229, 132.4, 0, 0, "A" },
	{ "chair", 3224.2, 135.6, 90, 0, "A" },
	{ "loot_drawer", 3233.6, 139, 270, 0, "A" },
	{ "rug", 3227, 136.5, 0, 0, "A" },
	{ "picture", 3234.9, 133, 270, 6.5, "A" },
	{ "loot_locker", 3191.8, 130.4, 0, 0, "A" },
	{ "loot_locker", 3197.6, 130.4, 0, 0, "A" },
	{ "press", 3179, 158, 90, 0, "A" },
	{ "generator", 3185, 158, 90, 0, "A" },
	{ "conveyor", 3204.2, 158, 0, 0, "A" },
	{ "hopper", 3218, 158, 0, 0, "A" },
	{ "workbench", 3194, 173.1, 180, 0, "A" },
	{ "workbench", 3206, 173.1, 180, 0, "A" },
	{ "crates", 3192, 148, 0, 0, "A" },
	{ "loot_locker", 3166.4, 170, 90, 0, "A" },
	{ "shelf_goods", 3233.7, 170, 270, 0, "A" },
	{ "pallet", 3218, 149, 0, 0, "A" },
	{ "barrels", 3229.4, 147.4, 0, 0, "A" },
	{ "loot_toolbox", 3206, 173, 180, 3.3, "A" },
	{ "awning", 3182, 178.6, 180, 12.2, "A" },
	{ "awning", 3218, 178.6, 180, 12.2, "A" },
	{ "gearbig", 3200, 177.2, 0, 14.5, "A" },
	{ "canopy", 3247, 158, 90, 0, "B" },
	{ "crates", 3245, 148.4, 0, 0, "B" },
	{ "forklift", 3248, 168, 0, 0, "B" },
	{ "pallet", 3242, 150, 0, 0, "B" },
	{ "pallet", 3252, 158.5, 0, 0, "B" },
	{ "truck", 3268, 156.5, 90, 0, "B" },
	{ "cont_red", 3271, 139.5, 0, 0, "B" },
	{ "sandbags", 3264, 173.5, 0, 0, "B" },
	{ "lamp", 3259, 177, 0, 0, "B" },
	{ "barrels", 3243, 138.5, 0, 0, "B" },
	{ "stack", 3152, 172, 0, 0, "C" },
	{ "tank", 3151, 141, 0, 0, "C" },
	{ "pipe_str", 3157.6, 141, 0, 9, "C" },
	{ "sandbags", 3133, 158, 90, 0, "C" },
	{ "barrels", 3128, 173, 0, 0, "C" },
	{ "lamp", 3161.5, 163, 180, 0, "C" },
	{ "log", 3118, 160, 70, 0, "C" },
	{ "barrier", 3128, 150, 100, 0, "C" },
	{ "tires", 3176, 124.6, 0, 0, "C" },
	{ "crates", 3222, 123.6, 0, 0, "C" },
	{ "post_kem", 3236, 226, 0, 0, "D" },
	{ "post_kem", 3236, 250, 0, 0, "D" },
	{ "post_kem", 3268, 226, 0, 0, "D" },
	{ "post_kem", 3268, 250, 0, 0, "D" },
	{ "wall_kem_door", 3240, 226, 0, 0, "D" },
	{ "wall_kem_window", 3240, 250, 180, 0, "D" },
	{ "wall_kem_window", 3248, 226, 0, 0, "D" },
	{ "wall_kem_solid", 3248, 250, 180, 0, "D" },
	{ "wall_kem_solid", 3256, 226, 0, 0, "D" },
	{ "wall_kem_window", 3256, 250, 180, 0, "D" },
	{ "wall_kem_window", 3264, 226, 0, 0, "D" },
	{ "wall_kem_door", 3264, 250, 180, 0, "D" },
	{ "wall_kem_solid", 3236, 230, 90, 0, "D" },
	{ "wall_kem_solid", 3268, 230, 270, 0, "D" },
	{ "wall_kem_window", 3236, 238, 90, 0, "D" },
	{ "wall_kem_window", 3268, 238, 270, 0, "D" },
	{ "wall_kem_solid", 3236, 246, 90, 0, "D" },
	{ "wall_kem_solid", 3268, 246, 270, 0, "D" },
	{ "wall_kem_solid", 3252, 230, 90, 0, "D" },
	{ "wall_kem_door", 3252, 238, 90, 0, "D" },
	{ "wall_kem_solid", 3252, 246, 90, 0, "D" },
	{ "floor_32", 3252, 238, 0, 0, "D" },
	{ "roof_32_lam", 3252, 238, 0, 12, "D" },
	{ "table", 3241.5, 241.5, 0, 0, "D" },
	{ "chair", 3241.5, 244.5, 0, 0, "D" },
	{ "shelf_books", 3246.5, 248, 180, 0, "D" },
	{ "loot_drawer", 3238.5, 245, 90, 0, "D" },
	{ "bed", 3264.2, 231.8, 0, 0, "D" },
	{ "fridge", 3254.7, 228.7, 0, 0, "D" },
	{ "stove", 3258.2, 228.7, 0, 0, "D" },
	{ "loot_cabinet", 3254.7, 245.6, 90, 0, "D" },
	{ "cont_blue", 3220, 204.5, 0, 0, "D" },
	{ "cont_open", 3248, 205, 0, 0, "D" },
	{ "cont_red", 3284, 214, 90, 0, "D" },
	{ "cont_green", 3216, 233, 90, 0, "D" },
	{ "tank", 3224, 270, 0, 0, "D" },
	{ "ruin_wall", 3252, 268, 0, 0, "D" },
	{ "rubble", 3262.5, 270, 0, 0, "D" },
	{ "crates", 3276, 238, 0, 0, "D" },
	{ "barrels", 3240, 262, 0, 0, "D" },
	{ "tires", 3272, 256, 0, 0, "D" },
	{ "barrier", 3205, 222, 80, 0, "D" },
	{ "pallet", 3266, 205, 0, 0, "D" },
	{ "lamp", 3232, 222, 0, 0, "D" },
	{ "sandbags", 3203, 199.5, 20, 0, "D" },
	{ "gate_post", 3172, 226, 0, 0, "E" },
	{ "gate_post", 3172, 246, 0, 0, "E" },
	{ "gate_sign", 3172, 236, 90, 11.5, "E" },
	{ "barrier", 3172, 214, 90, 0, "E" },
	{ "barrier", 3172, 203, 90, 0, "E" },
	{ "barrier", 3172, 280, 90, 0, "E" },
	{ "post_son", 3140, 250, 0, 0, "E" },
	{ "post_son", 3140, 274, 0, 0, "E" },
	{ "post_son", 3164, 250, 0, 0, "E" },
	{ "post_son", 3164, 274, 0, 0, "E" },
	{ "wall_son_window", 3144, 250, 0, 0, "E" },
	{ "wall_son_solid", 3144, 274, 180, 0, "E" },
	{ "wall_son_door", 3152, 250, 0, 0, "E" },
	{ "wall_son_window", 3152, 274, 180, 0, "E" },
	{ "wall_son_solid", 3160, 250, 0, 0, "E" },
	{ "wall_son_solid", 3160, 274, 180, 0, "E" },
	{ "wall_son_solid", 3140, 254, 90, 0, "E" },
	{ "wall_son_window", 3164, 254, 270, 0, "E" },
	{ "wall_son_window", 3140, 262, 90, 0, "E" },
	{ "wall_son_door", 3164, 262, 270, 0, "E" },
	{ "wall_son_solid", 3140, 270, 90, 0, "E" },
	{ "wall_son_solid", 3164, 270, 270, 0, "E" },
	{ "floor_24", 3152, 262, 0, 0, "E" },
	{ "roof_24_san", 3152, 262, 0, 12, "E" },
	{ "table", 3146, 268, 0, 0, "E" },
	{ "chair", 3146, 264.8, 0, 0, "E" },
	{ "loot_locker", 3142.3, 256, 90, 0, "E" },
	{ "counter", 3158, 271.6, 180, 0, "E" },
	{ "loot_ammo", 3158, 271.4, 180, 3.9, "E" },
	{ "bus", 3120, 210, 0, 0, "E" },
	{ "truck", 3150, 210, 0, 0, "E" },
	{ "car_blue", 3112, 230, 0, 0, "E" },
	{ "car_red", 3112, 244, 0, 0, "E" },
	{ "car_yellow", 3112, 258, 0, 0, "E" },
	{ "cont_green", 3140, 233, 0, 0, "E" },
	{ "pump", 3162, 222, 0, 0, "E" },
	{ "tires", 3128, 247, 0, 0, "E" },
	{ "tires", 3124, 222, 0, 0, "E" },
	{ "barrels", 3134, 284, 0, 0, "E" },
	{ "crates", 3158, 284, 0, 0, "E" },
	{ "lamp", 3168, 250.5, 0, 0, "E" },
	{ "sandbags", 3158, 196, 0, 0, "E" },
}
local SLOTS = {
	{ "hom+", 3169.6, 134.2, "A" },
	{ "hom", 3184.6, 141.4, "A" },
	{ "hom", 3178, 139.2, "A" },
	{ "hom+", 3230.8, 139, "A" },
	{ "hom", 3214.2, 130.6, "A" },
	{ "hom", 3191.8, 132.6, "A" },
	{ "hom", 3197.6, 132.6, "A" },
	{ "hom", 3168.2, 170, "A" },
	{ "hom", 3206, 170.4, "A" },
	{ "hom", 3232.2, 170, "A" },
	{ "hom", 3166.4, 147, "A" },
	{ "hom", 3240.9, 245, "D" },
	{ "hom+", 3257.4, 245.6, "D" },
	{ "hom", 3264.2, 237.4, "D" },
	{ "hom", 3144.2, 256, "E" },
	{ "hom+", 3158, 269.4, "E" },
	{ "hom", 3248.6, 151.6, "B" },
	{ "hom", 3247, 163.6, "B" },
	{ "hom", 3262.4, 152, "B" },
	{ "hom", 3273.6, 158, "B" },
	{ "hom", 3264, 171.4, "B" },
	{ "hom", 3239.6, 138.5, "B" },
	{ "hom", 3141, 160, "C" },
	{ "hom", 3152, 164.4, "C" },
	{ "hom", 3129.4, 169.4, "C" },
	{ "hom", 3176, 122.4, "C" },
	{ "hom", 3222, 121, "C" },
	{ "hom", 3120.4, 160.6, "C" },
	{ "hom", 3264.6, 207.6, "D" },
	{ "hom", 3220, 210.4, "D" },
	{ "hom", 3221.8, 240, "D" },
	{ "hom", 3289.8, 214, "D" },
	{ "hom", 3224, 260.8, "D" },
	{ "hom", 3252, 270.4, "D" },
	{ "hom", 3276, 241.6, "D" },
	{ "hom", 3272, 258.4, "D" },
	{ "hom", 3246.2, 264, "D" },
	{ "hom", 3140, 238.8, "E" },
	{ "hom", 3120, 216, "E" },
	{ "hom", 3150, 215.4, "E" },
	{ "hom", 3112, 235.2, "E" },
	{ "hom", 3128, 249.4, "E" },
	{ "hom", 3134, 281.2, "E" },
	{ "hom", 3158, 287.6, "E" },
	{ "hom", 3165.4, 222, "E" },
	{ "linh", 3176, 137, "A" },
	{ "linh", 3222, 140.6, "A" },
	{ "linh", 3200, 138, "A" },
	{ "linh", 3170, 152, "A" },
	{ "linh", 3192, 166, "A" },
	{ "linh", 3228, 164, "A" },
	{ "linh", 3247.5, 232, "D" },
	{ "linh", 3259, 240, "D" },
	{ "linh", 3152, 258, "E" },
	{ "linh", 3246, 154, "B" },
	{ "linh", 3276, 158, "B" },
	{ "linh", 3279, 150, "B" },
	{ "linh", 3138, 156, "C" },
	{ "linh", 3200, 121, "C" },
	{ "linh", 3232, 214, "D" },
	{ "linh", 3270, 222, "D" },
	{ "linh", 3240, 272, "D" },
	{ "linh", 3166, 236, "E" },
	{ "linh", 3132, 222, "E" },
	{ "linh", 3124, 266, "E" },
	{ "linh", 3176, 190, "E" },
}
local ServerStorage = game:GetService("ServerStorage")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

assert(PLACES[game.PlaceId], "Sai place: script nay chi chay trong Marlow Lake, khong chay trong Map1 hay map goc")
local map = workspace:FindFirstChild("Map08")
assert(map, "Khong thay Workspace.Map08")
local kit = ServerStorage:FindFirstChild("KitMap")

local function inZone(p: Vector3): boolean
	return p.X >= ZONE.x0 and p.X <= ZONE.x1 and p.Z >= ZONE.z0 and p.Z <= ZONE.z1
end

local function inPads(x: number, z: number, grow: number): boolean
	for _, poly in PADS do
		local inside = false
		local j = #poly
		local cx, cz = 0, 0
		for _, q in poly do
			cx += q[1] / #poly
			cz += q[2] / #poly
		end
		for i = 1, #poly do
			-- noi rong da giac ra `grow` stud tinh tu tam
			local function g(q)
				local dx, dz = q[1] - cx, q[2] - cz
				local len = math.max(1, math.sqrt(dx * dx + dz * dz))
				return q[1] + dx / len * grow, q[2] + dz / len * grow
			end
			local xi, zi = g(poly[i])
			local xj, zj = g(poly[j])
			if (zi > z) ~= (zj > z) and x < (xj - xi) * (z - zi) / (zj - zi) + xi then
				inside = not inside
			end
			j = i
		end
		if inside then
			return true
		end
	end
	return false
end

local kitByName = {}
if kit then
	for _, d in kit:GetDescendants() do
		if d:IsA("MeshPart") or d:IsA("Model") then
			kitByName[d.Name] = kitByName[d.Name] or d
		end
	end
end

-- do cao mat dat: ban tia xuong tu tren cao, chi nhan khoi va cham nen (khong nhan mon cu)
local function groundY(x: number, z: number): number?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	local ground = map:FindFirstChild("Collision") and map.Collision:FindFirstChild("Ground")
	params.FilterDescendantsInstances = { ground or map }
	local hit = workspace:Raycast(Vector3.new(x, 200, z), Vector3.new(0, -400, 0), params)
	return hit and hit.Position.Y or nil
end

local function oldVisuals(): { Instance }
	local want = {}
	for _, n in OLD_VISUALS do
		want[n] = true
	end
	local out = {}
	for _, d in workspace:GetDescendants() do
		if want[d.Name] and d:IsA("BasePart") then
			table.insert(out, d)
		end
	end
	return out
end

local function oldColliders(): { BasePart }
	local out = {}
	local col = map:FindFirstChild("Collision")
	if not col then
		return out
	end
	for _, d in col:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("POI") == "P14" and inZone(d.Position) then
			table.insert(out, d)
		end
	end
	return out
end

-- o cay cu (mot luoi gop nhieu cay) can go: moi cay trong pham vi o do duoc trong lai bang cay kieu moi
local function oldGroves(): { BasePart }
	local want = {}
	for _, n in OLD_GROVES do
		want[n] = true
	end
	local out = {}
	for _, d in workspace:GetDescendants() do
		if want[d.Name] and d:IsA("BasePart") then
			table.insert(out, d)
		end
	end
	return out
end

local function inBoxXZ(part: BasePart, p: Vector3): boolean
	local l = part.CFrame:PointToObjectSpace(p)
	return math.abs(l.X) <= part.Size.X / 2 and math.abs(l.Z) <= part.Size.Z / 2
end

local function collidersInGroves(groves: { BasePart }): { BasePart }
	local out = {}
	local col = map:FindFirstChild("Collision")
	if not col or #groves == 0 then
		return out
	end
	for _, d in col:GetDescendants() do
		if d:IsA("BasePart") then
			for _, g in groves do
				if inBoxXZ(g, d.Position) then
					table.insert(out, d)
					break
				end
			end
		end
	end
	return out
end

local function survey()
	print("[P14] place", game.PlaceId, "bo phong cach", STYLE, "KitMap", kit ~= nil)
	local missing, need = {}, {}
	for _, it in ITEMS do
		need[it[1]] = (need[it[1]] or 0) + 1
	end
	for n, c in need do
		if not kitByName[n] then
			table.insert(missing, n .. " x" .. c)
		end
	end
	table.sort(missing)
	print(
		"[P14] mon can:",
		#ITEMS,
		"thieu trong KitMap:",
		#missing > 0 and table.concat(missing, ", ") or "khong thieu"
	)
	local ys = {}
	for _, q in { { 3200, 150 }, { 3250, 230 }, { 3130, 240 }, { 3140, 160 }, { 3200, 190 } } do
		local y = groundY(q[1], q[2])
		table.insert(ys, y and string.format("%.3f", y) or "nil")
	end
	print("[P14] do cao nen tai 5 diem:", table.concat(ys, " "))
	for _, v in oldVisuals() do
		print("[P14] hinh cu:", v:GetFullName(), v.ClassName, tostring(v.Size))
	end
	local hist, groups = {}, {}
	local cols = oldColliders()
	for _, c in cols do
		local a = tostring(c:GetAttribute("Asset"))
		hist[a] = (hist[a] or 0) + 1
		groups[c.CollisionGroup] = (groups[c.CollisionGroup] or 0) + 1
	end
	local rows = {}
	for a, n in hist do
		table.insert(rows, a .. "=" .. n)
	end
	table.sort(rows)
	print("[P14] khoi va cham cu trong vung:", #cols, "| theo Asset:", table.concat(rows, ", "))
	rows = {}
	for g, n in groups do
		table.insert(rows, g .. "=" .. n)
	end
	print("[P14] theo nhom va cham:", table.concat(rows, ", "))
	local disc = map:FindFirstChild("Discovery") and map.Discovery:FindFirstChild("P14")
	print("[P14] Discovery.P14:", disc and #disc:GetDescendants() or "khong co")
	for _, d in workspace:GetDescendants() do
		if d:IsA("MeshPart") and string.find(d.Name, "GroveCell") then
			local half = d.Size / 2
			local p = d.Position
			if
				p.X + half.X >= ZONE.x0
				and p.X - half.X <= ZONE.x1
				and p.Z + half.Z >= ZONE.z0
				and p.Z - half.Z <= ZONE.z1
			then
				local h2 = {}
				local inside = collidersInGroves({ d })
				for _, c in inside do
					local a = tostring(c:GetAttribute("Asset")) .. "/" .. tostring(c:GetAttribute("POI"))
					h2[a] = (h2[a] or 0) + 1
				end
				local r2 = {}
				for a, n in h2 do
					table.insert(r2, a .. "=" .. n)
				end
				table.sort(r2)
				print(
					"[P14] o cay cu cham vung:",
					d:GetFullName(),
					tostring(d.Size),
					tostring(p),
					"| khoi va cham trong o (Asset/POI):",
					table.concat(r2, ", ")
				)
			end
		end
	end
end

local function skipTree(p: Vector3): boolean
	for _, q in SKIP_TREE_AT do
		if math.abs(p.X - q[1]) < 3 and math.abs(p.Z - q[2]) < 3 then
			return true
		end
	end
	return false
end

local function stash(inst: Instance, folder: Folder)
	inst:SetAttribute("P14OldParent", inst.Parent and inst.Parent:GetFullName() or "")
	inst.Parent = folder
end

local function build()
	assert(kit, "Chua co ServerStorage.KitMap")
	for _, it in ITEMS do
		assert(kitByName[it[1]], "KitMap thieu mon " .. it[1])
	end
	assert(not map:FindFirstChild("Rework_P14"), "Da co Map08.Rework_P14: chay MODE = undo truoc")
	local gy = groundY(3200, 190)
	assert(gy, "Khong do duoc do cao nen")
	local rec = ChangeHistoryService:TryBeginRecording("Dung P14 kieu moi")

	local keep, trees = {}, {}
	for _, a in KEEP_ASSET do
		keep[a] = true
	end
	for _, a in TREE_ASSET do
		trees[a] = true
	end
	local old = ServerStorage:FindFirstChild("P14_Cu") or Instance.new("Folder")
	old.Name = "P14_Cu"
	old.Parent = ServerStorage
	local root = Instance.new("Folder")
	root.Name = "Rework_P14"
	root:SetAttribute("Style", STYLE)
	root:SetAttribute("Source", "p14-bo-cuc-moi.json")

	local nOld, nTree = 0, 0
	for _, v in oldVisuals() do
		stash(v, old)
		nOld += 1
	end
	local disc = map:FindFirstChild("Discovery") and map.Discovery:FindFirstChild("P14")
	if disc then
		stash(disc, old)
	end
	local treeNames = { "pine_a", "pine_b", "pine_c", "tree_green", "tree_gold" }
	local treeFolder = Instance.new("Folder")
	treeFolder.Name = "Trees"
	treeFolder.Parent = root
	local groves = oldGroves()
	local seen = {}
	local work = oldColliders()
	for _, c in work do
		seen[c] = true
	end
	for _, c in collidersInGroves(groves) do
		-- ngoai vung P14 chi dung toi khoi va cham cua cay (de trong lai hinh cay), khong go gi khac
		if not seen[c] and trees[tostring(c:GetAttribute("Asset"))] then
			table.insert(work, c)
		end
	end
	for _, g in groves do
		stash(g, old)
		nOld += 1
	end
	for _, c in work do
		local a = tostring(c:GetAttribute("Asset"))
		if trees[a] then
			-- cay: trong san moi thi bo ca cay lan khoi va cham; ngoai san thi giu khoi va cham cu, trong hinh cay moi vao dung cho
			if inPads(c.Position.X, c.Position.Z, 6) then
				stash(c, old)
				nOld += 1
			elseif skipTree(c.Position) then
				continue
			else
				local h = math.floor(c.Position.X * 7 + c.Position.Z * 13) % #treeNames + 1
				local t = kitByName[treeNames[h]]
				if t then
					local cl = t:Clone()
					for _, p in cl:GetDescendants() do
						if p:IsA("BasePart") then
							p.CanCollide = false
						end
					end
					if cl:IsA("BasePart") then
						cl.CanCollide = false
						cl.Anchored = true
					end
					cl:PivotTo(
						CFrame.new(c.Position.X, gy, c.Position.Z) * CFrame.Angles(0, math.rad((h * 67) % 360), 0)
					)
					cl.Parent = treeFolder
					nTree += 1
				end
			end
		elseif not keep[a] and c.CollisionGroup ~= "MapLimits" then
			stash(c, old)
			nOld += 1
		end
	end

	local rockNames = { "rock_a", "rock_b", "rock_c" }
	local rockFolder = Instance.new("Folder")
	rockFolder.Name = "Rocks"
	rockFolder.Parent = root
	for i, q in ROCK_AT do
		local r = kitByName[rockNames[i % #rockNames + 1]]
		if r then
			local cl = r:Clone()
			if cl:IsA("BasePart") then
				cl.Anchored = true
				cl.CanCollide = false
			end
			cl:PivotTo(CFrame.new(q[1], gy, q[2]) * CFrame.Angles(0, math.rad((i * 97) % 360), 0))
			cl.Parent = rockFolder
		end
	end

	local zones = {}
	for _, it in ITEMS do
		local name, x, z, rot, y, zone = it[1], it[2], it[3], it[4], it[5], it[6]
		local f = zones[zone]
		if not f then
			f = Instance.new("Folder")
			f.Name = "Zone_" .. (zone ~= "" and zone or "X")
			f.Parent = root
			zones[zone] = f
		end
		local cl = kitByName[name]:Clone()
		if cl:IsA("BasePart") then
			cl.Anchored = true
		end
		-- bo cuc: x dong, z nam, rot nguoc chieu kim dong ho nhin tu tren, y la do cao goc mon so voi nen
		cl:PivotTo(CFrame.new(x, gy + y, z) * CFrame.Angles(0, math.rad(rot), 0))
		cl:SetAttribute("Zone", zone)
		cl.Parent = f
	end
	local slots = Instance.new("Folder")
	slots.Name = "Slots"
	slots.Parent = root
	for i, s in SLOTS do
		local p = Instance.new("Part")
		p.Name = s[1] .. "_" .. i
		p.Size = Vector3.new(1, 1, 1)
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Transparency = 1
		p.Position = Vector3.new(s[2], gy + 0.5, s[3])
		p:SetAttribute("Kind", s[1])
		p:SetAttribute("Zone", s[4])
		p.Parent = slots
	end
	root.Parent = map
	if rec then
		ChangeHistoryService:FinishRecording(rec, Enum.FinishRecordingOperation.Commit)
	end
	print(
		"[P14] da dat",
		#ITEMS,
		"mon,",
		nTree,
		"cay trong lai,",
		#SLOTS,
		"cho dat; da cat",
		nOld,
		"mon cu vao ServerStorage.P14_Cu; nen y =",
		gy
	)
end

local function undo()
	local rec = ChangeHistoryService:TryBeginRecording("Hoan tac P14 kieu moi")
	local root = map:FindFirstChild("Rework_P14")
	if root then
		root:Destroy()
	end
	local old = ServerStorage:FindFirstChild("P14_Cu")
	local n, lost = 0, 0
	if old then
		for _, inst in old:GetChildren() do
			local path = inst:GetAttribute("P14OldParent")
			local parent: Instance? = game
			for seg in string.gmatch(path or "", "[^%.]+") do
				parent = parent and parent:FindFirstChild(seg)
			end
			if parent and parent ~= game then
				inst:SetAttribute("P14OldParent", nil)
				inst.Parent = parent
				n += 1
			else
				lost += 1
			end
		end
		if lost == 0 then
			old:Destroy()
		end
	end
	if rec then
		ChangeHistoryService:FinishRecording(rec, Enum.FinishRecordingOperation.Commit)
	end
	print("[P14] hoan tac: tra lai", n, "mon cu, khong tim thay cha cua", lost)
end

if MODE == "survey" then
	survey()
elseif MODE == "build" then
	build()
elseif MODE == "undo" then
	undo()
else
	error("MODE khong hop le")
end
