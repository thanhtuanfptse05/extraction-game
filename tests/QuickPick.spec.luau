--!strict
-- Nút dùng nhanh trên điện thoại chọn "món đang cần nhất" (GĐ2.9, thứ tự và ngưỡng TẠM trong Config/Touch).
local Config = require("../src/Shared/Config/Touch")
local QuickPick = require("../src/Shared/Util/QuickPick")

local defs: any = {
	bandage = { id = "bandage", use = { duration = 2, cures = { "bleed" } } },
	splint = { id = "splint", use = { duration = 3, cures = { "fracture" } } },
	medkit = { id = "medkit", use = { duration = 4, health = 40 } },
	water = { id = "water", use = { duration = 2, thirst = 50 } },
	can = { id = "can", use = { duration = 2, hunger = 40 } },
	ammo = { id = "ammo" },
}

local function stack(id: string, count: number?): any
	return { uid = id, id = id, count = count or 1 }
end

local function needs(statuses: { string }?, health: number?, hunger: number?, thirst: number?): QuickPick.Needs
	return { statuses = statuses or {}, health = health or 1, hunger = hunger or 1, thirst = thirst or 1 }
end

local limits = Config.quickPick

return function(t)
	local quick: any = { stack("ammo"), stack("water"), stack("medkit"), stack("bandage"), stack("can") }

	t.test("đang chảy máu và có băng: chọn băng, gấp, chữ chữa trạng thái", function()
		local pick = QuickPick.pick(quick, 5, defs, needs({ "bleed" }), limits) :: QuickPick.Pick
		t.eq(pick.slot, 4)
		t.ok(pick.urgent)
		t.eq(pick.reason, "cure")
		t.eq(pick.status, "bleed")
	end)

	t.test("trạng thái không có món chữa trong ngăn thì xét tiếp máu thấp", function()
		local pick = QuickPick.pick(quick, 5, defs, needs({ "fracture" }, 0.3), limits) :: QuickPick.Pick
		t.eq(pick.slot, 3)
		t.eq(pick.reason, "heal")
	end)

	t.test("khát xét trước đói", function()
		local pick = QuickPick.pick(quick, 5, defs, needs(nil, 1, 0.1, 0.1), limits) :: QuickPick.Pick
		t.eq(pick.reason, "drink")
		t.eq(pick.slot, 2)
		local hungry = QuickPick.pick(quick, 5, defs, needs(nil, 1, 0.1, 1), limits) :: QuickPick.Pick
		t.eq(hungry.reason, "eat")
		t.eq(hungry.slot, 5)
	end)

	t.test(
		"khát: chai nước ở ngăn sau thắng đồ hộp chỉ bù một ít khát ở ngăn trước",
		function()
			local list: any = {
				soup = { id = "soup", use = { duration = 2, hunger = 40, thirst = 10 } },
				water = defs.water,
			}
			local slots: any = { stack("soup"), stack("water") }
			local thirsty = QuickPick.pick(slots, 2, list, needs(nil, 1, 1, 0.1), limits) :: QuickPick.Pick
			t.eq(thirsty.slot, 2)
			local only =
				QuickPick.pick({ stack("soup") } :: any, 1, list, needs(nil, 1, 1, 0.1), limits) :: QuickPick.Pick
			t.eq(only.slot, 1)
			t.eq(only.reason, "drink")
		end
	)

	t.test("bình thường: món hồi máu, không gấp, không chữ", function()
		local pick = QuickPick.pick(quick, 5, defs, needs(), limits) :: QuickPick.Pick
		t.eq(pick.slot, 3)
		t.ok(not pick.urgent)
		t.eq(pick.reason, nil)
	end)

	t.test("không có món hồi máu thì món đầu tiên trong ngăn", function()
		local pick =
			QuickPick.pick({ nil, stack("ammo"), stack("water") } :: any, 3, defs, needs(), limits) :: QuickPick.Pick
		t.eq(pick.slot, 2)
	end)

	t.test("ngăn trống hoặc ngăn vượt số ngăn đang có thì không chọn", function()
		t.eq(QuickPick.pick({}, 4, defs, needs({ "bleed" }), limits), nil)
		t.eq(QuickPick.pick({ nil, nil, nil, nil, stack("bandage") } :: any, 4, defs, needs({ "bleed" }), limits), nil)
		t.eq(QuickPick.pick({ stack("bandage", 0) } :: any, 1, defs, needs({ "bleed" }), limits), nil)
	end)
end
