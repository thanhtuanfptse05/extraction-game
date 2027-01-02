--!strict
-- Món đang cầm hiện trên tay phải nhân vật người chơi (phiếu GĐ1.3 mục 8).
--   * Đọc thuộc tính Held và HeldItem (Contracts/Attributes, WeaponService đặt), dựng món ở ô trang bị đó.
--   * Model lấy từ danh mục model (Models/Spawner, phiếu GĐ1.7): model thật khi ModelService đã nạp; chưa nạp thì
--     khối xám đúng cỡ và đúng điểm gắn, nạp xong thì tự thay bằng model thật. Điểm Grip hàn vào
--     RightGripAttachment trong RightHand; Muzzle là đầu nòng (-Z là hướng bắn), vệt đạn của người khác xuất phát
--     từ đó (CombatController).
--   * Model tên "HeldItem", thuộc tính ItemId; các mảnh không va chạm, không nhận tia nên không chặn đạn và tầm nhìn.
--   * Tư thế giơ tay cầm do máy người chơi chạy (Client/Controllers/HoldPoseController; súng tháo lắp: GunAnimController).
--   * Bản Dev: súng thử của menu chỉnh súng (WeaponService.trialOf) thay cho món ở ô trang bị; phụ kiện đang lắp trong
--     menu (LiveGuns.look) hiện luôn trên súng, đổi là dựng lại.
-- Đèn pin cầm tay (Held = "light") do luồng đèn dựng riêng; ở đây ô "light" không phải ô trang bị nên bỏ qua.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local AttachmentItems = require(ReplicatedStorage.Shared.Data.ItemGroups.AttachmentItems)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local LiveGuns = require(ReplicatedStorage.Shared.Core.LiveGuns)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local WeaponService = require(script.Parent.Parent.Core.WeaponService)

local HELD_NAME = "HeldItem"

local HeldVisualService = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

-- Nhân vật đang chờ model thật của món đang cầm: hàm hủy theo dõi.
local waiting: { [Model]: () -> () } = {}

local function stopWaiting(character: Model)
	local stop = waiting[character]
	if stop then
		waiting[character] = nil
		stop()
	end
end

local function clear(character: Model)
	stopWaiting(character)
	local old = character:FindFirstChild(HELD_NAME)
	if old then
		old:Destroy()
	end
end

-- Phụ kiện đang lắp trên một món, và chuỗi để biết khi nào phải dựng lại ("" là như model gốc). Súng sau lưng
-- (GearVisualService) cũng dùng, để cất súng đi vẫn thấy đúng phụ kiện.
function HeldVisualService.lookOf(weapon: string?, stack: Types.Stack): ({ [string]: string }?, string)
	local look = if weapon then LiveGuns.look(weapon, AttachmentItems.selection(stack)) else nil
	if look == nil then
		return nil, ""
	end
	local parts: { string } = {}
	for slot, option in look do
		table.insert(parts, `{slot}={option}`)
	end
	table.sort(parts)
	return look, table.concat(parts, ";")
end

local refresh: (player: Player, character: Model) -> ()

function refresh(player: Player, character: Model)
	local slot = character:GetAttribute(Attributes.Held)
	local uid = character:GetAttribute(Attributes.HeldItem)
	local current = character:FindFirstChild(HELD_NAME)
	local inv = InventoryService.get(player)
	local stack = if inv and type(slot) == "string" and slot ~= "" then inv.equipment[slot] else nil
	local trial = WeaponService.trialOf(player)
	if trial and trial.uid == uid then
		stack = trial
	end
	if stack == nil or stack.uid ~= uid then
		clear(character)
		return
	end
	local def = Items.byId[stack.id]
	local look, lookKey = HeldVisualService.lookOf(if def then def.weapon else nil, stack)
	if current and current:GetAttribute("ItemId") == stack.id and (current:GetAttribute("Look") or "") == lookKey then
		return
	end
	clear(character)
	local model = if def then Spawner.spawnForItem(def, nil, look) else nil
	if model == nil then
		return
	end
	model.Name = HELD_NAME
	model:SetAttribute("ItemId", stack.id)
	model:SetAttribute("Look", lookKey)
	if not Spawner.attach(model, character) then
		model:Destroy()
		return
	end
	-- Đang là khối xám mà danh mục có model thật: nạp xong thì dựng lại.
	local modelId = model:GetAttribute("ModelId")
	if not Spawner.isReal(model) and type(modelId) == "string" and (model:GetAttribute("ModelReal") == false) then
		waiting[character] = Spawner.onReady(modelId, function()
			waiting[character] = nil
			if model.Parent == character then
				model:Destroy()
				refresh(player, character)
			end
		end)
	end
end

local function watch(player: Player, character: Model)
	local function update()
		refresh(player, character)
	end
	character:GetAttributeChangedSignal(Attributes.Held):Connect(update)
	character:GetAttributeChangedSignal(Attributes.HeldItem):Connect(update)
	character.AncestryChanged:Connect(function()
		if character.Parent == nil then
			stopWaiting(character)
		end
	end)
	update()
end

function HeldVisualService:Start()
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function(character: Model)
			watch(player, character)
		end)
		if player.Character then
			watch(player, player.Character)
		end
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	-- Món ở ô đang cầm đổi (kéo khẩu khác vào ô) mà uid giữ nguyên ô: dựng lại theo túi đồ.
	InventoryService.onChanged(function(player: Player)
		local character = player.Character
		if character then
			refresh(player, character)
		end
	end)
	LiveGuns.onChanged(function()
		for _, player in Players:GetPlayers() do
			local character = player.Character
			if character then
				refresh(player, character)
			end
		end
	end)
end

return HeldVisualService
