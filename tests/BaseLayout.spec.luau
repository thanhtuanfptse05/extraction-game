--!strict
-- Rải người chơi quanh điểm hiện của căn cứ. Các bài kiểm bố cục sảnh khối xám (GĐ2.1) đã gỡ cùng sảnh đó (03/01/2027).
local BaseLayout = require("../src/Shared/Systems/BaseLayout")

return function(t)
	t.test("rải người chơi quanh điểm hiện trong bán kính cho phép", function()
		local zero = BaseLayout.spreadOffset(0, 4)
		t.eq(zero.x, 0)
		t.eq(zero.z, 0)
		local seen: { string } = {}
		for index = 1, 30 do
			local offset = BaseLayout.spreadOffset(index, 4)
			t.ok(math.sqrt(offset.x ^ 2 + offset.z ^ 2) <= 4 + 1e-9, `điểm {index} quá xa`)
			if index <= 12 then
				local key = `{math.floor(offset.x * 10)}:{math.floor(offset.z * 10)}`
				t.ok(table.find(seen, key) == nil, `điểm {index} trùng điểm trước`)
				table.insert(seen, key)
			end
		end
	end)
end
