--!strict
-- Vệt đạn phía máy người chơi (kế hoạch A4): một thanh sáng mảnh bay theo đường đạn.
-- Chỉ để nhìn; trúng hay trượt do server quyết định.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config.Combat)
local MapRay = require(ReplicatedStorage.Shared.Core.MapRay)
local TracerPath = require(ReplicatedStorage.Shared.View.TracerPath)
local AudioController = require(script.Parent.Parent.Controllers.AudioController)

local COLOR = Color3.fromRGB(255, 226, 150)

type Tracer = {
	part: BasePart,
	origin: Vector3,
	direction: Vector3,
	speed: number,
	length: number,
	travelled: number,
	pass: boolean?,
}

local Tracers = {}

local active: { Tracer } = {}
local effects: Folder? = nil
local started = false

function Tracers.folder(): Folder
	local existing = effects
	if existing and existing.Parent then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "LocalEffects"
	folder.Parent = workspace
	effects = folder
	return folder
end

local function step(dt: number)
	for index = #active, 1, -1 do
		local tracer = active[index]
		local before = tracer.travelled
		tracer.travelled += tracer.speed * dt
		local camera = workspace.CurrentCamera
		if tracer.pass and camera then
			local closest = (camera.CFrame.Position - tracer.origin):Dot(tracer.direction)
			if closest > before and closest <= math.min(tracer.length, tracer.travelled) then
				tracer.pass = false
				AudioController.flyby(tracer.origin + tracer.direction * closest)
			end
		end
		if tracer.travelled >= tracer.length then
			tracer.part:Destroy()
			table.remove(active, index)
			continue
		end
		local head = tracer.origin + tracer.direction * tracer.travelled
		local tailDistance = math.max(0, tracer.travelled - Config.tracerLength)
		local tail = tracer.origin + tracer.direction * tailDistance
		local size = (head - tail).Magnitude
		tracer.part.Size = Vector3.new(Config.tracerWidth, Config.tracerWidth, math.max(0.05, size))
		tracer.part.CFrame = CFrame.lookAt((head + tail) / 2, head)
	end
end

local function point(v: Vector3): TracerPath.Point
	return { x = v.X, y = v.Y, z = v.Z }
end

-- Vẽ một vệt đạn. Viên đạn thật đi từ `origin` theo `direction` và dừng ở vật đầu tiên chắn đường; vệt đạn bay từ
-- đầu nòng `muzzle` tới đúng chỗ đó (Shared/View/TracerPath). Không có `muzzle` thì vẽ từ `origin`.
function Tracers.fire(
	ignore: Instance?,
	origin: Vector3,
	direction: Vector3,
	speed: number,
	range: number,
	muzzle: Vector3?,
	pass: boolean?
)
	if not started then
		started = true
		RunService.RenderStepped:Connect(step)
	end
	local folder = Tracers.folder()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = if ignore then { ignore, folder } else { folder }
	MapRay.apply(params)
	local unit = direction.Unit
	local result = workspace:Raycast(origin, unit * range, params)
	local hit = if result then result.Position else origin + unit * range
	local path = TracerPath.between(point(origin), point(hit), if muzzle then point(muzzle) else nil)
	if path == nil then
		return
	end
	local start = Vector3.new(path.start.x, path.start.y, path.start.z)
	local along = Vector3.new(path.direction.x, path.direction.y, path.direction.z)

	local part: BasePart = Instance.new("Part")
	part.Name = "Tracer"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = COLOR
	part.Size = Vector3.new(Config.tracerWidth, Config.tracerWidth, 0.05)
	part.CFrame = CFrame.lookAt(start, start + along)
	part.Parent = folder
	table.insert(active, {
		part = part,
		origin = start,
		direction = along,
		speed = speed,
		length = path.length,
		travelled = 0,
		pass = pass,
	})
end

return Tracers
