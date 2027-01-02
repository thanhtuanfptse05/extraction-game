--!strict
-- Đẩy một nhân vật đi một quãng ngang trong thời gian ngắn: lăn né (MovementController), bị lợn rừng hất (GĐ5.6). Chạy ở
-- bên đang giữ quyền di chuyển của nhân vật: máy người chơi với người chơi, server với lính.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Movement)

local Shove = {}

-- Quãng đẩy được trước khi chạm vật chắn. Lực đẩy rất lớn: cứ đẩy tiếp khi đã chạm thì người trườn lên vật (Tuán 25/12).
-- Quét một khối bằng thân, từ mức bước qua được (Config.ground.step) tới đỉnh khối gốc.
function Shove.clear(humanoid: Humanoid, root: BasePart, direction: Vector3, distance: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { root.Parent :: Instance }
	params.RespectCanCollide = true
	local bottom = -root.Size.Y / 2 - humanoid.HipHeight + Config.ground.step
	local top = root.Size.Y / 2
	local size = Vector3.new(1.9, math.max(0.5, top - bottom), 0.4)
	local from = CFrame.lookAlong(root.Position + Vector3.new(0, (top + bottom) / 2, 0), direction)
	local hit = workspace:Blockcast(from, size, direction * (distance + 0.8), params)
	return if hit then math.clamp(hit.Distance - 0.8, 0, distance) else distance
end

-- Đẩy theo `direction` (đơn vị, nằm ngang). `done` chạy khi hết đẩy.
function Shove.apply(
	humanoid: Humanoid,
	root: BasePart,
	direction: Vector3,
	distance: number,
	duration: number,
	done: (() -> ())?
)
	local attachment = Instance.new("Attachment")
	attachment.Name = "ShoveAttachment"
	attachment.Parent = root
	local velocity = Instance.new("LinearVelocity")
	velocity.Name = "ShoveVelocity"
	velocity.Attachment0 = attachment
	velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	velocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	velocity.MaxAxesForce = Vector3.new(1e6, 0, 1e6)
	velocity.VectorVelocity = direction * (Shove.clear(humanoid, root, direction, distance) / duration)
	velocity.Parent = root
	task.delay(duration, function()
		velocity:Destroy()
		attachment:Destroy()
		if done then
			done()
		end
	end)
end

return Shove
