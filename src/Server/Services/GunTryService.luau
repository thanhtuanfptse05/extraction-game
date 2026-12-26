--!strict
-- Chỉ trong Studio: cho người thử xem bất kỳ khẩu nào trong 20 khẩu, với bộ phụ kiện tùy chọn, thay cho model của súng
-- đang cầm. Chỉ đổi hình và hoạt ảnh; chỉ số bắn vẫn của món súng thật trong túi. Ngoài Studio Remote này bị bỏ qua.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local GunLoadout = require(ReplicatedStorage.Shared.Models.GunLoadout)
local GunModels = require(ReplicatedStorage.Shared.Models.GunModels)
local Net = require(ReplicatedStorage.Shared.Util.Net)

local GunTryService = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

function GunTryService:Start()
	Net.on("GunTry", function(player: Player, gun: any, loadout: any)
		local character = player.Character
		if not RunService:IsStudio() or character == nil then
			return
		end
		if not GunModels.known(gun) then
			character:SetAttribute(Attributes.TryGun, nil)
			character:SetAttribute(Attributes.TryLoadout, nil)
			return
		end
		local parts = GunModels.parts(gun)
		local text = if type(loadout) == "string" and #loadout < 300 then loadout else ""
		character:SetAttribute(Attributes.TryLoadout, GunLoadout.encode(parts, GunLoadout.decode(parts, text)))
		character:SetAttribute(Attributes.TryGun, gun)
	end)
end

return GunTryService
