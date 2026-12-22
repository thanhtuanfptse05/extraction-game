--!strict
-- Món đang cầm hiện trên tay phải nhân vật người chơi (phiếu GĐ1.3 mục 8).
--   * Đọc thuộc tính Held và HeldItem (Contracts/Attributes, WeaponService đặt), dựng món ở ô trang bị đó.
--   * Chưa có model thật: khối xám trơn, cỡ theo nhóm súng (Config/Combat.heldBlocks, TẠM), có hai điểm gắn đúng
--     tên của hợp đồng model: Grip (chỗ tay cầm, khớp RightGripAttachment trong RightHand) và Muzzle (đầu nòng,
--     -Z là hướng bắn). Vệt đạn của người khác xuất phát từ Muzzle.
--   * Có model thật (luồng "GĐ1 đưa model vào game", danh mục src/Shared/Models) thì thay khối xám ở hàm `build`,
--     không sửa chỗ khác: model có cùng tên điểm gắn.
-- Khối không va chạm, không nhận tia (CanQuery = false) nên không chặn đạn và tầm nhìn.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Contracts.Assets)
local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Combat)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)

local InventoryService = require(script.Parent.InventoryService)

local HELD_NAME = "HeldItem"
local GREY = Color3.fromRGB(150, 150, 150)

local HeldVisualService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

-- Cỡ khối xám của một món cầm tay, stud: x ngang, y cao, z dài theo nòng.
local function blockSize(itemId: string): Vector3?
	local def = Items.byId[itemId]
	local weaponId = def and def.weapon
	if weaponId == nil then
		return nil
	end
	local gun = Weapons.guns[weaponId]
	local size = if gun then Config.heldBlocks[gun.group] else nil
	if size == nil and Weapons.melee[weaponId] then
		size = Config.heldBlocks.melee
	end
	return if size then Vector3.new(size[1], size[2], size[3]) else nil
end

-- Dựng món cầm tay: khối xám có Grip ở phần sau, Muzzle ở đầu trước (-Z).
local function build(itemId: string): BasePart?
	local size = blockSize(itemId)
	if size == nil then
		return nil
	end
	local part = Instance.new("Part")
	part.Name = HELD_NAME
	part.Size = size
	part.Color = GREY
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CastShadow = false
	part:SetAttribute("ItemId", itemId)
	local grip = Instance.new("Attachment")
	grip.Name = Assets.HELD_POINTS.grip
	-- Tay cầm ở một phần tư phía sau, dưới thân súng.
	grip.Position = Vector3.new(0, -size.Y / 2, size.Z / 4)
	grip.Parent = part
	local muzzle = Instance.new("Attachment")
	muzzle.Name = Assets.HELD_POINTS.muzzle
	muzzle.Position = Vector3.new(0, 0, -size.Z / 2)
	muzzle.Parent = part
	return part
end

local function clear(character: Model)
	local old = character:FindFirstChild(HELD_NAME)
	if old then
		old:Destroy()
	end
end

local function refresh(player: Player, character: Model)
	local slot = character:GetAttribute(Attributes.Held)
	local uid = character:GetAttribute(Attributes.HeldItem)
	local current = character:FindFirstChild(HELD_NAME)
	local inv = InventoryService.get(player)
	local stack = if inv and type(slot) == "string" and slot ~= "" then inv.equipment[slot] else nil
	if stack == nil or stack.uid ~= uid then
		clear(character)
		return
	end
	if current and current:GetAttribute("ItemId") == stack.id then
		return
	end
	clear(character)
	local hand = character:FindFirstChild("RightHand")
	local handPoint = hand and hand:FindFirstChild("RightGripAttachment")
	if hand == nil or handPoint == nil or not handPoint:IsA("Attachment") then
		return
	end
	local part = build(stack.id)
	if part == nil then
		return
	end
	local grip = part:FindFirstChild(Assets.HELD_POINTS.grip) :: Attachment
	local joint = Instance.new("RigidConstraint")
	joint.Attachment0 = handPoint
	joint.Attachment1 = grip
	joint.Parent = part
	part.CFrame = handPoint.WorldCFrame * grip.CFrame:Inverse()
	part.Parent = character
end

local function watch(player: Player, character: Model)
	local function update()
		refresh(player, character)
	end
	character:GetAttributeChangedSignal(Attributes.Held):Connect(update)
	character:GetAttributeChangedSignal(Attributes.HeldItem):Connect(update)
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
end

return HeldVisualService
