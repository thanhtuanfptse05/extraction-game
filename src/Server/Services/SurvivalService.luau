--!strict
-- Đói và khát trong trận (Cơ chế cốt lõi, "Bổ sung: đói và khát"; phiếu A8, Tuán duyệt 16/12).
--   * Server giữ hai thanh, ghi vào thuộc tính "Hunger", "Thirst" của nhân vật để máy người chơi hiện
--     và tính thể lực (một thanh cạn: thể lực tốn gấp đôi, MovementController).
--   * Cả hai cạn: mất máu dần, hết máu là chết như mọi cách chết khác (RaidService lo).
--   * Mỗi nhân vật mới (mỗi trận) bắt đầu đầy.
-- Logic thuần ở Util/Survival (đã test bằng Lune).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Survival)
local Survival = require(ReplicatedStorage.Shared.Util.Survival)

local SurvivalService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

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

local function onCharacter(character: Model)
	local state = Survival.new(Config)
	states[character] = state
	publish(character, state)
	character.Destroying:Connect(function()
		states[character] = nil
	end)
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
					humanoid.Health = math.max(0, humanoid.Health - damage)
				end
			end
		end
	end)
end

return SurvivalService
