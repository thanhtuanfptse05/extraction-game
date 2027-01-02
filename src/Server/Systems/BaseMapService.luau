--!strict
-- Sảnh của place căn cứ (docs/base-map.md). Sảnh là folder Workspace.BaseMap có sẵn trong place: bản Cửa Hầm do
-- tools/base16/Build.ps1 đặt vào (tools/base16/README.md). Service này KHÔNG dựng gì: lúc bắt đầu nó kiểm sảnh theo
-- hợp đồng Contracts/BaseMarkers (Shared/Systems/BaseMapCheck) và ghi khối thiếu, khối sai vào Output.
-- Place dựng chỉ bằng Rojo thì không có sảnh: báo lỗi đỏ kèm cách dựng. Sảnh khối xám tự dựng của GĐ2.1 đã gỡ ngày
-- 03/01/2027 theo lời Tuán (map cũ, sảnh của game là Cửa Hầm).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseMapCheck = require(ReplicatedStorage.Shared.Systems.BaseMapCheck)
local BaseMarkers = require(ReplicatedStorage.Shared.Contracts.BaseMarkers)
local BaseSites = require(ReplicatedStorage.Shared.Systems.BaseSites)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Strings = require(ReplicatedStorage.Shared.Localization.Strings)

local BaseMapService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

-- Kiểm sảnh theo hợp đồng (docs/base-map.md) và ghi kết quả vào Output. Trả về số lỗi.
function BaseMapService.check(): number
	local problems = BaseMapCheck.run(BaseSites.markers(), function(key: string): boolean
		return (Strings :: any)[key] ~= nil
	end)
	for _, problem in problems do
		if problem.level == "error" then
			Log.error(`sảnh căn cứ: {problem.text}`)
		else
			Log.warn(`sảnh căn cứ: {problem.text}`)
		end
	end
	return BaseMapCheck.errors(problems)
end

function BaseMapService:Init()
	if workspace:FindFirstChild(BaseMarkers.Folder) == nil then
		Log.error(
			"place căn cứ không có sảnh (folder BaseMap): bản này dựng chỉ bằng Rojo. Dựng bản có sảnh Cửa Hầm bằng tools/base16/Build.ps1 (tools/base16/README.md)"
		)
		return
	end
	local errors = BaseMapService.check()
	if errors == 0 then
		Log.info("sảnh căn cứ: đủ khối theo hợp đồng (docs/base-map.md)")
	end
end

return BaseMapService
