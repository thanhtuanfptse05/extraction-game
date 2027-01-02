--!strict
-- Lửa đầu nòng và vỏ đạn văng, chỉ để nhìn, mỗi máy tự vẽ. Đơn giản và thực tế; số ở Config/Guns.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Guns = require(ReplicatedStorage.Shared.Config.Guns)
local AudioController = require(script.Parent.Parent.Controllers.AudioController)

local GunEffects = {}

local random = Random.new()
local live = 0

local function plain(part: BasePart)
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
end

-- `at`: đầu nòng, -Z là hướng bắn.
function GunEffects.flash(at: CFrame, folder: Instance)
	local config = Guns.flash
	local core = Instance.new("Part")
	core.Name = "MuzzleFlash"
	core.Anchored = true
	plain(core)
	core.Material = Enum.Material.Neon
	core.Color = Color3.fromRGB(255, 214, 140)
	local size = config.size * random:NextNumber(0.7, 1.1)
	core.Size = Vector3.new(0.12, 0.12, size)
	core.CFrame = at * CFrame.new(0, 0, -size / 2) * CFrame.Angles(0, 0, random:NextNumber(0, math.pi))
	core.Transparency = 0.15
	local light = Instance.new("PointLight")
	light.Color = core.Color
	light.Range = config.light
	light.Brightness = config.brightness
	light.Parent = core
	core.Parent = folder
	Debris:AddItem(core, config.seconds)
end

-- `at`: cửa thoát vỏ, +X là bên phải súng. `length`: vỏ dài bao nhiêu stud.
function GunEffects.case(at: CFrame, velocity: Vector3, length: number, folder: Instance, id: string)
	local config = Guns.case
	if live >= config.most then
		return
	end
	live += 1
	local shell = Instance.new("Part")
	shell.Name = "Case"
	shell.Shape = Enum.PartType.Cylinder
	plain(shell)
	shell.CanCollide = true
	shell.CanTouch = true
	shell.CollisionGroup = "Default"
	shell.Material = Enum.Material.Metal
	shell.Color = Color3.fromRGB(184, 144, 60)
	shell.Size = Vector3.new(length, length * 0.28, length * 0.28)
	shell.CFrame = at * CFrame.Angles(0, math.rad(90), 0)
	shell.Parent = folder
	local landed = false
	shell.Touched:Connect(function(surface)
		if landed or not surface.Anchored or not surface.CanCollide or surface:IsDescendantOf(folder) then
			return
		end
		landed = true
		local material = surface.Material
		if surface:IsA("Terrain") then
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Include
			params.FilterDescendantsInstances = { surface }
			local result = workspace:Raycast(shell.Position + Vector3.yAxis, -Vector3.yAxis * 2, params)
			if result then
				material = result.Material
			end
		end
		AudioController.casing(id, shell.Position, material)
	end)
	shell.AssemblyLinearVelocity = velocity
		+ at:VectorToWorldSpace(
			Vector3.new(config.speed * random:NextNumber(0.8, 1.2), config.up * random:NextNumber(0.7, 1.2), 1.5)
		)
	shell.AssemblyAngularVelocity =
		Vector3.new(random:NextNumber(-20, 20), random:NextNumber(-25, 25), random:NextNumber(-20, 20))
	task.delay(config.seconds, function()
		live -= 1
		shell:Destroy()
	end)
end

return GunEffects
