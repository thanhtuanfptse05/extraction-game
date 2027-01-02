--!strict
-- Tán cây mờ đi khi che giữa camera và người chơi (Shared/View/LeafFade, Config/LeafFade).

local Config = require("../src/Shared/Config/LeafFade")
local LeafFade = require("../src/Shared/View/LeafFade")
local Movement = require("../src/Shared/Config/Movement")

local PINE = Config.trees.pine_a

return function(t)
	t.test("lại gần thì cây mờ, thông tán cao như cây tán tròn", function()
		-- điểm nhìn cao 5, camera sau lưng `distance` stud, cúi 15 độ như lúc vào trận
		local back, pitch = Movement.camera.distance, math.rad(15)
		for name, shape in Config.trees do
			for _, near in { 2, 4, 6 } do
				local head = { x = near, y = 5, z = 0 }
				local camera = { x = near, y = 5 + back * math.sin(pitch), z = back * math.cos(pitch) }
				t.ok(LeafFade.blocks(camera, head, shape, Config.margin), `{name} cách {near}`)
			end
			local far = shape.radius + 6
			local camera = { x = far, y = 5 + back * math.sin(pitch), z = back * math.cos(pitch) }
			t.ok(not LeafFade.blocks(camera, { x = far, y = 5, z = 0 }, shape, Config.margin), `{name} ở xa`)
		end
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
