--!strict
-- Đói và khát trong trận (Cơ chế cốt lõi, "Bổ sung: đói và khát"; phiếu A8, Tuán duyệt 16/12).
--   * Server giữ hai thanh, ghi vào thuộc tính "Hunger", "Thirst" của nhân vật để máy người chơi hiện
--     và tính thể lực (một thanh cạn: thể lực tốn gấp đôi, MovementController).
--   * Cả hai cạn: mất máu dần, hết máu là chết như mọi cách chết khác (RaidService lo); đi tổ đội thì gục (GĐ3.5).
--   * Mỗi nhân vật mới bắt đầu đầy; VitalsService đặt lại số mang theo người (rút giữ nguyên, D-043; GĐ2.3).
--   * Ở căn cứ (GĐ2.1, D-089): hai thanh đứng yên, chỉ đồ ăn làm đổi.
-- Logic thuần ở Shared/Core/Survival (đã test bằng Lune).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseConfig = require(ReplicatedStorage.Shared.Config.Survival)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local RaidMap = require(ReplicatedStorage.Shared.Core.RaidMap)
local Survival = require(ReplicatedStorage.Shared.Core.Survival)

local CombatService = require(script.Parent.CombatService)

-- Map to kéo dài thời gian đói, khát cạn (bảng map, survivalTimeMul; Shared/Core/RaidMap). Căn cứ dùng map xám: hệ số 1.
local Config = table.clone(BaseConfig)
do
	local mul = RaidMap.get().survivalTimeMul or 1
	Config.hungerEmptyAfter *= mul
	Config.thirstEmptyAfter *= mul
end

local SurvivalService = { Places = { "base", "raid" } } -- căn cứ: đứng yên (docs/places.md)

local states: { [Model]: Survival.State } = {}

local function publish(character: Model, state: Survival.State)
	-- Làm tròn một chữ số thập phân để thuộc tính không đổi liên tục vì số lẻ.
	character:SetAttribute("Hunger", math.floor(state.hunger * 10 + 0.5) / 10)
	character:SetAttribute("Thirst", math.floor(state.thirst * 10 + 0.5) / 10)
end

-- Đồ ăn hồi đói, khát (ItemUseService gọi từng nhịp khi đang dùng).
function SurvivalService.restore(player: Player, hunger: number, thirst: number)
	local character = player.Character
	local state = character and states[character]
	if character == nil or state == nil then
		return
	end
	Survival.restore(state, hunger, thirst, Config)
	publish(character, state)
end

local function stateOf(character: Model): Survival.State
	local state = states[character]
	if state == nil then
		local made = Survival.new(Config)
		states[character] = made
		character.Destroying:Connect(function()
			states[character] = nil
		end)
		state = made
	end
	return state :: Survival.State
end

-- Đói, khát của nhân vật; nil nếu chưa có.
function SurvivalService.get(character: Model): (number?, number?)
	local state = states[character]
	if state == nil then
		return nil, nil
	end
	return state.hunger, state.thirst
end

-- Đặt đói, khát (VitalsService: số mang theo người từ hồ sơ). Gọi được cả trước khi onCharacter chạy.
function SurvivalService.set(character: Model, hunger: number, thirst: number)
	local state = stateOf(character)
	state.hunger = math.clamp(hunger, 0, Config.max)
	state.thirst = math.clamp(thirst, 0, Config.max)
	publish(character, state)
end

local function onCharacter(character: Model)
	-- VitalsService có thể đã đặt số trước (thứ tự CharacterAdded không cố định): giữ số đó.
	publish(character, stateOf(character))
end

function SurvivalService:Start()
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(onCharacter)
		if player.Character then
			onCharacter(player.Character)
		end
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		if player.Character then
			states[player.Character] = nil
		end
	end)

	-- Căn cứ: hai thanh đứng yên, không cần nhịp giảm.
	if Place.role() == "base" then
		return
	end
	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(Config.tickInterval)
			local now = os.clock()
			local dt = now - last
			last = now
			for character, state in states do
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				if character.Parent == nil or humanoid == nil or humanoid.Health <= 0 then
					continue
				end
				local damage = Survival.step(state, dt, Config)
				publish(character, state)
				if damage > 0 then
					-- Không qua CombatService.damage: đói khát không né được bằng lăn và không có ai gây ra.
					-- Qua drain để hết máu vì đói khát cũng gục khi đi tổ đội (GĐ3.5).
					CombatService.drain(character, damage)
				end
			end
		end
	end)
end

return SurvivalService
