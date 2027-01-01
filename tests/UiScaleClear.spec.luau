--!strict
-- Màn hình thu nhỏ bằng UIScale nằm trong một khung. Gọi ClearAllChildren trên chính khung đó thì UIScale bị hủy theo
-- và màn giữ cỡ gốc mãi, tràn khỏi màn hình nhỏ. Từng xảy ra ở BuildRoomScreen (chạy thử Studio 01/01/2027).
local fs = require("@lune/fs")

local function sources(dir: string, out: { string }): { string }
	for _, name in fs.readDir(dir) do
		local path = `{dir}/{name}`
		if fs.isDir(path) then
			sources(path, out)
		elseif string.sub(name, -5) == ".luau" then
			table.insert(out, path)
		end
	end
	return out
end

return function(t)
	t.test("UI: không màn nào xóa luôn UIScale của khung khi vẽ lại", function()
		local bad: { string } = {}
		for _, path in sources("src/Client", {}) do
			local source = fs.readFile(path)
			for scale in string.gmatch(source, 'local ([%w_]+) = Instance%.new%("UIScale"%)') do
				local host = string.match(source, `%f[%w_]{scale}%.Parent = ([%w_]+)`)
				if host and string.find(source, `%f[%w_]{host}:ClearAllChildren%(%)`) then
					table.insert(bad, `{path}: {host}`)
				end
			end
		end
		t.eq(table.concat(bad, ", "), "")
	end)
end
