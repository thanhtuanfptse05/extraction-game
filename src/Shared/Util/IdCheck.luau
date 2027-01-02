--!strict
-- Kiểm một ID có đúng quy ước của Contracts/Ids không (snake_case có tiền tố loại). Dùng trong test dữ liệu và công
-- cụ kiểm; logic thuần, không có luật chơi.

local Ids = require("../Contracts/Ids")

local Prefixes = Ids.Prefixes

local IdCheck = {}

-- Trả về true nếu id đúng quy ước.
function IdCheck.isValid(id: string): boolean
	if #id > 48 then
		return false
	end
	if not string.match(id, "^[a-z][a-z0-9]*_[a-z0-9_]+$") then
		return false
	end
	if string.find(id, "__", 1, true) or string.sub(id, -1) == "_" then
		return false
	end
	for _, prefix in Prefixes do
		if string.sub(id, 1, #prefix) == prefix and #id > #prefix then
			return true
		end
	end
	return false
end

-- Trả về tiền tố loại (ví dụ "wpn") hoặc nil nếu id sai quy ước.
function IdCheck.kindOf(id: string): string?
	if not IdCheck.isValid(id) then
		return nil
	end
	for kind, prefix in Prefixes do
		if string.sub(id, 1, #prefix) == prefix then
			return kind
		end
	end
	return nil
end

return IdCheck
