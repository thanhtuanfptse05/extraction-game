--!strict
-- Bộ phận của súng chạy theo hoạt ảnh: khóa nòng, băng đạn, cò, nắp... cùng vật rời (băng cũ rơi, viên đạn trên tay).
-- Dùng cho cả khẩu trên tay nhân vật (đổi Transform của Motor6D) và khẩu trước camera (đọc `pose`).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GunClip = require(ReplicatedStorage.Shared.Models.GunClip)
local GunLoadout = require(ReplicatedStorage.Shared.Models.GunLoadout)
local GunModels = require(ReplicatedStorage.Shared.Models.GunModels)

type Piece = { part: BasePart, motor: Motor6D, shown: number }
type Loose = { instance: BasePart, where: CFrame, relative: CFrame? }
-- Băng đạn rời đang nằm trên đầu tay trái của người đang khoe súng (chỉ người ngoài thấy).
export type Carry = { torso: BasePart, tip: Vector3, weight: number }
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
	waitUntil: number?, -- còn chờ mảnh tới máy này; nil là đã đủ
}

local GunMotion = {}

local ARRIVE = 10 -- giây tối đa còn tìm mảnh chưa tới

-- Súng vừa đổi trên server tới máy này từng mảnh, trong vài khung hình. Mảnh tới muộn mà bỏ sót thì không ẩn và không
-- cử động được nữa: băng đạn rời hiện cùng lúc với băng còn trong súng.
local function collect(gun: Gun)
	local limit = gun.waitUntil
	if not limit then
		return
	end
	for _, item in gun.model:GetChildren() do
		if item:IsA("BasePart") and not gun.pieces[item.Name] then
			local motor = item:FindFirstChild("GunPart")
			local shown = item:GetAttribute("Shown")
			if motor and motor:IsA("Motor6D") and shown ~= nil then
				gun.pieces[item.Name] = { part = item, motor = motor, shown = tonumber(shown) or 0 }
			end
		end
	end
	for name in gun.placed do
		if not gun.pieces[name] and os.clock() < limit then
			return
		end
	end
	gun.waitUntil = nil
end

function GunMotion.new(model: Model): Gun?
	local id = model:GetAttribute("Gun")
	if type(id) ~= "string" then
		return nil
	end
	local parts = GunModels.parts(id)
	local loadout = GunLoadout.decode(parts, model:GetAttribute("Loadout"))
	local placed = {}
	for _, item in GunModels.placed(id, loadout) do
		placed[item.name] = item
	end
	local gun: Gun = {
		id = id,
		model = model,
		parts = parts,
		library = GunModels.library(id),
		loadout = loadout,
		placed = placed,
		pieces = {},
		touched = {},
		loose = {},
		names = {},
		waitUntil = os.clock() + ARRIVE,
	}
	collect(gun)
	return gun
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
-- Rebuild the authoring rig in nen_hoat_anh.py. Prop tracks are root-relative,
-- but the rendered weapon moves with the player's arm length and shoulder.
local function referenceGun(gun: Gun, clip: GunClip.Clip, frame: number): CFrame
	local lower, upper, weapon = CFrame.identity, CFrame.identity, CFrame.identity
	for _, track in clip.body do
		local name = track[1]
		if name == "LT" or name == "UT" or name == "GN" then
			local pose = GunModels.poseCFrame(GunClip.sample(gun.library, track, frame), 1)
			if name == "LT" then
				lower = pose
			elseif name == "UT" then
				upper = pose
			else
				weapon = pose
			end
		end
	end
	return CFrame.new(0, -0.8, 0) * lower * CFrame.new(0, 0.2, 0) * upper * CFrame.new(1, 1.363, 0) * weapon
end

-- Băng đạn đang rời khỏi súng, nếu có, và rãnh của nó trong hoạt ảnh.
local function looseMagazine(gun: Gun): (Loose?, any)
	local choice = gun.loadout.dan
	if choice then
		for track, item in gun.loose do
			if item.relative and item.instance.Name == "dan_" .. choice then
				return item, track
			end
		end
	end
	return nil, nil
end

-- Keep the palm near the surface of the installed magazine. The clip was
-- authored with a single magazine size. Ease in/out at the two handoffs.
-- Also returns how firmly the hand holds the loose magazine (0 to 1).
function GunMotion.magazineContact(gun: Gun, hand: CFrame, frame: number): (CFrame, number)
	local item, track = looseMagazine(gun)
	local cf = item and item.relative
	if not item or not cf then
		return hand, 0
	end
	local half = item.instance.Size * 0.5
	local point = cf:PointToObjectSpace(hand.Position)
	local delta = cf * point:Max(-half):Min(half) - hand.Position
	local gap = delta.Magnitude
	if gap >= 1 then
		return hand, 0
	end
	local edge = math.min(frame - track[2], track[3] - frame)
	local near = math.clamp((1 - gap) / 0.25, 0, 1)
	local function ease(frames: number): number
		local t = math.clamp(edge / frames, 0, 1)
		return near * t * t * (3 - 2 * t)
	end
	if gap <= 0.15 then
		return hand, ease(10)
	end
	return hand + delta * ((1 - 0.15 / gap) * ease(5)), ease(10)
end

function GunMotion.alignInspect(gun: Gun, main: BasePart, carry: Carry?)
	local shift = Vector3.zero
	local magazine = if carry and carry.weight > 0 then looseMagazine(gun) else nil
	if carry and magazine and magazine.relative then
		-- Đứng trên đầu tay, giữ nguyên hướng của hoạt ảnh.
		local frame = main.CFrame * magazine.relative
		local size = magazine.instance.Size
		local height = math.abs(frame.RightVector.Y) * size.X
			+ math.abs(frame.UpVector.Y) * size.Y
			+ math.abs(frame.LookVector.Y) * size.Z
		local torso = carry.torso.CFrame
		local target = torso * carry.tip + Vector3.new(0, 0.44 + height * 0.45, 0) - torso.LookVector * 0.02
		shift = (target - frame.Position) * carry.weight
	end
	for _, item in gun.loose do
		if item.relative then
			item.instance.CFrame = main.CFrame * item.relative + shift
		end
	end
end

function GunMotion.apply(
	gun: Gun,
	clip: GunClip.Clip?,
	frame: number,
	origin: CFrame,
	folder: Instance,
	inspecting: boolean?
)
	collect(gun)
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
	local reference: CFrame? = nil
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
				local sample = GunModels.poseCFrame(pose, 1)
				if inspecting then
					local base = reference or referenceGun(gun, clip, frame)
					reference = base
					local name = if type(prop[1]) == "string" then GunMotion.nameOf(gun, prop[1]) else nil
					local mounted = if name then gun.pieces[name] else nil
					-- Named tracks move the full mounted piece, including the socket offset.
					local where = if mounted then mounted.motor.C1:Inverse() else item.where
					item.relative = base:ToObjectSpace(sample) * where
				else
					item.relative = nil
					item.instance.CFrame = origin * sample * item.where
				end
			end
		end
	end
	clearLoose(gun, keep)
end

function GunMotion.destroy(gun: Gun)
	-- The same HeldItem can survive an interruption (e.g. a collectible inspect).
	-- Restore mounted parts as well as removing the detached copies.
	GunMotion.apply(gun, nil, 0, CFrame.identity, gun.model)
end

return GunMotion
