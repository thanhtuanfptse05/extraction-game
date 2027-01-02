--!strict
-- Tia của game (đạn, tầm nhìn người chơi và kẻ địch, camera) với map trận đang dùng. Không chờ gì, gọi được mỗi khung.
--   * Map dựng sẵn có giới hạn vô hình (nhóm va chạm MapLimits chặn người đi): tia đặt nhóm va chạm của map
--     (MapRay) để bay qua các khối đó (D-094). Nhóm chưa đăng ký trong place thì để nguyên, không lỗi.
--   * Thư mục chứa vật của map: Workspace.Map (MapService dựng mỗi trận) và thư mục hình học của map dựng sẵn.
-- MapService (server) ghi hai thuộc tính trên ReplicatedStorage lúc khởi động; place căn cứ không có thì không đổi gì.

local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MapRay = {}

MapRay.GROUP_ATTRIBUTE = "MapRayGroup"
MapRay.WORLD_ATTRIBUTE = "MapWorld"

local registered: { [string]: boolean } = {}

local function isRegistered(name: string): boolean
	local known = registered[name]
	if known == nil then
		local ok, result = pcall(function()
			return PhysicsService:IsCollisionGroupRegistered(name)
		end)
		known = ok and result == true
		registered[name] = known
	end
	return known
end

-- Nhóm va chạm cho tia, hoặc nil.
function MapRay.group(): string?
	local name = ReplicatedStorage:GetAttribute(MapRay.GROUP_ATTRIBUTE)
	if type(name) == "string" and name ~= "" and isRegistered(name) then
		return name
	end
	return nil
end

-- Đặt nhóm va chạm của map lên `params` (nếu có). Trả lại chính `params`.
function MapRay.apply(params: RaycastParams): RaycastParams
	local group = MapRay.group()
	if group then
		params.CollisionGroup = group
	end
	return params
end

-- Các thư mục vật của map đang có trong Workspace.
function MapRay.folders(): { Instance }
	local list: { Instance } = {}
	local map = workspace:FindFirstChild("Map")
	if map then
		table.insert(list, map)
	end
	local name = ReplicatedStorage:GetAttribute(MapRay.WORLD_ATTRIBUTE)
	if type(name) == "string" and name ~= "" then
		local world = workspace:FindFirstChild(name)
		if world then
			table.insert(list, world)
		end
	end
	return list
end

return MapRay
