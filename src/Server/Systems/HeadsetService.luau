--!strict
-- Đồng bộ hệ số tầm nghe từ Tai nghe gắn sẵn trên Mũ (D-114, CX-029) cho từng người chơi.
-- Chạy ở cả căn cứ và trận; ghi thuộc tính `Attributes.HearingMul` lên Player mỗi khi túi đồ đổi.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local HeadsetConfig = require(ReplicatedStorage.Shared.Config.Headset)
local Headset = require(ReplicatedStorage.Shared.Systems.Headset)
local Items = require(ReplicatedStorage.Shared.Data.Items)

local InventoryService = require(script.Parent.Parent.Core.InventoryService)

local HeadsetService = { Places = { "base", "raid" } }

local function sync(player: Player)
	if player.Parent ~= Players then
		return
	end
	local inv = InventoryService.get(player)
	local mul = Headset.fromInventory(inv, Items.byId)
	local attr = if mul ~= 1 then mul else nil
	if player:GetAttribute(Attributes.HearingMul) ~= attr then
		player:SetAttribute(Attributes.HearingMul, attr)
	end
end

function HeadsetService.hearingMul(player: Player): number
	local v = player:GetAttribute(Attributes.HearingMul)
	return if type(v) == "number" and v > 0 then v else 1
end

function HeadsetService.effectiveRange(player: Player, baseRange: number, soundKind: HeadsetConfig.SoundKind): number
	return Headset.effectiveRange(baseRange, HeadsetService.hearingMul(player), soundKind)
end

function HeadsetService:Start()
	InventoryService.onChanged(sync)
	for _, player in Players:GetPlayers() do
		sync(player)
	end
end

return HeadsetService
