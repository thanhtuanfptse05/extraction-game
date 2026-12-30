--!strict
-- Lắp và tháo trong một giao dịch kho đồ. Mỗi phụ kiện giữ UID qua cả hai thao tác.
local AttachmentItems = require("../Data/ItemGroups/AttachmentItems")
local Inventory = require("./Inventory")
local LiveGuns = require("./LiveGuns")
local Types = require("../Contracts/Types")

local InventoryAttachments = {}

function InventoryAttachments.change(
	inv: Types.Inventory,
	defs: { [string]: Types.ItemDef },
	baseCells: number,
	gunUid: string,
	slot: string,
	partUid: string?
): (boolean, string?, number?)
	local gun = Inventory.gunCandidate(inv, gunUid)
	local def = if gun then defs[gun.id] else nil
	local weapon = if def and def.kind == "gun" then def.weapon else nil
	if not gun or not weapon then
		return false
	end
	local mounted = gun.attachments
	local parts: { [string]: Types.MountedAttachment } = if mounted then table.clone(mounted) else {}
	local old = parts[slot]
	local sourceCell: number? = nil
	local count = Inventory.cellCount(inv, defs, baseCells)
	if partUid then
		for index, stack in inv.cells do
			if index <= count and stack.uid == partUid and stack.lock == nil then
				local part = AttachmentItems.definition(weapon, stack.id)
				if not part or part.slot ~= slot then
					return false
				end
				parts[slot] = { uid = stack.uid, id = stack.id }
				sourceCell = index
				break
			end
		end
		if not sourceCell then
			return false
		end
	elseif old then
		parts[slot] = nil
	else
		return false
	end
	local destinationCell = sourceCell
	if old and not destinationCell then
		for index = 1, count do
			if not inv.cells[index] then
				destinationCell = index
				break
			end
		end
		if not destinationCell then
			return false
		end
	end
	if sourceCell then
		inv.cells[sourceCell] = nil
	end
	if old and destinationCell then
		inv.cells[destinationCell] = { uid = old.uid, id = old.id, count = 1 }
	end
	gun.attachments = if next(parts) then parts else nil
	local live = assert(LiveGuns.forStack(weapon, gun), "Thiếu chỉ số của súng đang lắp phụ kiện")
	local extra = (gun.mag or 0) - live.magazine
	if extra <= 0 then
		return true
	end
	local ammo = gun.magAmmo or Inventory.lowestAmmo(defs, live.ammoType)
	if not ammo or Inventory.returnRounds(inv, defs, baseCells, ammo, extra, gun.magLock) ~= extra then
		return false -- giao dịch hoàn tác cả súng, phụ kiện và đạn
	end
	gun.mag = live.magazine
	return true, ammo, extra
end

return InventoryAttachments
