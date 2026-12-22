--!strict
-- Hình trên bản đồ nhỏ (bản vẽ GĐ1.6-9a, 9b, 9d: bản đồ tròn, người chơi ở giữa), tính bằng stud theo trục x, z của
-- thế giới. UI/Minimap chỉ vẽ danh sách này nên mỗi place tự cấp hình của mình: place trận lấy từ Config/TestMap,
-- căn cứ lấy từ các khối khu (tag BaseZone, Contracts/BaseMarkers). Thay map hay dựng lại sảnh không phải sửa UI.
-- Logic thuần: dùng chung Studio và Lune, không dùng game/script.

export type Kind = "obstacle" | "cover" | "outline" | "quest" | "zone" | "extract"

export type Shape = {
	kind: Kind,
	x: number, -- tâm, stud
	z: number,
	w: number, -- bề ngang theo x, stud (điểm rút: đường kính)
	d: number, -- bề sâu theo z, stud
	turn: number?, -- độ, quanh trục đứng
}

export type Block = { x: number, z: number, w: number, d: number, turn: number? }

local MinimapShapes = {}

-- Place trận: vật cản, chỗ nấp, trại lớn (khung), khu nhiệm vụ (khung cam), điểm rút (tròn xanh lá).
function MinimapShapes.fromTestMap(map: any): { Shape }
	local shapes: { Shape } = {}
	for _, b in map.obstacles do
		table.insert(shapes, { kind = "obstacle", x = b.x, z = b.z, w = b.w, d = b.d, turn = b.turn })
	end
	for _, b in map.cover do
		table.insert(shapes, { kind = "cover", x = b.x, z = b.z, w = b.w, d = b.d, turn = b.turn })
	end
	table.insert(shapes, {
		kind = "outline",
		x = map.bigCamp.x,
		z = map.bigCamp.z,
		w = map.bigCampSize,
		d = map.bigCampSize,
	})
	table.insert(shapes, {
		kind = "quest",
		x = map.questZone.x,
		z = map.questZone.z,
		w = map.questZoneSize,
		d = map.questZoneSize,
	})
	for _, p in map.extractionPoints do
		local size = map.extractionRadius * 2
		table.insert(shapes, { kind = "extract", x = p.x, z = p.z, w = size, d = size })
	end
	return shapes
end

-- Căn cứ: mỗi khối khu thành một khung. Khối to nhất vẽ trước để khu nhỏ nằm trên.
function MinimapShapes.fromZones(blocks: { Block }): { Shape }
	local sorted = table.clone(blocks)
	table.sort(sorted, function(a, b)
		return a.w * a.d > b.w * b.d
	end)
	local shapes: { Shape } = {}
	for _, b in sorted do
		table.insert(shapes, { kind = "zone", x = b.x, z = b.z, w = b.w, d = b.d, turn = b.turn })
	end
	return shapes
end

-- Chỗ đặt gốc thế giới (0, 0) trong khung tròn bán kính `radius` px để người chơi ở (x, z) nằm giữa.
function MinimapShapes.origin(x: number, z: number, perStud: number, radius: number): (number, number)
	return radius - x * perStud, radius - z * perStud
end

return MinimapShapes
