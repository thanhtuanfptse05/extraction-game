--!strict
-- Logic thuần chuẩn hóa và hợp nhất Cài đặt người chơi (GĐ6.4, CX-025). Test trực tiếp bằng Lune.

local MobileHud = require("../Util/MobileHud")
local Keys = require("../Config/Keys")
local Config = require("../Config/Settings")
local UIActions = require("../Contracts/UIActions")

export type PlayerSettings = {
	hud: { MobileHud.Profile },
	sensitivity: number,
	aimSensitivity: number,
	volumeSfx: number,
	volumeAmbient: number,
	volumeUi: number,
	volumeMusic: number,
	language: "en" | "vi" | "auto",
	showDamageNumbers: boolean,
	showDamageIndicator: boolean,
	showSoundCompass: boolean,
	aimAssist: boolean,
	keybinds: { [string]: string },
}

local Settings = {}

local function clampNum(value: any, fallback: number, lo: number, hi: number): number
	if type(value) ~= "number" or value ~= value then
		return fallback
	end
	return math.clamp(value, lo, hi)
end

local function boolOr(value: any, fallback: boolean): boolean
	if type(value) == "boolean" then
		return value
	end
	return fallback
end

function Settings.defaults(): PlayerSettings
	local d = Config.defaults
	return {
		sensitivity = d.sensitivity,
		aimSensitivity = d.aimSensitivity,
		volumeSfx = d.volumeSfx,
		volumeAmbient = d.volumeAmbient,
		volumeUi = d.volumeUi,
		volumeMusic = d.volumeMusic,
		language = d.language :: "en" | "vi",
		showDamageNumbers = d.showDamageNumbers,
		showDamageIndicator = d.showDamageIndicator,
		showSoundCompass = d.showSoundCompass,
		aimAssist = d.aimAssist,
		hud = {},
		keybinds = {},
	}
end

-- Chấp nhận mã phím hợp lệ dạng chuỗi chữ/số đơn giản (khớp Enum.KeyCode).
function Settings.isValidKeyName(name: any): boolean
	if type(name) ~= "string" then
		return false
	end
	return #name >= 1 and #name <= 20 and string.match(name, "^[A-Za-z][A-Za-z0-9]*$") ~= nil
end

-- Chuẩn hóa bảng cài đặt từ client hoặc từ hồ sơ đã lưu; loại bỏ giá trị lỗi và khóa trùng phím.
function Settings.sanitize(raw: any): PlayerSettings
	local out = Settings.defaults()
	if type(raw) ~= "table" then
		return out
	end
	out.hud = MobileHud.clean(raw.hud)
	local lim = Config.limits
	out.sensitivity = clampNum(raw.sensitivity, out.sensitivity, lim.sensitivityMin, lim.sensitivityMax)
	out.aimSensitivity = clampNum(raw.aimSensitivity, out.aimSensitivity, lim.sensitivityMin, lim.sensitivityMax)
	out.volumeSfx = clampNum(raw.volumeSfx, out.volumeSfx, 0, 1)
	out.volumeAmbient = clampNum(raw.volumeAmbient, out.volumeAmbient, 0, 1)
	out.volumeUi = clampNum(raw.volumeUi, out.volumeUi, 0, 1)
	out.volumeMusic = clampNum(raw.volumeMusic, out.volumeMusic, 0, 1)
	if raw.language == "en" or raw.language == "vi" or raw.language == "auto" then
		out.language = raw.language
	end
	out.showDamageNumbers = boolOr(raw.showDamageNumbers, out.showDamageNumbers)
	out.showDamageIndicator = boolOr(raw.showDamageIndicator, out.showDamageIndicator)
	out.showSoundCompass = boolOr(raw.showSoundCompass, out.showSoundCompass)
	out.aimAssist = boolOr(raw.aimAssist, out.aimAssist)

	if type(raw.keybinds) == "table" then
		local usedKey: { [string]: boolean } = {}
		for _, binding in Keys.bindings do
			usedKey[binding.input] = true
		end
		for _, action in Config.rebindable do
			local key = raw.keybinds[action]
			if UIActions.byName[action] and Settings.isValidKeyName(key) and not usedKey[key] then
				out.keybinds[action] = key
				usedKey[key] = true
			end
		end
	end
	return out
end

return Settings
