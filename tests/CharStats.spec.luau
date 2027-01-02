--!strict
-- Chỉ số cộng dồn của nhân vật (phiếu GĐ0.8 phần B): mỗi hàm phải ra đúng số mà chuỗi phép nhân cũ ở từng nơi từng ra.
local CharStats = require("../src/Shared/Core/CharStats")
local Consumables = require("../src/Shared/Config/Consumables")
local Movement = require("../src/Shared/Config/Movement")
local StatusConfig = require("../src/Shared/Config/Status")

-- Các hệ số thật trong Config cộng vài số lẻ, để phép so chạy trên đúng những số game dùng.
local function mulValues(field: string): { number }
	local out = { 1, 0.5, 0.85, 1.15, 1.3, 2 }
	for _, spec in Consumables.stims :: { [string]: any } do
		local value = spec[field]
		if type(value) == "number" and not table.find(out, value) then
			table.insert(out, value)
		end
	end
	return out
end

return function(t)
	t.test("thuộc tính thiếu, sai kiểu hoặc không dương thì hệ số là 1", function()
		t.eq(CharStats.mul(nil), 1)
		t.eq(CharStats.mul("2"), 1)
		t.eq(CharStats.mul(0), 1)
		t.eq(CharStats.mul(-3), 1)
		t.eq(CharStats.mul(0.7), 0.7)
	end)

	t.test("độ lệch: đúng bằng phép nhân cũ của CombatController và của lính (lệch 0)", function()
		local count = 0
		for _, base in { 0, 0.4, 1.25, 3, 7.5 } do
			for _, status in { 1, StatusConfig.stunSpreadMul, 1.5 } do
				for _, buff in mulValues("spreadMul") do
					for _, crouching in { false, true } do
						-- CombatController.currentSpread trước phiếu GĐ0.8.
						local mul = status * buff
						if crouching then
							mul *= Movement.crouch.spreadMul
						end
						local old = base * mul
						local new = CharStats.spread({
							base = base,
							statusMul = status,
							buffMul = buff,
							crouching = crouching,
							crouchMul = Movement.crouch.spreadMul,
						})
						t.eq(new, old)
						count += 1
					end
				end
				-- WeaponService.enemyFire trước phiếu GĐ0.8: (độ lệch + phần thêm của lính) × choáng.
				local extra = 1.5
				t.eq(
					CharStats.spread({
						base = base + extra,
						statusMul = status,
						buffMul = 1,
						crouching = false,
						crouchMul = 1,
					}),
					(base + extra) * status
				)
			end
		end
		t.ok(count >= 180, `mới so {count} tổ hợp`)
	end)

	t.test(
		"thời gian thay đạn và sức mang: đúng bằng phép nhân cũ; tính ngược ra đúng số gốc",
		function()
			for _, base in { 0.8, 1.7, 2.35, 4.2, 30, 45.5 } do
				for _, buff in mulValues("reloadMul") do
					t.eq(CharStats.reloadSeconds(base, buff), base * buff)
					t.eq(CharStats.reloadBase(base * buff, buff), base * buff / buff)
				end
				for _, buff in mulValues("capacityMul") do
					t.eq(CharStats.capacity(base, buff), base * buff)
				end
			end
		end
	)

	t.test(
		"thông số thể lực: hệ số 1 giữ nguyên bảng, hệ số khác đúng bằng phép nhân cũ",
		function()
			local base = Movement.stamina
			t.ok(CharStats.stamina(base, 1, 1) == base, "không thuốc thì dùng lại đúng bảng gốc")
			for _, maxMul in mulValues("staminaMaxMul") do
				for _, regenMul in mulValues("staminaRegenMul") do
					local out = CharStats.stamina(base, maxMul, regenMul)
					t.eq(out.max, base.max * maxMul)
					t.eq(out.regenFull, base.regenFull * regenMul)
					t.eq(out.regenEmpty, base.regenEmpty * regenMul)
				end
			end
			t.eq(base.max, Movement.stamina.max, "bảng gốc không bị sửa")
		end
	)

	t.test("giá thể lực của cú lăn ở server: so với chuỗi nhân cũ của CombatService", function()
		local worst = 0
		local count = 0
		for _, place in { 0, 1 } do
			for _, tonic in { 1, 0.7, 0.85 } do
				for _, pack in { 1, 0.9, 0.95, 1.05, 1.1, 1.2 } do
					-- CombatService trước phiếu GĐ0.8: nhân lần lượt từng hệ số vào giá gốc.
					local old = Movement.rollCost * place
					old *= tonic
					old *= pack
					local new = CharStats.rollCost({
						base = Movement.rollCost,
						placeMul = place,
						tonicMul = tonic,
						packMul = pack,
					})
					worst = math.max(worst, math.abs(new - old))
					count += 1
				end
			end
		end
		-- Hai cách nhóm phép nhân số thực có thể lệch nhau ở chữ số cuối cùng; không hơn.
		t.ok(worst < 1e-12, `lệch lớn nhất {worst} trên {count} tổ hợp`)
		t.eq(CharStats.rollCost({ base = Movement.rollCost, placeMul = 0, tonicMul = 0.7, packMul = 1.1 }), 0)
	end)
end
