--!strict
-- Khẩu súng tháo lắp trước camera khi ngắm góc nhìn thứ nhất: mắt đặt đúng sau kính đang lắp (Models/GunSights), kính
-- thay bằng bản có lòng ống rỗng nhìn xuyên được (mẫu gun_kinh_ngam), mảnh nhỏ phía trước chắn lòng kính thì ẩn.
-- Không lắp kính thì nhìn qua thước ngắm (điểm AimPoint). Đặt theo camera mỗi khung, mọi mảnh neo cứng.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GunClip = require(ReplicatedStorage.Shared.Models.GunClip)
local GunLoadout = require(ReplicatedStorage.Shared.Models.GunLoadout)
local GunModels = require(ReplicatedStorage.Shared.Models.GunModels)
local GunSights = require(ReplicatedStorage.Shared.Models.GunSights) :: any
local Guns = require(ReplicatedStorage.Shared.Config.Guns)
local GunMotion = require(script.Parent.GunMotion)

type Item = { name: string, part: BasePart, where: CFrame, shown: number }
export type View = {
	gun: GunMotion.Gun,
	model: Model,
	items: { Item },
	rest: { [string]: CFrame },
	eye: CFrame, -- mắt trong hệ súng
	fov: number,
	lens: number,
	reticle: string?,
	muzzle: Vector3, -- trong hệ súng
	eject: Vector3,
	at: CFrame, -- chỗ khẩu súng ở khung vừa rồi
}

local GunAimView = {}

-- Tên góc ngắm của kính đang lắp; `far`: nấc xa của kính hai nấc. nil là ngắm bằng thước.
local function sightOf(loadout: GunLoadout.Loadout, far: boolean): (string?, string?)
	for _, slot in { "hong", "kinh" } do
		local option = loadout[slot]
		if option and GunSights.sights[option] then
			local second = option .. "_xa"
			return slot, if far and GunSights.sights[second] then second else option
		end
	end
	return nil, nil
end

function GunAimView.hasTwoStages(loadout: GunLoadout.Loadout): boolean
	local _, sight = sightOf(loadout, true)
	return sight ~= nil and string.sub(sight, -3) == "_xa"
end

local function vector(v: { number }, scale: number): Vector3
	return Vector3.new(v[1], v[2], v[3]) * scale
end

function GunAimView.new(source: Model, far: boolean): View?
	local gun = GunMotion.new(source)
	if gun == nil or GunModels.template(GunModels.SIGHTS) == nil then
		return nil
	end
	local parts, scale = gun.parts, gun.library.scale
	local slot, sight = sightOf(gun.loadout, far)
	local rest, hidden = GunModels.rest(gun.id, gun.loadout)
	local blocked: { [string]: boolean } = {}
	for _, name in ((if sight then parts.block[sight] else nil) or {}) :: { string } do
		blocked[name] = true
	end
	local model = Instance.new("Model")
	model.Name = "AimView"
	local items: { Item } = {}
	local function add(item: GunLoadout.Placed, piece: BasePart, where: CFrame)
		piece.Anchored = true
		piece.CastShadow = false
		piece.Parent = model
		table.insert(items, { name = item.name, part = piece, where = where, shown = if item.glass then 0.8 else 0 })
	end
	local optic = if slot then `{slot}_{gun.loadout[slot]}` else nil
	for _, item in gun.placed do
		local isOptic = optic ~= nil and (item.name == optic or string.sub(item.name, 1, #optic + 1) == optic .. "_")
		if isOptic or blocked[item.name] or hidden[item.name] then
			continue
		end
		local piece = GunModels.clonePiece(item, gun.id, scale)
		if piece then
			add(item, piece, GunModels.placement(item, scale) * piece.CFrame.Rotation)
		end
	end

	local eye: CFrame
	local fov, lens, reticle = Guns.ironFov, 0, nil :: string?
	if slot and sight then
		local info = GunSights.sights[sight]
		local mount = GunLoadout.mount(parts, gun.loadout, slot)
		local seat = GunModels.toCFrame(mount, scale)
		local template = GunModels.template(GunModels.SIGHTS) :: Model
		for key, mesh in GunSights.meshes do
			local from = template:FindFirstChild(key)
			if (key == sight or mesh.owner == sight) and from and from:IsA("MeshPart") then
				local piece = from:Clone()
				piece.Size = from.Size * scale
				piece.CanCollide, piece.CanQuery, piece.CanTouch = false, false, false
				local item: GunLoadout.Placed = {
					name = key,
					mesh = key,
					shared = true,
					at = mount,
					scale = 1,
					glass = false,
					info = mesh,
				}
				add(item, piece, seat * CFrame.new(vector(mesh.center, scale)) * from.CFrame.Rotation)
			end
		end
		eye = seat * CFrame.new(vector(info.eye, scale))
		fov, lens, reticle = info.fov, info.lens, info.reticle
	else
		eye = CFrame.new(vector(parts.points.AimPoint, scale) + Vector3.new(0, 0, Guns.ironEye * scale))
	end
	local placed = {}
	for _, item in gun.placed do
		table.insert(placed, item)
	end
	return {
		gun = gun,
		model = model,
		items = items,
		rest = rest,
		eye = eye,
		fov = fov,
		lens = lens,
		reticle = reticle,
		muzzle = vector(GunLoadout.muzzle(parts, placed), scale),
		eject = vector(parts.points.EjectPoint or parts.points.Grip, scale),
		at = CFrame.identity,
	}
end

-- `camera`: CFrame camera; `raised`: 0 mới đưa lên, 1 đã vào tầm ngắm; `kick`: 0..1 độ giật còn lại;
-- `shot`, `elapsed`: phát bắn gần nhất, để khóa nòng chạy.
function GunAimView.place(
	view: View,
	camera: CFrame,
	raised: number,
	rise: number,
	kick: number,
	shot: number,
	elapsed: number,
	pump: boolean?
)
	local config = Guns.aimKick
	local at = camera
		* CFrame.new(0, -rise * (1 - raised), config.back * kick)
		* CFrame.Angles(math.rad(config.up) * kick, 0, 0)
		* view.eye:Inverse()
	view.at = at
	local moved, hidden = view.rest, nil :: { [string]: boolean }?
	if shot > 0 then
		local clips = view.gun.library.clips
		local clip = if pump and clips.firePump then clips.firePump else clips.fire
		moved, hidden = GunMotion.pose(view.gun, clip, GunClip.actionFrame(clip, shot, elapsed))
	end
	for _, item in view.items do
		item.part.CFrame = at * (moved[item.name] or CFrame.identity) * item.where
		if hidden then
			item.part.Transparency = if hidden[item.name] then 1 else item.shown
		end
	end
end

return GunAimView
