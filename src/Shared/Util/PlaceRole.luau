--!strict
-- Vai của place: căn cứ (base) hay trận (raid), và module nào chạy ở place nào (phiếu GĐ0.5).
-- Logic thuần, không đụng engine, test bằng tests/PlaceRole.spec.luau. Phần đọc engine ở Util/Place.
-- Cách dùng: docs/places.md.

local PlaceRole = {}

-- "base" (căn cứ) hoặc "raid" (trận). Để kiểu string vì bộ kiểm kiểu nới kiểu chữ cố định khi
-- trả qua hàm của bảng; giá trị luôn được kiểm bằng isRole.
export type Role = string

export type Ids = { base: number, raid: number, raidByMap: { [string]: number }? }

export type Config = {
	dev: Ids,
	main: Ids,
	fallbackRole: string,
}

-- Mọi vai hợp lệ, theo thứ tự.
PlaceRole.ROLES = { "base", "raid" } :: { Role }

function PlaceRole.isRole(value: any): boolean
	return value == "base" or value == "raid"
end

function PlaceRole.isRaid(ids: Ids, placeId: number): boolean
	if placeId == 0 then
		return false
	end
	if ids.raid == placeId then
		return true
	end
	if ids.raidByMap then
		for _, id in ids.raidByMap do
			if id == placeId then
				return true
			end
		end
	end
	return false
end

-- Vai của một PlaceId theo Config/Places (game Dev hoặc game chính). nil: không có trong bảng.
-- PlaceId 0 (file place chưa publish) không bao giờ khớp, kể cả khi bảng còn số 0.
function PlaceRole.ofPlaceId(config: Config, placeId: number): Role?
	if placeId == 0 then
		return nil
	end
	for _, ids in { config.dev, config.main } do
		if ids.base == placeId then
			return "base"
		elseif PlaceRole.isRaid(ids, placeId) then
			return "raid"
		end
	end
	return nil
end

-- Quyết vai của place đang chạy.
--   declared: giá trị PlaceRole trong file place (do file project Rojo đặt), nil nếu không có.
--   isStudio: đang chạy trong Studio.
-- Server thật: Config thắng, vì Config biết chắc place nào là place nào, còn file place có thể bị đưa nhầm.
-- Studio: file place thắng, để Rojo serve file project nào thì chạy đúng vai đó.
-- Trả về vai và một câu cảnh báo cho Output (nil nếu không có gì lạ).
function PlaceRole.resolve(config: Config, placeId: number, declared: any, isStudio: boolean): (Role, string?)
	local note: string? = nil
	local valid: Role? = nil
	if declared ~= nil then
		if PlaceRole.isRole(declared) then
			valid = declared
		else
			note =
				`PlaceRole "{tostring(declared)}" trong file place không hợp lệ (chỉ có base, raid): bỏ qua`
		end
	end
	local mapped = PlaceRole.ofPlaceId(config, placeId)

	if isStudio then
		if valid then
			return valid, note
		end
		if mapped then
			return mapped, note
		end
	else
		if mapped then
			if valid and valid ~= mapped then
				note = `place {placeId} là {mapped} theo Config/Places nhưng file place ghi {valid}: chạy {mapped}`
			end
			return mapped, note
		end
		if valid then
			return valid, note
		end
	end

	local fallback: Role = if PlaceRole.isRole(config.fallbackRole) then config.fallbackRole else "raid"
	return fallback, note or `không rõ vai của place {placeId}: chạy như place {fallback}`
end

-- Module có chạy ở place này không, theo trường Places của module.
--   places nil: chạy ở mọi place. Có thì phải là danh sách vai hợp lệ, không rỗng.
--   role nil: chạy mọi module (Loader gọi không kèm vai).
-- Trả về (có chạy, lỗi khai báo). Có lỗi khai báo thì không chạy.
function PlaceRole.runsIn(places: any, role: Role?): (boolean, string?)
	if places == nil then
		return true, nil
	end
	if type(places) ~= "table" or #places == 0 then
		return false, 'Places phải là danh sách vai, ví dụ { "raid" }'
	end
	local found = role == nil
	for key, value in places do
		if type(key) ~= "number" or not PlaceRole.isRole(value) then
			return false, `Places có vai không hợp lệ "{tostring(value)}" (chỉ có base, raid)`
		end
		if value == role then
			found = true
		end
	end
	return found, nil
end

return PlaceRole
