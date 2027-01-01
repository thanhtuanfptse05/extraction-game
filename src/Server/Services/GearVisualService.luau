--!strict
-- Đồ hiện trên người (phiếu docs/demos/GD1.5-phan-con-lai.md; D-019, D-026, D-068).
--   * Người chơi: giáp thân, vật đội đầu, balo và súng không cầm trên tay (đeo sau lưng); dao không hiện khi cất.
--     Dựng lại khi túi đồ đổi (InventoryService.onChanged) hoặc món đang cầm đổi (thuộc tính Held).
--   * Lính: giáp thân và giáp đầu đang mặc thật (CombatService.wornStack), vì mỗi người lính mặc một bộ khác nhau (D-104).
--   * Model lấy từ Models/Spawner (luồng đưa model vào game): model thật khi đã nạp, chưa có thì khối xám đúng cỡ;
--     model thật nạp xong thì tự thay.
--   * Hai điểm súng sau lưng (BackWeapon1Attachment, BackWeapon2Attachment, hợp đồng Contracts/Assets) do service
--     này tạo trong UpperTorso, vị trí theo Config/GearVisual, đẩy ra sau theo độ dày balo đang đeo.
--   * Model không va chạm, không nặng, tia không trúng (Spawner.preparePart): đạn trúng đúng thân, đầu như cũ.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Contracts.Assets)
local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.GearVisual)
local GearVisual = require(ReplicatedStorage.Shared.Util.GearVisual)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local CombatService = require(script.Parent.CombatService)
local InventoryService = require(script.Parent.InventoryService)
local PlayerAppearance = require(script.Parent.PlayerAppearance)

local GearVisualService = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local FOLDER_NAME = "Gear"

type Worn = {
	pieces: { GearVisual.Piece },
	folder: Folder,
	stopReady: { () -> () },
}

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

-- Đặt (hay dời) hai điểm súng sau lưng trong UpperTorso. `depth` là độ dày balo đang đeo (0 khi không đeo).
local function placeBackPoints(character: Model, depth: number)
	local torso = upperTorso(character)
	if torso == nil then
		return
	end
	for _, entry in BACK_POINTS do
		local name = entry.name
		local base = Config.backPoints[entry.slot]
		if base then
			local point = GearVisual.backPoint(base, depth)
			local existing = torso:FindFirstChild(name)
			local attachment: Attachment
			if existing and existing:IsA("Attachment") then
				attachment = existing
			else
				attachment = Instance.new("Attachment")
				attachment.Name = name
				attachment.Parent = torso
			end
			-- Nòng súng (-Z của model) chỉ lên trên qua vai, rồi nghiêng trong mặt phẳng lưng.
			attachment.CFrame = CFrame.new(point.x, point.y, point.z)
				* CFrame.Angles(0, 0, math.rad(point.tilt))
				* CFrame.Angles(math.rad(90), 0, 0)
		end
	end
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

-- Dựng một món lên người. Trả model đã gắn (nil khi món không có model).
local function wear(character: Model, folder: Folder, piece: GearVisual.Piece): Model?
	local def = Items.byId[piece.item]
	if def == nil then
		return nil
	end
	local model = Spawner.spawnForItem(def)
	if model == nil then
		return nil
	end
	model:SetAttribute("GearSlot", piece.slot)
	local target = backTarget(piece.anchor)
	if character:GetAttribute("EnemyId") ~= nil and (piece.slot == "head" or piece.slot == "armor") then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local scale = humanoid
			and humanoid:FindFirstChild(if piece.slot == "head" then "HeadScale" else "BodyWidthScale")
		if scale and scale:IsA("NumberValue") and scale.Value > 0 then
			model:ScaleTo(scale.Value)
		end
	end
	model.Parent = folder
	if not Spawner.attach(model, character, target) then
		model:Destroy()
		Log.warn(`Đồ trên người: thiếu điểm gắn cho {piece.item} ({piece.anchor}) trên {character.Name}`)
		return nil
	end
	return model
end

-- Balo nhô ra sau lưng bao nhiêu (stud) để đẩy súng sau lưng ra ngoài balo. Đo khung bao balo đã gắn trong
-- UpperTorso: model balo bọc quanh thân, nên bề dày cả khung bao (GetExtentsSize) lớn hơn phần nhô ra nhiều.
local function backpackDepth(character: Model, model: Model?): number
	local torso = upperTorso(character)
	if model == nil or torso == nil then
		return 0
	end
	local box, size = model:GetBoundingBox()
	local bare = torso:FindFirstChild("BodyBackAttachment")
	local point = model:FindFirstChild("BodyBackAttachment", true)
	local piece = point and point.Parent
	local relative: CFrame
	if bare and bare:IsA("Attachment") and point and point:IsA("Attachment") and piece and piece:IsA("BasePart") then
		-- Theo mối hàn (Spawner.attach): mảnh balo nằm ở anchor * point⁻¹ trong UpperTorso. Không đọc vị trí thế giới
		-- để khỏi phụ thuộc lúc mối hàn đã kéo balo về chỗ hay chưa.
		relative = bare.CFrame * point.CFrame:Inverse() * piece.CFrame:ToObjectSpace(box)
	else
		relative = torso.CFrame:ToObjectSpace(box)
	end
	-- Nửa bề dày theo trục z của UpperTorso, kể cả khi khung bao xoay lệch.
	local halfZ = (
		math.abs(relative.RightVector.Z) * size.X
		+ math.abs(relative.UpVector.Z) * size.Y
		+ math.abs(relative.LookVector.Z) * size.Z
	) / 2
	local bareBack = if bare and bare:IsA("Attachment") then bare.Position.Z else torso.Size.Z / 2
	return GearVisual.packDepth(relative.Position.Z, halfZ, bareBack)
end

local function build(character: Model, pieces: { GearVisual.Piece })
	clear(character)
	if #pieces == 0 then
		placeBackPoints(character, 0)
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	local entry: Worn = { pieces = pieces, folder = folder, stopReady = {} }
	worn[character] = entry
	-- Đặt súng ngoài cả tấm giáp lưng và balo. Chỉ công bố sau khi hàn xong.
	local depth = 0
	for _, piece in pieces do
		if not backTarget(piece.anchor) then
			local model = wear(character, folder, piece)
			if piece.anchor == "back" or piece.anchor == "body" then
				depth = math.max(depth, backpackDepth(character, model))
			end
		end
	end
	placeBackPoints(character, depth)
	for _, piece in pieces do
		if backTarget(piece.anchor) then
			wear(character, folder, piece)
		end
	end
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
						build(character, pieces)
					end
				end)
			)
		end
	end
end

local function refresh(character: Model, pieces: { GearVisual.Piece })
	local entry = worn[character]
	if entry and GearVisual.same(entry.pieces, pieces) then
		return
	end
	if entry == nil and #pieces == 0 then
		placeBackPoints(character, 0)
		return
	end
	build(character, pieces)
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
	if inv then
		for slot, stack in inv.equipment do
			equipment[slot] = stack.id
		end
	end
	PlayerAppearance.hair(character, equipment.head ~= nil, equipment.armor ~= nil)
	local held = character:GetAttribute(Attributes.Held)
	refresh(character, GearVisual.plan(equipment, if type(held) == "string" then held else nil))
end

local function onCharacter(player: Player, character: Model)
	if ready[character] ~= nil then
		return
	end
	ready[character] = false
	character:GetAttributeChangedSignal(Attributes.Held):Connect(function()
		refreshPlayer(player)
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
	refresh(model, GearVisual.plan(equipment, nil))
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
