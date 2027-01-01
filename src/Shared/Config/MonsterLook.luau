--!strict
-- Khối tạm bốn chân của năm con quái (GĐ5.6) để chơi thử cơ chế khi chưa có model. TẠM TOÀN BỘ: có model thật thì bỏ.
-- Đơn vị stud. `body`, `head`: rộng, cao, dài. `leg`: chiều cao chân. Cao vai = leg + body cao.

export type Shape = {
	body: { number },
	leg: number,
	legWidth: number,
	head: { number },
	headUp: number, -- tâm đầu cao hơn tâm thân
	tail: number, -- dài đuôi
	ears: number, -- cao tai
	spikes: number, -- số gai xương dọc lưng
	spike: number, -- cao gai
	plates: boolean, -- tấm vỏ sừng phủ vai và lưng
	tusks: boolean?,
}

export type Pose = {
	pitch: number?, -- độ, dương là chúi đuôi ngẩng đầu
	roll: number?,
	up: number?, -- nâng thân, stud
	head: number?, -- độ, dương là ngẩng
	sway: number?, -- độ, lắc qua lại
}

local shapes: { [string]: Shape } = {
	wolf = {
		body = { 0.95, 1.1, 2.9 },
		leg = 1.3,
		legWidth = 0.32,
		head = { 0.75, 0.75, 1.1 },
		headUp = 0.45,
		tail = 1.6,
		ears = 0.45,
		spikes = 4,
		spike = 0.45,
		plates = false,
	},
	alpha = {
		body = { 1.3, 1.45, 3.5 },
		leg = 1.6,
		legWidth = 0.42,
		head = { 1, 1, 1.4 },
		headUp = 0.65,
		tail = 1.9,
		ears = 0.55,
		spikes = 6,
		spike = 0.9,
		plates = true,
	},
	boar = {
		body = { 1.8, 1.9, 3.3 },
		leg = 0.9,
		legWidth = 0.45,
		head = { 1.2, 1.2, 1.4 },
		headUp = -0.1,
		tail = 0.5,
		ears = 0.3,
		spikes = 5,
		spike = 0.5,
		plates = true,
		tusks = true,
	},
	lynx = {
		body = { 0.8, 0.95, 2.3 },
		leg = 1.25,
		legWidth = 0.3,
		head = { 0.8, 0.75, 0.8 },
		headUp = 0.5,
		tail = 0.4,
		ears = 0.75,
		spikes = 3,
		spike = 0.3,
		plates = false,
	},
	bear = {
		body = { 2.8, 2.7, 4.8 },
		leg = 1.7,
		legWidth = 0.85,
		head = { 1.6, 1.5, 1.8 },
		headUp = 0.5,
		tail = 0.3,
		ears = 0.35,
		spikes = 7,
		spike = 0.9,
		plates = true,
	},
}

-- Dáng theo động tác (Attributes.EnemyAct). Không có tên ở đây thì đứng bình thường.
local poses: { [string]: Pose } = {
	bite_ready = { pitch = -8, up = -0.25, head = 12 },
	bite = { pitch = 4, head = -6 },
	charge_ready = { pitch = -14, up = -0.15, head = -18, sway = 3 },
	charge = { pitch = -6, head = -24 },
	toss_ready = { pitch = -10, head = -34 },
	howl_ready = { pitch = 12, head = 60 },
	pounce_ready = { pitch = -12, up = -0.45, head = 8 },
	pounce = { pitch = 18, up = 0.9 },
	swipe_ready = { pitch = 26, up = 0.5, head = -12 },
	stomp_ready = { pitch = 48, up = 1.4, head = -20 },
	warn = { pitch = 55, up = 1.6, head = -30, sway = 4 },
	stunned = { pitch = -6, roll = 12, up = -0.3, head = -26, sway = 8 },
	hide = { up = -0.55, head = -4 },
}

return {
	shapes = shapes,
	poses = poses,
	hornColor = { 58, 52, 54 },
	boneColor = { 226, 214, 190 },
	eyeColor = { 190, 144, 84 },
	eyeReady = { 255, 52, 40 }, -- mắt đỏ lên khi sắp ra đòn
	stompColor = { 230, 70, 50 },
	poseRange = 160, -- chỉ vẽ dáng cho quái trong tầm này
}
