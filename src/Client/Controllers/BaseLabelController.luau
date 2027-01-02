--!strict
-- Tên khu và tên NPC khối xám ở căn cứ (phiếu docs/demos/GD2.1-can-cu-khoi-xam.md). Server đặt khóa chuỗi vào thuộc
-- tính "NameKey" của khối mang tag "BaseLabel" (Contracts/BaseMarkers, docs/base-map.md); máy người chơi gắn một bảng chữ nổi
-- (BillboardGui) theo ngôn ngữ người chơi và đổi chữ khi đổi ngôn ngữ.
-- TẠM tới khi có bản vẽ: chữ trắng kiểu "chữ trên cảnh game" của bộ khung mẫu C (Kit/Label có viền), không khung nền.
-- Tên khu treo cao, nhìn từ xa; tên NPC ngay trên đầu, chỉ hiện khi đứng gần.
-- Tên khu chồng nhau trên màn hình thì chỉ hiện biển gần hơn (Shared/View/LabelDeclutter; chạy thử GĐ2 22/12: từ bãi xe
-- nhìn vào, tên các khu đè lên nhau).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseMarkers = require(ReplicatedStorage.Shared.Contracts.BaseMarkers)
local LabelDeclutter = require(ReplicatedStorage.Shared.View.LabelDeclutter)

local Label = require(script.Parent.Parent.UI.Kit.Label)
local Tokens = require(script.Parent.Parent.UI.Kit.Tokens)

local TAG = BaseMarkers.Tags.Label
-- Khoảng nhìn thấy chữ (stud) theo loại.
local ZONE_DISTANCE = 220
local NPC_DISTANCE = 45
local NPC_OFFSET = 3.6 -- stud trên tâm khối NPC (khối cao 5 stud)
local NPC_TOWARD = 3 -- stud, kéo tên NPC về phía người xem để mái quầy không che mất chữ
local DECLUTTER_EVERY = 0.1 -- giây giữa hai lần xét biển tên khu chồng nhau
local DECLUTTER_GAP = 6 -- điểm ảnh trống tối thiểu giữa hai biển tên khu

type ZoneBoard = { part: BasePart, board: BillboardGui, text: GuiObject }
local zoneBoards: { [string]: ZoneBoard } = {}
local nextId = 0

local BaseLabelController = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local function attach(instance: Instance, playerGui: Instance)
	if not instance:IsA("BasePart") then
		return
	end
	local key = instance:GetAttribute(BaseMarkers.Attributes.NameKey)
	if type(key) ~= "string" then
		return
	end
	local isZone = instance:GetAttribute(BaseMarkers.Attributes.LabelKind) == "zone"
	local board = Instance.new("BillboardGui")
	board.Name = `Label_{instance.Name}`
	board.AutoLocalize = false -- chữ đã dịch qua Text.get (Kit/Label), Roblox không dịch lần hai
	board.ResetOnSpawn = false
	board.Adornee = instance
	board.AlwaysOnTop = false
	board.LightInfluence = 0
	board.MaxDistance = if isZone then ZONE_DISTANCE else NPC_DISTANCE
	-- Cỡ theo điểm ảnh (chữ đọc được ở mọi khoảng cách). Rộng gấp đôi chữ tiếng Việt dài nhất để chừa chỗ cho chữ
	-- dịch dài hơn (luật đa ngôn ngữ: ít nhất 40%); chữ tự co dãn theo nội dung (AutomaticSize của Kit/Label).
	board.Size = if isZone then UDim2.fromOffset(520, 64) else UDim2.fromOffset(360, 40)
	board.StudsOffsetWorldSpace = if isZone then Vector3.zero else Vector3.new(0, NPC_OFFSET, 0)
	board.StudsOffset = if isZone then Vector3.zero else Vector3.new(0, 0, NPC_TOWARD)

	local text = Label.create({
		name = "Name",
		style = if isZone then "display" else "heading",
		key = key,
		outline = true,
		color = Color3.fromHex(Tokens.color.white),
		xAlign = Enum.TextXAlignment.Center,
		parent = board,
	})
	text.instance.AnchorPoint = Vector2.new(0.5, 0.5)
	text.instance.Position = UDim2.fromScale(0.5, 0.5)
	board.Parent = playerGui

	local id: string? = nil
	if isZone then
		nextId += 1
		id = tostring(nextId)
		zoneBoards[id :: string] = { part = instance, board = board, text = text.instance }
	end
	instance.Destroying:Connect(function()
		if id then
			zoneBoards[id] = nil
		end
		board:Destroy()
	end)
end

function BaseLabelController:Start()
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")
	for _, instance in CollectionService:GetTagged(TAG) do
		attach(instance, playerGui)
	end
	CollectionService:GetInstanceAddedSignal(TAG):Connect(function(instance: Instance)
		attach(instance, playerGui)
	end)

	task.spawn(function()
		while true do
			task.wait(DECLUTTER_EVERY)
			local camera = workspace.CurrentCamera
			if camera == nil then
				continue
			end
			local signs: { LabelDeclutter.Sign } = {}
			for id, entry in zoneBoards do
				local point, onScreen = camera:WorldToViewportPoint(entry.part.Position)
				local depth = (entry.part.Position - camera.CFrame.Position).Magnitude
				local size = entry.text.AbsoluteSize
				table.insert(signs, {
					id = id,
					x = point.X,
					y = point.Y,
					width = size.X,
					height = size.Y,
					depth = if point.Z > 0 and depth <= ZONE_DISTANCE then depth else -1,
					onScreen = onScreen,
				})
			end
			local shown = LabelDeclutter.visible(signs, DECLUTTER_GAP)
			for id, entry in zoneBoards do
				entry.board.Enabled = shown[id] == true
			end
		end
	end)
end

return BaseLabelController
