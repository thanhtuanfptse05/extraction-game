--!strict
-- Đứng dưới đất, không leo lên đồ vật (Util/Ground, Config/Movement.ground).

local Ground = require("../src/Shared/Util/Ground")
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
end
