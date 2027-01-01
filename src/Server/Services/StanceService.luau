--!strict
-- Tư thế ngồi và ngắm của người chơi (GĐ3.10, D-106): nhận Remote Crouch, ghi thuộc tính Crouching để máy khác vẽ tư thế.
-- Hạ người là do máy người chơi (nó giữ vị trí nhân vật), nên server thấy thân và đầu thấp xuống như nó báo; đạn và
-- tia nhìn của địch vẫn tính theo vị trí thật đó. Tầm phát hiện của địch không đổi.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Net = require(ReplicatedStorage.Shared.Util.Net)

local StanceService = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local function watch(character: Model)
	-- Gục, nằm giường hay ngồi ghế thì không còn cúi.
	for _, name in { Attributes.Downed, Attributes.Resting, Attributes.Seated } do
		character:GetAttributeChangedSignal(name):Connect(function()
			if character:GetAttribute(name) == true then
				character:SetAttribute(Attributes.Crouching, nil)
				character:SetAttribute(Attributes.Aiming, nil)
			end
		end)
	end
end

function StanceService:Start()
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(watch)
		if player.Character then
			watch(player.Character)
		end
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)

	Net.on("Crouch", function(player: Player, value: any)
		local character = player.Character
		if type(value) ~= "boolean" or character == nil then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if
			value
			and (
				humanoid == nil
				or humanoid.Health <= 0
				or character:GetAttribute(Attributes.Resting) == true
				or character:GetAttribute(Attributes.Seated) == true
			)
		then
			return
		end
		character:SetAttribute(Attributes.Crouching, if value then true else nil)
	end)

	-- Ngắm: chỉ để máy khác vẽ dáng giơ súng; độ chính xác và tốc độ đi không tính theo thuộc tính này.
	Net.on("Aim", function(player: Player, value: any)
		local character = player.Character
		if type(value) ~= "boolean" or character == nil then
			return
		end
		character:SetAttribute(Attributes.Aiming, if value then true else nil)
	end)
end

return StanceService
