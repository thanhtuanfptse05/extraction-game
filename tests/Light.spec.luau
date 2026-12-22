--!strict
-- Đèn pin cầm tay và mũ có đèn (GĐ1.5; D-014, D-020, D-057, D-083).
local Config = require("../src/Shared/Config/Light")
local Types = require("../src/Shared/Contracts/Types")
local Light = require("../src/Shared/Util/Light")

local DEFS: { [string]: Types.ItemDef } = {
	flash = {
		id = "flash",
		kind = "light",
		nameKey = "x",
		weight = 0.3,
		value = 1,
		stack = 1,
		durability = 300,
		light = { range = 40, brightness = 2, angle = 45, drain = 1 },
	},
	lamp = {
		id = "lamp",
		kind = "headgear",
		nameKey = "x",
		weight = 0.5,
		value = 1,
		stack = 1,
		durability = 400,
		light = { range = 30, brightness = 1.6, angle = 60, drain = 1 },
	},
	helmet = { id = "helmet", kind = "helmet", nameKey = "x", weight = 1, value = 1, stack = 1 },
}

local function stack(uid: string, id: string, durability: number?): Types.Stack
	return { uid = uid, id = id, count = 1, durability = durability }
end

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-6
end

return function(t)
	t.test("chỉ bật được khi còn độ bền", function()
		t.ok(Light.canTurnOn(10))
		t.ok(not Light.canTurnOn(0))
		t.ok(not Light.canTurnOn(nil))
	end)

	t.test("bật thì hao độ bền đều; hết thì báo một lần và dừng ở 0", function()
		local durability, emptied = Light.drain(10, 4, 1, Config)
		t.ok(near(durability, 10 - 4 * 1))
		t.ok(not emptied)
		durability, emptied = Light.drain(durability, 100, 1, Config)
		t.eq(durability, 0)
		t.ok(emptied)
		durability, emptied = Light.drain(durability, 1, 1, Config)
		t.eq(durability, 0)
		t.ok(not emptied)
	end)

	t.test("tốc độ hao theo món; drainTestMul chỉ để thử", function()
		t.ok(near(Light.drain(100, 10, 3, Config), 70))
		local fast = table.clone(Config) :: any
		fast.drainTestMul = 30
		t.ok(near(Light.drain(1000, 1, 1, fast), 970))
	end)

	t.test("phần độ bền còn lại cho HUD", function()
		t.eq(Light.fraction(300, 600), 0.5)
		t.eq(Light.fraction(nil, 600), 0)
		t.eq(Light.fraction(700, 600), 1)
	end)

	t.test("đèn bật thì vùng nhìn rõ không ngắn hơn chùm đèn", function()
		t.eq(Light.coneRange(30, true, 40), 40)
		t.eq(Light.coneRange(30, false, 40), 30)
		t.eq(Light.coneRange(60, true, 40), 60)
	end)

	t.test("bật đèn lộ vị trí: tối hẳn thì địch thấy xa hơn, ban ngày không đổi", function()
		t.eq(Light.detectRange(40, true, 0, Config), 40)
		t.ok(near(Light.detectRange(40, true, 1, Config), 40 * Config.revealRangeMul))
		t.ok(near(Light.detectRange(40, true, 0.5, Config), 40 * (1 + (Config.revealRangeMul - 1) * 0.5)))
		t.eq(Light.detectRange(40, false, 1, Config), 40)
	end)

	t.test("phím đèn: đang cầm đèn pin thì là đèn pin, không thì mũ có đèn", function()
		local inv: Types.Inventory = {
			equipment = { head = stack("h", "lamp", 400) },
			cells = { [3] = stack("f", "flash", 100) },
			safe = {},
			quick = {},
		}
		local hand = Light.activeSource(inv, "light", "f", DEFS)
		t.eq(hand and hand.where, "hand")
		t.eq(hand and hand.stack.uid, "f")
		t.eq(hand and hand.light.range, 40)
		local head = Light.activeSource(inv, "gun1", "g", DEFS)
		t.eq(head and head.where, "head")
		t.eq(head and head.stack.uid, "h")
		-- Đèn pin trong ngăn dùng nhanh (hợp đồng v5) cũng cầm được.
		inv.cells[3] = nil
		inv.quick[2] = stack("f", "flash", 100)
		local pouch = Light.activeSource(inv, "light", "f", DEFS)
		t.eq(pouch and pouch.where, "hand")
		-- Đèn pin đang cầm đã rời túi: về mũ có đèn.
		local gone = Light.activeSource(inv, "light", "khong-co", DEFS)
		t.eq(gone and gone.where, "head")
		inv.equipment.head = stack("m", "helmet")
		t.eq(Light.activeSource(inv, "", "", DEFS), nil)
		t.eq(Light.activeSource(nil, "light", "f", DEFS), nil)
	end)

	t.test(
		"lấy đèn pin ra: món còn độ bền trước, ô balo số nhỏ trước ngăn dùng nhanh",
		function()
			local inv: Types.Inventory = {
				equipment = {},
				cells = { [7] = stack("a", "flash", 0), [2] = stack("b", "flash", 50), [5] = stack("c", "flash", 80) },
				safe = {},
				quick = { [1] = stack("d", "flash", 300) },
			}
			local picked = Light.pickToHold(inv, "flash")
			t.eq(picked and picked.uid, "b")
			inv.cells[2] = nil
			inv.cells[5] = nil
			picked = Light.pickToHold(inv, "flash")
			t.eq(picked and picked.uid, "d")
			inv.quick[1] = nil
			picked = Light.pickToHold(inv, "flash")
			t.eq(picked and picked.uid, "a")
			t.eq(Light.pickToHold(inv, "lamp"), nil)
		end
	)

	t.test("nấc độ bền gửi cho máy người chơi và màu thanh", function()
		t.eq(Light.step(300, 300, 20), 20)
		t.eq(Light.step(299, 300, 20), 20)
		t.eq(Light.step(285, 300, 20), 19)
		t.eq(Light.step(0.1, 300, 20), 1)
		t.eq(Light.step(0, 300, 20), 0)
		t.eq(Light.level(0.5, Config.lowFraction), "ok")
		t.eq(Light.level(0.1, Config.lowFraction), "low")
		t.eq(Light.level(0, Config.lowFraction), "empty")
	end)
end
