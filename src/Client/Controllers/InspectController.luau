--!strict
local InspectHud = require(script.Parent.Parent.UI.InspectHud)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage").Shared
local Attributes = require(Shared.Contracts.Attributes)
local Times = require(Shared.Config.InspectTimes)
local Log = require(Shared.Util.Log)
local Net = require(Shared.Util.Net)
local Hands = require(script.Parent.Parent.InspectHands)
local Rig = require(script.Parent.Parent.InspectRig)
local Camera = require(script.Parent.CameraController)
local UIState = require(script.Parent.Parent.UI.UIState)
local Controller = { Places = { "base", "raid" } }
local player = Players.LocalPlayer
local active: { [Model]: Rig.Scene } = {}
local loading: { [Model]: boolean } = {}
local rejected: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any
local function load(model: Model, code: string, started: number)
	local scene = Rig.new()
	local ok, err = pcall(function()
		Rig.load(scene, code)
		if model.Parent and model:GetAttribute(Attributes.InspectStart) == started then
			scene.hands = Hands.new(model, if model == player.Character then scene.model else nil)
		end
	end)
	loading[model] = nil
	if not ok then
		rejected[model] = started
		Log.warn("Inspect", code, err)
		if model == player.Character and model:GetAttribute(Attributes.InspectStart) == started then
			Net.event("CancelAction"):FireServer()
		end
	end
	if not ok or not model.Parent or model:GetAttribute(Attributes.InspectStart) ~= started then
		Rig.destroy(scene)
		return
	end
	scene.started = started
	if model ~= player.Character then
		local held = model:FindFirstChild("HeldItem")
		if held then
			for _, part in held:GetDescendants() do
				if part:IsA("BasePart") then
					scene.hidden[part] = part.LocalTransparencyModifier
					part.LocalTransparencyModifier = 1
				end
			end
		end
	end
	active[model] = scene
end

-- Keep nearby walls and NPCs from occluding the first-person model.
local function createView(): ViewportFrame
	local gui = Instance.new("ScreenGui")
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.Name = "InspectView"
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.ResetOnSpawn = false
	gui.DisplayOrder = -1
	local view = Instance.new("ViewportFrame")
	view.Size = UDim2.fromScale(1, 1)
	view.BackgroundTransparency = 1
	view.Ambient = Color3.fromRGB(175, 180, 190)
	view.LightColor = Color3.fromRGB(255, 241, 218)
	view.LightDirection = Vector3.new(0.6, -1, -0.65)
	view.Parent = gui
	local lens = Instance.new("Camera")
	lens.FieldOfView = Rig.FOV
	lens.CFrame = CFrame.identity
	lens.Parent = view
	view.CurrentCamera = lens
	gui.Parent = player.PlayerGui
	gui.Enabled = false
	return view
end
function Controller:Start()
	local view = createView()
	local overlay = view.Parent :: ScreenGui
	local owner: Model? = nil
	local function release()
		InspectHud.restore()
		overlay.Enabled = false
		Camera.setOverride(nil)
		owner = nil
	end
	UIState.onChanged(function()
		local model = player.Character
		if model and model:GetAttribute(Attributes.InspectCode) and UIState.anyOpen() then
			Net.event("CancelAction"):FireServer()
		end
	end)
	RunService:BindToRenderStep("CollectibleInspect", Enum.RenderPriority.Camera.Value + 3, function()
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local now = workspace:GetServerTimeNow()
		for model, scene in active do
			if
				not model.Parent
				or not Players:GetPlayerFromCharacter(model)
				or model:GetAttribute(Attributes.InspectStart) ~= scene.started
				or not model:GetAttribute(Attributes.InspectCode)
				or not model:FindFirstChild("HumanoidRootPart")
			then
				if model == owner then
					release()
				end
				active[model] = nil
				Rig.destroy(scene)
			end
		end
		for _, who in Players:GetPlayers() do
			local model = who.Character
			if not model then
				continue
			end
			local code = model:GetAttribute(Attributes.InspectCode)
			if not code then
				continue
			end
			local started = model:GetAttribute(Attributes.InspectStart)
			local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
			if not root or not started or rejected[model] == started or not (Times :: any)[code] then
				continue
			end
			local mine = who == player
			if not mine and (camera.CFrame.Position - root.Position).Magnitude > 80 then
				if active[model] then
					Rig.destroy(active[model])
					active[model] = nil
				end
				continue
			end
			local scene = active[model]
			if not scene then
				if not loading[model] then
					loading[model] = true
					task.spawn(load, model, code, started)
				end
				continue
			end
			local base = root.CFrame * CFrame.new(0, 0.5, -1.25)
			if mine then
				if owner ~= model then
					owner = model
					Camera.setOverride(function()
						return root.CFrame * CFrame.new(0, 1.55, 0), Rig.FOV
					end)
					InspectHud.hide()
					for _, obj in model:GetDescendants() do
						if obj:IsA("BasePart") then
							scene.hidden[obj] = obj.LocalTransparencyModifier
						end
					end
				end
				for part in scene.hidden do
					part.LocalTransparencyModifier = 1
				end
				overlay.Enabled = true
				base = CFrame.identity
			end
			Rig.play(scene, base, now - started, mine)
			if mine then
				view.BackgroundColor3 = Color3.fromHex("101722")
				view.BackgroundTransparency = math.clamp(scene.dim or 1, 0.45, 1)
				view.LightColor = scene.tint or Color3.new(1, 1, 1)
			end
			scene.model.Parent = if mine then view else workspace
		end
	end)
end
return Controller
