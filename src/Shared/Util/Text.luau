--!strict
-- Module dịch dùng chung. Mọi chữ hiển thị cho người chơi đi qua đây:
--   label.Text = Text.get("hud.version", { version = GameVersion })
--
-- Cách tra:
--   1. Bảng dịch trên Roblox (LocalizationService, gồm bản dịch tự động mọi ngôn ngữ sau khi
--      tải CSV lên Creator Dashboard, xem docs/localization.md).
--   2. Nếu chưa có (Studio, place chưa publish, khóa mới): bảng chuỗi trong repo (en, vi).
--   3. Khóa không tồn tại: hiện chính khóa và cảnh báo trong Output, không làm sập game.

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Format = require(script.Parent.Parent.Localization.Format)
local Strings = require(script.Parent.Parent.Localization.Strings)
local Log = require(script.Parent.Log)

local Text = {}

local translator: Translator? = nil
local forcedLanguage: string? = require(script.Parent.Parent.Config.Settings).defaults.language
local warned: { [string]: boolean } = {}
local listeners: { () -> () } = {}

-- Chỉ trong Studio: thuộc tính workspace DevLocale ("vi-vn", "en-us") ép ngôn ngữ khi chạy thử, cho
-- việc chụp bằng chứng qua Studio MCP (MCP không bấm được Player Emulator). Đặt rồi bỏ được khi đang Play.
local DEV_LOCALE = "DevLocale"

local function currentLocale(): string
	-- Trong Studio, Player Emulator chỉ đổi RobloxLocaleId (Player.LocaleId giữ nguyên),
	-- nên đọc từ đây để thử được mọi ngôn ngữ trước khi publish.
	if RunService:IsStudio() then
		local forced = workspace:GetAttribute(DEV_LOCALE)
		if type(forced) == "string" and forced ~= "" then
			return forced
		end
		return forcedLanguage or LocalizationService.RobloxLocaleId
	end
	if forcedLanguage then
		return forcedLanguage
	end
	if translator then
		return translator.LocaleId
	end
	local player = Players.LocalPlayer
	if player then
		return player.LocaleId
	end
	return LocalizationService.RobloxLocaleId
end

-- Ngôn ngữ đang dùng ("vi", "en", "de", ...).
function Text.language(): string
	return Format.languageOf(currentLocale())
end

-- Chữ đã dịch của một khóa, thay sẵn tham số.
function Text.get(key: string, args: { [string]: any }?): string
	local t = if forcedLanguage == nil then translator else nil
	if t then
		local ok, result = pcall(function()
			return t:FormatByKey(key, args or {})
		end)
		if ok and type(result) == "string" then
			return result
		end
	end

	local template = Format.lookup(Strings, key, Text.language())
	if template == nil then
		if not warned[key] then
			warned[key] = true
			Log.warn(`Thiếu khóa chuỗi "{key}" trong Localization/Strings.luau`)
		end
		return key
	end
	return Format.fill(template, args)
end

-- Định dạng số theo ngôn ngữ đang dùng.
function Text.number(n: number): string
	return Format.number(n, Text.language())
end

-- Số có đúng `places` chữ số thập phân theo ngôn ngữ đang dùng (đồng hồ đếm: "6,4").
function Text.fixed(n: number, places: number): string
	return Format.fixed(n, places, Text.language())
end

-- Gọi callback khi người chơi đổi ngôn ngữ, để màn hình vẽ lại chữ. Trả về hàm hủy đăng ký.
function Text.onLanguageChanged(callback: () -> ()): () -> ()
	table.insert(listeners, callback)
	return function()
		local index = table.find(listeners, callback)
		if index then
			table.remove(listeners, index)
		end
	end
end

local function notify()
	for _, callback in table.clone(listeners) do
		task.spawn(callback)
	end
end

-- nil theo Roblox. DevLocale chỉ ghi đè trong Studio.
function Text.setLanguage(lang: string?)
	local clean = if lang == "en" or lang == "vi" then lang else nil
	if forcedLanguage ~= clean then
		forcedLanguage = clean
		notify()
	end
end

-- Bảng chuỗi trong repo được nạp thành một LocalizationTable, để Translator của Roblox
-- (kể cả trong Studio với Player Emulator) tra được en/vi, và bản dịch tự động trên
-- Creator Dashboard dùng cùng khóa.
local TABLE_NAME = "GameStrings"

local function ensureLocalizationTable()
	local existing = LocalizationService:FindFirstChild(TABLE_NAME)
	if existing and existing:IsA("LocalizationTable") then
		return
	end
	local localizationTable = Instance.new("LocalizationTable")
	localizationTable.Name = TABLE_NAME
	localizationTable.SourceLocaleId = "en"
	local entries = {}
	for key, entry in Strings do
		table.insert(entries, {
			Key = key,
			Source = entry.en,
			Context = "",
			Example = "",
			Values = { en = entry.en, vi = entry.vi },
		})
	end
	localizationTable:SetEntries(entries)
	localizationTable.Parent = LocalizationService
end

-- Translator của người chơi (cần game đã publish). Trong Studio không dùng Translator:
-- chữ lấy từ bảng chuỗi trong repo theo RobloxLocaleId (xem currentLocale).
local function acquireTranslator(player: Player): Translator?
	if RunService:IsStudio() then
		return nil
	end
	local ok, result = pcall(function()
		return LocalizationService:GetTranslatorForPlayerAsync(player)
	end)
	if ok then
		return result :: Translator
	end
	Log.warn(`Không lấy được Translator, dùng bảng chuỗi trong repo: {result}`)
	return nil
end

-- Chỉ client có ngôn ngữ của người chơi. Lấy Translator ở nền để không chặn lúc nạp.
if RunService:IsClient() then
	local player = Players.LocalPlayer :: Player
	ensureLocalizationTable()
	task.spawn(function()
		translator = acquireTranslator(player)
		notify()
	end)
	LocalizationService:GetPropertyChangedSignal("RobloxLocaleId"):Connect(notify)
	if RunService:IsStudio() then
		workspace:GetAttributeChangedSignal(DEV_LOCALE):Connect(notify)
	end
	player:GetPropertyChangedSignal("LocaleId"):Connect(function()
		translator = acquireTranslator(player)
		notify()
	end)
end

return Text
