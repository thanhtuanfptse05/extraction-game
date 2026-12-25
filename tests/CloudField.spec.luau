--!strict
-- Mây khối trên trời của trận (Util/CloudField, Config/Clouds).

local CloudField = require("../src/Shared/Util/CloudField")
local Config = require("../src/Shared/Config/Clouds")

local KINDS = 4

return function(t)
	t.test("mỗi ô một cụm, mẫu và số đo trong khoảng của Config, tính lại ra y hệt", function()
		local clouds = CloudField.build(Config, KINDS)
		t.eq(#clouds, Config.rows * Config.rows)
		local seen: { [number]: boolean } = {}
		for index, cloud in clouds do
			t.ok(cloud.kind >= 1 and cloud.kind <= KINDS and cloud.kind % 1 == 0)
			t.ok(cloud.y >= Config.heightMin and cloud.y <= Config.heightMax)
			t.ok(cloud.scale >= Config.scaleMin and cloud.scale <= Config.scaleMax)
			t.eq(cloud.x, CloudField.build(Config, KINDS)[index].x)
			seen[cloud.kind] = true
		end
		for kind = 1, KINDS do
			t.ok(seen[kind], "mẫu nào cũng được dùng")
		end
	end)

	t.test("không có mẫu mây thì không có mây", function()
		t.eq(#CloudField.build(Config, 0), 0)
	end)

	t.test("mây trôi đều về phía đông, đứng yên theo chiều kia", function()
		local cloud: CloudField.Cloud = { kind = 1, x = Config.span / 2, z = 1000, y = 500, yaw = 0, scale = 1 }
		local x0, z0, clear = CloudField.at(Config, cloud, 0)
		local x1, z1 = CloudField.at(Config, cloud, 10)
		t.eq(x0, 0)
		t.eq(clear, 0)
		t.eq(x1 - x0, Config.speed * 10)
		t.eq(z0, z1)
	end)

	t.test("mây mất hẳn đúng lúc vòng từ mép đông về mép tây", function()
		local cloud: CloudField.Cloud = { kind = 1, x = 0, z = 0, y = 500, yaw = 0, scale = 1 }
		local lap = Config.span / Config.speed
		local before, _, fadeOut = CloudField.at(Config, cloud, lap - 0.1)
		local after, _, fadeIn = CloudField.at(Config, cloud, lap + 0.1)
		t.ok(before > 0 and after < 0)
		t.ok(fadeOut > 0.99 and fadeIn > 0.99)
		local _, _, half = CloudField.at(Config, cloud, Config.fade / 2 / Config.speed)
		t.ok(math.abs(half - 0.5) < 1e-6)
	end)

	t.test(
		"kéo mây về gần mắt: hướng nhìn giữ nguyên, mây thấp nhất vẫn cao hơn mọi vật trong map",
		function()
			local eye, at = { 2000, 8, -300 }, { 3500, 1100, 900 }
			local near = {}
			for axis = 1, 3 do
				near[axis] = CloudField.pull(eye[axis], at[axis], Config.pull)
			end
			for axis = 1, 3 do
				t.ok(math.abs((near[axis] - eye[axis]) / (at[axis] - eye[axis]) - Config.pull) < 1e-9)
			end
			t.ok(
				Config.heightMin * Config.pull + 8 > 126,
				"đồi cao nhất trong map 126 stud, mắt camera cao khoảng 8"
			)
		end
	)
end
