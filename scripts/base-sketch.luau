--!strict
-- Sơ đồ căn cứ khối xám nhìn từ trên xuống (GĐ2.1), vẽ từ đúng bảng số Config/Base mà BaseMapService dựng.
-- Chạy: `lune run scripts/base-sketch` -> build/base-sketch.svg (mở bằng trình duyệt, hoặc đổi sang PNG).
-- Chữ trên sơ đồ là tài liệu cho người duyệt, không phải chữ trong game, nên lấy thẳng từ bảng chuỗi (vi và en).
local fs = require("@lune/fs")

local Base = require("../src/Shared/Config/Base")
local BaseLayout = require("../src/Shared/Systems/BaseLayout")
local Strings = require("../src/Shared/Localization/Strings")

local SCALE = 4 -- điểm ảnh mỗi stud
local MARGIN = 40
local LEGEND = 440

local floor = Base.floor
local x0 = floor.center.x - floor.size.x / 2
local z0 = floor.center.z - floor.size.z / 2
local width = floor.size.x * SCALE + MARGIN * 2 + LEGEND
local height = floor.size.z * SCALE + MARGIN * 2

local function px(x: number): number
	return MARGIN + (x - x0) * SCALE
end
local function pz(z: number): number
	return MARGIN + (z - z0) * SCALE
end

local function esc(s: string): string
	return (string.gsub(string.gsub(string.gsub(s, "&", "&amp;"), "<", "&lt;"), ">", "&gt;"))
end

local function text(key: string, lang: string): string
	local entry = Strings[key]
	return if entry then (entry :: any)[lang] else key
end

local out: { string } = {}
local function add(s: string)
	table.insert(out, s)
end

local function rect(r: BaseLayout.Rect, fill: string, stroke: string?, extra: string?)
	add(
		`<rect x="{px(r.center.x - r.size.x / 2)}" y="{pz(r.center.z - r.size.z / 2)}" width="{r.size.x * SCALE}" height="{r.size.z * SCALE}" fill="{fill}" stroke="{stroke or "none"}" stroke-width="2" {extra or ""}/>`
	)
end

local function label(x: number, y: number, key: string, size: number, weight: number?)
	add(
		`<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight or 700}" text-anchor="middle" fill="#1f1f1f">{esc(
			text(key, "vi")
		)}</text>`
	)
	add(
		`<text x="{x}" y="{y + size + 2}" font-size="{size - 3}" font-weight="500" text-anchor="middle" fill="#555">{esc(
			text(key, "en")
		)}</text>`
	)
end

add(
	`<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}" font-family="Be Vietnam Pro, Noto Sans, Arial, sans-serif">`
)
add(`<rect width="{width}" height="{height}" fill="#f4f2ee"/>`)
-- Sàn chung và tường bao.
rect({ center = floor.center, size = floor.size }, "#c9c9c9", "#5a5a5a")
-- Vòng đi sau trận và lối rẽ.
for _, r in BaseLayout.loopRects(Base.loop) do
	rect(r, "#e6e6e6")
end
for _, spur in Base.spurs do
	rect(BaseLayout.pathRect(spur), "#e6e6e6")
end
-- Mũi tên chiều đi của vòng: bãi xe -> khu thương nhân -> thang máy -> bãi xe.
local l = Base.loop
local arrows = {
	{ x = 20, z = l.halfZ, dx = 1, dz = 0 },
	{ x = l.halfX, z = 25, dx = 0, dz = -1 },
	{ x = l.halfX, z = -30, dx = 0, dz = -1 },
	{ x = 20, z = -l.halfZ, dx = -1, dz = 0 },
	{ x = -30, z = -l.halfZ, dx = -1, dz = 0 },
	{ x = -l.halfX, z = -20, dx = 0, dz = 1 },
	{ x = -l.halfX, z = 25, dx = 0, dz = 1 },
	{ x = -25, z = l.halfZ, dx = 1, dz = 0 },
}
for _, a in arrows do
	local cx, cy = px(a.x), pz(a.z)
	local tipX, tipY = cx + a.dx * 14, cy + a.dz * 14
	local lx, ly = cx - a.dx * 10 - a.dz * 9, cy - a.dz * 10 + a.dx * 9
	local rx, ry = cx - a.dx * 10 + a.dz * 9, cy - a.dz * 10 - a.dx * 9
	add(`<polygon points="{tipX},{tipY} {lx},{ly} {rx},{ry}" fill="#8a8a8a"/>`)
end

-- Các khu.
for _, zone in Base.zones do
	local fill = if zone.stop then "#b9d3e8" elseif zone.outer then "#e3d3b5" else "#c9e0c3"
	rect(BaseLayout.zoneRect(zone), fill, "#4d4d4d")
	for _, side in zone.walls or {} do
		local c, s = zone.center, zone.size
		local ax, az, bx, bz
		if side == "n" then
			ax, az, bx, bz = c.x - s.x / 2, c.z - s.z / 2, c.x + s.x / 2, c.z - s.z / 2
		elseif side == "s" then
			ax, az, bx, bz = c.x - s.x / 2, c.z + s.z / 2, c.x + s.x / 2, c.z + s.z / 2
		elseif side == "e" then
			ax, az, bx, bz = c.x + s.x / 2, c.z - s.z / 2, c.x + s.x / 2, c.z + s.z / 2
		else
			ax, az, bx, bz = c.x - s.x / 2, c.z - s.z / 2, c.x - s.x / 2, c.z + s.z / 2
		end
		add(`<line x1="{px(ax)}" y1="{pz(az)}" x2="{px(bx)}" y2="{pz(bz)}" stroke="#333" stroke-width="6"/>`)
	end
	local top = pz(zone.center.z - zone.size.z / 2)
	local bottom = pz(zone.center.z + zone.size.z / 2)
	-- Tên khu nằm ngoài khu (phía trên; bãi xe phía dưới) để không đè lên NPC.
	local nameY = if zone.id == "carpark" then bottom + 20 else top - 26
	label(px(zone.center.x), nameY, zone.nameKey, 17)
	if zone.stop then
		local cx = px(zone.center.x - zone.size.x / 2) + 14
		add(
			`<circle cx="{cx}" cy="{top + 14}" r="11" fill="#2c6fa8"/><text x="{cx}" y="{top + 19}" font-size="14" font-weight="800" text-anchor="middle" fill="#fff">{zone.stop}</text>`
		)
	end
	for _, npc in zone.npcs do
		local cx, cy = px(npc.at.x), pz(npc.at.z)
		add(`<circle cx="{cx}" cy="{cy}" r="6" fill="#4a4a4a"/>`)
		-- Tên NPC: bên phải chấm nếu NPC lệch phải tâm khu, bên trái nếu lệch trái, dưới chấm nếu đứng giữa.
		local dx = npc.at.x - zone.center.x
		local anchor, tx, ty = "middle", cx, cy + 18
		if dx > 0.5 then
			anchor, tx, ty = "start", cx + 10, cy + 4
		elseif dx < -0.5 then
			anchor, tx, ty = "end", cx - 10, cy + 4
		end
		add(
			`<text x="{tx}" y="{ty}" font-size="11" font-weight="600" text-anchor="{anchor}" fill="#222">{esc(
				text(npc.nameKey, "vi")
			)}</text>`
		)
	end
end

-- Xe, thang máy, bia, vạch bắn.
local car = Base.car
rect({ center = car.at, size = { x = car.size.x, z = car.size.z } }, "#555", "#222")
local e = Base.elevator
rect({ center = e.at, size = { x = e.size.x, z = e.size.z } }, "#555", "#222")
local range = BaseLayout.zone(Base, "range")
if range then
	add(
		`<line x1="{px(range.center.x - range.size.x / 2)}" y1="{pz(Base.range.firingLine)}" x2="{px(
			range.center.x + range.size.x / 2
		)}" y2="{pz(Base.range.firingLine)}" stroke="#d9534f" stroke-width="3" stroke-dasharray="8 5"/>`
	)
end
for _, t in Base.range.targets do
	rect({ center = t, size = { x = Base.range.targetSize.x, z = 2 } }, "#d9534f")
end
-- Điểm hiện.
local spawnNames = {
	carpark = "Hiện sau trận / after a raid",
	starter = "Người mới hiện / new player",
	lobby = "Sảnh thang máy / elevator lobby",
}
for name, spawn in Base.spawns do
	local cx, cy = px(spawn.at.x), pz(spawn.at.z)
	add(
		`<polygon points="{cx},{cy - 9} {cx + 8},{cy + 6} {cx - 8},{cy + 6}" fill="#f0ad4e" stroke="#8a5a12" stroke-width="1.5"/>`
	)
	add(
		`<text x="{cx + 12}" y="{cy + 4}" font-size="11" font-weight="600" fill="#8a5a12">{esc(
			(spawnNames :: any)[name] or name
		)}</text>`
	)
end

-- Chú thích.
local lx = floor.size.x * SCALE + MARGIN * 2
local ly = MARGIN
local loopLength = (Base.loop.halfX * 2 + Base.loop.halfZ * 2) * 2
local lines = {
	{ "Căn cứ khối xám GĐ2.1 (nhìn từ trên xuống)", 18, 800 },
	{ "Grey-box base, top view", 14, 500 },
	{ "", 8, 500 },
	{ `Sàn {floor.size.x} x {floor.size.z} stud, 1 ô lưới = 10 stud`, 13, 600 },
	{ `Vòng đi {loopLength} stud: đi bộ khoảng {math.floor(loopLength / 12 + 0.5)} giây,`, 13, 600 },
	{ `chạy nhanh khoảng {math.floor(loopLength / 20 + 0.5)} giây`, 13, 600 },
	{ "", 8, 500 },
	{ "Xanh dương: 3 điểm dừng của vòng (D-018)", 13, 600 },
	{ "1 bãi xe, 2 khu thương nhân (NPC linh tinh", 13, 500 },
	{ "giữa khu), 3 thang máy, rồi về bãi xe", 13, 500 },
	{ "Xanh lá: sát lối đi (khu nhiệm vụ theo D-018;", 13, 600 },
	{ "khu y tế: chỗ đặt do Claude đề xuất)", 13, 500 },
	{ "Vàng nâu: vòng ngoài (quán rượu, tập bắn)", 13, 600 },
	{ "Chấm xám: NPC khối xám có tên", 13, 500 },
	{ "Khối xám đậm: xe ở bãi xe, thang máy", 13, 500 },
	{ "Vạch đỏ đứt: vạch bắn; khối đỏ: bia", 13, 500 },
	{ "Tam giác cam: điểm hiện", 13, 500 },
	{ "Mũi tên: chiều đi sau mỗi trận", 13, 500 },
	{ "Gạch đậm: tường của khu", 13, 500 },
}
for _, entry in lines do
	local s, size, weight = entry[1] :: string, entry[2] :: number, entry[3] :: number
	ly += size + 6
	if s ~= "" then
		add(`<text x="{lx}" y="{ly}" font-size="{size}" font-weight="{weight}" fill="#1f1f1f">{esc(s)}</text>`)
	end
end
-- Lưới 10 stud.
for gx = math.ceil(x0 / 10) * 10, x0 + floor.size.x, 10 do
	add(
		`<line x1="{px(gx)}" y1="{pz(z0)}" x2="{px(gx)}" y2="{pz(z0 + floor.size.z)}" stroke="#000" stroke-opacity="0.06"/>`
	)
end
for gz = math.ceil(z0 / 10) * 10, z0 + floor.size.z, 10 do
	add(
		`<line x1="{px(x0)}" y1="{pz(gz)}" x2="{px(x0 + floor.size.x)}" y2="{pz(gz)}" stroke="#000" stroke-opacity="0.06"/>`
	)
end
add("</svg>")

if not fs.isDir("build") then
	fs.writeDir("build")
end
fs.writeFile("build/base-sketch.svg", table.concat(out, "\n"))
print(`build/base-sketch.svg: {width} x {height}`)
