--!strict
-- Chữ trên nhắc bấm phím của cổng vào trận ở place căn cứ (đợt 2 của phiếu GĐ0.5; GĐ2.1: cổng là xe ở bãi xe).
-- Nhắc là ProximityPrompt mặc định của Roblox (khối xám tạm, chưa có bản vẽ riêng); server tạo nó
-- với chữ trống và AutoLocalize tắt, client đặt chữ theo ngôn ngữ người chơi qua khóa chuỗi.
-- Bấm cổng: RaidGateService.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Places)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local RaidGateController = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local function label(instance: Instance)
	if instance:IsA("ProximityPrompt") then
		instance.AutoLocalize = false
		instance.ActionText = Text.get("base.enter_raid")
		instance.ObjectText = Text.get("base.car")
	end
end

local function labelAll()
	for _, instance in CollectionService:GetTagged(Config.gate.tag) do
		label(instance)
	end
end

function RaidGateController:Start()
	labelAll()
	CollectionService:GetInstanceAddedSignal(Config.gate.tag):Connect(label)
	Text.onLanguageChanged(labelAll)
end

return RaidGateController
