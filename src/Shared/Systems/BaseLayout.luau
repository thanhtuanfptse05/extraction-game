--!strict
-- Logic thuần của căn cứ khối xám (phiếu docs/demos/GD2.1-can-cu-khoi-xam.md): hình chữ nhật của vòng đi và các
-- khu, kiểm bố cục theo luật của thiết kế (D-018), rải người chơi quanh điểm hiện. Chọn điểm hiện (người mới, bãi xe,
-- phòng riêng) là Shared/Core/Profile.takeSpawnPoint của hợp đồng GĐ2.0.
-- Không đụng engine, test bằng tests/BaseLayout.spec.luau. Bảng số ở Config/Base.

local Base = require("../Config/Base")

export type Rect = { center: Base.Point, size: Base.Size }

local BaseLayout = {}

-- Khoảng hở tối đa (stud) để hai hình chữ nhật vẫn coi là sát nhau.
BaseLayout.TOUCH_GAP = 2

function BaseLayout.zoneRect(zone: Base.Zone): Rect
	return { center = zone.center, size = zone.size }
end

-- Đoạn lối đi (hai đầu cùng x hoặc cùng z) thành hình chữ nhật.
function BaseLayout.pathRect(path: Base.Path): Rect
	local dx = math.abs(path.to.x - path.from.x)
	local dz = math.abs(path.to.z - path.from.z)
	return {
		center = { x = (path.from.x + path.to.x) / 2, z = (path.from.z + path.to.z) / 2 },
		size = { x = if dx > 0 then dx else path.width, z = if dz > 0 then dz else path.width },
	}
end

-- Bốn cạnh của vòng đi sau trận (hình chữ nhật tâm (0, 0)), theo thứ tự cạnh z dương, x dương, z âm, x âm.
-- Hai cạnh ngang dài thêm một bề rộng để phủ kín bốn góc.
function BaseLayout.loopRects(loop: { halfX: number, halfZ: number, width: number }): { Rect }
	local w = loop.width
	local longX = loop.halfX * 2 + w
	local longZ = loop.halfZ * 2 - w
	return {
		{ center = { x = 0, z = loop.halfZ }, size = { x = longX, z = w } },
		{ center = { x = loop.halfX, z = 0 }, size = { x = w, z = longZ } },
		{ center = { x = 0, z = -loop.halfZ }, size = { x = longX, z = w } },
		{ center = { x = -loop.halfX, z = 0 }, size = { x = w, z = longZ } },
	}
end

local function bounds(rect: Rect): (number, number, number, number)
	local hx, hz = rect.size.x / 2, rect.size.z / 2
	return rect.center.x - hx, rect.center.x + hx, rect.center.z - hz, rect.center.z + hz
end

-- Hai hình chồng lên nhau (phần chung có diện tích > 0).
function BaseLayout.overlaps(a: Rect, b: Rect): boolean
	local ax0, ax1, az0, az1 = bounds(a)
	local bx0, bx1, bz0, bz1 = bounds(b)
	return ax0 < bx1 and bx0 < ax1 and az0 < bz1 and bz0 < az1
end

-- Hai hình sát nhau: chồng lên nhau hoặc cách nhau không quá `gap` stud.
function BaseLayout.touches(a: Rect, b: Rect, gap: number?): boolean
	local g = gap or BaseLayout.TOUCH_GAP
	local ax0, ax1, az0, az1 = bounds(a)
	local bx0, bx1, bz0, bz1 = bounds(b)
	return ax0 <= bx1 + g and bx0 <= ax1 + g and az0 <= bz1 + g and bz0 <= az1 + g
end

-- Hình `inner` nằm trọn trong `outer`.
function BaseLayout.contains(outer: Rect, inner: Rect): boolean
	local ox0, ox1, oz0, oz1 = bounds(outer)
	local ix0, ix1, iz0, iz1 = bounds(inner)
	return ix0 >= ox0 and ix1 <= ox1 and iz0 >= oz0 and iz1 <= oz1
end

function BaseLayout.containsPoint(rect: Rect, x: number, z: number): boolean
	local x0, x1, z0, z1 = bounds(rect)
	return x >= x0 and x <= x1 and z >= z0 and z <= z1
end

local function touchesAny(rect: Rect, list: { Rect }): boolean
	for _, other in list do
		if BaseLayout.touches(rect, other) then
			return true
		end
	end
	return false
end

-- Góc của một điểm quanh tâm vòng, đo theo chiều đi của vòng tính từ bãi xe: bãi xe 0, tăng dần khi đi tiếp.
-- Chiều đi: bãi xe (z dương) sang khu thương nhân (x dương) rồi sang phía z âm, tức góc atan2(z, x) giảm dần.
function BaseLayout.ringAngle(start: Base.Point, point: Base.Point): number
	local a0 = math.atan2(start.z, start.x)
	local a = math.atan2(point.z, point.x)
	local d = (a0 - a) % (2 * math.pi)
	return d
end

function BaseLayout.zone(config: typeof(Base), id: string): Base.Zone?
	for _, zone in config.zones do
		if zone.id == id then
			return zone
		end
	end
	return nil
end

-- Kiểm bố cục theo luật của thiết kế và theo bảng số. Trả về danh sách lỗi (rỗng là đúng).
function BaseLayout.check(config: typeof(Base)): { string }
	local problems: { string } = {}
	local function fail(message: string)
		table.insert(problems, message)
	end
	local floor: Rect = { center = config.floor.center, size = config.floor.size }
	local loop = BaseLayout.loopRects(config.loop)
	local spurs: { Rect } = {}
	for index, spur in config.spurs do
		local rect = BaseLayout.pathRect(spur)
		table.insert(spurs, rect)
		if not touchesAny(rect, loop) then
			fail(`lối rẽ {index} không nối vào vòng`)
		end
	end
	for _, rect in loop do
		if not BaseLayout.contains(floor, rect) then
			fail("vòng đi nằm ngoài sàn")
		end
	end

	local seen: { [string]: boolean } = {}
	local stops: { { order: number, zone: Base.Zone } } = {}
	for i, zone in config.zones do
		if seen[zone.id] then
			fail(`khu {zone.id} bị trùng`)
		end
		seen[zone.id] = true
		local rect = BaseLayout.zoneRect(zone)
		if not BaseLayout.contains(floor, rect) then
			fail(`khu {zone.id} nằm ngoài sàn`)
		end
		local kinds = (if zone.stop then 1 else 0) + (if zone.byPath then 1 else 0) + (if zone.outer then 1 else 0)
		if kinds ~= 1 then
			fail(`khu {zone.id} phải có đúng một trong stop, byPath, outer`)
		end
		if zone.stop or zone.byPath then
			if not touchesAny(rect, loop) then
				fail(`khu {zone.id} không sát vòng đi`)
			end
		end
		if zone.stop then
			table.insert(stops, { order = zone.stop, zone = zone })
		end
		if zone.outer then
			if touchesAny(rect, loop) then
				fail(`khu {zone.id} ở vòng ngoài mà lại sát vòng đi`)
			end
			if not touchesAny(rect, spurs) then
				fail(`khu {zone.id} ở vòng ngoài mà không có lối rẽ tới`)
			end
		end
		for j, other in config.zones do
			if j > i and BaseLayout.overlaps(rect, BaseLayout.zoneRect(other)) then
				fail(`khu {zone.id} chồng lên khu {other.id}`)
			end
		end
		for _, npc in zone.npcs do
			if not BaseLayout.containsPoint(rect, npc.at.x, npc.at.z) then
				fail(`NPC {npc.id} đứng ngoài khu {zone.id}`)
			end
		end
	end

	-- Ba điểm dừng theo đúng thứ tự đi vòng (D-018): bãi xe, khu thương nhân, thang máy.
	table.sort(stops, function(a, b)
		return a.order < b.order
	end)
	local expected = { "carpark", "traders", "elevator" }
	for index, id in expected do
		local entry = stops[index]
		if entry == nil or entry.zone.id ~= id or entry.order ~= index then
			fail(`điểm dừng {index} của vòng phải là {id}`)
		end
	end
	if #stops == #expected then
		local start = stops[1].zone.center
		local last = -1
		for _, entry in stops do
			local angle = BaseLayout.ringAngle(start, entry.zone.center)
			if angle < last then
				fail(`khu {entry.zone.id} không theo chiều đi của vòng`)
			end
			last = angle
		end
	end

	local carpark = BaseLayout.zone(config, "carpark")
	local car = config.car
	if carpark == nil or not BaseLayout.containsPoint(BaseLayout.zoneRect(carpark), car.at.x, car.at.z) then
		fail("xe phải đỗ trong bãi xe")
	end
	local range = BaseLayout.zone(config, "range")
	if range then
		local rect = BaseLayout.zoneRect(range)
		for index, target in config.range.targets do
			if not BaseLayout.containsPoint(rect, target.x, target.z) then
				fail(`bia {index} nằm ngoài khu tập bắn`)
			elseif target.z >= config.range.firingLine then
				fail(`bia {index} không nằm sau vạch bắn`)
			end
		end
	else
		fail("thiếu khu tập bắn")
	end
	local spawnZones: { [string]: string } = { carpark = "carpark", starter = "quests", lobby = "elevator" }
	for name, zoneId in spawnZones do
		local spawn = (config.spawns :: any)[name]
		local zone = BaseLayout.zone(config, zoneId)
		if spawn == nil or zone == nil then
			fail(`thiếu điểm hiện {name}`)
		elseif not BaseLayout.containsPoint(BaseLayout.zoneRect(zone), spawn.at.x, spawn.at.z) then
			fail(`điểm hiện {name} nằm ngoài khu {zoneId}`)
		end
	end
	return problems
end

-- Độ lệch rải người chơi quanh điểm hiện: điểm thứ `index` trên vòng xoắn, bán kính tối đa `spread`.
function BaseLayout.spreadOffset(index: number, spread: number): Base.Point
	if index <= 0 or spread <= 0 then
		return { x = 0, z = 0 }
	end
	local golden = math.pi * (3 - math.sqrt(5))
	local r = spread * math.sqrt(((index - 1) % 12 + 1) / 12)
	local a = index * golden
	return { x = r * math.cos(a), z = r * math.sin(a) }
end

return BaseLayout
