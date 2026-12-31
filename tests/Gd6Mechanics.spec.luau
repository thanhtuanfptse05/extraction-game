--!strict
local CombatHudMath = require("../src/Shared/Util/CombatHudMath")
local Settings = require("../src/Shared/Util/Settings")
local SettingsConfig = require("../src/Shared/Config/Settings")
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

	t.test("relativeBearingDeg tính đúng trước (0), phải (+90), trái (-90), sau (±180)", function()
		-- Hướng nhìn về -Z (0, -1): bên phải là +X (1, 0), bên trái là -X (-1, 0)
		near(CombatHudMath.relativeBearingDeg(0, -1, 0, -10), 0, 1e-3)
		near(CombatHudMath.relativeBearingDeg(0, -1, 10, 0), 90, 1e-3)
		near(CombatHudMath.relativeBearingDeg(0, -1, -10, 0), -90, 1e-3)
		near(math.abs(CombatHudMath.relativeBearingDeg(0, -1, 0, 10)), 180, 1e-3)
		t.eq(CombatHudMath.relativeBearingDeg(0, 0, 1, 0), 0)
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
end
