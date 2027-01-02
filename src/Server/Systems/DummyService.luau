--!strict
-- Hình nộm xám đứng yên trước điểm vào trận để thử bắn (kế hoạch A4).
-- Hồi đầy máu khi một lúc không bị bắn; bị hạ thì dựng lại sau ít giây.
-- GĐ1.2 (phiếu docs/demos/GD1.2-giap-dan.md mục 7): thêm một hàng hình nộm thử giáp. Hình nộm thứ n mặc giáp thân
-- và giáp đầu cấp n; giáp đầy lại cùng lúc hồi máu, để thử ba trường hợp đạn gặp giáp ở mọi cấp.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Combat)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local CombatService = require(script.Parent.Parent.Core.CombatService)
local HealthService = require(script.Parent.Parent.Core.HealthService)
local MapService = require(script.Parent.Parent.Core.MapService)
local Rig = require(script.Parent.Parent.Core.Rig)

local DummyService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

-- Chỗ đứng 0 là hình nộm không giáp (A4); chỗ 1..n là hàng thử giáp, cấp giáp bằng số chỗ.
local current: { [number]: Model } = {}
local slotOf: { [Model]: number } = {}
local lastHit: { [Model]: number } = {}

local function cframeFor(slot: number): CFrame
	local spawn = MapService.spawnCFrame()
	local offset = if slot == 0
		then CFrame.new(0, 0, -Config.dummyDistance)
		else CFrame.new(
			(slot - (Config.armorDummies.count + 1) / 2) * Config.armorDummies.gap,
			0,
			-Config.armorDummies.distance
		)
	local position = (spawn * offset).Position
	return CFrame.lookAt(position, Vector3.new(spawn.Position.X, position.Y, spawn.Position.Z))
end

local function dress(dummy: Model, tier: number)
	local gear: { { zone: Types.HitZone, id: string } } = {
		{ zone = "body" :: Types.HitZone, id = `gear_armor_t{tier}` },
		{ zone = "head" :: Types.HitZone, id = `gear_helmet_t{tier}` },
	}
	for _, entry in gear do
		local item = Items.byId[entry.id]
		if item then
			CombatService.wear(dummy, entry.zone, Inventory.newStack(item, 1))
		end
	end
end

-- Giáp đầy lại (hình nộm không lục được, bản ghi giáp chỉ sống trong trận).
local function repairAll(dummy: Model)
	local function refill(zone: Types.HitZone)
		local stack = CombatService.wornStack(dummy, zone)
		if stack then
			stack.durability = stack.maxDurability
		end
	end
	refill("body")
	refill("head")
end

local function spawnDummy(slot: number)
	local old = current[slot]
	if old then
		old:Destroy()
	end
	local name = if slot == 0 then "TestDummy" else `ArmorDummy{slot}`
	local dummy = Rig.make(name, Color3.fromRGB(160, 160, 160), 1, cframeFor(slot))
	local root = dummy:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		root.Anchored = true
	end
	local humanoid = dummy:FindFirstChildOfClass("Humanoid")
	if humanoid then
		HealthService.reset(humanoid, Config.maxHealth, "spawn")
	end
	CombatService.register(dummy, "dummy")
	if slot > 0 then
		dress(dummy, slot)
	end
	dummy.Destroying:Connect(function()
		slotOf[dummy] = nil
		lastHit[dummy] = nil
	end)
	dummy.Parent = Rig.folder("Dummies")
	current[slot] = dummy
	slotOf[dummy] = slot
end

local function spawnAll()
	for slot = 0, Config.armorDummies.count do
		spawnDummy(slot)
	end
end

function DummyService:Init()
	-- Map thật (MAP08) không có hàng hình nộm trước điểm vào: tập bắn ở khu tập bắn của căn cứ (GĐ2.7).
	if MapService.layout().dummies == false then
		return
	end
	MapService.onRaid(function()
		spawnAll()
	end)
end

function DummyService:Start()
	CombatService.onDamaged(function(model: Model)
		if slotOf[model] == nil then
			return
		end
		local stamp = os.clock()
		lastHit[model] = stamp
		task.delay(Config.dummyRegenDelay, function()
			if lastHit[model] == stamp and CombatService.isAlive(model) then
				CombatService.heal(model, Config.maxHealth)
				repairAll(model)
			end
		end)
	end)
	CombatService.onKilled(function(model: Model)
		local slot = slotOf[model]
		if slot ~= nil then
			task.delay(Config.dummyRegenDelay, function()
				if current[slot] == model then
					spawnDummy(slot)
				end
			end)
		end
	end)
end

return DummyService
