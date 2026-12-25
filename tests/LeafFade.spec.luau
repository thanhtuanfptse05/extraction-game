--!strict
-- Tán cây mờ đi khi che giữa camera và người chơi (Util/LeafFade, Config/LeafFade).

local Config = require("../src/Shared/Config/LeafFade")
local LeafFade = require("../src/Shared/Util/LeafFade")

local PINE = Config.trees.pine_a

return function(t)
	t.test("đứng dưới tán nhìn ngang: camera dưới đáy tán, cây không mờ", function()
		local head, camera = { x = 5, y = 5, z = 0 }, { x = 5, y = 6.5, z = 10 }
		t.ok(not LeafFade.blocks(camera, head, PINE, Config.margin))
	end)

	t.test("cúi camera nhìn xuống: camera lên giữa lá thì mờ", function()
		local head = { x = 7, y = 5, z = 0 }
		t.ok(LeafFade.blocks({ x = 7, y = 12, z = 3 }, head, PINE, Config.margin))
		-- camera đã ra ngoài tán nhưng lá vẫn nằm giữa
		t.ok(LeafFade.blocks({ x = 12, y = 13, z = 0 }, { x = 1, y = 5, z = 0 }, PINE, Config.margin))
	end)

	t.test("cây ở xa không mờ; mọi tán nằm gọn trong ô tìm kiếm", function()
		t.ok(not LeafFade.blocks({ x = 20, y = 12, z = 0 }, { x = 25, y = 5, z = 0 }, PINE, Config.margin))
		for name, shape in Config.trees do
			t.ok(shape.top > shape.from and shape.radius > shape.tip, name)
			t.ok(shape.radius + Config.margin < Config.cell, name)
		end
	end)
end
