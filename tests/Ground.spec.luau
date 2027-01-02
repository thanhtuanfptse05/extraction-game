--!strict
-- Đứng dưới đất, không leo lên đồ vật (Shared/Core/Ground, Config/Movement.ground).

local Ground = require("../src/Shared/Core/Ground")
local Movement = require("../src/Shared/Config/Movement")

local C = Movement.ground
local ROOT, HIP, FLOOR = 2, 2, -0.11 -- cỡ R15 mặc định, sàn Map08

return function(t)
	t.test(
		"đứng trên sàn, trong nhà sàn cao 0,4 thì được; đứng trên thùng cao 3 thì bị đưa về",
		function()
			local function at(top: number): number
				return Ground.feet(FLOOR + top + HIP + ROOT / 2, ROOT, HIP, FLOOR)
			end
			t.ok(math.abs(at(0)) < 1e-6)
			t.eq(Ground.judge(at(0), nil, C), "ok")
			t.eq(Ground.judge(at(0.4), 0.2, C), "ok")
			t.eq(Ground.judge(at(3), 0.5, C), "back")
			t.eq(Ground.judge(at(2), 0.5, C), "back")
			t.eq(
				Ground.judge(at(1), 0.5, C),
				"back",
				"chân đã lên sườn đá thì không nhớ làm chỗ đứng đúng"
			)
		end
	)

	t.test("vừa vào trận hoặc vừa dịch chuyển thì không kéo về", function()
		t.eq(Ground.judge(6, nil, C), "wait")
		t.eq(Ground.judge(6, 400, C), "wait")
	end)

	t.test("kẹt ở mép vật: bị kéo về mãi một chỗ thì lùi dần theo dấu chân cũ", function()
		local trail = Ground.trail()
		for i = 0, 40 do
			Ground.stood(trail, { x = i * 0.25, y = 0, z = 0 }) -- đi thẳng 10 stud
		end
		t.eq(#trail.spots, 11)
		local out: Ground.Spot? = nil
		local frames = 0
		while out == nil and frames < 200 do
			out = Ground.pulled(trail, 1 / 60, C.patience)
			frames += 1
		end
		t.ok(frames / 60 <= C.patience + 0.05, "phải thoát ngay sau thời gian chờ")
		t.eq((out :: Ground.Spot).x, 10)
		frames = 0
		out = nil
		while out == nil and frames < 200 do
			out = Ground.pulled(trail, 1 / 60, C.patience)
			frames += 1
		end
		t.eq((out :: Ground.Spot).x, 9, "vẫn kẹt thì lùi thêm một dấu")
	end)

	t.test("dấu chân chỉ giữ một đoạn ngắn, hết dấu thì thôi", function()
		local trail = Ground.trail()
		for i = 1, 100 do
			Ground.stood(trail, { x = i, y = 0, z = 0 })
		end
		t.ok(#trail.spots <= 12)
		t.eq(trail.spots[#trail.spots].x, 100)
		t.eq(Ground.pulled(Ground.trail(), 10, C.patience), nil)
	end)

	t.test("khối chặn phủ từ mức bước tới đáy khối gốc", function()
		local height, offset = Ground.skirt(ROOT, HIP, C.step)
		t.ok(height ~= nil)
		local h = height :: number
		t.ok(math.abs((offset + h / 2) - -ROOT / 2) < 1e-6, "đỉnh khối chạm đáy khối gốc")
		t.ok(math.abs((offset - h / 2) - (C.step - HIP - ROOT / 2)) < 1e-6, "đáy khối cao đúng mức bước")
	end)

	t.test(
		"khối gốc đã thấp gần tới mức bước thì không cần khối chặn; đang ngồi với mức bước của Config thì vẫn cần",
		function()
			local crouched = HIP - Movement.crouch.drop
			t.eq(Ground.skirt(ROOT, crouched, crouched - 0.05), nil)
			t.ok(Ground.skirt(ROOT, crouched, C.step) ~= nil)
		end
	)

	t.test(
		"mức bước nằm giữa sàn cao 0,4 và mức kéo về, để không rung khi ép vào vật",
		function()
			t.ok(C.step > 0.4 and C.step < C.limit)
		end
	)

	t.test(
		"đường đi của địch bỏ các điểm nằm trên đồ vật, đích trên đồ vật thì dừng ở cạnh",
		function()
			local kept, ends = Ground.lowPath({ 0, 0.3, 2.4, 2.4, 0 }, FLOOR, 1)
			t.eq(#kept, 3)
			t.eq(kept[3], 5)
			t.ok(ends)
			kept, ends = Ground.lowPath({ 0, 0, 3 }, FLOOR, 1)
			t.eq(#kept, 2)
			t.ok(not ends)
			kept, ends = Ground.lowPath({}, FLOOR, 1)
			t.eq(#kept, 0)
			t.ok(ends)
		end
	)
end
