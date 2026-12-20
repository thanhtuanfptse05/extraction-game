--!strict
-- CHỈ CÓ TRÊN NHÁNH THỬ claude/gd1-dot1-thu, KHÔNG MERGE: đồ thử cho buổi chơi thử cuối đợt GĐ1 trong Studio.
-- Chạy khi Play trong Studio đang dùng kho giả (mặc định từ issue 77; không chạy khi đặt
-- workspace.StudioUseRealData = true), trừ khi đặt workspace.StudioTestKit = false. Mỗi người chơi nhận một lần mỗi lượt Play, sau bộ đồ mẫu:
--   * giáp thân cấp 4 còn 35/70 và giáp đầu cấp 3 còn 15/30 (để thử sửa), súng săn ở ô súng 2 đầy băng;
--   * balo mẫu đổi thành balo lớn nhất (đủ chỗ cho đồ thử);
--   * đạn súng trường cấp 2 và cấp 5 (thử phím T), đạn súng săn, đồ sửa giáp thân cấp 4 và cấp 1
--     (cấp 1 thấp hơn giáp 3 cấp: phải bị từ chối), đồ sửa giáp đầu cấp 3, đèn pin;
--   * cho luồng trạng thái xấu và đèn: gạc, nẹp, thuốc giảm đau, bộ chữa vết thương nặng, bộ phẫu thuật, mũ đèn
--     (để trong balo, không đội thay giáp đầu).
-- Đồ sinh ra qua TransactionService.run (tx:create), như bộ đồ mẫu.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Profile = require(ReplicatedStorage.Shared.Util.Profile)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)

local InventoryService = require(script.Parent.InventoryService)
local TransactionService = require(script.Parent.TransactionService)

local StudioTestKitService = { Places = { "raid" } }

local WORN = {
	{ slot = "armor", id = "gear_armor_t4", durability = 35 },
	{ slot = "head", id = "gear_helmet_t3", durability = 15 },
}
local SECOND_GUN = { id = "wpn_shotgun_sample", ammo = "ammo_shotgun_t1" }
local CELLS = {
	{ id = "ammo_rifle_t2", count = 60 },
	{ id = "ammo_rifle_t5", count = 30 },
	{ id = "ammo_shotgun_t1", count = 24 },
	{ id = "gear_repair_armor_t4", count = 1 },
	{ id = "gear_repair_helmet_t3", count = 1 },
	{ id = "gear_repair_armor_t1", count = 1 },
	{ id = "gear_flashlight", count = 1 },
	{ id = "med_gauze", count = 1 },
	{ id = "med_splint", count = 1 },
	{ id = "med_painkillers", count = 1 },
	{ id = "med_trauma_kit", count = 1 },
	{ id = "med_surgical_kit", count = 1 },
	{ id = "gear_headlamp", count = 1 },
}
local BACKPACK = { from = "gear_backpack_sample", to = "gear_backpack_xl" }

local given: { [Player]: boolean } = {}

-- Cùng luật với DataService (issue 77): chỉ khi Studio đang dùng kho giả, để đồ thử không bao giờ vào hồ sơ thật.
local function enabled(): boolean
	local mock = Profile.useMockStore(
		RunService:IsStudio(),
		workspace:GetAttribute("StudioUseRealData"),
		workspace:GetAttribute("StudioTestNoSave")
	)
	return mock and workspace:GetAttribute("StudioTestKit") ~= false
end

local function give(player: Player, inv: Types.Inventory)
	local ok = TransactionService.run(
		player,
		"đồ thử Studio",
		{ TransactionService.body(player, inv) },
		function(tx)
			for _, worn in WORN do
				local def = Items.byId[worn.id]
				if def and inv.equipment[worn.slot] == nil then
					local stack = Inventory.newStack(def, 1)
					stack.durability = worn.durability
					inv.equipment[worn.slot] = stack
					tx:create(worn.id, 1, "đồ thử Studio")
				end
			end
			local pack = inv.equipment.backpack
			local bigDef = Items.byId[BACKPACK.to]
			if pack and pack.id == BACKPACK.from and bigDef then
				inv.equipment.backpack = Inventory.newStack(bigDef, 1)
				tx:destroy(BACKPACK.from, 1, "đồ thử Studio: đổi balo")
				tx:create(BACKPACK.to, 1, "đồ thử Studio: đổi balo")
			end
			local gunDef = Items.byId[SECOND_GUN.id]
			local gun = gunDef and gunDef.weapon and Weapons.guns[gunDef.weapon]
			if gunDef and gun and inv.equipment.gun2 == nil then
				local stack = Inventory.newStack(gunDef, 1, gun.magazine)
				stack.magAmmo = SECOND_GUN.ammo
				inv.equipment.gun2 = stack
				tx:create(SECOND_GUN.id, 1, "đồ thử Studio")
			end
			for _, entry in CELLS do
				local added = Inventory.add(inv, Items.byId, Config.baseCells, entry.id, entry.count)
				if added > 0 then
					tx:create(entry.id, added, "đồ thử Studio")
				end
			end
			return true
		end
	)
	if ok then
		InventoryService.changed(player)
		Log.info(`{player.Name}: nhận đồ thử Studio (nhánh thử GĐ1)`)
	end
end

local function watch(player: Player)
	task.spawn(function()
		-- Chờ túi đồ có và bộ đồ mẫu đã phát (RaidService gọi prepareRaid khi vào trận).
		for _ = 1, 60 do
			if given[player] or player.Parent == nil then
				return
			end
			local inv = InventoryService.get(player)
			if inv and player.Character and inv.equipment.gun1 ~= nil then
				task.wait(1)
				given[player] = true
				give(player, inv)
				return
			end
			task.wait(0.5)
		end
	end)
end

function StudioTestKitService:Start()
	if not enabled() then
		return
	end
	Log.warn(
		"Nhánh thử: bật đồ thử Studio (StudioTestKitService). Đặt workspace.StudioTestKit = false để tắt."
	)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player: Player)
		given[player] = nil
	end)
end

return StudioTestKitService
