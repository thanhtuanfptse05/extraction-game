--!strict
-- Khung khớp của NPC ghép từ nhiều mảnh (Models/NpcParts, Models/NpcCrowdParts): chép mẫu ra và tính chỗ của từng mảnh
-- theo góc khớp. Dùng cho NPC có chức năng (NpcController) và người ngoại cảnh (NpcCrowdController).

local NpcIdle = require("./NpcIdle")
local NpcParts = require("../Models/NpcParts")

export type Piece = { part: BasePart, joint: string, rest: CFrame }

local NpcRig = {}

-- Mẫu nhiều mảnh tới máy người chơi dần dần: đủ mảnh rồi mới chép được.
function NpcRig.ready(template: Instance, npc: NpcParts.Npc): boolean
	for name in npc.meshes do
		if template:FindFirstChild(name) == nil then
			return false
		end
	end
	return true
end

function NpcRig.clone(template: Model, npc: NpcParts.Npc): (Model, { Piece })
	local model = template:Clone()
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
	return model, pieces
end

-- Khung của từng khớp: khớp con đi theo khớp cha. Trả về khung sau khi xoay, tính cả chỗ đứng.
function NpcRig.frames(joints: { [string]: NpcParts.Joint }, root: CFrame, pose: NpcIdle.Pose): { [string]: CFrame }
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

return NpcRig
