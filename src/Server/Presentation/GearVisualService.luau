--!strict
-- Đồ hiện trên người (phiếu docs/demos/GD1.5-phan-con-lai.md; D-019, D-026, D-068).
--   * Người chơi: giáp thân, vật đội đầu, balo và súng không cầm trên tay (đeo sau lưng); dao không hiện khi cất.
--     Dựng lại khi túi đồ đổi (InventoryService.onChanged) hoặc món đang cầm đổi (thuộc tính Held).
--   * Lính: giáp thân và giáp đầu đang mặc thật (CombatService.wornStack), vì mỗi người lính mặc một bộ khác nhau (D-104).
--   * Model lấy từ Models/Spawner (luồng đưa model vào game): model thật khi đã nạp, chưa có thì khối xám đúng cỡ;
--     model thật nạp xong thì tự thay.
--   * Hai điểm súng sau lưng (BackWeapon1Attachment, BackWeapon2Attachment, hợp đồng Contracts/Assets) do service
--     này tạo trong UpperTorso và đặt theo từng khẩu (D-215): không balo thì bắt chéo áp lưng (hay áp tấm lưng của
--     giáp), có balo thì kẹp hai bên túi. Súng sau lưng mang đúng phụ kiện đang lắp.
--   * Balo đeo ngoài giáp (D-216): bỏ tấm lưng của giáp, dời túi ra sau và nới quai (Config.packFit).
--   * Model không va chạm, không nặng, tia không trúng (Spawner.preparePart): đạn trúng đúng thân, đầu như cũ.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Contracts.Assets)
local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.GearVisual)
local GearVisual = require(ReplicatedStorage.Shared.View.GearVisual)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local CombatService = require(script.Parent.Parent.Core.CombatService)
local HeldVisualService = require(script.Parent.HeldVisualService)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local PlayerAppearance = require(script.Parent.Parent.Core.PlayerAppearance)

local GearVisualService = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local FOLDER_NAME = "Gear"
local BACK_POINT = "BodyBackAttachment"
-- Tên mảnh trong model: tấm lưng và giáp vai (chỉ bản nặng có) của giáp, túi và quai của balo.
local ARMOR_BACK, ARMOR_SHOULDER = "Lung", "VaiP"
local PACK_BAG, PACK_STRAP = "Tui", "Quai"

type BackGun = {
	weld: Weld,
	at: CFrame,
	pose: GearVisual.Pose,
	box: GearVisual.GunBox,
	shown: { [BasePart]: number }, -- độ trong gốc của từng mảnh
}
type Worn = {
	pieces: { GearVisual.Piece },
	guns: { BackGun },
	folder: Folder,
	stopReady: { () -> () },
}

-- Phụ kiện đang lắp của từng ô súng (khe = lựa chọn).
type Looks = { [string]: { [string]: string } }

local worn: { [Model]: Worn } = {}

-- Điểm gắn ứng với từng chỗ sau lưng, và ô súng của nó.
local BACK_POINTS: { { anchor: string, slot: string, name: string } } = {
	{ anchor = "back_gun_1", slot = "gun1", name = Assets.BACK_WEAPON_POINTS.gun1 },
	{ anchor = "back_gun_2", slot = "gun2", name = Assets.BACK_WEAPON_POINTS.gun2 },
}

local function backTarget(anchor: string): string?
	for _, entry in BACK_POINTS do
		if entry.anchor == anchor then
			return entry.name
		end
	end
	return nil
end

local function upperTorso(character: Model): BasePart?
	local part = character:FindFirstChild("UpperTorso")
	return if part and part:IsA("BasePart") then part else nil
end

-- Điểm súng sau lưng trong UpperTorso (tạo khi chưa có).
local function backAttachment(torso: BasePart, name: string): Attachment
	local existing = torso:FindFirstChild(name)
	if existing and existing:IsA("Attachment") then
		return existing
	end
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Parent = torso
	return attachment
end

local function clear(character: Model)
	local entry = worn[character]
	if entry == nil then
		return
	end
	for _, stop in entry.stopReady do
		stop()
	end
	entry.folder:Destroy()
	worn[character] = nil
end

-- Dựng model của một món, chưa gắn lên người (nil khi món không có model).
local function make(character: Model, piece: GearVisual.Piece, look: { [string]: string }?): Model?
	local def = Items.byId[piece.item]
	local model = if def then Spawner.spawnForItem(def, nil, look) else nil
	if model == nil then
		return nil
	end
	model:SetAttribute("GearSlot", piece.slot)
	if character:GetAttribute("EnemyId") ~= nil and (piece.slot == "head" or piece.slot == "armor") then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local scale = humanoid
			and humanoid:FindFirstChild(if piece.slot == "head" then "HeadScale" else "BodyWidthScale")
		if scale and scale:IsA("NumberValue") and scale.Value > 0 then
			model:ScaleTo(scale.Value)
		end
	end
	return model
end

local function put(character: Model, folder: Folder, piece: GearVisual.Piece, model: Model)
	model.Parent = folder
	if not Spawner.attach(model, character, backTarget(piece.anchor)) then
		model:Destroy()
		Log.warn(`Đồ trên người: thiếu điểm gắn cho {piece.item} ({piece.anchor}) trên {character.Name}`)
	end
end

local function childPart(model: Model?, name: string): BasePart?
	local part = model and model:FindFirstChild(name)
	return if part and part:IsA("BasePart") then part else nil
end

-- Tâm của một mảnh gắn vào lưng, tính trong UpperTorso. Đọc theo điểm gắn nên không phụ thuộc mối hàn đã kéo mảnh
-- về chỗ hay chưa.
local function onBack(part: BasePart, bare: Vector3): Vector3
	local point = part:FindFirstChild(BACK_POINT)
	return if point and point:IsA("Attachment") then bare - point.Position else bare
end

-- Balo đeo ngoài giáp: dời túi ra sau, nới quai quanh giữa thân.
local function fitPack(pack: Model, fit: GearVisual.PackFit, bare: Vector3)
	local bag, strap = childPart(pack, PACK_BAG), childPart(pack, PACK_STRAP)
	local bagPoint = bag and bag:FindFirstChild(BACK_POINT)
	if bagPoint and bagPoint:IsA("Attachment") then
		bagPoint.Position -= Vector3.new(0, 0, fit.back)
	end
	local strapPoint = strap and strap:FindFirstChild(BACK_POINT)
	if strap and strapPoint and strapPoint:IsA("Attachment") then
		local grow = Vector3.new(fit.strap[1], fit.strap[2], fit.strap[3])
		local waist = Vector3.new(0, bare.Y, 0) -- giữa thân, gốc của model balo
		local center = bare - strapPoint.Position
		strap.Size *= grow
		strapPoint.Position = bare - (waist + (center - waist) * grow)
	end
end

-- Hộp bao từng bộ phận của súng trong hệ tọa độ điểm Grip.
local function gunBox(model: Model): GearVisual.GunBox?
	local grip = model:FindFirstChild(Assets.HELD_POINTS.grip, true)
	if not (grip and grip:IsA("Attachment")) then
		return nil
	end
	local parts = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			local at, half = grip.WorldCFrame:ToObjectSpace(part.CFrame), part.Size / 2
			local right, up, look = at.RightVector, at.UpVector, at.LookVector
			local reach = Vector3.new(
				math.abs(right.X) * half.X + math.abs(up.X) * half.Y + math.abs(look.X) * half.Z,
				math.abs(right.Y) * half.X + math.abs(up.Y) * half.Y + math.abs(look.Y) * half.Z,
				math.abs(right.Z) * half.X + math.abs(up.Z) * half.Y + math.abs(look.Z) * half.Z
			)
			local low, high = at.Position - reach, at.Position + reach
			table.insert(parts, { low = { low.X, low.Y, low.Z }, high = { high.X, high.Y, high.Z } })
		end
	end
	return GearVisual.gunBox(parts, Config.backGun.longPart)
end

local function poseCFrame(pose: GearVisual.Pose): CFrame
	local function vector(v: { number }): Vector3
		return Vector3.new(v[1], v[2], v[3])
	end
	return CFrame.fromMatrix(vector(pose.pos), vector(pose.right), vector(pose.up), vector(pose.back))
end

-- Mối hàn giữ súng vào điểm sau lưng (Spawner.attach).
local function backWeld(model: Model, torso: BasePart): Weld?
	for _, item in model:GetDescendants() do
		if item:IsA("Weld") and item.Part0 == torso then
			return item
		end
	end
	return nil
end

-- Ngồi xổm thì nâng súng sau lưng lên để nòng không cắm đất. Ngồi ghế thì ẩn súng, không thì súng xuyên tựa ghế
-- (TẠM, 02/01/2027). Đứng dậy thì trả về.
local function settle(character: Model)
	local entry = worn[character]
	if entry == nil then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rule = Config.backGun
	local seated = humanoid ~= nil and humanoid.Sit
	local drop = if character:GetAttribute(Attributes.Crouching) == true then rule.crouch else 0
	for _, gun in entry.guns do
		local lift = if drop > 0 then GearVisual.lift(rule, gun.pose, gun.box, drop) else 0
		gun.weld.C0 = gun.at + Vector3.new(0, lift, 0)
		for part, transparency in gun.shown do
			part.Transparency = if seated then 1 else transparency
		end
	end
end

local function build(character: Model, pieces: { GearVisual.Piece }, looks: Looks)
	clear(character)
	local torso = upperTorso(character)
	if #pieces == 0 or torso == nil then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	local entry: Worn = { pieces = pieces, guns = {}, folder = folder, stopReady = {} }
	worn[character] = entry
	local point = torso:FindFirstChild(BACK_POINT)
	local bare = if point and point:IsA("Attachment") then point.Position else Vector3.new(0, 0, torso.Size.Z / 2)

	local models: { [string]: Model } = {}
	for _, piece in pieces do
		local model = make(character, piece, looks[piece.slot])
		if model then
			models[piece.slot] = model
		end
	end
	local armor: Model?, pack: Model? = models.armor, models.backpack
	local surface = bare.Z
	if pack then
		if armor then
			local fit = if armor:FindFirstChild(ARMOR_SHOULDER) then Config.packFit.heavy else Config.packFit.light
			local plate = armor:FindFirstChild(ARMOR_BACK)
			if plate then
				plate:Destroy()
			end
			fitPack(pack, fit, bare)
			surface += fit.back
		end
	else
		local plate = childPart(armor, ARMOR_BACK)
		if plate then
			surface = onBack(plate, bare).Z + plate.Size.Z / 2
		end
	end

	-- Chỉ công bố sau khi hàn xong.
	local bag = childPart(pack, PACK_BAG)
	for _, piece in pieces do
		local model = models[piece.slot]
		local target = backTarget(piece.anchor)
		local gun: { at: CFrame, pose: GearVisual.Pose, box: GearVisual.GunBox }? = nil
		if model and target then
			local side = if piece.anchor == "back_gun_1" then 1 else -1
			local box = gunBox(model)
			if box then
				local pose
				if bag then
					local edge = side * onBack(bag, bare).X + bag.Size.X / 2
					pose = GearVisual.beside(Config.backGun, box, side, edge, surface)
				else
					pose = GearVisual.across(Config.backGun, box, side, surface)
					surface += GearVisual.stacked(Config.backGun, box)
				end
				local at = poseCFrame(pose)
				backAttachment(torso, target).CFrame = at
				gun = { at = at, pose = pose, box = box }
			end
		end
		if model then
			put(character, folder, piece, model)
			local weld = if gun then backWeld(model, torso) else nil
			if gun and weld then
				local shown: { [BasePart]: number } = {}
				for _, part in model:GetDescendants() do
					if part:IsA("BasePart") then
						shown[part] = part.Transparency
					end
				end
				table.insert(entry.guns, { weld = weld, at = gun.at, pose = gun.pose, box = gun.box, shown = shown })
			end
		end
	end
	settle(character)
	folder.Parent = character

	-- Model thật nạp xong sau khi đã hiện khối xám: dựng lại một lần.
	for _, piece in pieces do
		local def = Items.byId[piece.item]
		local modelId = def and Spawner.modelIdFor(def)
		if modelId and not Spawner.isReady(modelId) then
			table.insert(
				entry.stopReady,
				Spawner.onReady(modelId, function()
					if worn[character] == entry then
						build(character, pieces, looks)
					end
				end)
			)
		end
	end
end

local function refresh(character: Model, pieces: { GearVisual.Piece }, looks: Looks)
	local entry = worn[character]
	if entry and GearVisual.same(entry.pieces, pieces) then
		return
	end
	if entry == nil and #pieces == 0 then
		return
	end
	build(character, pieces, looks)
end

-- Người chơi: đọc ô trang bị và món đang cầm.
local ready: { [Model]: boolean } = {}
local function refreshPlayer(player: Player)
	local character = player.Character
	if character == nil or character.Parent == nil or not ready[character] then
		return
	end
	local inv = InventoryService.get(player)
	local equipment: { [string]: string } = {}
	local looks: Looks = {}
	local lookKeys: { [string]: string } = {}
	if inv then
		for slot, stack in inv.equipment do
			equipment[slot] = stack.id
			local def = Items.byId[stack.id]
			local look, key = HeldVisualService.lookOf(if def then def.weapon else nil, stack)
			if look then
				looks[slot] = look
				lookKeys[slot] = key
			end
		end
	end
	PlayerAppearance.hair(character, equipment.head ~= nil, equipment.armor ~= nil)
	local held = character:GetAttribute(Attributes.Held)
	refresh(character, GearVisual.plan(equipment, if type(held) == "string" then held else nil, lookKeys), looks)
end

local function onCharacter(player: Player, character: Model)
	if ready[character] ~= nil then
		return
	end
	ready[character] = false
	character:GetAttributeChangedSignal(Attributes.Held):Connect(function()
		refreshPlayer(player)
	end)
	character:GetAttributeChangedSignal(Attributes.Crouching):Connect(function()
		settle(character)
	end)
	task.spawn(function()
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid and humanoid:IsA("Humanoid") then
			humanoid:GetPropertyChangedSignal("Sit"):Connect(function()
				settle(character)
			end)
			settle(character)
		end
	end)
	-- CharacterAdded có thể đến trước các khớp và tóc. Thử lại khi mảnh còn thiếu tới.
	local function sync()
		if player.Character ~= character or not character.Parent then
			return
		end
		for point, bone in Assets.BODY_POINTS do
			local part = character:FindFirstChild(bone)
			if not part or not part:FindFirstChild(point) then
				return
			end
		end
		ready[character] = true
		refreshPlayer(player)
	end
	-- CharacterAdded cũng có thể đến khi đã đủ khớp nhưng nhân vật chưa vào Workspace.
	character.AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			ready[character] = nil
			clear(character)
		elseif not ready[character] then
			sync()
		end
	end)
	character.DescendantAdded:Connect(function(item)
		if
			item:IsA("Accessory")
			or item.Name == "HairAttachment"
			or (item.Name == "Handle" and item.Parent and item.Parent:IsA("Accessory"))
			or (not ready[character] and (Assets.BODY_POINTS[item.Name] or item:IsA("BasePart")))
		then
			task.defer(sync)
		end
	end)
	sync()
end

-- Lính: giáp đang mặc thật (mỗi người lính bốc một bộ lúc sinh ra, D-104). Lính cầm súng trên tay nên không có súng sau lưng.
local function onEnemy(model: Model)
	local equipment: { [string]: string } = {}
	local armor = CombatService.wornStack(model, "body")
	if armor then
		equipment.armor = armor.id
	end
	local helmet = CombatService.wornStack(model, "head")
	if helmet then
		equipment.head = helmet.id
	end
	refresh(model, GearVisual.plan(equipment, nil), {})
	model.AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			clear(model)
		end
	end)
end

function GearVisualService:Start()
	local function watchPlayer(player: Player)
		player.CharacterAdded:Connect(function(character)
			onCharacter(player, character)
		end)
		if player.Character then
			task.spawn(onCharacter, player, player.Character)
		end
	end
	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	InventoryService.onChanged(refreshPlayer)

	-- Kẻ địch do EnemyService dựng đều có tag VisionTarget và thuộc tính EnemyId trước khi vào workspace.
	CollectionService:GetInstanceAddedSignal("VisionTarget"):Connect(function(instance: Instance)
		if instance:IsA("Model") and instance:GetAttribute("EnemyId") ~= nil then
			task.defer(onEnemy, instance :: Model)
		end
	end)
	for _, instance in CollectionService:GetTagged("VisionTarget") do
		if instance:IsA("Model") and instance:GetAttribute("EnemyId") ~= nil then
			task.spawn(onEnemy, instance :: Model)
		end
	end
end

return GearVisualService
