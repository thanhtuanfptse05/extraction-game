--!strict
-- Menu chỉnh súng của bản Dev, phía server (GĐ4-SÚNG phần 3, phiếu docs/demos/GD4-chinh-sung.md).
--   * Chỉ chạy ở game Dev và Studio (Travel.isDev). Ở game chính service không nghe lệnh nào.
--   * Mỗi lệnh kiểm người (GunTuning.allowed), khẩu, chỉ số và giới hạn từng số (Shared/Core/GunTuning).
--   * Số áp cho cả server: LiveGuns ở đây, rồi gửi cho mọi máy để máy nào cũng tính như nhau. Lính theo cùng số đó.
--   * Bản đã lưu nằm ở một DataStore riêng của game Dev, dùng chung cho căn cứ và trận, không đụng hồ sơ người chơi.
--     Studio dùng bộ nhớ. Đọc kho lỗi thì phiên này chỉ sửa được, không lưu, để không ghi đè bản cũ.
--   * Nút lấy khẩu đưa vật phẩm súng vào balo qua cùng giao dịch với tab Đồ vật.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config.GunTuning)
local Schema = require(ReplicatedStorage.Shared.Config.DevSchema)
local AttachmentItems = require(ReplicatedStorage.Shared.Data.ItemGroups.AttachmentItems)
local GunTuning = require(ReplicatedStorage.Shared.Core.GunTuning)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local LiveGuns = require(ReplicatedStorage.Shared.Core.LiveGuns)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local PlacesConfig = require(ReplicatedStorage.Shared.Config.Places)
local Travel = require(ReplicatedStorage.Shared.Core.Travel)
local TuningSets = require(ReplicatedStorage.Shared.Core.TuningSets)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)

local LiveConfig = require(script.Parent.Parent.Core.LiveConfig)
local DevEconomyService = require(script.Parent.DevEconomyService)
local WeaponService = require(script.Parent.Parent.Core.WeaponService)

local GunTuningService = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local all: { [string]: TuningSets.Sets } = {}
local enabled = true
local loaded = false
local canSave = false

local function setsOf(gunId: string): TuningSets.Sets
	local sets = all[gunId]
	if sets == nil then
		sets = TuningSets.new()
		all[gunId] = sets
	end
	return sets
end

local function allowed(player: Player): boolean
	local owner = if game.CreatorType == Enum.CreatorType.User then game.CreatorId else 0
	return GunTuning.allowed(PlacesConfig, Config, game.PlaceId, RunService:IsStudio(), owner, player.UserId)
end

local function apply(gunId: string)
	LiveGuns.setPreset(gunId, if enabled then setsOf(gunId).draft else nil)
end

-- Gửi trạng thái của các khẩu trong `ids`; người không được phép chỉ cần số đang dùng.
local function send(player: Player, ids: { string }, takeResult: string?)
	local may = allowed(player)
	local guns: { [string]: TuningSets.Sets } = {}
	for _, id in ids do
		local sets = setsOf(id)
		guns[id] = if may then sets else { current = 0, saved = {}, draft = sets.draft }
	end
	Net.event("TuneState"):FireClient(player, {
		allowed = may,
		enabled = enabled,
		loaded = loaded,
		canSave = canSave,
		guns = guns,
		takeResult = takeResult,
	})
end

local function known(): { string }
	local ids: { string } = {}
	for id in all do
		table.insert(ids, id)
	end
	return ids
end

local function broadcast(ids: { string })
	local diff: { [string]: number | string | boolean } = {}
	if enabled then
		for gunId, sets in all do
			for key, value in sets.draft.edits do
				diff[`guns.{gunId}.{key}`] = value
			end
			for key, value in sets.draft.parts do
				diff[`guns.{gunId}.parts.{key}`] = value
			end
		end
	end
	LiveConfig.publish("guns", diff)
	for _, id in ids do
		apply(id)
	end
	for _, player in Players:GetPlayers() do
		send(player, ids)
		WeaponService.refresh(player)
	end
end

-- Kho lưu.
local store: DataStore? = nil
local baseline = Schema.baseline("guns", Weapons.order)
local dirty: { [string]: boolean } = {}
local saving = false

local function flush()
	local target = store
	if target == nil or not canSave or next(dirty) == nil then
		return
	end
	local ids = dirty
	dirty = {}
	local ok, problem = pcall(function()
		target:UpdateAsync(Config.storeKey, function(old: any)
			-- Chỉ thay khẩu vừa lưu: server khác có thể đang lưu khẩu khác.
			if old ~= nil and (type(old) ~= "table" or old.baseline ~= baseline) then
				return nil
			end
			local data = if type(old) == "table" then old else {}
			local guns = if type(data.guns) == "table" then data.guns else {}
			for id in ids do
				guns[id] = TuningSets.encode(setsOf(id))
			end
			return { guns = guns, baseline = baseline }
		end)
	end)
	if not ok then
		Log.warn(`menu chỉnh súng: chưa lưu được, sẽ thử lại ở lần lưu sau: {problem}`)
		for id in ids do
			dirty[id] = true
		end
	end
end

local function saveSoon(gunId: string)
	dirty[gunId] = true
	if saving then
		return
	end
	saving = true
	task.delay(Config.saveDelay, function()
		saving = false
		flush()
	end)
end

local function load()
	local data: any = nil
	local ok, problem = false, nil :: any
	for try = 1, Config.loadTries do
		ok, problem = pcall(function()
			local target = DataStoreService:GetDataStore(Config.storeName)
			data = target:GetAsync(Config.storeKey)
			store = target
		end)
		if ok then
			break
		end
		task.wait(try)
	end
	if not ok then
		Log.warn(
			`menu chỉnh súng: không đọc được bản đã lưu, lần này chỉ sửa chứ không lưu: {problem}`
		)
	end
	local compatible = data == nil or (type(data) == "table" and data.baseline == baseline)
	canSave = ok and compatible
	loaded = true
	if not compatible then
		Log.warn("Menu DEV: bản lưu súng khác cấu hình gốc, phiên này chỉ xuất Diff.")
		return
	end
	if type(data) == "table" then
		-- Chỉ nạp danh sách slot. Chọn slot mới áp số.
		local guns = if type(data.guns) == "table" then data.guns else {}
		for _, id in Weapons.order do
			if guns[id] ~= nil then
				all[id] = TuningSets.decode(guns[id], Config.maxSets, function(raw: any): TuningSets.Preset
					return GunTuning.cleanPreset(id, raw)
				end)
				all[id].draft = TuningSets.preset()
				all[id].current = 0
			end
		end
	end
	broadcast(known())
end

local function onTune(player: Player, action: any, gunId: any, id: any, value: any)
	if type(action) ~= "string" then
		return
	end
	if action == "hello" then
		send(player, known())
		return
	end
	if not allowed(player) or not loaded then
		return
	end
	if action == "enable" then
		if type(id) == "boolean" and id ~= enabled then
			enabled = id
			broadcast(known())
			for _, gun in known() do
				saveSoon(gun)
			end
		end
		return
	end
	local sheet = if type(gunId) == "string" then GunTuning.sheet(gunId) else nil
	if sheet == nil then
		return
	end
	if action == "take" then
		local def = Items.byId[gunId]
		local taken = def ~= nil and def.kind == "gun" and DevEconomyService.giveItem(player, def.id, 1, false)
		send(player, {}, if taken then "ok" else "unavailable")
		return
	end
	if action == "take_ammo" then
		local ammo = Inventory.lowestAmmo(Items.byId, sheet.base.ammoType)
		local taken = ammo ~= nil and DevEconomyService.giveItem(player, ammo, sheet.base.magazine, false)
		send(player, {}, if taken then "ammo" else "unavailable")
		return
	end
	if action == "take_attachment" then
		local item = if type(id) == "string" then AttachmentItems.definition(gunId, id) else nil
		local taken = item ~= nil and DevEconomyService.giveItem(player, id, 1, false)
		send(player, {}, if taken then "attachment" else "unavailable")
		return
	end
	local sets = setsOf(gunId)
	local changed, keep = false, false
	if action == "nudge" then
		changed = GunTuning.nudge(sheet, sets.draft, id, value)
	elseif action == "set" then
		changed = GunTuning.set(sheet, sets.draft, id, value)
	elseif action == "reset" then
		changed = GunTuning.reset(sets.draft, id)
	elseif action == "item" then
		changed = GunTuning.toggleItem(sheet, sets.draft, id)
	elseif action == "select" then
		changed = type(id) == "number" and TuningSets.select(sets, id)
		keep = changed
	elseif action == "new" then
		changed = TuningSets.add(sets, Config.maxSets)
		keep = changed
	elseif action == "save" then
		changed = TuningSets.save(sets, Config.maxSets)
		keep = changed
	end
	if changed then
		broadcast({ gunId })
	end
	if keep then
		saveSoon(gunId)
	end
end

function GunTuningService.disableOverrides()
	enabled = false
	for _, sets in all do
		sets.draft = TuningSets.preset()
		sets.current = 0
	end
	broadcast(known())
end

function GunTuningService.setField(player: Player, gunId: string, fieldId: string, value: number)
	if not allowed(player) or not loaded then
		return
	end
	enabled = true
	onTune(player, "set", gunId, fieldId, value)
end

function GunTuningService:Init()
	Net.event("TuneState")
end

function GunTuningService:Start()
	if not Travel.isDev(PlacesConfig, game.PlaceId, RunService:IsStudio()) then
		return
	end
	Net.on("TuneGun", onTune)
	if RunService:IsStudio() then
		loaded = true
	else
		task.spawn(load)
	end
	game:BindToClose(flush)
end

return GunTuningService
