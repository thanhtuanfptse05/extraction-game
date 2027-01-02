--!strict
-- Trạm soát tốc độ chạy và thể lực khi chạy nhanh (D-219, phiếu GĐ0.8 phần D). Luật ở Shared/Systems/MoveGuard.
-- Máy người chơi giữ quyền di chuyển nhân vật của nó, nên trước đây tốc độ chạy và thanh thể lực hoàn toàn do máy
-- đó quyết. Service này chỉ đứng ngoài đo: theo nhịp, nó so quãng đường ngang mỗi người đi được với tốc độ luật cho
-- phép lúc đó (cùng công thức MoveStats mà máy người chơi dùng), và giữ một thanh thể lực riêng của server.
--   * Lúc server tự dời nhân vật (Core/Relocate) thì bỏ qua lần đo. Cú lăn server đã nhận được tính tốc độ riêng.
--   * Vượt đủ số lần liên tiếp thì ghi log và phát tin `MoveSuspect`. Không khóa, không phạt. Kéo nhân vật về chỉ
--     khi `Config/Movement.guard.enforce` bật (Tuán chọn tắt, D-219).
--   * Những thứ chỉ máy người chơi biết (cúi, ngắm, đang xoay nòng) server lấy theo hướng có lợi cho người chơi.
-- Lớp Hệ thống: tháo service này ra thì game chạy như trước.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local CharStats = require(ReplicatedStorage.Shared.Core.CharStats)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local MoveGuard = require(ReplicatedStorage.Shared.Systems.MoveGuard)
local MoveStats = require(ReplicatedStorage.Shared.Core.MoveStats)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local Stamina = require(ReplicatedStorage.Shared.Core.Stamina)
local SurvivalConfig = require(ReplicatedStorage.Shared.Config.Survival)

local CombatService = require(script.Parent.Parent.Core.CombatService)
local Events = require(script.Parent.Parent.Core.Events)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local Relocate = require(script.Parent.Parent.Core.Relocate)
local WeaponService = require(script.Parent.Parent.Core.WeaponService)

local MoveGuardService = { Places = { "base", "raid" } }

local guard = Movement.guard
local states: { [Player]: MoveGuard.State } = {}
local rollStart: { [Player]: number } = {}

-- Số của luật cho một người chơi lúc này: tốc độ đi, tốc độ chạy nhanh, giá thể lực mỗi giây khi chạy nhanh, giá một
-- cú lăn, thông số thanh thể lực. Mọi số tính lại từ gốc bằng các hàm máy người chơi cũng gọi.
local function rules(player: Player, character: Model)
	local inv = InventoryService.get(player)
	local weight = if inv then Inventory.weight(inv, Items.byId) else 0
	local capacity = CharStats.capacity(
		if inv then Inventory.capacity(inv, Items.byId, Movement.carryCapacity) else Movement.carryCapacity,
		CharStats.mul(character:GetAttribute(Attributes.BuffCapacityMul))
	)
	local _, tier = Stamina.tierFor(weight, capacity, Movement.tiers)
	local statusMul = CharStats.mul(character:GetAttribute(Attributes.StatusSpeedMul))
	local gunMul = WeaponService.moveMul(player)
	local function limit(sprinting: boolean): number
		return MoveStats.walkSpeed({
			base = if sprinting then Movement.sprintSpeed else Movement.walkSpeed,
			sprinting = sprinting,
			weightMul = tier.speed,
			statusMul = statusMul,
			gunMul = gunMul,
			-- Chỉ máy người chơi biết: lấy theo hướng nhanh nhất.
			spinning = false,
			spinMul = 1,
			crouching = false,
			crouchMul = 1,
			aiming = false,
			aimMul = 1,
			job = nil,
			useMul = 1,
			blocked = false,
		})
	end
	local costMul = tier.cost
		* MoveStats.staminaCostMul(
			MoveStats.costInput(
				function(name: string): any
					return character:GetAttribute(name)
				end,
				Stamina.placeCostMul(Place.role(), Movement.staminaCostByPlace),
				if inv then Inventory.staminaMul(inv, Items.byId) else 1,
				SurvivalConfig
			)
		)
	return {
		walk = limit(false),
		sprint = limit(true),
		sprintCost = Movement.sprintCost * costMul,
		rollCost = Movement.rollCost * costMul,
		stamina = CharStats.stamina(
			Movement.stamina,
			CharStats.mul(character:GetAttribute(Attributes.BuffStaminaMaxMul)),
			CharStats.mul(character:GetAttribute(Attributes.BuffStaminaRegenMul))
		),
	}
end

local function stateOf(player: Player, now: number): MoveGuard.State
	local state = states[player]
	if state == nil then
		state = MoveGuard.new(now, Movement.stamina)
		states[player] = state
	end
	return state
end

local function measure(player: Player, now: number)
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local state = stateOf(player, now)
	if character == nil or root == nil or not root:IsA("BasePart") or not CombatService.isAlive(character) then
		state.last = nil -- không có gì để đo; lần có nhân vật kế tiếp bắt đầu lại từ đầu
		state.at = now
		return
	end
	local rule = rules(player, character)
	local movedUntil = Relocate.movedUntil(character)
	local rolling = MoveGuard.overlapsRoll(state.at, now, rollStart[player], Movement.rollDuration, guard.rollMargin)
	local position = root.Position
	local verdict = MoveGuard.measure(state, {
		now = now,
		at = { x = position.X, y = position.Y, z = position.Z },
		walkLimit = rule.walk,
		sprintLimit = rule.sprint,
		rollSpeed = if rolling then Movement.rollDistance / Movement.rollDuration else nil,
		moved = movedUntil ~= nil and movedUntil + guard.settle >= state.at,
		sprintCost = rule.sprintCost,
		stamina = rule.stamina,
	}, guard)
	if not verdict.report then
		return
	end
	Log.warn(
		`MoveGuard: {player.Name} vượt kiểu {verdict.kind}, {string.format("%.1f", verdict.speed)} stud/giây, `
			.. `gấp {string.format("%.2f", verdict.over)} lần mức cho phép`
	)
	Events.emit("MoveSuspect", { player = player, kind = verdict.kind, over = verdict.over })
	local pull = verdict.pull
	if pull then
		Relocate.pivot(character, CFrame.new(pull.x, pull.y, pull.z) * character:GetPivot().Rotation)
	end
end

function MoveGuardService:Start()
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function()
			local now = os.clock()
			MoveGuard.reset(stateOf(player, now), now, Movement.stamina)
			rollStart[player] = nil
		end)
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		states[player] = nil
		rollStart[player] = nil
	end)

	-- Cú lăn server đã nhận (CombatService): lần đo trùng cú lăn được tính tốc độ riêng, thanh của server trừ giá lăn.
	Events.on("Rolled", function(info: any)
		local player = info.player :: Player
		local character = player.Character
		local now = os.clock()
		rollStart[player] = now
		if character then
			MoveGuard.spend(stateOf(player, now), rules(player, character).rollCost, guard)
		end
	end)
	-- Đồ hồi thể lực (ItemUseService qua CombatService.addStamina).
	Events.on("StaminaAdded", function(info: any)
		local player = info.player :: Player
		local character = player.Character
		if character and type(info.amount) == "number" then
			MoveGuard.addStamina(stateOf(player, os.clock()), info.amount, rules(player, character).stamina, guard)
		end
	end)

	task.spawn(function()
		while true do
			task.wait(guard.interval)
			local now = os.clock()
			for _, player in Players:GetPlayers() do
				measure(player, now)
			end
		end
	end)
end

return MoveGuardService
