--!strict
-- Cổng vào trận ở place căn cứ (đợt 2 của phiếu GĐ0.5): vào trận một mình, mỗi trận một server riêng. Cổng là mọi
-- ProximityPrompt có tag Config.gate.tag (GĐ2.1: chiếc xe ở bãi xe của BaseMapService; căn cứ thật chỉ cần gắn tag).
-- GĐ2.1 (bản vẽ GĐ2.6-4b ô 5): bấm nhắc ở xe chỉ mở bảng "Vào trận" trên máy người chơi (RaidGateController); nút
-- "Vào trận" của bảng gửi Remote NewRaid. Server không tin client: kiểm hồ sơ đã tải, còn sống, đứng gần một cổng
-- (khoảng bấm của nhắc cộng Config.gate.serverSlack), không đang chuyển place.
-- Trước khi chuyển place, ghi lại túi đồ và máu, đói, khát vào hồ sơ (độ bền đèn đổi ngoài giao dịch; VitalsService
-- thường đã ghi rồi, ghi lại cho chắc).
-- Tổ đội, chọn map, mức độ: GĐ3.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Places)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)

local DataService = require(script.Parent.DataService)
local InventoryService = require(script.Parent.InventoryService)
local PlaceService = require(script.Parent.PlaceService)
local VitalsService = require(script.Parent.VitalsService)

local RaidGateService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local function gatePosition(prompt: ProximityPrompt): Vector3?
	local parent = prompt.Parent
	if parent and parent:IsA("BasePart") then
		return parent.Position
	elseif parent and parent:IsA("Attachment") then
		return parent.WorldPosition
	elseif parent and parent:IsA("Model") then
		return parent:GetPivot().Position
	end
	return nil
end

-- Khoảng cách (stud) từ `position` tới cổng gần nhất còn bật, và khoảng cho phép của cổng đó.
local function nearestGate(position: Vector3): (number, number)
	local best, allowed = math.huge, 0
	for _, instance in CollectionService:GetTagged(Config.gate.tag) do
		if not instance:IsA("ProximityPrompt") or not instance.Enabled then
			continue
		end
		local gate = gatePosition(instance)
		if gate then
			local distance = (position - gate).Magnitude
			if distance < best then
				best, allowed = distance, instance.MaxActivationDistance + Config.gate.serverSlack
			end
		end
	end
	return best, allowed
end

local function onNewRaid(player: Player)
	if DataService.get(player) == nil or PlaceService.isSending(player) then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return
	end
	local distance, allowed = nearestGate(root.Position)
	if distance > allowed then
		if distance < math.huge then
			Log.warn(`{player.Name}: bấm vào trận từ xa {math.floor(distance)} stud, bỏ qua`)
		end
		return
	end
	local inv = InventoryService.get(player)
	if inv then
		DataService.saveBody(player, inv)
	end
	VitalsService.save(player)
	-- Không chuyển được (Studio, thiếu PlaceId, Roblox từ chối sau mọi lần thử): báo ngắn, người chơi ở lại căn cứ.
	-- Trước đây bảng đóng, chuột khóa lại giữa màn mà không có báo gì (lượt chạy cuối GĐ2).
	local function notifyFailed()
		Net.event("Notice"):FireClient(player, { key = "base.raid_failed" })
	end
	if PlaceService.send(player, "raid", { reserved = true, onFail = notifyFailed }) then
		Log.info(`{player.Name}: vào trận từ căn cứ`)
	else
		notifyFailed()
	end
end

function RaidGateService:Start()
	Net.on("NewRaid", onNewRaid)
end

return RaidGateService
