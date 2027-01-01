--!strict
-- Kiểm thử cơ chế Đồ cứu thương độ bền, Hồi máu dần (HoT) & Ống tiêm tăng sức (D-112 T1–T15, CX-027 A1–A5).

local Consumables = require("../src/Shared/Config/Consumables")
local ConsumableBuffs = require("../src/Shared/Util/ConsumableBuffs")
local HealOverTime = require("../src/Shared/Util/HealOverTime")
local MedDurability = require("../src/Shared/Util/MedDurability")
local Status = require("../src/Shared/Util/Status")

return function(t)
	t.test("08.03 CN4: 5 điểm hồi còn lại không được làm tròn thành một nhịp 50 HP/s", function()
		local hot = HealOverTime.new()
		HealOverTime.add(hot, 5, 50)
		t.eq(HealOverTime.step(hot, 0.27, 40, 100), 5)
		t.eq(HealOverTime.pending(hot), 0)
		t.eq(HealOverTime.step(hot, 1, 45, 100), 0)
	end)
	t.test("Danh mục thật có đủ 19 thuốc, 9 ống, hai đồ uống và đúng độ bền", function()
		local Items = require("../src/Shared/Data/Items")
		local I = require("../src/Shared/Util/Inventory")
		local n, m = 0, 0
		for id, spec in Consumables.meds do
			local def = Items.byId[id]
			t.eq(def.kind, "med")
			t.eq(I.newStack(def, 1).durability, spec.durability)
			n += 1
		end
		for id, spec in Consumables.stims do
			t.eq(Items.byId[id].stack, 1)
			t.eq(spec.id, id)
			m += 1
		end
		t.eq(n, 19)
		t.eq(m, 9)
		for id in Consumables.energyDrinks do
			t.ok(Items.byId[id] ~= nil)
		end
		t.eq(Consumables.meds.med_ct4.healMax, 50)
	end)
	t.test(
		"MedDurability T3 & T6: đủ độ bền thì chữa gãy xương -> vết thương nặng -> đau -> chảy máu -> máu -> thể lực",
		function()
			local st = Status.new()
			st.bleeding = true
			st.fracture = true
			st.pain = true
			st.heavyWound = true

			local plan = MedDurability.planUse(Consumables.meds.med_ct15, 340, 50, 100, 0, 30, 100, st)
			t.eq(#plan.cured, 4)
			t.eq(plan.cured[1], "fracture")
			t.eq(plan.cured[2], "heavy_wound")
			t.eq(plan.cured[3], "pain")
			t.eq(plan.cured[4], "bleeding")
			t.eq(plan.healAmount, 50)
			t.eq(plan.staminaAmount, 100)
			-- 35 + 40 + 20 + 25 + 50 + 15 = 185
			t.eq(plan.spent, 185)
			t.eq(plan.remaining, 155)
			t.eq(plan.destroyed, false)
		end
	)

	t.test(
		"MedDurability T5: thiếu độ bền ưu tiên cầm máu trước; món không hồi máu vẫn chữa 1 vết rồi hết",
		function()
			-- Ví dụ chính thức của T5 trong tài liệu: gãy xương (35) + chảy máu (25)
			local st = Status.new()
			st.fracture = true
			st.bleeding = true

			-- Bộ cứu thương cao cấp còn 30 -> cầm máu hết 25, rồi hồi 5 máu, món hết luôn
			local p1 = MedDurability.planUse(Consumables.meds.med_ct13, 30, 60, 100, 0, 100, 100, st)
			t.eq(#p1.cured, 1)
			t.eq(p1.cured[1], "bleeding")
			t.eq(p1.healAmount, 5)
			t.eq(p1.spent, 30)
			t.eq(p1.remaining, 0)
			t.eq(p1.destroyed, true)

			-- Còn 10 -> chỉ hồi 10 máu
			local p2 = MedDurability.planUse(Consumables.meds.med_ct13, 10, 60, 100, 0, 100, 100, st)
			t.eq(#p2.cured, 0)
			t.eq(p2.healAmount, 10)
			t.eq(p2.destroyed, true)

			-- Bộ y tế chấn thương (không hồi máu) còn 10 -> vẫn cầm được máu rồi hết
			local p3 = MedDurability.planUse(Consumables.meds.med_ct11, 10, 60, 100, 0, 100, 100, st)
			t.eq(#p3.cured, 1)
			t.eq(p3.cured[1], "bleeding")
			t.eq(p3.spent, 10)
			t.eq(p3.remaining, 0)
			t.eq(p3.destroyed, true)
		end
	)

	t.test(
		"MedDurability T4, T6 & T14: trừ phần máu đang hồi dở, không cần gì thì không mất độ bền, CT5/CT9 luôn hồi thể lực",
		function()
			local empty = Status.new()
			-- Đã đầy máu, không vết thương -> T14 không tốn độ bền
			local noop = MedDurability.planUse(Consumables.meds.med_ct4, 50, 100, 100, 0, 100, 100, empty)
			t.eq(noop.spent, 0)
			t.eq(noop.remaining, 50)
			t.eq(noop.destroyed, false)

			-- Máu 60/100 nhưng đang có 25 máu HoT chờ hồi -> chỉ tính 15 máu còn thiếu (T4)
			local partial = MedDurability.planUse(Consumables.meds.med_ct4, 50, 60, 100, 25, 100, 100, empty)
			t.eq(partial.healAmount, 15)
			t.eq(partial.spent, 15)

			-- CT5 luôn hồi thể lực kể cả khi thể lực >= 50% (T6) và bật energyBuff
			local tonic = MedDurability.planUse(Consumables.meds.med_ct5, 30, 100, 100, 0, 80, 100, empty)
			t.eq(tonic.staminaAmount, 50)
			t.eq(tonic.energyBuff, true)
			t.eq(tonic.spent, 15)

			-- T15: chọn món rẻ nhất chữa đủ chảy máu
			local st = Status.new()
			st.bleeding = true
			local pick = MedDurability.pickCheapestQuick({
				{
					id = "med_ct13",
					value = 500,
					durability = 260,
					spec = Consumables.meds.med_ct13,
				},
				{ id = "med_ct1", value = 30, durability = 50, spec = Consumables.meds.med_ct1 },
			}, 100, 100, 0, 100, 100, st)
			t.eq(pick and pick.id, "med_ct1")
		end
	)

	t.test(
		"HealOverTime T12, T13 & CX-027 A2: lấy tốc độ cao nhất (kể cả cùng TS9), máu đầy chỉ tắt HoT cứu thương",
		function()
			local hot = HealOverTime.new()
			HealOverTime.add(hot, 40, 10)
			HealOverTime.add(hot, 20, 25) -- nhanh hơn

			-- Tốc độ phải là max(25, 10, TS9=2) = 25, không cộng dồn
			local g1 = HealOverTime.step(hot, 0.5, 40, 100, 2)
			t.eq(math.abs(g1 - 12.5) < 1e-3, true)

			-- Đầy máu -> xóa sạch pool cứu thương (T12)
			local gFull = HealOverTime.step(hot, 1, 100, 100, 2)
			t.eq(gFull, 0)
			t.eq(HealOverTime.pending(hot), 0)

			-- Khi không còn pool cứu thương nhưng TS9 (2 HP/s) vẫn còn chạy -> dính đạn lại hồi tiếp 2 HP/s (CX-027 A2)
			local gTs9 = HealOverTime.step(hot, 1, 80, 100, 2)
			t.eq(math.abs(gTs9 - 2) < 1e-3, true)

			-- T13: gục/rời trận hủy sạch phần HoT cứu thương
			HealOverTime.add(hot, 30, 10)
			HealOverTime.clear(hot)
			t.eq(HealOverTime.pending(hot), 0)
		end
	)

	t.test(
		"ConsumableBuffs D-112 & CX-027: 6 nhóm TS1-TS9, lấy bậc cao nhất, Mệt 60s khi hết sạch, xóa Mệt khi bấm ống mới",
		function()
			local b = ConsumableBuffs.new()
			-- Khác nhóm cộng dồn; cùng nhóm (carry: TS1 bậc 3 + TS2 bậc 4) lấy bậc cao nhất (1.35)
			ConsumableBuffs.applyStim(b, Consumables.stims.med_ts1, 100)
			ConsumableBuffs.applyStim(b, Consumables.stims.med_ts2, 100)
			ConsumableBuffs.applyStim(b, Consumables.stims.med_ts8, 100)
			ConsumableBuffs.applyStim(b, Consumables.stims.med_ts5, 100)
			ConsumableBuffs.applyStim(b, Consumables.stims.med_ts6, 100)
			ConsumableBuffs.applyStim(b, Consumables.stims.med_ts9, 100)

			local fx = ConsumableBuffs.compute(b, 110)
			t.eq(math.abs(fx.capacityMul - 1.35) < 1e-3, true)
			t.eq(math.abs(fx.spreadMul - 0.85) < 1e-3, true)
			t.eq(math.abs(fx.reloadMul - 0.85) < 1e-3, true)
			t.eq(fx.painGuard, true)
			t.eq(fx.clotting, true)
			t.eq(fx.regenPerSec, 2)
			t.eq(fx.fatigued, false)

			-- Còn 1 ống chạy (tại t=350 TS1/TS2 vẫn còn tới 400) -> chưa Mệt
			local fxMid = ConsumableBuffs.compute(b, 350)
			t.eq(fxMid.fatigued, false)
			t.eq(fxMid.painGuard, false)

			-- Hết sạch mọi ống TS (t=401) -> bật Mệt 60s (-25% hồi thể lực), sức mang về 1 (tự quá tải nếu nặng)
			local fxEnd = ConsumableBuffs.compute(b, 401)
			t.eq(fxEnd.fatigued, true)
			t.eq(fxEnd.capacityMul, 1)
			t.eq(math.abs(fxEnd.staminaRegenMul - 0.75) < 1e-3, true)

			-- Dùng ống TS mới khi đang Mệt -> xóa Mệt ngay (CX-027 A5)
			ConsumableBuffs.applyStim(b, Consumables.stims.med_ts3, 410)
			local fxFresh = ConsumableBuffs.compute(b, 411)
			t.eq(fxFresh.fatigued, false)
			t.eq(math.abs(fxFresh.staminaRegenMul - 1.25) < 1e-3, true)

			-- Đồ tăng lực (CT5/CT9/NU6/NU7): -30% thể lực 30s, làm mới không cộng dồn, hết KHÔNG gây Mệt
			local b2 = ConsumableBuffs.new()
			ConsumableBuffs.applyEnergyTonic(b2, 10)
			ConsumableBuffs.applyEnergyTonic(b2, 20)
			local fxTonic = ConsumableBuffs.compute(b2, 45)
			t.eq(math.abs(fxTonic.staminaCostMul - 0.70) < 1e-3, true)
			t.eq(fxTonic.fatigued, false)
			local fxAfterTonic = ConsumableBuffs.compute(b2, 55)
			t.eq(fxAfterTonic.staminaCostMul, 1)
			t.eq(fxAfterTonic.fatigued, false)
		end
	)
end
