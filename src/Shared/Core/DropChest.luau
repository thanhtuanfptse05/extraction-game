--!strict
-- Rương đồ rơi (GĐ1.1, D-026, D-030, D-051 G16): đồ vứt ra gom vào một rương chung theo khu, không có đồ nằm
-- trên đất từng món. Ai mở balo ở gần cũng thấy rương. Rương không cần thời gian lục lần đầu và biến mất khi
-- đã được lấy hết. Logic thuần (vị trí là bảng số {x, y, z}), test bằng Lune (tests/DropChest.spec.luau).
-- Bán kính gom là thông số TẠM (Config/Inventory.dropChestRadius): thiết kế chưa có số (mục "số chưa có giá trị").

export type Point = { x: number, y: number, z: number }

export type Chest = {
	id: string,
	position: Point,
}

local DropChest = {}

local function distance(a: Point, b: Point): number
	local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end

-- Rương gần `at` nhất trong bán kính `radius`; nil thì tạo rương mới tại chỗ vứt.
function DropChest.nearest(chests: { Chest }, at: Point, radius: number): Chest?
	local best: Chest? = nil
	local bestDistance = radius
	for _, chest in chests do
		local d = distance(chest.position, at)
		if d <= bestDistance then
			best = chest
			bestDistance = d
		end
	end
	return best
end

-- Các rương mà người chơi đứng ở `at` thấy khi mở balo (trong tầm `range`), gần trước.
function DropChest.visible(chests: { Chest }, at: Point, range: number): { Chest }
	local list: { Chest } = {}
	for _, chest in chests do
		if distance(chest.position, at) <= range then
			table.insert(list, chest)
		end
	end
	table.sort(list, function(a: Chest, b: Chest): boolean
		return distance(a.position, at) < distance(b.position, at)
	end)
	return list
end

-- Rương hết đồ thì biến mất.
function DropChest.isEmpty(items: { any }): boolean
	return #items == 0
end

return DropChest
