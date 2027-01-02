--!strict
-- Khẩu súng đang cầm hiện trước camera khi ngắm góc nhìn thứ nhất (GĐ3.11, D-106: "có hiện súng, giống PUBG").
-- Lúc ngắm, CameraController ẩn cả thân mình, nên ở đây chép khẩu đang cầm (model HeldItem của HeldVisualService)
-- thành một bản chỉ máy này thấy, đặt theo camera: đỉnh súng ngay dưới tâm ngắm, nòng chỉ đúng hướng nhìn.
-- Súng tháo lắp (thuộc tính Gun): Client/Gun/GunAimView đặt mắt đúng sau kính đang lắp, có tâm ngắm theo kính.
-- Chỉ là hình: đạn thật và tia ngắm không đổi; vệt đạn vẽ từ đầu nòng của bản này. Số ở Config/Movement.aimView, phép tính ở Shared/View/AimView.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AimView = require(ReplicatedStorage.Shared.View.AimView)
local Assets = require(ReplicatedStorage.Shared.Contracts.Assets)
local Config = require(ReplicatedStorage.Shared.Config.Movement)
local Guns = require(ReplicatedStorage.Shared.Config.Guns)
local InputActions = require(ReplicatedStorage.Shared.View.InputActions)
local CameraController = require(script.Parent.CameraController)
local GunAimView = require(script.Parent.Parent.Gun.GunAimView)
local GunEffects = require(script.Parent.Parent.Gun.GunEffects)
local Reticle = require(script.Parent.Parent.UI.Reticle)
local Tracers = require(script.Parent.Parent.UI.Tracers)
local AudioController = require(script.Parent.AudioController)
local Timeline = require(ReplicatedStorage.Shared.View.GunAudioTimeline)
local AudioConfig = require(ReplicatedStorage.Shared.Config.GunAudio)

local AimViewController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local BIND_NAME = "GameAimView"
local HELD_NAME = "HeldItem" -- tên model do HeldVisualService đặt
local SHOW_FROM = 0.5 -- cùng ngưỡng CameraController ẩn thân mình

type View = {
	source: Model,
	model: Model,
	muzzle: Attachment,
	pivot: CFrame, -- điểm xoay của model so với đầu nòng
	top: number,
	back: number,
}

local view: View? = nil

-- Súng tháo lắp.
local gunView: GunAimView.View? = nil
local gunSource: Model? = nil
local gunFar = false -- khẩu đang dựng ở nấc nào
local farStage = false -- nấc xa của kính hai nấc
local shot, shotAt, kick = 0, 0, 0
local casePending: number? = nil
local pump, shotRate = false, 1

local function hide(source: Model, amount: number?)
	for _, item in source:GetDescendants() do
		if item:IsA("BasePart") or item:IsA("Decal") then
			(item :: any).LocalTransparencyModifier = amount or 1
		end
	end
end

local function clear()
	local current = view
	if current then
		view = nil
		current.model:Destroy()
	end
end

local function clearGun()
	if gunView then
		gunView.model:Destroy()
		gunView = nil
		Reticle.hide()
	end
	gunSource = nil
	shot = 0
	casePending = nil
end

-- Góc nhìn khi ngắm theo khẩu đang cầm; gọi mỗi khung, kể cả lúc chưa ngắm, để camera biết trước.
local function updateGun(source: Model, camera: Camera, blend: number, dt: number)
	local id = source:GetAttribute("Gun") :: string
	if Guns.hipOnly[id] then
		CameraController.setAimView(nil, false)
		clearGun()
		return
	end
	if gunSource ~= source or gunFar ~= farStage then
		clearGun()
		gunSource = source
		gunFar = farStage
		gunView = GunAimView.new(source, farStage)
	end
	local shown = gunView
	if shown == nil then
		CameraController.setAimView(nil, true)
		return
	end
	CameraController.setAimView(shown.fov, true)
	if blend <= SHOW_FROM then
		if shown.model.Parent then
			shown.model.Parent = nil
			hide(source, 0) -- trả khẩu trên tay lại cho góc nhìn sau lưng
		end
		Reticle.hide()
		return
	end
	if shown.model.Parent == nil then
		hide(source)
		shown.model.Parent = camera
	end
	local raised = (blend - SHOW_FROM) / (1 - SHOW_FROM)
	kick *= math.exp(-Guns.aimKick.recover * dt)
	GunAimView.place(
		shown,
		camera.CFrame,
		raised,
		Config.aimView.rise,
		kick,
		shot,
		(os.clock() - shotAt) * shotRate,
		pump
	)
	if casePending and os.clock() >= casePending then
		casePending = nil
		GunEffects.case(
			shown.at * CFrame.new(shown.eject),
			Vector3.zero,
			0.45 * shown.gun.library.scale,
			Tracers.folder(),
			shown.gun.id
		)
	end
	local reticle = shown.reticle
	local gui = (Players.LocalPlayer :: Player):FindFirstChildOfClass("PlayerGui")
	if reticle and gui and raised >= 0.95 then
		Reticle.show(gui, reticle, shown.lens, camera.ViewportSize.Y)
	else
		Reticle.hide()
	end
end

local function build(source: Model): View?
	local model = source:Clone()
	local muzzle = model:FindFirstChild(Assets.HELD_POINTS.muzzle, true)
	if muzzle == nil or not muzzle:IsA("Attachment") then
		model:Destroy()
		return nil
	end
	local frame = muzzle.WorldCFrame
	local top, back = 0, 0
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			local at = frame:ToObjectSpace(item.CFrame)
			local half = item.Size / 2
			-- Nửa bề của khối theo trục Y và Z của đầu nòng.
			local x, y, z = at.RightVector, at.UpVector, at.LookVector
			top =
				math.max(top, at.Position.Y + math.abs(x.Y) * half.X + math.abs(y.Y) * half.Y + math.abs(z.Y) * half.Z)
			back =
				math.max(back, at.Position.Z + math.abs(x.Z) * half.X + math.abs(y.Z) * half.Y + math.abs(z.Z) * half.Z)
			item.Anchored = true
			item.CanCollide = false
			item.CanQuery = false
			item.CanTouch = false
			item.CastShadow = false
			item.LocalTransparencyModifier = 0
		elseif item:IsA("Decal") then
			item.LocalTransparencyModifier = 0
		elseif item:IsA("JointInstance") or item:IsA("WeldConstraint") then
			item:Destroy()
		end
	end
	model.Name = "AimView"
	return {
		source = source,
		model = model,
		muzzle = muzzle,
		pivot = frame:ToObjectSpace(model:GetPivot()),
		top = top,
		back = back,
	}
end

local function update(dt: number)
	local camera = workspace.CurrentCamera
	local character = (Players.LocalPlayer :: Player).Character
	local blend = CameraController.firstPerson()
	local source = character and character:FindFirstChild(HELD_NAME)
	if camera and source and source:IsA("Model") and source:GetAttribute("Gun") ~= nil then
		clear()
		updateGun(source, camera, blend, dt)
		return
	end
	clearGun()
	CameraController.setAimView(nil, true)
	if camera == nil or source == nil or not source:IsA("Model") or blend <= SHOW_FROM then
		clear()
		return
	end
	local current = view
	if current == nil or current.source ~= source then
		clear()
		current = build(source)
		view = current
		if current == nil then
			return
		end
		hide(source) -- model vừa thay trong lúc đang ngắm (nạp xong model thật) thì camera chưa ẩn nó
		current.model.Parent = camera
	end
	local shown = current :: View
	local raised = (blend - SHOW_FROM) / (1 - SHOW_FROM)
	local x, y, z = AimView.muzzle(shown.top, shown.back, raised, Config.aimView)
	shown.model:PivotTo(camera.CFrame * CFrame.new(x, y, z) * shown.pivot)
end

-- Đầu nòng của khẩu đang hiện trước camera; nil khi không ở góc nhìn thứ nhất. CombatController vẽ vệt đạn từ đây.
function AimViewController.muzzlePosition(): Vector3?
	if gunView and gunView.model.Parent then
		return gunView.at * gunView.muzzle
	end
	return if view then view.muzzle.WorldPosition else nil
end

-- Đang nhìn qua kính hay thước ngắm của khẩu trước camera: tâm ngắm của HUD ẩn đi.
function AimViewController.isShown(): boolean
	return gunView ~= nil and gunView.model.Parent ~= nil
end

-- Vừa bắn một phát (CombatController gọi): súng giật, khóa nòng chạy, lửa đầu nòng, vỏ đạn.
function AimViewController.shot(pumpInterval: number?)
	local now = os.clock()
	shot = if now - shotAt < 1.6 then shot + 1 else 1
	shotAt = now
	kick = 1
	local shown = gunView
	pump, shotRate = false, 1
	if shown and shown.model.Parent then
		local clip = shown.gun.library.clips.firePump
		if pumpInterval and clip then
			pump, shotRate = true, Timeline.fireRate(clip, pumpInterval)
		end
		GunEffects.flash(shown.at * CFrame.new(shown.muzzle), Tracers.folder())
		-- Súng kéo khóa từng phát thì vỏ văng lúc đã hạ súng, GunAnimController vẽ.
		if not Guns.keepsCase[shown.gun.id] and not Guns.cycle[shown.gun.id] then
			casePending = now + (if pump then AudioConfig.pumpEject / shotRate else 0)
		end
	end
end

function AimViewController:Start()
	-- Ngay sau CameraController (Camera + 1) để súng không trễ một khung.
	RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value + 2, update)
	-- Kính hai nấc: đổi giữa nấc gần và nấc xa (phím TẠM, Config/Keys).
	InputActions.bind("sight_mode", function(actionState: InputActions.State)
		if actionState == "begin" and gunView and GunAimView.hasTwoStages(gunView.gun.loadout) then
			farStage = not farStage
			AudioController.gun("kit", "zoom", nil)
		end
	end)
end

return AimViewController
