--!strict
-- Dựng khẩu súng tháo lắp từ các mảnh đã nạp (Models/GunLoadout tính mảnh nào, ở đâu). Chạy ở server và client.
--   * Mẫu của mỗi khẩu là Model `gun_<khẩu>` trong ReplicatedStorage.Models (GunModelService nạp), mỗi MeshPart mang
--     tên khóa lưới, cỡ theo đơn vị model, CFrame chỉ giữ hướng đưa lưới về trục của súng. Bộ dùng chung là `gun_chung`, kính cho góc ngắm là `gun_kinh_ngam`.
--   * Khẩu dựng ra: Part gốc tên Main (trong suốt, ở gốc súng, nòng -Z), mỗi mảnh nối với Main bằng một Motor6D nên
--     hoạt ảnh trên máy người chơi chỉ đổi Transform. Main có các điểm Grip, Support, Muzzle, Eject.
--   * Thuộc tính: Gun (khẩu), Loadout (chuỗi phụ kiện), ModelId, ModelReal như Models/Spawner.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(script.Parent.Parent.Contracts.Assets)
local Guns = require(script.Parent.Parent.Config.Guns)
local GunClip = require(script.Parent.GunClip)
local GunLoadout = require(script.Parent.GunLoadout)

local GunModels = {}

GunModels.PREFIX = "gun_"
GunModels.SHARED = "chung"
GunModels.SIGHTS = "kinh_ngam"
GunModels.ROOT = "Main"

local GLASS = 0.7 -- độ trong của mặt kính

function GunModels.known(gun: any): boolean
	return type(gun) == "string" and table.find(Guns.order, gun) ~= nil
end

function GunModels.parts(gun: string): GunLoadout.Parts
	local module = script.Parent.GunParts:FindFirstChild(gun)
	assert(module, `không có bảng bộ phận của {gun}`)
	return (require :: any)(module)
end

local function sharedParts(): GunLoadout.Shared
	return (require :: any)(script.Parent.GunParts:FindFirstChild(GunModels.SHARED))
end

function GunModels.library(gun: string): GunClip.Library
	local module = script.Parent.GunClips:FindFirstChild(gun)
	assert(module, `không có hoạt ảnh của {gun}`)
	return (require :: any)(module)
end

function GunModels.modelId(gun: string): string
	return GunModels.PREFIX .. gun
end

function GunModels.template(id: string): Model?
	local folder = ReplicatedStorage:FindFirstChild(Assets.FOLDER)
	local model = folder and folder:FindFirstChild(GunModels.modelId(id))
	return if model and model:IsA("Model") and model:GetAttribute("ModelReal") == true then model else nil
end

function GunModels.toCFrame(at: { number }?, scale: number): CFrame
	if at == nil then
		return CFrame.identity
	end
	return CFrame.new(
		at[1] * scale,
		at[2] * scale,
		at[3] * scale,
		at[4],
		at[5],
		at[6],
		at[7],
		at[8],
		at[9],
		at[10],
		at[11],
		at[12]
	)
end

function GunModels.poseCFrame(pose: GunClip.Pose, scale: number): CFrame
	return CFrame.new(pose.x * scale, pose.y * scale, pose.z * scale, pose.qx, pose.qy, pose.qz, pose.qw)
end

-- Chỗ đứng của một mảnh trong hệ súng (stud).
function GunModels.placement(item: GunLoadout.Placed, scale: number): CFrame
	local center = item.info.center
	local size = item.scale * scale
	return GunModels.toCFrame(item.at, scale) * CFrame.new(center[1] * size, center[2] * size, center[3] * size)
end

local function prepare(part: BasePart)
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
end

-- Bản sao một mảnh, đúng cỡ stud. Trả nil khi mẫu thiếu lưới đó.
function GunModels.clonePiece(item: GunLoadout.Placed, gun: string, scale: number): MeshPart?
	local template = GunModels.template(if item.shared then GunModels.SHARED else gun)
	local source = template and template:FindFirstChild(item.mesh)
	if source == nil or not source:IsA("MeshPart") then
		return nil
	end
	local piece = source:Clone()
	piece.Name = item.name
	piece.Size = source.Size * (item.scale * scale)
	piece.CFrame = source.CFrame.Rotation
	prepare(piece)
	if item.glass then
		piece.Transparency = GLASS
		piece.CastShadow = false
	end
	return piece
end

local function point(root: BasePart, name: string, position: Vector3)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Position = position
	attachment.Parent = root
end

-- Tư thế nghỉ của các bộ phận (búa đã lên, nắp bụi đóng...): khung đầu của đoạn bắn.
function GunModels.rest(gun: string, loadout: GunLoadout.Loadout): ({ [string]: CFrame }, { [string]: boolean })
	local parts, library = GunModels.parts(gun), GunModels.library(gun)
	local moved: { [string]: CFrame } = {}
	local hidden: { [string]: boolean } = {}
	local clip = library.clips.fire
	for _, track in clip.parts do
		local name = GunLoadout.actual(parts, loadout, track[1])
		if name then
			moved[name] = GunModels.poseCFrame(GunClip.sample(library, track, 0), library.scale)
		end
	end
	for _, entry in clip.hidden do
		local name = GunLoadout.actual(parts, loadout, entry[1])
		if name and GunClip.isHidden(entry, 0) then
			hidden[name] = true
		end
	end
	return moved, hidden
end

-- Đủ mẫu để dựng khẩu này chưa.
function GunModels.ready(gun: string): boolean
	return GunModels.template(gun) ~= nil and GunModels.template(GunModels.SHARED) ~= nil
end

function GunModels.build(gun: string, wanted: GunLoadout.Loadout?): Model?
	if not GunModels.known(gun) or not GunModels.ready(gun) then
		return nil
	end
	local parts, library = GunModels.parts(gun), GunModels.library(gun)
	local scale = library.scale
	local loadout = GunLoadout.clean(parts, wanted)
	local placed = GunLoadout.place(parts, sharedParts(), loadout)
	local rest, hidden = GunModels.rest(gun, loadout)

	local model = Instance.new("Model")
	model.Name = GunModels.modelId(gun)
	local root = Instance.new("Part")
	root.Name = GunModels.ROOT
	root.Size = Vector3.new(0.2, 0.2, 0.2)
	root.Transparency = 1
	root.CastShadow = false
	prepare(root)
	root.Parent = model
	model.PrimaryPart = root

	for _, item in placed do
		local piece = GunModels.clonePiece(item, gun, scale)
		if piece then
			local where = GunModels.placement(item, scale) * piece.CFrame.Rotation -- hướng lưới do GunModelService chỉnh
			local pose = rest[item.name] or CFrame.identity
			piece.CFrame = root.CFrame * pose * where
			if hidden[item.name] then
				piece:SetAttribute("RestHidden", true)
				piece.Transparency = 1
			end
			-- Độ trong lúc hiện, để hoạt ảnh trả lại sau khi ẩn.
			piece:SetAttribute("Shown", if item.glass then GLASS else 0)
			local motor = Instance.new("Motor6D")
			motor.Name = "GunPart"
			motor.Part0 = root
			motor.Part1 = piece
			motor.C0 = pose
			motor.C1 = where:Inverse()
			motor.Parent = piece
			piece.Parent = model
		end
	end

	local points = parts.points
	local function at(value: GunLoadout.Vec3): Vector3
		return Vector3.new(value[1], value[2], value[3]) * scale
	end
	point(root, Assets.HELD_POINTS.grip, at(points.Grip))
	if points.SupportHand then
		point(root, Assets.HELD_POINTS.support, at(points.SupportHand))
	end
	point(root, Assets.HELD_POINTS.muzzle, at(GunLoadout.muzzle(parts, placed)))
	point(root, "Eject", at(points.EjectPoint or points.Grip))

	model:SetAttribute("Gun", gun)
	model:SetAttribute("Loadout", GunLoadout.encode(parts, loadout))
	model:SetAttribute("ModelId", GunModels.modelId(gun))
	model:SetAttribute("ModelReal", true)
	return model
end

-- Các mảnh đang lắp, để máy người chơi dựng băng đạn rời, góc ngắm.
function GunModels.placed(gun: string, loadout: GunLoadout.Loadout): { GunLoadout.Placed }
	return GunLoadout.place(GunModels.parts(gun), sharedParts(), loadout)
end

return GunModels
