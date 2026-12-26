--!strict
-- Thông số hình ảnh của 20 khẩu súng (phiếu docs/demos/GD4-dua-sung-vao-game.md). Mọi con số là TẠM, chỉnh khi thử.
-- Chỉ số bắn (sát thương, giật, nhịp bắn, thời gian thay đạn) nằm ở Data/Weapons, không nằm ở đây.

local Guns = {
	-- Thứ tự trong danh sách súng của game (phím đổi khẩu ở chế độ thử trong Studio đi theo thứ tự này).
	order = {
		"glock_17",
		"desert_eagle",
		"colt_python",
		"uzi",
		"mp5",
		"p90",
		"vector",
		"hai_nong",
		"remington_870",
		"spas_12",
		"ak_47",
		"m4a1",
		"aug",
		"scar_l",
		"kar98k",
		"svd",
		"awm",
		"rpk",
		"m249",
		"m134",
	},

	-- Món súng nào dùng model nào. 20 khẩu thật (`wpn_<khẩu>`) thêm ở cuối tệp.
	byItem = {
		wpn_pistol_sample = "glock_17",
		wpn_smg_sample = "mp5",
		wpn_shotgun_sample = "remington_870",
		wpn_rifle_sample = "m4a1",
		wpn_sniper_sample = "awm",
		wpn_mg_sample = "m249",
	} :: { [string]: string },

	-- Kính riêng của vài khẩu là thước hay vòng ngắm: ngắm thẳng qua, không có ống kính.
	iron = { thanh_ngam = true, vong = true, ray = true, thuoc = true } :: { [string]: boolean },
	-- Không có ngắm góc nhìn thứ nhất (bắn từ hông).
	hipOnly = { m134 = true } :: { [string]: boolean },
	-- Súng nhiều nòng quay: bắn là chạy vòng đoạn đang quay.
	spin = { m134 = true } :: { [string]: boolean },
	-- Mỗi phát phải kéo khóa hay lên đạn: rời góc ngắm trong lúc đó. Số: giây từ lúc nổ tới lúc vỏ đạn văng ra.
	cycle = { kar98k = 0.87, awm = 0.93, remington_870 = 0.63 } :: { [string]: number },
	-- Rời góc ngắm sau phát bắn bao lâu (giây) thì bắt đầu kéo khóa.
	cycleDelay = 0.3,
	-- Không văng vỏ đạn khi bắn (vỏ nằm lại trong ổ).
	keepsCase = { colt_python = true, hai_nong = true } :: { [string]: boolean },

	-- Chuyển giữa hai động tác (giây).
	fade = { move = 0.18, action = 0.12, fire = 0.06, stop = 0.2 },
	-- Đang chạy nhanh thì dáng bắn còn giữ lại bao lâu sau phát cuối (giây).
	fireHoldRunning = 0.35,
	-- Tốc độ từ đó trở lên là đi, là chạy (stud/giây).
	walkFrom = 1.5,
	runFrom = 15.5,
	-- Hông quay theo hướng đi ngang tối đa bấy nhiêu độ.
	hipTurn = 60,
	-- Ngẩng, cúi theo tâm ngắm lúc giơ súng, tối đa bấy nhiêu độ.
	pitchMax = 50,

	-- Góc ngắm qua thước ngắm khi không lắp kính: mắt sau thước bao xa (đơn vị model), góc nhìn (độ).
	ironEye = 1.3,
	ironFov = 54,
	-- Súng giật trước camera: lùi (stud), ngóc (độ), và tốc độ hồi (lần/giây).
	aimKick = { back = 0.09, up = 1.1, recover = 13 },

	-- Lửa đầu nòng và vỏ đạn. Hiệu ứng thực tế, không màu mè.
	flash = { seconds = 0.045, size = 0.55, light = 7, brightness = 2.2 },
	case = { seconds = 1.6, speed = 9, up = 6, most = 40 },

	-- Đoạn Inspect: góc nhìn thứ nhất, camera so với HumanoidRootPart (đứng thẳng).
	inspect = {
		eye = { 0.05, 1.85, 1.35 },
		look = { 0.05, 0.75, -2.2 },
		fov = 65,
		ease = 0.3,
		-- Khẩu cần góc nhìn khác.
		fovOf = { colt_python = 44 } :: { [string]: number },
	},
}

for _, gun in Guns.order do
	Guns.byItem[`wpn_{gun}`] = gun
end

return Guns
