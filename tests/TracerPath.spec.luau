--!strict
local TracerPath = require("../src/Shared/Util/TracerPath")

type Point = TracerPath.Point

local function p(x: number, y: number, z: number): Point
	return { x = x, y = y, z = z }
end

-- Điểm cuối của vệt đạn.
local function finish(path: TracerPath.Path): Point
	return p(
		path.start.x + path.direction.x * path.length,
		path.start.y + path.direction.y * path.length,
		path.start.z + path.direction.z * path.length
	)
end

return function(t)
	local function near(a: Point, b: Point)
		t.ok(math.abs(a.x - b.x) < 1e-6, `x {a.x} khác {b.x}`)
		t.ok(math.abs(a.y - b.y) < 1e-6, `y {a.y} khác {b.y}`)
		t.ok(math.abs(a.z - b.z) < 1e-6, `z {a.z} khác {b.z}`)
	end

	local head = p(0, 5, 0)
	local hit = p(0, 5, -100)

	t.test("vệt đạn bắt đầu ở đầu nòng, không phải ở đầu nhân vật", function()
		local muzzle = p(0.6, 4.2, -4)
		local path = TracerPath.between(head, hit, muzzle) :: TracerPath.Path
		near(path.start, muzzle)
	end)

	t.test("vệt đạn từ đầu nòng vẫn tới đúng chỗ viên đạn thật chạm", function()
		for _, muzzle in { p(0.6, 4.2, -4), p(-1.5, 3, -2), p(0, 4.7, -6) } do
			local path = TracerPath.between(head, hit, muzzle) :: TracerPath.Path
			near(finish(path), hit)
		end
	end)

	t.test("chưa có model súng thì vẽ từ gốc viên đạn", function()
		local path = TracerPath.between(head, hit, nil) :: TracerPath.Path
		near(path.start, head)
		near(finish(path), hit)
	end)

	t.test(
		"vật chắn nằm sau đầu nòng (dí súng vào tường) thì không vẽ vệt bay ngược",
		function()
			t.eq(TracerPath.between(head, p(0, 5, -3), p(0.6, 4.2, -4)), nil)
		end
	)

	t.test("chỗ chạm trùng gốc thì không vẽ", function()
		t.eq(TracerPath.between(head, head, nil), nil)
	end)
end
