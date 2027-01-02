--!strict
-- Chỉ số thật của một khẩu súng: số gốc (Data/Weapons), cộng số đang chỉnh trong menu, cộng phụ kiện đang lắp.
-- Logic thuần, test bằng Lune (tests/GunStats.spec.luau so với docs/design/GD4/sung/mau-kiem-lap.json).
--   * percent: phần trăm, nhiều món thì nhân dồn. Riêng `di` chỉ nhân vào phần lệch thêm khi di chuyển.
--   * add: cộng thẳng vào trường cùng tên. Khẩu không ngắm (M134) thì phần nâng ngắm cộng vào trễ bắn sau khi chạy,
--     phần lệch khi ngắm nhân vào độ lệch đứng yên.
-- Sáu thanh điểm tính từ số thật, cùng công thức với tools/gun-balance/sung.py.

local Types = require("../Contracts/Types")

type GunDef = Types.GunDef
type AttachmentDef = Types.AttachmentDef

local GunStats = {}

-- Khóa phần trăm của phụ kiện nhân vào trường nào. `di` và `ngam` xử lý riêng trong `fit`.
GunStats.PERCENT = table.freeze({
	gd = { "recoilPitch", "recoilPitchSemi" },
	gn = { "recoilYaw", "recoilYawSemi" },
	no = { "bloomPerShot", "bloomMax" },
	di = {},
	ngam = {},
	f0 = { "range" }, -- cùng falloff.start, falloff.stop
	v = { "bulletSpeed" },
	on = { "noise" },
	chum = { "pelletSpread" },
	cng = {},
	cd = {},
	nap = { "reloadTime" },
}) :: { [string]: { string } }

GunStats.MIN_AIM = 0.1 -- giây, nâng ngắm không nhanh hơn
GunStats.MIN_DRAW = 0.2 -- giây, rút súng không nhanh hơn

-- Bản sao đủ sâu để sửa mà không đụng số gốc.
function GunStats.copy(gun: GunDef): GunDef
	local out = table.clone(gun)
	out.spread = table.clone(gun.spread)
	out.falloff = table.clone(gun.falloff)
	return out
end

-- Các món trong `list` có mã nằm trong `ids`, mỗi chỗ gắn tối đa một món, theo thứ tự chỗ gắn.
function GunStats.pick(list: { AttachmentDef }?, ids: { [string]: string }): { AttachmentDef }
	local out: { AttachmentDef } = {}
	local all: { AttachmentDef } = list or {}
	for _, slot in Types.ATTACHMENT_SLOTS do
		for _, item in all do
			if item.slot == slot and ids[slot] == item.id then
				table.insert(out, item)
				break
			end
		end
	end
	return out
end

-- Khẩu súng sau khi lắp `items`.
function GunStats.fit(gun: GunDef, items: { AttachmentDef }): GunDef
	local out = GunStats.copy(gun)
	local raw = out :: any
	local spread = out.spread
	local wide, tall = 1, 1
	for _, item in items do
		for key, value in item.percent do
			local mul = 1 + value / 100
			local fields: { string } = GunStats.PERCENT[key] or {}
			for _, field in fields do
				if raw[field] ~= nil then
					raw[field] *= mul
				end
			end
			if key == "f0" then
				out.falloff.start *= mul
				out.falloff.stop *= mul
			elseif key == "di" then
				spread.walk = spread.stand + (spread.walk - spread.stand) * mul
				spread.sprint = spread.stand + (spread.sprint - spread.stand) * mul
			elseif key == "ngam" then
				local aim = spread.aim
				if aim then
					spread.aim = aim * mul
				else
					local walk, sprint = spread.walk - spread.stand, spread.sprint - spread.stand
					spread.stand *= mul
					spread.walk = spread.stand + walk
					spread.sprint = spread.stand + sprint
				end
			elseif key == "cng" then
				wide *= mul
			elseif key == "cd" then
				tall *= mul
			end
		end
		for field, value in item.add do
			if field == "aimTime" then
				local aimTime = out.aimTime
				if aimTime then
					out.aimTime = math.max(GunStats.MIN_AIM, aimTime + value)
				else
					out.sprintFireDelay += value
				end
			elseif field == "drawTime" then
				out.drawTime = math.max(GunStats.MIN_DRAW, out.drawTime + value)
			elseif field == "moveMul" then
				out.moveMul = math.min(1, out.moveMul + value)
			elseif raw[field] ~= nil then
				raw[field] += value
			end
		end
		if item.magazine then
			out.magazine = item.magazine
		end
		if item.zoom then
			out.zoom = item.zoom
		end
	end
	local cone = out.pelletSpread
	if cone and (wide ~= 1 or tall ~= 1) then
		out.pelletSpreadX = cone * wide
		out.pelletSpreadY = cone * tall
	end
	return out
end

-- Khe và lựa chọn trong Models/GunParts của các món đang lắp.
function GunStats.look(items: { AttachmentDef }): { [string]: string }
	local out: { [string]: string } = {}
	for _, item in items do
		local look: { [string]: string } = item.look or {}
		for slot, option in look do
			out[slot] = option
		end
	end
	return out
end

export type Scores = {
	damage: number,
	range: number,
	control: number,
	handling: number,
	stability: number,
	accuracy: number,
}

local function clamp(value: number): number
	return math.clamp(value, 0, 100)
end

-- 1 khi bằng `best`, 0 khi bằng `worst`.
local function part(value: number, worst: number, best: number): number
	return math.clamp((worst - value) / (worst - best), 0, 1)
end

local function round(value: number): number
	return math.floor(value + 0.5)
end

function GunStats.scores(gun: GunDef): Scores
	local spread = gun.spread
	local reload = gun.reloadTime * (if gun.reloadPerShell then gun.magazine else 1)
	local handling = 0.3 * part(gun.aimTime or 0.6, 0.6, 0.15)
		+ 0.15 * part(gun.sprintFireDelay, 0.45, 0.09)
		+ 0.25 * part(gun.moveMul, 0.7, 1)
		+ 0.15 * part(reload, 5, 1.3)
		+ 0.15 * part(gun.drawTime, 1.4, 0.28)
	local bloom = clamp(10 * math.log(math.max(gun.bloomPerShot, 1e-4) / 0.8) / math.log(0.8))
	return {
		damage = round(clamp(gun.damage * (gun.pellets or 1))),
		range = round(clamp(100 * gun.falloff.start / 300)),
		control = round(
			clamp(10 * math.log(math.max(gun.recoilPitch + 0.5 * gun.recoilYaw, 1e-4) / 4.4) / math.log(0.72))
		),
		handling = round(100 * handling),
		stability = round(clamp(0.6 * bloom + 40 * part(spread.walk - spread.stand, 2.6, 0.35))),
		accuracy = round(
			if gun.pelletSpread
				then 15 * part(gun.pelletSpread, 9, 1)
				else clamp(85 * part(spread.aim or 0.57, 0.57, 0.02) + 15 * part(spread.stand, 12, 1))
		),
	}
end

return GunStats
