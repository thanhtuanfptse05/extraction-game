--!strict
-- Chuyển người chơi giữa place căn cứ và place trận (đợt 2 của phiếu GĐ0.5): phần logic thuần.
-- Không đụng engine, test bằng tests/Travel.spec.luau. Phần teleport ở Server/Services/PlaceService.
-- Cách dùng: docs/places.md.

local PlaceRole = require("./PlaceRole")

local Travel = {}

export type Config = PlaceRole.Config & {
	teleportRetries: number,
	teleportRetryDelay: number,
	teleportFloodedDelay: number,
	travelInStudio: boolean,
}

-- Lỗi teleport mà thử lại cũng vô ích (tên Enum.TeleportResult).
local NO_RETRY = {
	GameNotFound = true,
	Unauthorized = true,
}

-- Bộ số (game Dev hoặc game chính) chứa PlaceId đang chạy. nil: place không có trong Config.
local function idsOf(config: Config, placeId: number): PlaceRole.Ids?
	if placeId == 0 then
		return nil
	end
	for _, ids in { config.dev, config.main } do
		if ids.base == placeId or PlaceRole.isRaid(ids, placeId) then
			return ids
		end
	end
	return nil
end

-- PlaceId của place có vai `role` trong cùng game với place đang chạy. nil: chưa có (số 0) hay
-- place đang chạy không có trong Config. Không bao giờ trả về place của game kia (Dev sang chính).
function Travel.targetOf(config: Config, placeId: number, role: PlaceRole.Role, map: string?): number?
	local ids = idsOf(config, placeId)
	if ids == nil then
		return nil
	end
	-- Với vé trận, thiếu đích phải báo lỗi trước khi khóa hồ sơ, không tự sang map mặc định.
	if role == "raid" and map ~= nil then
		local id = if ids.raidByMap then ids.raidByMap[map] else nil
		return if id and id > 0 then id else nil
	end
	local target = if role == "base" then ids.base elseif role == "raid" then ids.raid else 0
	return if target ~= 0 then target else nil
end

-- Đang chạy ở game Dev (hoặc Studio): map chỉ có ở game Dev (map thử, phiếu GĐ3.3) hiện trong bảng điều khiển.
function Travel.isDev(config: Config, placeId: number, isStudio: boolean): boolean
	return isStudio or (placeId ~= 0 and (config.dev.base == placeId or PlaceRole.isRaid(config.dev, placeId)))
end

-- Có chuyển place được không: place đang chạy có trong Config, game đó đủ hai place,
-- và không phải Studio (trừ khi bật travelInStudio).
function Travel.enabled(config: Config, placeId: number, isStudio: boolean, studioOptIn: boolean?): boolean
	if isStudio and not (config.travelInStudio or studioOptIn) then
		return false
	end
	return Travel.targetOf(config, placeId, "base") ~= nil and Travel.targetOf(config, placeId, "raid") ~= nil
end

-- Server riêng do game tạo (reserved server): có PrivateServerId, không có chủ.
-- Server riêng có chủ (VIP) có PrivateServerOwnerId khác 0.
function Travel.isReserved(privateServerId: string, privateServerOwnerId: number): boolean
	return privateServerId ~= "" and privateServerOwnerId == 0
end

-- Place trận có nhận người chơi này không. Khi không chuyển place được (Studio, game chưa đủ hai
-- place) thì nhận hết, như chặng A. Khi chuyển được thì chỉ nhận trong server riêng của một trận.
function Travel.raidAccepts(enabled: boolean, reserved: boolean): boolean
	return not enabled or reserved
end

-- Lần thử thứ `tries` (đếm từ 1) bị lỗi với `result` (tên Enum.TeleportResult, hay "Error" khi
-- TeleportAsync báo lỗi). Trả về số giây chờ trước lần thử sau; nil = thôi, không thử nữa.
function Travel.retryDelay(config: Config, tries: number, result: string): number?
	if NO_RETRY[result] or tries > config.teleportRetries then
		return nil
	end
	if result == "Flooded" then
		return config.teleportFloodedDelay
	end
	return config.teleportRetryDelay
end

return Travel
