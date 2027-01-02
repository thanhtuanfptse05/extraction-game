--!strict
-- Kiểm thử cơ chế GĐ6 (CX-025): chuẩn hóa Cài đặt, cung chỉ hướng sát thương, la bàn sóng âm kiểu Delta Force
-- (chỉ ĐT), hỗ trợ ngắm nhẹ 2 lớp (chỉ ĐT), phân loại Ping tổ đội và bảng âm thanh 4 kênh.

local AudioConfig = require("../src/Shared/Config/Audio")
local CombatHudMath = require("../src/Shared/Systems/CombatHudMath")
local Settings = require("../src/Shared/Systems/Settings")
local SettingsConfig = require("../src/Shared/Config/Settings")
local UIActions = require("../src/Shared/Contracts/UIActions")

return function(t)
	local function near(actual: number, expected: number, eps: number?)
		local tol = eps or 1e-3
		t.eq(math.abs(actual - expected) <= tol, true, `kỳ vọng ~{expected}, nhận {actual}`)
	end

	t.test("Settings.sanitize kẹp phạm vi, lọc giá trị hỏng và chặn trùng phím", function()
		local clean = Settings.sanitize({
			sensitivity = 99,
			aimSensitivity = -5,
			volumeSfx = 2.5,
			volumeAmbient = -1,
			volumeUi = "bad",
			volumeMusic = 0 / 0,
			language = "fr",
			showDamageNumbers = false,
			showDamageIndicator = "nope",
			showSoundCompass = false,
			aimAssist = false,
			keybinds = {
				reload = "G",
				crouch = "G", -- trùng với reload, phải bị bỏ
				ping = "123_bad!", -- ký tự sai, phải bị bỏ
				unknown_action = "H", -- hành động không tồn tại
				settings = "P",
			},
		})
		t.eq(clean.sensitivity, SettingsConfig.limits.sensitivityMax)
		t.eq(clean.aimSensitivity, SettingsConfig.limits.sensitivityMin)
		t.eq(clean.volumeSfx, 1)
		t.eq(clean.volumeAmbient, 0)
		t.eq(clean.volumeUi, SettingsConfig.defaults.volumeUi)
		t.eq(clean.volumeMusic, SettingsConfig.defaults.volumeMusic)
		t.eq(clean.language, "en")
		t.eq(clean.showDamageNumbers, false)
		t.eq(clean.showDamageIndicator, true)
		t.eq(clean.showSoundCompass, false)
		t.eq(clean.aimAssist, false)
		t.eq(clean.keybinds.reload, "G")
		t.eq(clean.keybinds.crouch, nil)
		t.eq(clean.keybinds.ping, nil)
		t.eq(clean.keybinds.unknown_action, nil)
		t.eq(clean.keybinds.settings, "P")

		local vi = Settings.sanitize({ language = "vi" })
		t.eq(vi.language, "vi")

		local empty = Settings.sanitize(nil)
		t.eq(empty.sensitivity, SettingsConfig.defaults.sensitivity)
		t.eq(empty.language, "en")
	end)

	t.test("mọi hành động rebindable trong SettingsConfig đều có thật trong UIActions", function()
		for _, action in SettingsConfig.rebindable do
			t.eq(UIActions.byName[action] ~= nil, true, action)
		end
	end)

	t.test("relativeBearingDeg tính đúng trước (0), phải (+90), trái (-90), sau (±180)", function()
		-- Hướng nhìn về -Z (0, -1): bên phải là +X (1, 0), bên trái là -X (-1, 0)
		near(CombatHudMath.relativeBearingDeg(0, -1, 0, -10), 0, 1e-3)
		near(CombatHudMath.relativeBearingDeg(0, -1, 10, 0), 90, 1e-3)
		near(CombatHudMath.relativeBearingDeg(0, -1, -10, 0), -90, 1e-3)
		near(math.abs(CombatHudMath.relativeBearingDeg(0, -1, 0, 10)), 180, 1e-3)
		t.eq(CombatHudMath.relativeBearingDeg(0, 0, 1, 0), 0)
	end)

	t.test(
		"soundCompass kiểu Delta Force ánh xạ [-90..+90], kẹp mép sau lưng và giảm theo cự ly",
		function()
			local center = CombatHudMath.soundCompass(0, 20, 160, 1)
			t.eq(center ~= nil, true)
			if center then
				near(center.xNorm, 0.5, 1e-3)
				t.eq(center.clamped, nil)
			end

			local far = CombatHudMath.soundCompass(0, 150, 160, 1)
			t.eq(far ~= nil, true)
			if center and far then
				t.eq(center.intensity > far.intensity, true)
			end

			local backLeft = CombatHudMath.soundCompass(-135, 40, 160, 1)
			t.eq(backLeft ~= nil, true)
			if backLeft then
				t.eq(backLeft.xNorm, 0)
				t.eq(backLeft.clamped, "left")
			end

			local backRight = CombatHudMath.soundCompass(140, 40, 160, 1)
			t.eq(backRight ~= nil, true)
			if backRight then
				t.eq(backRight.xNorm, 1)
				t.eq(backRight.clamped, "right")
			end

			t.eq(CombatHudMath.soundCompass(0, 180, 160, 1), nil)
		end
	)

	t.test("aimSlowDown và aimSoftPull tắt hẳn trên PC, chỉ hoạt động trên ĐT khi bật", function()
		-- Trên PC (isTouchOnly = false) luôn tắt hoàn toàn
		t.eq(CombatHudMath.aimSlowDown(2, 6, 0.65, true, false), 1)
		local py, pp = CombatHudMath.aimSoftPull(5, -3, 28, 0.1, true, false)
		t.eq(py, 0)
		t.eq(pp, 0)

		-- Trên ĐT nhưng tắt trong Cài đặt
		t.eq(CombatHudMath.aimSlowDown(2, 6, 0.65, false, true), 1)
		local oy, op = CombatHudMath.aimSoftPull(5, -3, 28, 0.1, false, true)
		t.eq(oy, 0)
		t.eq(op, 0)

		-- Trên ĐT và bật: giảm độ nhạy trong nón, ngoài nón giữ nguyên 1
		near(CombatHudMath.aimSlowDown(4, 6, 0.65, true, true), 0.65, 1e-3)
		t.eq(CombatHudMath.aimSlowDown(12, 6, 0.65, true, true), 1)

		-- Soft pull giới hạn bước góc theo maxDegPerSec * dt
		local dy, dp = CombatHudMath.aimSoftPull(10, 0, 20, 0.1, true, true)
		near(dy, 2.0, 1e-3)
		near(dp, 0, 1e-3)
	end)

	t.test("pingKind phân biệt đánh dấu vị trí và nguy hiểm", function()
		t.eq(CombatHudMath.pingKind(false, false), "location")
		t.eq(CombatHudMath.pingKind(true, false), "danger")
		t.eq(CombatHudMath.pingKind(false, true), "danger")
		t.eq(CombatHudMath.pingKind(true, true), "danger")
	end)

	t.test("AudioConfig có đủ 4 kênh âm thanh và mọi âm thanh trỏ đúng kênh", function()
		local valid: { [string]: boolean } = {}
		for _, ch in AudioConfig.channels do
			valid[ch] = true
		end
		t.eq(valid.sfx, true)
		t.eq(valid.ambient, true)
		t.eq(valid.ui, true)
		t.eq(valid.music, true)
		for id, spec in AudioConfig.sounds do
			t.eq(valid[spec.channel], true, id)
			t.eq(spec.volume >= 0 and spec.volume <= 1, true, id)
		end
	end)
	t.test("Quay camera về +X, nguồn phía -Z chuyển sang trái", function()
		near(CombatHudMath.relativeBearingDeg(2, 0, 0, -5), -90)
		near(CombatHudMath.relativeBearingDeg(1, 0, 0, 5), 90)
		near(CombatHudMath.relativeBearingDeg(0, 1, 0, 0), 0)
		t.eq(Settings.sanitize({ showDamageIndicator = false }).showDamageIndicator, false)
	end)
	t.test("Số sát thương làm tròn, đòn nhỏ vẫn hiện 1", function()
		t.eq(CombatHudMath.damageAmount(0.04), 1)
		t.eq(CombatHudMath.damageAmount(2.49), 2)
		t.eq(CombatHudMath.damageAmount(2.5), 3)
	end)
	t.test("Không chia sẻ ping qua đội trống, thiếu hoặc khác", function()
		t.eq(CombatHudMath.sameSquad("", ""), false)
		t.eq(CombatHudMath.sameSquad(nil, nil), false)
		t.eq(CombatHudMath.sameSquad("a", "b"), false)
		t.eq(CombatHudMath.sameSquad("a", "a"), true)
	end)
	t.test("Cho phép dịch Roblox, bảo vệ phím gốc và bỏ tiếng câm", function()
		local d = Settings.sanitize({ language = "auto", keybinds = { ping = "Space", settings = "J" } })
		t.eq(d.language, "auto")
		t.eq(next(d.keybinds), nil)
		t.eq(CombatHudMath.soundCompass(0, 1, 160, 0), nil)
	end)
end
