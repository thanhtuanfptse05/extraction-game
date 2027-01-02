--!strict
-- Tìm chỗ trong sảnh căn cứ qua tag và thuộc tính (Contracts/BaseMarkers), không đọc tọa độ: điểm hiện, khu đang
-- đứng, danh sách khối để kiểm. Dùng ở server và máy người chơi của place căn cứ. Phần logic thuần: Shared/Systems/BaseZone,
-- Shared/Systems/BaseMapCheck.

local CollectionService = game:GetService("CollectionService")

local BaseMapCheck = require(script.Parent.BaseMapCheck)
local BaseMarkers = require(script.Parent.Parent.Contracts.BaseMarkers)
local BaseZone = require(script.Parent.BaseZone)

local Tags = BaseMarkers.Tags
local Attr = BaseMarkers.Attributes
local STAND = 3 -- stud trên mặt khối điểm hiện (tâm nhân vật R15)

local BaseSites = {}

-- CFrame đứng ở một khối điểm (BasePart: trên mặt khối, quay theo LookVector; Attachment: tại WorldCFrame).
function BaseSites.standOn(instance: Instance): CFrame?
	if instance:IsA("BasePart") then
		local look = instance.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		local top = instance.Position + Vector3.new(0, instance.Size.Y / 2 + STAND, 0)
		if flat.Magnitude < 0.01 then
			return CFrame.new(top)
		end
		return CFrame.lookAt(top, top + flat.Unit)
	elseif instance:IsA("Attachment") then
		local world = instance.WorldCFrame
		local look = world.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		local at = world.Position + Vector3.new(0, STAND, 0)
		if flat.Magnitude < 0.01 then
			return CFrame.new(at)
		end
		return CFrame.lookAt(at, at + flat.Unit)
	end
	return nil
end

-- Các điểm hiện loại `kind` ("carpark", "starter").
function BaseSites.spawns(kind: string): { CFrame }
	local list = {}
	for _, instance in CollectionService:GetTagged(Tags.Spawn) do
		if instance:GetAttribute(Attr.SpawnKind) == kind and instance:IsDescendantOf(workspace) then
			local cframe = BaseSites.standOn(instance)
			if cframe then
				table.insert(list, cframe)
			end
		end
	end
	return list
end

-- Một điểm hiện loại `kind`; nhiều điểm thì lần lượt xoay vòng theo `index`. nil nếu sảnh không có điểm loại này.
function BaseSites.spawn(kind: string, index: number): CFrame?
	local list = BaseSites.spawns(kind)
	if #list == 0 then
		return nil
	end
	return list[(index - 1) % #list + 1]
end

-- Khu chứa điểm `position` (khối BaseZone nhỏ nhất chứa điểm): mã khu và khóa chuỗi tên, hoặc nil.
function BaseSites.zoneAt(position: Vector3): (string?, string?)
	local candidates: { BaseZone.Candidate } = {}
	for _, instance in CollectionService:GetTagged(Tags.Zone) do
		if instance:IsA("BasePart") and instance:IsDescendantOf(workspace) then
			local id = instance:GetAttribute(Attr.ZoneId)
			local key = instance:GetAttribute(Attr.NameKey)
			if type(id) == "string" and type(key) == "string" then
				local p = instance.CFrame:PointToObjectSpace(position)
				local s = instance.Size
				table.insert(candidates, {
					zoneId = id,
					nameKey = key,
					inside = BaseZone.inside({ x = p.X, y = p.Y, z = p.Z }, { x = s.X, y = s.Y, z = s.Z }),
					volume = s.X * s.Y * s.Z,
				})
			end
		end
	end
	local best = BaseZone.pick(candidates)
	if best == nil then
		return nil, nil
	end
	return best.zoneId, best.nameKey
end

-- Mọi khối mang tag của hợp đồng trong Workspace, cho Shared/Systems/BaseMapCheck.
function BaseSites.markers(): { BaseMapCheck.Marker }
	local seen: { [Instance]: BaseMapCheck.Marker } = {}
	local list: { BaseMapCheck.Marker } = {}
	for _, tag in Tags :: { [string]: string } do
		for _, instance in CollectionService:GetTagged(tag) do
			if not instance:IsDescendantOf(workspace) then
				continue
			end
			local marker = seen[instance]
			if marker == nil then
				marker = {
					path = instance:GetFullName(),
					className = instance.ClassName,
					isPart = instance:IsA("BasePart"),
					tags = {},
					attributes = instance:GetAttributes(),
				}
				seen[instance] = marker
				table.insert(list, marker)
			end
			table.insert((marker :: BaseMapCheck.Marker).tags, tag)
		end
	end
	return list
end

return BaseSites
