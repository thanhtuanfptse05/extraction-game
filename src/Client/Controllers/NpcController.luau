--!strict
-- Hiện 11 NPC căn cứ (phiếu docs/demos/GD4-npc-can-cu.md): mỗi khối mang NpcId có model trong Config/Npcs thì đặt một
-- bản chép của mẫu `npc_<mã>` (NpcModelService nạp) đứng dưới khối, quay mặt theo FaceYaw, và cho cử động quanh khớp.
--   * Model chỉ ở máy người chơi, không va chạm. Khối gốc giữ nguyên biển tên và nhắc bấm của các hệ khác.
--   * Ở xa hơn Config/Npcs.animateDistance thì đứng yên.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Assets = require(ReplicatedStorage.Shared.Contracts.Assets)
local BaseMarkers = require(ReplicatedStorage.Shared.Contracts.BaseMarkers)
local Npcs = require(ReplicatedStorage.Shared.Config.Npcs)
local NpcIdle = require(ReplicatedStorage.Shared.Util.NpcIdle)
local NpcParts = require(ReplicatedStorage.Shared.Models.NpcParts)

type Piece = { part: BasePart, joint: string, rest: CFrame }
type Figure = {
	id: string,
	model: Model,
	root: CFrame,
	pieces: { Piece },
	near: number,
	placed: boolean, -- đã đặt vào chỗ đứng ít nhất một lần
	offset: number, -- giây lệch nhau giữa các NPC
}

local NpcController = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local figures: { [Instance]: Figure } = {}
local folder: Folder
local count = 0

local function groundBelow(marker: BasePart): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { marker, folder }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local hit = Workspace:Raycast(marker.Position, Vector3.new(0, -Npcs.groundProbe, 0), params)
	return if hit then hit.Position.Y else marker.Position.Y - Npcs.standHeight
end

-- Khung của từng khớp: khớp con đi theo khớp cha. Trả về khung sau khi xoay, tính cả chỗ đứng.
local function frames(id: string, root: CFrame, pose: NpcIdle.Pose): { [string]: CFrame }
	local joints = NpcParts[id].joints
	local out: { [string]: CFrame } = {}
	local function solve(name: string): CFrame
		local known = out[name]
		if known then
			return known
		end
		local joint = joints[name]
		local at = Vector3.new(joint.at[1], joint.at[2], joint.at[3])
		local frame: CFrame
		if joint.parent then
			local parent = joints[joint.parent].at
			frame = solve(joint.parent) * CFrame.new(at - Vector3.new(parent[1], parent[2], parent[3]))
		else
			frame = root * CFrame.new(at)
		end
		local angles = pose[name]
		if angles then
			frame *= CFrame.Angles(math.rad(angles.x), math.rad(angles.y), math.rad(angles.z))
		end
		out[name] = frame
		return frame
	end
	for name in joints do
		solve(name)
	end
	return out
end

local function place(marker: BasePart, id: string, template: Model)
	local yaw = marker:GetAttribute(BaseMarkers.Attributes.FaceYaw)
	if type(yaw) ~= "number" then
		yaw = Npcs.faceYaw[marker:GetAttribute("NpcId") :: string] or 0
	end
	local foot = Vector3.new(marker.Position.X, groundBelow(marker), marker.Position.Z)
	local model = template:Clone()
	local npc = NpcParts[id]
	local pieces: { Piece } = {}
	for name, mesh in npc.meshes do
		local part = model:FindFirstChild(name) :: BasePart
		local at = npc.joints[mesh.joint].at
		table.insert(pieces, {
			part = part,
			joint = mesh.joint,
			rest = CFrame.new(-at[1], -at[2], -at[3]) * part.CFrame,
		})
	end
	count += 1
	local figure: Figure = {
		id = id,
		model = model,
		root = CFrame.new(foot) * CFrame.Angles(0, math.rad(yaw :: number), 0),
		pieces = pieces,
		near = 0,
		placed = false,
		offset = count * 1.7,
	}
	figures[marker] = figure
	marker.Transparency = 1 -- khối xám của sảnh mẫu nhường chỗ cho model
	model.Parent = folder
end

local function attach(instance: Instance)
	local npcId = instance:GetAttribute("NpcId")
	local id = if type(npcId) == "string" then Npcs.models[npcId] else nil
	if id == nil or not instance:IsA("BasePart") then
		return
	end
	if instance:GetAttribute(BaseMarkers.Attributes.TalkRange) == nil then
		return -- khối chưa được đặt theo bảng vị trí (D-213): giữ nguyên biển tên như cũ
	end
	local models = ReplicatedStorage:WaitForChild(Assets.FOLDER)
	local name = `npc_{id}`
	local template = models:FindFirstChild(name)
	while template == nil and instance:IsDescendantOf(Workspace) do
		-- Mẫu nạp sau khi vào game; NPC chưa có mã asset thì chờ ở đây, khối và biển tên vẫn dùng được.
		models.ChildAdded:Wait()
		template = models:FindFirstChild(name)
	end
	if template and figures[instance] == nil and instance:IsDescendantOf(Workspace) then
		-- Mẫu là một model nhiều mảnh, chờ tới đủ mảnh rồi mới chép.
		for mesh in NpcParts[id].meshes do
			template:WaitForChild(mesh)
		end
		place(instance, id, template :: Model)
	end
end

local function detach(instance: Instance)
	local figure = figures[instance]
	if figure then
		figures[instance] = nil
		figure.model:Destroy()
	end
end

local function step(dt: number)
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return
	end
	local character = Players.LocalPlayer.Character
	local person = if character then character:GetPivot().Position else camera.CFrame.Position
	local parts: { BasePart } = {}
	local cframes: { CFrame } = {}
	local now = os.clock()
	for _, figure in figures do
		local far = (figure.root.Position - camera.CFrame.Position).Magnitude > Npcs.animateDistance
		if far and figure.placed then
			continue
		end
		figure.placed = true
		local close = (figure.root.Position - person).Magnitude <= Npcs.nearDistance
		figure.near = math.clamp(figure.near + (if close then dt else -dt) / Npcs.nearTime, 0, 1)
		local pose = NpcIdle.pose(
			{ Npcs.common, Npcs.idle[figure.id] },
			Npcs.still[figure.id],
			now + figure.offset,
			figure.near * figure.near * (3 - 2 * figure.near)
		)
		local solved = frames(figure.id, figure.root, pose)
		for _, piece in figure.pieces do
			table.insert(parts, piece.part)
			table.insert(cframes, solved[piece.joint] * piece.rest)
		end
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function NpcController:Start()
	if not Npcs.enabled then
		return
	end
	folder = Instance.new("Folder")
	folder.Name = "NpcModels"
	folder.Parent = Workspace
	local tag = BaseMarkers.Tags.Label
	CollectionService:GetInstanceAddedSignal(tag):Connect(attach)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(detach)
	for _, instance in CollectionService:GetTagged(tag) do
		task.spawn(attach, instance)
	end
	RunService.PreRender:Connect(step)
end

return NpcController
