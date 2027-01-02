--!strict
-- Chế độ Xây dựng: đẩy phòng sang trái bao nhiêu để khung chọn món ở góc dưới phải không che ô sàn nào.
-- Logic thuần, test bằng Lune. Camera nhìn vào giữa phòng từ hướng `offset` (x sang phải, z ra cửa).

export type Input = {
	screenWidth: number, -- px
	screenHeight: number,
	fov: number, -- độ, theo chiều dọc
	from: number, -- phần màn dành cho phòng, tỉ lệ theo bề ngang
	to: number,
	width: number, -- bề ngang và bề sâu của sàn, stud
	depth: number,
	offset: { number }, -- từ giữa phòng tới camera, stud
	panelLeft: number, -- px: góc trên trái của khung chọn món
	panelTop: number,
}

local RoomView = {}

local GAP = 8 -- px giữa sàn và khung
local STEP = 0.005

-- Chỗ của điểm (x, z) trên sàn, tính bằng px từ góc trên trái màn hình. `move`: phòng lệch sang trái (tỉ lệ bề ngang).
function RoomView.project(input: Input, move: number, x: number, z: number): (number, number)
	local ox, oy, oz = input.offset[1], input.offset[2], input.offset[3]
	local far = math.sqrt(ox * ox + oy * oy + oz * oz)
	local lx, ly, lz = -ox / far, -oy / far, -oz / far
	local flat = math.sqrt(lx * lx + lz * lz)
	local rx, rz = -lz / flat, lx / flat
	local ux, uy, uz = -rz * ly, rz * lx - rx * lz, rx * ly -- trục lên: phải nhân chéo nhìn
	local vx, vy, vz = x - ox, -oy, z - oz
	local ahead = vx * lx + vy * ly + vz * lz
	local tangent = math.tan(math.rad(input.fov / 2))
	local aspect = input.screenWidth / math.max(1, input.screenHeight)
	local across = vx * rx + vz * rz + tangent * aspect * far * (input.from + input.to - 1 - 2 * move)
	local up = vx * ux + vy * uy + vz * uz
	return (0.5 + across / (ahead * tangent * aspect) / 2) * input.screenWidth,
		(0.5 - up / (ahead * tangent) / 2) * input.screenHeight
end

-- Mức đẩy sang trái nhỏ nhất để sàn không nằm dưới khung; hết chỗ bên trái thì dừng ở đó.
function RoomView.move(input: Input): number
	local halfWidth, halfDepth = input.width / 2, input.depth / 2
	local left, top = input.panelLeft - GAP, input.panelTop - GAP
	local move = 0
	while true do
		local nearX, nearY = RoomView.project(input, move, halfWidth, halfDepth)
		local rightX, rightY = RoomView.project(input, move, halfWidth, -halfDepth)
		-- Mép sàn bên phải ở độ cao mép trên của khung.
		local t = math.clamp((nearY - top) / math.max(1, nearY - rightY), 0, 1)
		if nearY <= top or nearX + (rightX - nearX) * t <= left then
			return move
		end
		if RoomView.project(input, move + STEP, -halfWidth, halfDepth) < input.from * input.screenWidth + GAP then
			return move
		end
		move += STEP
	end
end

return RoomView
