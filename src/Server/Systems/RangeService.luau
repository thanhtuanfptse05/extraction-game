--!strict
-- Khu tập bắn ở căn cứ (phiếu docs/demos/GD2.7-khu-tap-ban.md; D-089, D-214; tách khỏi WeaponService ở phiếu GĐ0.8 phần E).
--   * Server xét mỗi Config/Base.range.checkEvery giây thân nhân vật có nằm trong khối phủ khu (tag ShootingRange,
--     Contracts/BaseMarkers, BaseMapService dựng; căn cứ thật chỉ cần gắn tag vào khối) không, rồi đặt thuộc tính
--     InShootingRange (Contracts/Attributes) trên nhân vật: true trong khu, bỏ khi ra. Máy người chơi đọc thuộc tính
--     này để hiện cụm súng và nhãn khu.
--   * Băng tập (D-214): service này là nguồn cho mượn băng đạn của WeaponService (setLoaner). Trong khu, khẩu đang
--     cầm dùng bản tập có băng riêng (Shared/Systems/Range.practice): bắn vẫn vơi, thay đạn không tốn viên nào, băng
--     thật và đạn trong túi giữ nguyên. Ra khỏi khu hay có nhân vật mới là bỏ băng tập; vào lại là băng đầy mới.
--   * Trúng bia (tag RangeTarget): nghe bước nối `BulletHitPart` của WeaponService, nhận viên đạn chạm bia; phần
--     trên cùng của bia là đầu.
-- Tháo service này ra thì ở căn cứ không ai cầm được vũ khí, phần còn lại của game chạy như trước.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Base = require(ReplicatedStorage.Shared.Config.Base)
local BaseMarkers = require(ReplicatedStorage.Shared.Contracts.BaseMarkers)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Range = require(ReplicatedStorage.Shared.Systems.Range)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local Events = require(script.Parent.Parent.Core.Events)
local WeaponService = require(script.Parent.Parent.Core.WeaponService)

local RangeService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

-- Băng tập của từng người, theo uid khẩu súng.
local practice: { [Player]: { [string]: Types.Stack } } = {}

local function inside(player: Player): boolean
	local character = player.Character
	return character ~= nil and character:GetAttribute(Attributes.InShootingRange) == true
end

-- Bản tập của khẩu đang cầm. Băng thật còn đạn thì bản tập dùng đúng loại đạn đó, không thì loại thấp nhất của cỡ đạn.
local function practiceStack(player: Player, real: Types.Stack, gun: Types.GunDef): Types.Stack
	local mine = practice[player]
	if mine == nil then
		mine = {}
		practice[player] = mine
	end
	local ammo = if (real.mag or 0) > 0 then real.magAmmo else nil
	local copy =
		Range.practice(real, mine[real.uid], gun.magazine, ammo or Inventory.lowestAmmo(Items.byId, gun.ammoType))
	mine[real.uid] = copy
	return copy
end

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
	local now = humanoid ~= nil
		and humanoid.Health > 0
		and root ~= nil
		and root:IsA("BasePart")
		and inRange(root.Position)
	if now ~= inside(player) then
		character:SetAttribute(Attributes.InShootingRange, if now then true else nil)
		practice[player] = nil -- ra khỏi khu: bỏ băng tập; vào lại là băng đầy mới
		WeaponService.redraw(player) -- cầm vũ khí lên (chờ như đổi ô) hay cất đi
	end
end

function RangeService:Init()
	WeaponService.setLoaner({ active = inside, stack = practiceStack })
	-- Đạn chạm bia: dấu trúng như trúng người, viên đạn dừng ở bia.
	Events.onStep("BulletHitPart", function(hit: any)
		local part = hit.part :: BasePart
		if hit.claimed or not CollectionService:HasTag(part, BaseMarkers.Tags.RangeTarget) then
			return
		end
		hit.claimed = true
		hit.surface = "target"
		hit.headshot = Range.isHeadshot(hit.position.Y, part.Position.Y, part.Size.Y, Base.range.headHeight)
	end)
end

function RangeService:Start()
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function()
			practice[player] = nil -- nhân vật mới: băng tập mới
		end)
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		practice[player] = nil
	end)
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
