--!strict
-- Dựng model của một món cho code dùng (hợp đồng Contracts/Assets, phiếu docs/demos/GD1.7-dua-model-vao-game.md).
-- Chạy được ở server và client.
--   * `spawn(id)`: bản sao model thật trong ReplicatedStorage.Models khi ModelService đã nạp xong; chưa có thì khối
--     xám đúng cỡ danh mục, đúng tên mảnh và tên điểm gắn. Code gọi không cần biết model thật hay xám.
--   * `spawnForItem(def)`: như trên theo ItemDef; món chưa có model nguồn (đèn pin, mũ đèn) nhận khối xám dự phòng.
--   * `attach(model, character, target?)`: hàn lên nhân vật R15. Đồ cầm tay: điểm Grip vào RightGripAttachment
--     (hoặc `target`, ví dụ BackWeapon1Attachment). Đồ mặc: từng mảnh vào điểm thân cùng tên (giáp vai chạy theo tay).
--   * `onReady(id, fn)`: báo khi model thật của mã đó vừa nạp xong, để code đang hiện khối xám thay bằng model thật.
-- Mọi model trả về: Model tên = mã model, mỗi mảnh là một BasePart tên = tên mảnh, điểm gắn là Attachment trong mảnh.
-- Thuộc tính trên Model: ModelId (mã), ModelReal (true khi là model thật). Các mảnh không va chạm, không nặng.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(script.Parent.Parent.Contracts.Assets)
local Types = require(script.Parent.Parent.Contracts.Types)
local Catalog = require(script.Parent.Catalog)
local Guns = require(script.Parent.Parent.Config.Guns)
local GunLoadout = require(script.Parent.GunLoadout)
local GunModels = require(script.Parent.GunModels)
local Icons = require(script.Parent.Icons)
local Shape = require(script.Parent.Shape)

type ModelEntry = Assets.ModelEntry
type Vec3 = Assets.Vec3

local Spawner = {}

local GREY = Color3.fromRGB(163, 162, 165)
local INNER_WELD = "ModelInnerWeld"
local ATTACH_WELD = "ModelAttachWeld"
local GUN_GRIP = "GunGrip"

local function vector(v: Vec3): Vector3
	return Vector3.new(v[1], v[2], v[3])
end

-- CFrame của một điểm gắn trong mảnh: vị trí stud, góc độ như thuộc tính Orientation của Roblox.
function Spawner.pointCFrame(point: Assets.ModelPoint): CFrame
	local rot = point.rot
	return CFrame.new(vector(point.pos)) * CFrame.fromOrientation(math.rad(rot[1]), math.rad(rot[2]), math.rad(rot[3]))
end

-- Đặt thuộc tính chung cho một mảnh: không va chạm, không nặng, không neo (hàn vào nhân vật hay vào mảnh chính).
function Spawner.preparePart(part: BasePart)
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CastShadow = true
end

-- Thêm điểm gắn theo danh mục vào các mảnh, và hàn các mảnh vào mảnh đầu (bỏ khi gắn lên người).
function Spawner.finish(model: Model, entry: ModelEntry, real: boolean)
	local function mount(name: string, point: Assets.ModelPoint)
		local part = model:FindFirstChild(point.piece)
		if part and part:IsA("BasePart") then
			local existing = part:FindFirstChild(name)
			if existing then
				existing:Destroy()
			end
			local attachment = Instance.new("Attachment")
			attachment.Name = name
			attachment.CFrame = Spawner.pointCFrame(point)
			attachment.Parent = part
		end
	end
	if entry.kind == "worn" then
		for _, piece in entry.pieces do
			local point = Shape.wornPoint(entry, piece, Catalog.centers[entry.id])
			if point and piece.bodyPoint then
				mount(piece.bodyPoint, point)
			end
		end
	else
		for name, point in entry.points do
			mount(name, point)
		end
	end
	local primary = model:FindFirstChild(entry.pieces[1].name)
	if primary and primary:IsA("BasePart") then
		model.PrimaryPart = primary
		for i = 2, #entry.pieces do
			local part = model:FindFirstChild(entry.pieces[i].name)
			if part and part:IsA("BasePart") then
				local weld = Instance.new("WeldConstraint")
				weld.Name = INNER_WELD
				weld.Part0 = primary
				weld.Part1 = part
				weld.Parent = part
			end
		end
	end
	model:SetAttribute("ModelId", entry.id)
	model:SetAttribute("ModelReal", real)
end

-- Khối xám đúng cỡ và bố cục danh mục.
function Spawner.grey(entry: ModelEntry): Model
	local model = Instance.new("Model")
	model.Name = entry.id
	for _, piece in Shape.layout(entry, Catalog.centers[entry.id]) do
		local part = Instance.new("Part")
		part.Name = piece.name
		part.Size = vector(piece.size)
		part.CFrame = CFrame.new(vector(piece.center))
		part.Color = GREY
		part.Material = Enum.Material.SmoothPlastic
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		Spawner.preparePart(part)
		part.Parent = model
	end
	Spawner.finish(model, entry, false)
	return model
end

local function folder(): Instance?
	return ReplicatedStorage:FindFirstChild(Assets.FOLDER)
end

-- Mục danh mục của một mã model (nil khi danh mục chưa có).
function Spawner.entry(id: string): ModelEntry?
	return Catalog.byId[id]
end

-- Model thật của mã đó đã nạp xong chưa.
function Spawner.isReady(id: string): boolean
	if string.sub(id, 1, #GunModels.PREFIX) == GunModels.PREFIX then
		return GunModels.ready(string.sub(id, #GunModels.PREFIX + 1))
	end
	local models = folder()
	local template = models and models:FindFirstChild(id)
	return template ~= nil and template:IsA("Model") and template:GetAttribute("ModelReal") == true
end

function Spawner.isReal(model: Model): boolean
	return model:GetAttribute("ModelReal") == true
end

local function build(entry: ModelEntry): Model
	local models = folder()
	local template = models and models:FindFirstChild(entry.id)
	if template and template:IsA("Model") and template:GetAttribute("ModelReal") == true then
		return template:Clone()
	end
	return Spawner.grey(entry)
end

-- Model của một mã model; nil khi danh mục không có mã đó.
function Spawner.spawn(id: string): Model?
	local entry = Catalog.byId[id]
	if entry == nil then
		return nil
	end
	return build(entry)
end

-- Mã model thật của một món: súng có model tháo lắp thì là mã đó (Models/GunModels), không thì `def.model`.
function Spawner.modelIdFor(def: Types.ItemDef): string?
	local gun = Guns.byItem[def.id]
	return if gun then GunModels.modelId(gun) else def.model
end

-- Model của một món: súng tháo lắp (Config/Guns.byItem, hay `gun` khi bên gọi chỉ định khẩu khác), theo `def.model`, hoặc khối xám dự phòng theo nhóm món. nil khi nhóm món không có model
-- (đạn, đồ vặt).
function Spawner.spawnForItem(def: Types.ItemDef, gun: string?, loadout: GunLoadout.Loadout?): Model?
	local chosen = gun or Guns.byItem[def.id]
	if chosen then
		local built = GunModels.build(chosen, loadout)
		if built then
			return built
		end
		-- Mẫu súng chưa nạp xong: tạm dùng model cũ, mang mã của khẩu mới để bên gọi chờ bằng onReady.
		local entry, fallback = Shape.entryFor(def, Catalog.byId)
		local stand = if entry then (if fallback then Spawner.grey(entry) else build(entry)) else nil
		if stand then
			stand:SetAttribute("ModelId", GunModels.modelId(chosen))
			stand:SetAttribute("ModelReal", false)
		end
		return stand
	end
	local entry, fallback = Shape.entryFor(def, Catalog.byId)
	if entry == nil then
		return nil
	end
	if fallback then
		return Spawner.grey(entry)
	end
	return build(entry)
end

-- Ảnh icon cho ô đồ ("rbxassetid://..."), nil khi chưa có.
function Spawner.icon(id: string): string?
	local entry = Catalog.byId[id]
	if entry and entry.iconId then
		return `rbxassetid://{entry.iconId}`
	end
	-- Món chưa có model (túi ngực, đạn, đồ thu nhặt): icon riêng (Models/Icons, bản vẽ GĐ2.6-5a).
	return Icons.image(id)
end

local function findAttachment(character: Model, partName: string?, name: string): Attachment?
	if partName then
		local part = character:FindFirstChild(partName)
		local found = part and part:FindFirstChild(name)
		if found and found:IsA("Attachment") then
			return found
		end
	end
	for _, item in character:GetDescendants() do
		if
			item:IsA("Attachment")
			and item.Name == name
			and item.Parent
			and item.Parent:IsA("BasePart")
			and item.Parent.Parent == character
		then
			return item
		end
	end
	return nil
end

local function weld(target: Attachment, point: Attachment)
	local part0 = target.Parent :: BasePart
	local part1 = point.Parent :: BasePart
	local joint = Instance.new("Weld")
	joint.Name = ATTACH_WELD
	joint.Part0 = part0
	joint.Part1 = part1
	joint.C0 = target.CFrame
	joint.C1 = point.CFrame
	joint.Parent = part1
end

-- Gắn model lên nhân vật R15. Đồ cầm tay: điểm Grip vào `target` (mặc định RightGripAttachment trong RightHand).
-- Đồ mặc: mỗi mảnh vào điểm thân cùng tên trên nhân vật. Model chưa có cha thì đặt vào nhân vật.
-- Trả false khi thiếu điểm (model vẫn được gắn các mảnh còn lại).
function Spawner.attach(model: Model, character: Model, target: string?): boolean
	local id = model:GetAttribute("ModelId")
	local entry = if type(id) == "string" then Catalog.byId[id] else nil
	local kind = if entry
		then entry.kind
		else (if model:FindFirstChild(Assets.HELD_POINTS.grip, true) then "held" else "worn")
	for _, item in model:GetDescendants() do
		if item.Name == INNER_WELD or item.Name == ATTACH_WELD or item.Name == GUN_GRIP then
			item:Destroy()
		end
	end
	local ok = true
	if kind == "held" then
		local name = target or "RightGripAttachment"
		local point = model:FindFirstChild(Assets.HELD_POINTS.grip, true)
		local partName = if name == "RightGripAttachment" then "RightHand" else "UpperTorso"
		local anchor = findAttachment(character, partName, name)
		if not anchor and name == "RightGripAttachment" then
			local arm = character:FindFirstChild("Right Arm")
			if arm and arm:IsA("BasePart") then
				local grip = Instance.new("Attachment")
				grip.Name = name
				grip.CFrame = CFrame.new(0, -arm.Size.Y * 0.38, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
				grip.Parent = arm
				anchor = grip
			end
		end
		if
			point
			and point:IsA("Attachment")
			and anchor
			and model:GetAttribute("Gun")
			and name == "RightGripAttachment"
		then
			-- Súng trên tay: khớp Motor6D để hoạt ảnh trên máy người chơi xoay súng theo tay (GunAnimController).
			local motor = Instance.new("Motor6D")
			motor.Name = GUN_GRIP
			motor.Part0 = anchor.Parent :: BasePart
			motor.Part1 = point.Parent :: BasePart
			motor.C0 = anchor.CFrame
			motor.C1 = point.CFrame
			motor.Parent = point.Parent
		elseif point and point:IsA("Attachment") and anchor then
			weld(anchor, point)
		else
			ok = false
		end
	else
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				local attached = false
				for pointName, bodyPart in Assets.BODY_POINTS do
					local point = part:FindFirstChild(pointName)
					if point and point:IsA("Attachment") then
						local anchor = findAttachment(character, bodyPart, pointName)
						if anchor then
							weld(anchor, point)
							attached = true
						end
						break
					end
				end
				ok = ok and attached
			end
		end
	end
	if model.Parent == nil then
		model.Parent = character
	end
	return ok
end

-- Gọi `fn(id)` khi model thật của `id` vừa nạp xong (đã nạp rồi thì gọi ngay). Trả hàm hủy theo dõi.
function Spawner.onReady(id: string, fn: (string) -> ()): () -> ()
	if Spawner.isReady(id) then
		task.spawn(fn, id)
		return function() end
	end
	local connections: { RBXScriptConnection } = {}
	local done = false
	local function stop()
		done = true
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
	end
	local function watch(models: Instance)
		table.insert(
			connections,
			models.ChildAdded:Connect(function()
				if not done and Spawner.isReady(id) then
					stop()
					fn(id)
				end
			end)
		)
	end
	local models = folder()
	if models then
		watch(models)
	else
		table.insert(
			connections,
			ReplicatedStorage.ChildAdded:Connect(function(child)
				if child.Name == Assets.FOLDER and not done then
					watch(child)
					if Spawner.isReady(id) then
						stop()
						fn(id)
					end
				end
			end)
		)
	end
	return stop
end

return Spawner
