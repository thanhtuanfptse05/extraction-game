--!strict
-- Nạp mọi ModuleScript trong một thư mục (Services hoặc Controllers).
-- Muốn thêm Service/Controller mới: chỉ cần đặt file vào đúng thư mục, không sửa file nào khác.
--
-- Mỗi module trả về một bảng, có thể có:
--   Places      : danh sách place được chạy, ví dụ { "raid" } (phiếu GĐ0.5, docs/places.md).
--                 Không có thì chạy ở mọi place.
--   Init(self)  : chạy lần lượt, đồng bộ; dùng để chuẩn bị, không gọi module khác.
--   Start(self) : chạy sau khi mọi Init xong, mỗi module một luồng riêng.

local Log = require(script.Parent.Log)
local PlaceRole = require(script.Parent.PlaceRole)

export type Module = {
	Places: { string }?,
	Init: ((self: any) -> ())?,
	Start: ((self: any) -> ())?,
	[any]: any,
}

type Entry = {
	name: string,
	module: Module,
}

local Loader = {}

local function collect(folder: Instance): { ModuleScript }
	local found: { ModuleScript } = {}
	for _, child in folder:GetDescendants() do
		if child:IsA("ModuleScript") then
			table.insert(found, child)
		end
	end
	table.sort(found, function(a: ModuleScript, b: ModuleScript): boolean
		return a:GetFullName() < b:GetFullName()
	end)
	return found
end

-- Nạp và khởi động các module trong folder.
-- role: vai của place đang chạy (Util/Place). Có thì chỉ chạy module hợp vai; nil thì chạy hết.
-- Trả về số module chạy được.
function Loader.run(folder: Instance, role: PlaceRole.Role?): number
	local entries: { Entry } = {}
	local skipped: { string } = {}

	for _, moduleScript in collect(folder) do
		local ok, result = pcall(require, moduleScript)
		if not ok then
			Log.error(`Không nạp được {moduleScript.Name}: {result}`)
		elseif typeof(result) ~= "table" then
			Log.error(`{moduleScript.Name} phải trả về một bảng, nhận được {typeof(result)}`)
		else
			local module = result :: Module
			local runs, problem = PlaceRole.runsIn(module.Places, role)
			if problem then
				Log.error(`{moduleScript.Name} không chạy: {problem}`)
			elseif runs then
				table.insert(entries, { name = moduleScript.Name, module = module })
			else
				table.insert(skipped, moduleScript.Name)
			end
		end
	end

	if #skipped > 0 then
		Log.info(`place {role}: không chạy {#skipped} module ({table.concat(skipped, ", ")})`)
	end

	local ready: { Entry } = {}
	for _, entry in entries do
		local init = entry.module.Init
		if init then
			local module = entry.module
			local ok, err = pcall(function()
				init(module)
				return true
			end)
			if ok then
				table.insert(ready, entry)
			else
				Log.error(`{entry.name}:Init lỗi: {err}`)
			end
		else
			table.insert(ready, entry)
		end
	end

	for _, entry in ready do
		local start = entry.module.Start
		if start then
			task.spawn(function()
				local module = entry.module
				local ok, err = pcall(function()
					start(module)
					return true
				end)
				if not ok then
					Log.error(`{entry.name}:Start lỗi: {err}`)
				end
			end)
		end
	end

	return #ready
end

return Loader
