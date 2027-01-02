--!strict
-- Hình hòm loot (Tuán duyệt 26/12): viền màu theo cấp, nắp mở lúc có người lục và để mở tới hết trận.
-- Server chỉ có khối va chạm vô hình mang tên mẫu (MapService); máy này đặt hình vào trong khối khi hòm tải về tới. Hòm chưa
-- mở dùng bộ mảnh gộp, chỉ hòm đã mở mới dựng từng phần rời (Shared/Core/CrateLook), nên cả map gần 300 hòm vẫn ít mảnh.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local CrateLook = require(ReplicatedStorage.Shared.Core.CrateLook)
local CrateLooks = require(ReplicatedStorage.Shared.Config.CrateLooks)
local Log = require(ReplicatedStorage.Shared.Util.Log)

local CONTAINER_TAG = "Container"
local OPEN_TIME = 0.45 -- giây nắp mở ra, không bật quá đà: hòm trong nhà chỉ chừa vừa chỗ cho nắp mở hết. TẠM

local CrateController = { Places = { "raid" } }

type Piece = { part: BasePart, rest: CFrame, lid: CrateLooks.Lid? }
type Shown = { model: Model?, connection: RBXScriptConnection }

local shown: { [BasePart]: Shown } = {}
-- Nắp đang mở dở: hòm -> bước chạy mỗi khung, trả false khi xong.
local moving: { [BasePart]: (dt: number) -> boolean } = {}

-- Khối hòm đặt ở tâm, mẫu lấy gốc ở giữa đáy.
local function pose(box: BasePart, look: CrateLooks.Look, pieces: { Piece }, alpha: number)
	local base = box.CFrame * CFrame.new(-look.center[1], -look.center[2], -look.center[3])
	for _, piece in pieces do
		local lid = piece.lid
		piece.part.CFrame = base * (if lid then CrateLook.lid(lid, alpha) else CFrame.identity) * piece.rest
	end
end

local function show(box: BasePart, look: CrateLooks.Look, template: Instance, animate: boolean)
	local current = shown[box]
	if current == nil then
		return
	end
	local opened = box:GetAttribute(CrateLook.OPENED) == true
	local model = Instance.new("Model")
	model.Name = CrateLook.MODEL
	local pieces: { Piece } = {}
	for _, source in template:GetChildren() do
		if source:IsA("BasePart") and CrateLook.closedPiece(source.Name) ~= opened then
			local part = source:Clone()
			part.Parent = model
			table.insert(pieces, { part = part, rest = source.CFrame, lid = look.lids[CrateLook.partOf(source.Name)] })
		end
	end
	moving[box] = nil
	if opened and animate then
		local passed = 0
		moving[box] = function(dt: number): boolean
			passed += dt
			local ratio = math.min(passed / OPEN_TIME, 1)
			pose(box, look, pieces, TweenService:GetValue(ratio, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out))
			return ratio < 1
		end
	end
	pose(box, look, pieces, if opened and not animate then 1 else 0)
	if current.model then
		current.model:Destroy()
	end
	model.Parent = box
	current.model = model
end

local function add(instance: Instance)
	local name = instance:GetAttribute(CrateLook.LOOK)
	if type(name) ~= "string" or not instance:IsA("BasePart") or shown[instance] then
		return
	end
	local box: BasePart = instance
	local look = CrateLooks[name]
	local folder = CrateLook.folder()
	local template = if folder then folder:FindFirstChild(name) else nil
	if look == nil or template == nil then
		Log.warn(`CrateController: thiếu mẫu hòm {name}`)
		return
	end
	shown[box] = {
		model = nil,
		connection = box:GetAttributeChangedSignal(CrateLook.OPENED):Connect(function()
			show(box, look, template, true)
		end),
	}
	show(box, look, template, false)
end

local function remove(instance: Instance)
	local box = instance :: BasePart
	local current = shown[box]
	if current then
		current.connection:Disconnect()
		if current.model then
			current.model:Destroy()
		end
		shown[box] = nil
		moving[box] = nil
	end
end

function CrateController:Start()
	-- Hòm tải về dần theo StreamingEnabled và được dựng lại mỗi trận.
	CollectionService:GetInstanceAddedSignal(CONTAINER_TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(CONTAINER_TAG):Connect(remove)
	for _, instance in CollectionService:GetTagged(CONTAINER_TAG) do
		add(instance)
	end
	RunService.Heartbeat:Connect(function(dt: number)
		for box, step in moving do
			if not step(dt) then
				moving[box] = nil
			end
		end
	end)
end

return CrateController
