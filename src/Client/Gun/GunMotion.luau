--!strict
-- Bộ phận của súng chạy theo hoạt ảnh: khóa nòng, băng đạn, cò, nắp... cùng vật rời (băng cũ rơi, viên đạn trên tay).
-- Dùng cho cả khẩu trên tay nhân vật (đổi Transform của Motor6D) và khẩu trước camera (đọc `pose`).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GunClip = require(ReplicatedStorage.Shared.Models.GunClip)
local GunLoadout = require(ReplicatedStorage.Shared.Models.GunLoadout)
local GunModels = require(ReplicatedStorage.Shared.Models.GunModels)

type Piece = { part: BasePart, motor: Motor6D, shown: number }
type Loose = { instance: BasePart, where: CFrame }
export type Gun = {
	id: string,
	model: Model,
	parts: GunLoadout.Parts,
	library: GunClip.Library,
	loadout: GunLoadout.Loadout,
	placed: { [string]: GunLoadout.Placed },
	pieces: { [string]: Piece },
	touched: { [string]: boolean }, -- mảnh đang lệch khỏi thế nghỉ hay đang ẩn
	loose: { [any]: Loose },
	names: { [string]: string | false },
}

local GunMotion = {}

function GunMotion.new(model: Model): Gun?
	local id = model:GetAttribute("Gun")
	if type(id) ~= "string" then
		return nil
	end
	local parts = GunModels.parts(id)
	local loadout = GunLoadout.decode(parts, model:GetAttribute("Loadout"))
	local pieces: { [string]: Piece } = {}
	for _, item in model:GetChildren() do
		local motor = item:FindFirstChild("GunPart")
		if item:IsA("BasePart") and motor and motor:IsA("Motor6D") then
			pieces[item.Name] = { part = item, motor = motor, shown = tonumber(item:GetAttribute("Shown")) or 0 }
		end
	end
	local placed = {}
	for _, item in GunModels.placed(id, loadout) do
		placed[item.name] = item
	end
	return {
		id = id,
		model = model,
		parts = parts,
		library = GunModels.library(id),
		loadout = loadout,
		placed = placed,
		pieces = pieces,
		touched = {},
		loose = {},
		names = {},
	}
end

-- Tên mảnh đang lắp ứng với tên trong hoạt ảnh.
function GunMotion.nameOf(gun: Gun, name: string): string?
	local known = gun.names[name]
	if known == nil then
		known = GunLoadout.actual(gun.parts, gun.loadout, name) or false
		gun.names[name] = known :: string | false
	end
	return if known then known :: string else nil
end

-- Vị trí mọi bộ phận động ở khung này, trong hệ súng (stud), và các mảnh đang ẩn.
function GunMotion.pose(gun: Gun, clip: GunClip.Clip, frame: number): ({ [string]: CFrame }, { [string]: boolean })
	local moved: { [string]: CFrame } = {}
	local hidden: { [string]: boolean } = {}
	for _, track in clip.parts do
		local name = GunMotion.nameOf(gun, track[1])
		if name then
			moved[name] = GunModels.poseCFrame(GunClip.sample(gun.library, track, frame), gun.library.scale)
		end
	end
	for _, entry in clip.hidden do
		if GunClip.isHidden(entry, frame) then
			local name = GunMotion.nameOf(gun, entry[1])
			if name then
				hidden[name] = true
			end
		end
	end
	return moved, hidden
end

local function makeLoose(gun: Gun, what: any): Loose?
	if type(what) == "string" then
		local name = GunMotion.nameOf(gun, what)
		local item = if name then gun.placed[name] else nil
		local piece = if item then GunModels.clonePiece(item, gun.id, gun.library.scale) else nil
		if item == nil or piece == nil then
			return nil
		end
		local center, scale = item.info.center, item.scale * gun.library.scale
		-- Rãnh của vật rời đã gồm chỗ lắp của mảnh, chỉ còn tâm lưới.
		local where = CFrame.new(center[1] * scale, center[2] * scale, center[3] * scale) * piece.CFrame.Rotation
		return { instance = piece :: BasePart, where = where }
	end
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(what.l, what.r * 2, what.r * 2)
	part.Color = Color3.fromRGB(what.color // 65536, what.color // 256 % 256, what.color % 256)
	part.Material = if what.metal then Enum.Material.Metal else Enum.Material.SmoothPlastic
	return { instance = part :: BasePart, where = CFrame.identity }
end

local function clearLoose(gun: Gun, keep: { [any]: boolean }?)
	for key, item in gun.loose do
		if keep == nil or not keep[key] then
			item.instance:Destroy()
			gun.loose[key] = nil
		end
	end
end

-- Áp một khung lên khẩu trên tay. `clip` nil là về thế nghỉ. `origin`: gốc để đặt vật rời (HumanoidRootPart, đã bù
-- phần hạ người khi ngồi).
function GunMotion.apply(gun: Gun, clip: GunClip.Clip?, frame: number, origin: CFrame, folder: Instance)
	local moved: { [string]: CFrame }, hidden: { [string]: boolean } = {}, {}
	if clip then
		moved, hidden = GunMotion.pose(gun, clip, frame)
	end
	for name in gun.touched do
		local piece = gun.pieces[name]
		if piece and not moved[name] then
			piece.motor.Transform = CFrame.identity
			piece.part.Transparency = if piece.part:GetAttribute("RestHidden") then 1 else piece.shown
		end
	end
	if clip == nil then
		table.clear(gun.touched)
		clearLoose(gun)
		return
	end
	for name, pose in moved do
		local piece = gun.pieces[name]
		if piece then
			piece.motor.Transform = piece.motor.C0:Inverse() * pose
			gun.touched[name] = true
		end
	end
	for _, entry in clip.hidden do
		local name = GunMotion.nameOf(gun, entry[1])
		local piece = if name then gun.pieces[name] else nil
		if name and piece then
			piece.part.Transparency = if hidden[name] then 1 else piece.shown
			gun.touched[name] = true
		end
	end
	local keep: { [any]: boolean } = {}
	for _, prop in clip.props do
		if frame >= prop[2] and frame <= prop[3] + 0.99 then
			local item = gun.loose[prop]
			if item == nil then
				local made = makeLoose(gun, prop[1])
				if made then
					made.instance.Anchored = true
					made.instance.CanCollide = false
					made.instance.CanQuery = false
					made.instance.CanTouch = false
					made.instance.Parent = folder
					gun.loose[prop] = made
					item = made
				end
			end
			if item then
				keep[prop] = true
				local track: GunClip.Track = { "", prop[4], prop[5], prop[6] }
				local pose = GunClip.sample(gun.library, track, frame)
				item.instance.CFrame = origin * GunModels.poseCFrame(pose, 1) * item.where
			end
		end
	end
	clearLoose(gun, keep)
end

function GunMotion.destroy(gun: Gun)
	clearLoose(gun)
end

return GunMotion
