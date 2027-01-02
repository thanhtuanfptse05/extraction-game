--!strict
-- Khi nào hiện phím F ở NPC (D-211): đứng phía trước mặt NPC, trong khoảng cho phép, và camera đang nhìn vào NPC.
-- Chỉ áp cho khối NPC có thuộc tính TalkRange (Contracts/BaseMarkers); khối không có thì giữ luật khoảng cách cũ.
-- Số thuần, không dùng engine: máy người chơi dùng để bật tắt gợi ý, server dùng `reach` để kiểm khoảng cách.

local Config = require("../Config/Npcs").talk

export type Vec = { x: number, y: number, z: number }

local NpcTalk = {}

local function rangeOf(attribute: any): number?
	if type(attribute) == "number" and attribute > 0 and attribute <= Config.maxRange then
		return attribute
	end
	return nil
end

-- Khoảng hiện phím F, stud. `default` là khoảng của hệ gọi khi khối không đặt TalkRange.
function NpcTalk.range(attribute: any, default: number): number
	return rangeOf(attribute) or default
end

-- Khoảng server chấp nhận (cộng lệch mạng). `default` là giới hạn cũ của hệ gọi, đã gồm phần cộng thêm của nó.
function NpcTalk.reach(attribute: any, default: number): number
	local range = rangeOf(attribute)
	return if range then range + Config.slack else default
end

-- Người ở phía trước mặt NPC (không phải sau quầy hay ngang hông). `yaw` theo FaceYaw: 0 là nhìn về -Z.
function NpcTalk.inFront(npc: Vec, yaw: number, person: Vec): boolean
	local dx, dz = person.x - npc.x, person.z - npc.z
	local length = math.sqrt(dx * dx + dz * dz)
	if length < 0.01 then
		return true
	end
	local a = math.rad(yaw)
	return (-math.sin(a) * dx - math.cos(a) * dz) / length >= Config.frontCos
end

-- Camera đang nhìn vào NPC. `look` là hướng nhìn (độ dài 1). Đang hiện rồi thì được lệch thêm một chút, khỏi chớp tắt.
function NpcTalk.lookingAt(camera: Vec, look: Vec, npc: Vec, shown: boolean): boolean
	local dx, dy, dz = npc.x - camera.x, npc.y - camera.y, npc.z - camera.z
	local length = math.sqrt(dx * dx + dy * dy + dz * dz)
	if length < 0.01 then
		return true
	end
	local limit = if shown then Config.lookAngle + Config.lookSlack else Config.lookAngle
	return (dx * look.x + dy * look.y + dz * look.z) / length >= math.cos(math.rad(limit))
end

return NpcTalk
