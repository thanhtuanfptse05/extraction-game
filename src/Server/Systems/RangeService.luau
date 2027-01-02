--!strict
-- Khu tập bắn ở căn cứ (phiếu docs/demos/GD2.7-khu-tap-ban.md; D-089). Server xét mỗi Config/Base.range.checkEvery
-- giây thân nhân vật có nằm trong khối phủ khu (tag ShootingRange, Contracts/BaseMarkers, BaseMapService dựng; căn cứ thật
-- chỉ cần gắn tag vào khối) không, rồi đặt thuộc tính InShootingRange (Contracts/Attributes) trên nhân vật: true
-- trong khu, bỏ khi ra. WeaponService đọc thuộc tính này để cho cầm súng, dao và bắn không tốn đạn; máy người chơi
-- đọc để hiện cụm súng và nhãn khu.
-- Trúng bia: WeaponService (bia mang tag RangeTarget, Contracts/BaseMarkers).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Base = require(ReplicatedStorage.Shared.Config.Base)
local BaseMarkers = require(ReplicatedStorage.Shared.Contracts.BaseMarkers)
local Range = require(ReplicatedStorage.Shared.Systems.Range)

local RangeService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local function inRange(position: Vector3): boolean
	for _, volume in CollectionService:GetTagged(BaseMarkers.Tags.ShootingRange) do
		if volume:IsA("BasePart") then
			local localPoint = volume.CFrame:PointToObjectSpace(position)
			local size = volume.Size
			if
				Range.inside(
					{ x = localPoint.X, y = localPoint.Y, z = localPoint.Z },
					{ x = size.X, y = size.Y, z = size.Z }
				)
			then
				return true
			end
		end
	end
	return false
end

local function update(player: Player)
	local character = player.Character
	if character == nil then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	local inside = humanoid ~= nil
		and humanoid.Health > 0
		and root ~= nil
		and root:IsA("BasePart")
		and inRange(root.Position)
	local current = character:GetAttribute(Attributes.InShootingRange) == true
	if inside ~= current then
		character:SetAttribute(Attributes.InShootingRange, if inside then true else nil)
	end
end

function RangeService:Start()
	task.spawn(function()
		while true do
			for _, player in Players:GetPlayers() do
				update(player)
			end
			task.wait(Base.range.checkEvery)
		end
	end)
end

return RangeService
