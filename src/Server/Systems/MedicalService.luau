--!strict
-- Khu y tế căn cứ (GĐ4.5, CX-021):
--   * NPC Chữa trị (`healer`): chọn lẻ hồi máu / từng trạng thái xấu, rẻ hơn 30% giá quầy, chữa tức thì qua TransactionService.run.
--   * Nâng cấp Giường hồi máu 3 cấp bằng vật liệu từ balo và rương kho qua TransactionService.run.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Medical)
local Medical = require(ReplicatedStorage.Shared.Systems.Medical)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local NpcTalk = require(ReplicatedStorage.Shared.Systems.NpcTalk)

local ContainerService = require(script.Parent.Parent.Core.ContainerService)
local DataService = require(script.Parent.Parent.Core.DataService)
local HealthService = require(script.Parent.Parent.Core.HealthService)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local StationHost = require(script.Parent.Parent.Core.StationHost)
local EffectService = require(script.Parent.Parent.Core.EffectService)
local StatusBaseService = require(script.Parent.Parent.Core.StatusBaseService)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)
local VitalsService = require(script.Parent.Parent.Core.VitalsService)

local MedicalService = { Places = { "base" } }

local healerParts: { [BasePart]: boolean } = {}

local function partOf(instance: Instance): BasePart?
	if instance:IsA("BasePart") then
		return instance
	elseif instance:IsA("Model") then
		return instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function nearHealer(player: Player): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return false
	end
	local limit = Config.interactRange + Config.interactSlack
	for part in healerParts do
		if part.Parent then
			local reach = NpcTalk.reach(part:GetAttribute("TalkRange"), limit)
			if (part.Position - root.Position).Magnitude <= reach + part.Size.Magnitude / 2 then
				return true
			end
		else
			healerParts[part] = nil
		end
	end
	return false
end

local function sendClinicView(player: Player, notice: string?)
	local data = DataService.get(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if data == nil or humanoid == nil or humanoid.Health <= 0 then
		return
	end
	local activeStatuses = StatusBaseService.activeIds(player)
	local lines = Medical.availableLines(humanoid.Health, humanoid.MaxHealth, activeStatuses)
	Net.event("ClinicState"):FireClient(player, {
		money = data.money,
		health = math.floor(humanoid.Health),
		maxHealth = math.floor(humanoid.MaxHealth),
		lines = lines,
		bedLevel = Medical.bedLevel(data),
		notice = notice,
	})
end

local function handleTreat(player: Player, selected: any)
	if type(selected) ~= "table" or not nearHealer(player) then
		return
	end
	local clean: { string } = {}
	for _, value in selected do
		if type(value) == "string" and #clean < 10 then
			table.insert(clean, value)
		end
	end
	local data = DataService.get(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if data == nil or humanoid == nil or humanoid.Health <= 0 then
		return
	end

	local activeStatuses = StatusBaseService.activeIds(player)
	local quote = Medical.quote(humanoid.Health, humanoid.MaxHealth, activeStatuses, clean)
	local failReason: string? = nil
	local paid = TransactionService.run(player, "clinic_treat", {}, function(tx)
		local ok, why = Medical.payTreatment(tx, data, quote)
		failReason = why
		return ok, why
	end, data)

	if not paid then
		sendClinicView(player, if failReason == "funds" then "funds" else nil)
		return
	end

	if quote.healHealth then
		HealthService.set(humanoid, humanoid.MaxHealth, "clinic")
		VitalsService.save(player)
	end
	if #quote.statuses > 0 then
		EffectService.cure(player, quote.statuses)
	end
	sendClinicView(player, "done")
end

local function handleBedUpgrade(player: Player)
	if not StationHost.canUse(player) then
		Net.event("Notice"):FireClient(player, { key = "interact.notice.unavailable" })
		return
	end
	local data = DataService.get(player)
	local inv = InventoryService.get(player)
	if data == nil or inv == nil then
		return
	end
	ContainerService.close(player)
	local places: { TransactionService.Place } = {
		TransactionService.body(player, inv),
	}
	for uid, chest in data.chests do
		table.insert(places, TransactionService.stacks(`chest:{player.UserId}:{uid}`, chest.cells))
	end
	local reason: string? = nil
	local nextLevel: number? = nil
	local oldLevel = data.room.bedLevel
	local ok = TransactionService.run(player, "bed_upgrade", places, function(tx)
		local done, why, level = Medical.upgradeBed(tx, data, inv)
		reason = why
		nextLevel = level
		return done, why
	end)
	if not ok then
		DataService.update(player, "bed_rollback", function(profile)
			profile.room.bedLevel = oldLevel
		end)
	end
	if ok and nextLevel then
		StationHost.changed(player)
		InventoryService.changed(player)
		local character = player.Character
		if character then
			character:SetAttribute("BedLevel", nextLevel)
		end

		Net.event("Notice"):FireClient(player, {
			key = "medical.bed.upgraded",
			args = { level = nextLevel },
		})
	elseif reason == "materials" then
		Net.event("Notice"):FireClient(player, { key = "medical.bed.need_mat" })
	elseif reason == "max_level" then
		Net.event("Notice"):FireClient(player, { key = "medical.bed.max" })
	end
end

local function attachHealerPrompt(instance: Instance)
	if instance:GetAttribute("NpcId") ~= Config.healerNpcId then
		return
	end
	local part = partOf(instance)
	if part == nil or healerParts[part] then
		return
	end
	healerParts[part] = true
	part.Destroying:Connect(function()
		healerParts[part] = nil
	end)
	if part:FindFirstChild("ClinicPrompt") then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ClinicPrompt"
	prompt.AutoLocalize = false
	prompt.ActionText = ""
	prompt.ObjectText = ""
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = NpcTalk.range(part:GetAttribute("TalkRange"), Config.interactRange)
	prompt.Parent = part
end

function MedicalService:Init()
	Net.event("ClinicState")
end

function MedicalService:Start()
	for _, desc in workspace:GetDescendants() do
		attachHealerPrompt(desc)
	end
	workspace.DescendantAdded:Connect(attachHealerPrompt)

	Net.on("ClinicOpen", function(player: Player)
		if not nearHealer(player) then
			Net.event("Notice"):FireClient(player, { key = "interact.notice.far" })
		elseif DataService.get(player) == nil then
			Net.event("Notice"):FireClient(player, { key = "interact.notice.loading" })
		else
			sendClinicView(player, nil)
		end
	end)
	Net.on("ClinicTreat", handleTreat)
	Net.on("BedUpgrade", handleBedUpgrade)

	Players.PlayerAdded:Connect(function(player: Player)
		player.CharacterAdded:Connect(function(character: Model)
			local data = DataService.waitFor(player)
			if data and player.Character == character then
				character:SetAttribute("BedLevel", Medical.bedLevel(data))
			end
		end)
	end)
end

return MedicalService
