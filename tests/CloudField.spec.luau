--!strict
-- Mây khối trên trời của trận (Shared/View/CloudField, Config/Clouds).

local CloudField = require("../src/Shared/View/CloudField")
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
		local cloud: CloudField.Cloud = { kind = 1, x = 100, z = 200, y = 500, yaw = 0, scale = 1 }
		local x0, z0, clear = CloudField.at(Config, cloud, 0, 0, 0)
		local x1, z1 = CloudField.at(Config, cloud, 10, 0, 0)
		t.eq(x0, 100)
		t.eq(clear, 0)
		t.eq(x1 - x0, Config.speed * 10)
		t.eq(z0, 200)
		t.eq(z1, 200)
	end)

	t.test("mây đang thấy không đi theo người chơi", function()
		local cloud: CloudField.Cloud = { kind = 1, x = 100, z = 200, y = 500, yaw = 0, scale = 1 }
		for step = 0, 10 do
			local x, z = CloudField.at(Config, cloud, 0, step * 50, step * -40)
			t.ok(math.abs(x - 100) < 1e-6 and math.abs(z - 200) < 1e-6)
		end
	end)

	t.test(
		"mây chỉ đổi sang bản lặp khác khi đã mất hẳn, đi đâu quanh mắt cũng còn mây",
		function()
			local clouds = CloudField.build(Config, KINDS)
			for step = 0, 400 do
				local eyeX, eyeZ = 1400 + step * 5, -900 + step * 4
				local visible = 0
				for _, cloud in clouds do
					local x, z, transparency = CloudField.at(Config, cloud, 1.76e9, eyeX, eyeZ)
					local nextX, nextZ = CloudField.at(Config, cloud, 1.76e9, eyeX + 5, eyeZ + 4)
					if math.abs(nextX - x) > 1 or math.abs(nextZ - z) > 1 then
						t.ok(transparency > 0.98, "mây nhảy chỗ khi còn thấy")
					end
					if transparency < 0.5 then
						visible += 1
					end
				end
				t.ok(visible >= 10, "trời trống mây")
			end
		end
	)

	t.test("kéo mây về gần mắt: hướng nhìn giữ nguyên", function()
		local eye, at = { 2000, 8, -300 }, { 3500, 1100, 900 }
		for axis = 1, 3 do
			local near = CloudField.pull(eye[axis], at[axis], 0.3)
			t.ok(math.abs((near - eye[axis]) / (at[axis] - eye[axis]) - 0.3) < 1e-9)
			t.eq(CloudField.pull(eye[axis], at[axis], 1), at[axis])
		end
	end)

	t.test("mây thấp nhất, sau khi kéo, vẫn cao hơn mọi vật trong map", function()
		t.ok(
			Config.heightMin * Config.pull + 8 > 126,
			"đồi cao nhất trong map 126 stud, mắt camera cao khoảng 8"
		)
	end)
end
