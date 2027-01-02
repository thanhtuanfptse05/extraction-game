--!strict
-- Máu, đói, khát mang theo người giữa căn cứ và trận (D-043, phiếu GĐ2.3; căn cứ GĐ2.1). Hồ sơ giữ bản đang
-- mang (DataService.getVitals, setVitals; nil là đầy). Logic thuần ở Shared/Core/Vitals.
--   * Place trận: RaidService gọi beginRaid lúc bắt đầu trận: đọc bản trong hồ sơ để áp cho nhân vật của trận,
--     rồi xóa bản đó (thoát giữa trận, rớt mạng hay server sập là chết: lần sau đầy, D-010). Rút thì RaidService
--     gọi save: ghi số lúc rút. Chết thì không ghi.
--   * Place căn cứ: nhân vật hiện ra thì áp bản trong hồ sơ. Ba số chỉ đổi khi ăn, uống, dùng đồ y tế (đói khát
--     đứng yên, máu không tự hồi, không ai gây sát thương): đổi là ghi lại ngay, nên lúc lên xe hồ sơ đã đúng.
--     Chết ở căn cứ (Reset) thì không ghi: hiện lại với số trước đó.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatConfig = require(ReplicatedStorage.Shared.Config.Combat)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local SurvivalConfig = require(ReplicatedStorage.Shared.Config.Survival)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Vitals = require(ReplicatedStorage.Shared.Core.Vitals)

local CombatService = require(script.Parent.CombatService)
local DataService = require(script.Parent.DataService)
local HealthService = require(script.Parent.HealthService)
local SurvivalService = require(script.Parent.SurvivalService)

local VitalsService = { Places = { "base", "raid" } } -- mỗi place một cách (docs/places.md)

local LIMITS: Vitals.Limits = { maxHealth = CombatConfig.maxHealth, survivalMax = SurvivalConfig.max }

-- Place trận: số sẽ áp cho nhân vật kế tiếp của người chơi (đọc lúc bắt đầu trận).
local pending: { [Player]: Types.Vitals } = {}
-- Bản đã ghi gần nhất, để không ghi lại khi không đổi.
local written: { [Player]: Types.Vitals | false } = {}

-- Số đang có trên nhân vật, dạng ghi hồ sơ (nil = đầy hoặc đã chết).
function VitalsService.read(character: Model): Types.Vitals?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid == nil then
		return nil
	end
	local hunger, thirst = SurvivalService.get(character)
	return Vitals.snapshot(humanoid.Health, hunger or LIMITS.survivalMax, thirst or LIMITS.survivalMax, LIMITS)
end

-- Áp ba số cho nhân vật.
function VitalsService.apply(character: Model, vitals: Types.Vitals)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		HealthService.set(humanoid, vitals.health, "restore")
	end
	SurvivalService.set(character, vitals.hunger, vitals.thirst)
end

-- Ghi số đang có trên nhân vật vào hồ sơ. Nhân vật đã chết hay không còn thì không ghi gì.
function VitalsService.save(player: Player): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if character == nil or humanoid == nil or humanoid.Health <= 0 then
		return false
	end
	local snap = VitalsService.read(character)
	local last = written[player]
	if last ~= nil then
		local previous: Types.Vitals? = if type(last) == "table" then last else nil
		if Vitals.same(previous, snap) then
			return true
		end
	end
	if not DataService.setVitals(player, snap) then
		return false
	end
	written[player] = snap or false
	return true
end

-- Place trận, lúc bắt đầu trận: đọc số mang vào rồi xóa khỏi hồ sơ.
function VitalsService.beginRaid(player: Player)
	local saved = DataService.getVitals(player)
	pending[player] = Vitals.resolve(saved, LIMITS)
	DataService.setVitals(player, nil)
	written[player] = false
	if saved then
		Log.info(
			`{player.Name} vào trận với máu {saved.health}, đói {saved.hunger}, khát {saved.thirst} (mang từ căn cứ)`
		)
	end
end

local function onRaidSetup(character: Model)
	local player = Players:GetPlayerFromCharacter(character)
	local vitals = if player then pending[player] else nil
	if player == nil or vitals == nil then
		return
	end
	pending[player] = nil
	VitalsService.apply(character, vitals)
end

local function onBaseSetup(character: Model)
	local player = Players:GetPlayerFromCharacter(character)
	if player == nil or DataService.waitFor(player) == nil then
		return
	end
	local saved = DataService.getVitals(player)
	written[player] = saved or false
	VitalsService.apply(character, Vitals.resolve(saved, LIMITS))
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid == nil then
		return
	end
	local function changed()
		if player.Character == character and humanoid.Health > 0 then
			VitalsService.save(player)
		end
	end
	humanoid.HealthChanged:Connect(changed)
	character:GetAttributeChangedSignal("Hunger"):Connect(changed)
	character:GetAttributeChangedSignal("Thirst"):Connect(changed)
end

function VitalsService:Start()
	if Place.role() == "base" then
		CombatService.onSetup(onBaseSetup)
	else
		CombatService.onSetup(onRaidSetup)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		pending[player] = nil
		written[player] = nil
	end)
end

return VitalsService
