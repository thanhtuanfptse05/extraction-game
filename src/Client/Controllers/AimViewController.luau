--!strict
-- Khẩu súng đang cầm hiện trước camera khi ngắm góc nhìn thứ nhất (GĐ3.11, D-106: "có hiện súng, giống PUBG").
-- Lúc ngắm, CameraController ẩn cả thân mình, nên ở đây chép khẩu đang cầm (model HeldItem của HeldVisualService)
-- thành một bản chỉ máy này thấy, đặt theo camera: đỉnh súng ngay dưới tâm ngắm, nòng chỉ đúng hướng nhìn.
-- Chỉ là hình: đạn thật và tia ngắm không đổi; vệt đạn vẽ từ đầu nòng của bản này. Số ở Config/Movement.aimView, phép tính ở Util/AimView.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AimView = require(ReplicatedStorage.Shared.Util.AimView)
local Assets = require(ReplicatedStorage.Shared.Contracts.Assets)
local Config = require(ReplicatedStorage.Shared.Config.Movement)
local CameraController = require(script.Parent.CameraController)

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

local function hide(source: Model)
	for _, item in source:GetDescendants() do
		if item:IsA("BasePart") or item:IsA("Decal") then
			(item :: any).LocalTransparencyModifier = 1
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

local function update()
	local camera = workspace.CurrentCamera
	local character = (Players.LocalPlayer :: Player).Character
	local blend = CameraController.firstPerson()
	local source = character and character:FindFirstChild(HELD_NAME)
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
	return if view then view.muzzle.WorldPosition else nil
end

function AimViewController:Start()
	-- Ngay sau CameraController (Camera + 1) để súng không trễ một khung.
	RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value + 2, update)
end

return AimViewController
