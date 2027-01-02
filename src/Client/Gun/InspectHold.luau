--!strict
-- Dáng người ngoài nhìn thấy khi ai đó Inspect súng hay món cấp 7 (bảng vẽ Tuán duyệt 02/01/2027, D-212): hai tay
-- duỗi gần thẳng ra trước, cẳng tay và bàn tay một đường. Súng cầm ngang trước ngực và chỉ giữ một phần góc xoay của
-- hoạt ảnh, nên cổ tay không phải xoắn theo. Mọi vị trí tính trong hệ của thân trên. Số đo theo khung R15 chuẩn, tay
-- dài ngắn khác thì nhân theo `scale`.
local InspectHold = {}

export type Contacts = {
	weight: number, -- 0 là dáng cầm của hoạt ảnh, 1 là dáng khoe
	right: Vector3, -- chỗ tay phải chạm, trong hệ súng
	grip: Vector3, -- tay cầm, trong hệ súng
	left: Vector3, -- chỗ tay trái chạm (đã tính băng đạn), trong hệ súng
	support: number, -- tay trái đang đỡ thân súng tới mức nào
	magazine: number, -- tay trái đang cầm băng đạn rời tới mức nào
	long: boolean, -- súng cầm hai tay
	rear: { Vector3 }, -- các góc phần sau súng, trong hệ súng
	front: number, -- mặt ngực, z trong hệ thân trên: phần sau súng phải nằm trước mặt này
}

InspectHold.HAND = 0.25 -- từ cổ tay tới đầu bàn tay
InspectHold.LONGEST = 1.809 -- vai tới đầu bàn tay khi duỗi thẳng
InspectHold.POLE = Vector3.new(0.04, -1, 0.1) -- khuỷu chúc xuống

local WAIST = Vector3.new(0, -0.763, 0) -- từ vai xuống ngang bụng
local GRIP = Vector3.new(-0.45, -0.763, -1.5) -- từ vai phải tới báng súng
local MAGAZINE = Vector3.new(-0.12, -0.55, -1.65) -- từ vai trái tới tay đang giơ băng đạn
local LONG = CFrame.lookAt(Vector3.zero, Vector3.new(-0.93, 0.16, -0.33))
local SHORT = CFrame.lookAt(Vector3.zero, Vector3.new(-0.5, 0.1, -0.86))
local KEEP = 0.35
local MOST = math.rad(26)
local FADE = math.rad(60)
local ROOM = 0.5 -- lấn chừng này thì bỏ hẳn góc xoay của hoạt ảnh
local FOLLOW = 0.6 -- súng nhích theo tay phải nhiều nhất
local PUSH = 0.3 -- đưa súng ra trước nhiều nhất, để tay còn chạm súng

-- Kéo đầu tay về vùng mà một cánh tay gần thẳng với tới được.
local function natural(shoulder: Vector3, side: number, tip: Vector3, scale: number): Vector3
	local offset = (tip - shoulder) / scale
	offset = Vector3.new(
		side * math.clamp(offset.X * side, -0.8, 0.12),
		math.clamp(offset.Y, -1.05, -0.25),
		math.min(offset.Z, -1.1)
	)
	return shoulder + offset.Unit * (math.clamp(offset.Magnitude, 1.7, 1.77) * scale)
end

-- Chỗ đặt súng, đầu tay phải, đầu tay trái. `turn` là hướng súng của hoạt ảnh.
function InspectHold.gun(
	rightShoulder: Vector3,
	leftShoulder: Vector3,
	scale: number,
	turn: CFrame,
	contacts: Contacts
): (CFrame, Vector3, Vector3)
	local base = if contacts.long then LONG else SHORT
	local trace = base.RightVector:Dot(turn.RightVector)
		+ base.UpVector:Dot(turn.UpVector)
		+ base.LookVector:Dot(turn.LookVector)
	local angle = math.acos(math.clamp((trace - 1) / 2, -1, 1))
	-- Gần 180 độ thì trục xoay lật chiều, nên góc giữ lại phải về 0 ở đó, không thì súng giật sang phía kia.
	local most = MOST * math.clamp((math.pi - angle) / FADE, 0, 1)
	local spot = rightShoulder + GRIP * scale
	-- Tay phải rời tay cầm đi kéo khóa nòng thì súng chỉ nhích theo một đoạn, không lùi cả khẩu vào ngực.
	local away = contacts.right - contacts.grip
	local anchor = contacts.grip + away * math.min(1, FOLLOW / math.max(away.Magnitude, 0.01))
	-- Phần sau súng lấn qua mặt ngực bao nhiêu (stud).
	local function over(frame: CFrame): number
		local deepest = 0
		for _, corner in contacts.rear do
			deepest = math.max(deepest, spot.Z + (frame * (corner - anchor)).Z - contacts.front)
		end
		return deepest
	end
	-- Càng lấn thì càng giữ ít góc xoay của hoạt ảnh; vẫn còn lấn thì đưa súng ra trước.
	local keep = math.min(KEEP, most / math.max(angle, 0.01))
	keep *= 1 - math.min(1, over(base:Lerp(turn.Rotation, keep)) / ROOM)
	local frame = base:Lerp(turn.Rotation, keep)
	spot -= Vector3.new(0, 0, math.min(PUSH, over(frame)))
	local gun = frame + (spot - frame * anchor)
	local axis = frame.LookVector
	-- Bàn tay là khối lớn: lùi về phía người để không nuốt thân súng.
	local function toward(point: Vector3, shoulder: Vector3, distance: number): Vector3
		local back = shoulder + WAIST * scale - point
		back -= axis * back:Dot(axis)
		return if back.Magnitude > 0.01 then point + back.Unit * distance else point
	end
	local right = natural(rightShoulder, 1, toward(gun * contacts.right, rightShoulder, 0.06), scale)
	local left = toward(gun * contacts.left, leftShoulder, 0.12 + 0.22 * contacts.support)
	left = natural(leftShoulder, -1, left:Lerp(leftShoulder + MAGAZINE * scale, contacts.magazine), scale)
	return gun, right, left
end

-- Đầu tay khi đỡ hoặc bấm vào món. `contact` là chỗ chạm của hoạt ảnh.
function InspectHold.item(shoulder: Vector3, side: number, scale: number, contact: CFrame, press: number): Vector3
	local hold = contact.Position + Vector3.new(-contact.UpVector.X * 0.4, -0.05, -0.05)
	return natural(shoulder, side, hold:Lerp(contact * Vector3.new(side * 0.14, 0, -0.6), press), scale)
end

return InspectHold
