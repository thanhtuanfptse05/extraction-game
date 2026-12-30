--!strict
-- Mọi vật phẩm của game, gộp từ các file nhóm trong ItemGroups/ (GĐ1.0). Code chỉ đọc qua file này:
-- `list` theo thứ tự nhóm, `byId` tra theo mã món. Thêm hay sửa món thì sửa file nhóm, không sửa file này.
-- Mỗi file nhóm có một luồng giữ (docs/OWNERSHIP.md, mục GĐ1): Weapons, Ammo, Armor, Repair do luồng giáp,
-- đạn và súng; Medical, Lights do luồng trạng thái xấu; Backpacks, Food, Loot do luồng điều phối.
-- Mọi con số là thông số TẠM, chỉnh khi chơi thử.

local Types = require("../Contracts/Types")

local groups: { { Types.ItemDef } } = {
	require("./ItemGroups/Weapons"),
	require("./ItemGroups/AttachmentItems").list,
	require("./ItemGroups/Ammo"),
	require("./ItemGroups/Armor"),
	require("./ItemGroups/Repair"),
	require("./ItemGroups/Medical"),
	require("./ItemGroups/Lights"),
	require("./ItemGroups/Backpacks"),
	require("./ItemGroups/Food"),
	require("./ItemGroups/Loot"),
}

local list: { Types.ItemDef } = {}
local byId: { [string]: Types.ItemDef } = {}
for _, group in groups do
	for _, def in group do
		assert(byId[def.id] == nil, `trùng mã món {def.id}`)
		table.insert(list, def)
		byId[def.id] = def
	end
end

return {
	list = list,
	byId = byId,
}
