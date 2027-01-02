--!strict
-- Giáp gặp đòn và sửa giáp (D-019, phiếu GĐ1.2): đủ ba trường hợp ở mọi cặp cấp, mòn, sửa.
local Armor = require("../src/Shared/Core/Armor")
local Config = require("../src/Shared/Config/Combat")

local tuning: Armor.Tuning = Config.armor
local HEAD = Config.headshotMul

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-6
end

return function(t)
	t.test("ba trường hợp đạn gặp giáp ở mọi cặp cấp 1..7", function()
		for armorTier = 1, 7 do
			for ammoTier = 1, 7 do
				local piece = { tier = armorTier, durability = 50 }
				local hit = Armor.resolve(20, ammoTier, piece, false, HEAD, tuning)
				local where = `giáp {armorTier}, đạn {ammoTier}`
				t.ok(hit.armored, where)
				if ammoTier > armorTier then
					t.ok(near(hit.damage, 20), `{where}: xuyên hẳn, như không mặc`)
					t.ok(hit.penetrated, where)
				elseif ammoTier == armorTier then
					t.ok(hit.damage < 20 and hit.damage >= 10, `{where}: xuyên, bị trừ một chút`)
					t.ok(near(hit.damage, 20 * tuning.equalPass), where)
					t.ok(hit.penetrated, where)
				else
					t.ok(near(hit.damage, 20 * tuning.belowPass[armorTier - ammoTier]), where)
					t.ok(hit.damage < 20 * tuning.equalPass, `{where}: chặn nhiều hơn cùng cấp`)
					t.ok(not hit.penetrated, `{where}: bị chặn`)
				end
				t.ok(hit.wear > 0, `{where}: giáp mòn ở cả ba trường hợp`)
			end
		end
	end)

	t.test("chênh càng nhiều cấp thì càng ít lọt qua", function()
		local last = math.huge
		for ammoTier = 6, 1, -1 do
			local hit = Armor.resolve(30, ammoTier, { tier = 7, durability = 80 }, false, HEAD, tuning)
			t.ok(hit.damage < last, `đạn cấp {ammoTier} gặp giáp cấp 7`)
			last = hit.damage
		end
	end)

	t.test("không mặc giáp thì cấp đạn nào cũng như nhau", function()
		for ammoTier = 1, 7 do
			local hit = Armor.resolve(25, ammoTier, nil, false, HEAD, tuning)
			t.eq(hit.damage, 25)
			t.ok(hit.penetrated)
			t.ok(not hit.armored)
			t.eq(hit.wear, 0)
			t.eq(hit.durability, nil)
		end
	end)

	t.test("giáp đã mòn vẫn chặn như mới cho tới khi hết độ bền", function()
		local fresh = Armor.resolve(25, 2, { tier = 4, durability = 80 }, false, HEAD, tuning)
		local worn = Armor.resolve(25, 2, { tier = 4, durability = 0.5 }, false, HEAD, tuning)
		t.eq(worn.damage, fresh.damage)
		t.ok(not worn.penetrated)
		t.eq(worn.durability, 0, "độ bền không xuống dưới 0")
	end)

	t.test("giáp hết độ bền thì như không mặc, không mòn thêm", function()
		local hit = Armor.resolve(25, 1, { tier = 7, durability = 0 }, false, HEAD, tuning)
		t.eq(hit.damage, 25)
		t.ok(hit.penetrated)
		t.ok(not hit.armored)
		t.eq(hit.wear, 0)
		t.eq(hit.durability, 0)
	end)

	t.test("cấp xuyên càng cao giáp càng mòn nhiều", function()
		local last = 0
		for ammoTier = 1, 7 do
			local wear = Armor.wear(25, ammoTier, tuning)
			t.ok(wear > last, `đạn cấp {ammoTier}`)
			last = wear
		end
		t.eq(Armor.wear(25, 1, tuning), 7.5)
		t.eq(Armor.wear(25, 7, tuning), 25)
	end)

	t.test("mòn trừ đúng độ bền sau mỗi đòn", function()
		local piece = { tier = 3, durability = 50 }
		local hit = Armor.resolve(25, 3, piece, false, HEAD, tuning)
		t.eq(hit.durability, 50 - Armor.wear(25, 3, tuning))
	end)

	t.test("trúng đầu: phần lọt qua giáp đầu tăng 50%", function()
		local helmet = { tier = 3, durability = 40 }
		local body = Armor.resolve(20, 3, helmet, false, HEAD, tuning)
		local head = Armor.resolve(20, 3, helmet, true, HEAD, tuning)
		t.ok(near(head.damage, body.damage * 1.5))
		t.eq(head.wear, body.wear, "trúng đầu không làm giáp mòn thêm")
		local bare = Armor.resolve(20, 1, nil, true, HEAD, tuning)
		t.eq(bare.damage, 30, "không có giáp đầu thì tăng 50% trên cả viên")
	end)

	t.test("cấp ngoài 1..7 bị kẹp về 1..7", function()
		local fraction, penetrated = Armor.passFraction(9, 7, tuning)
		t.eq(fraction, tuning.equalPass)
		t.ok(penetrated)
		fraction, penetrated = Armor.passFraction(0, 2, tuning)
		t.eq(fraction, tuning.belowPass[1])
		t.ok(not penetrated)
	end)

	t.test("sửa bằng đồ cùng cấp: hồi 1 đổi 1, độ bền tối đa giảm", function()
		local result = Armor.repair({ tier = 4, durability = 30, maxDurability = 60 }, 4, 20, tuning)
		assert(result, "phải sửa được")
		t.eq(result.restored, 20)
		t.eq(result.durability, 50)
		t.eq(result.maxLoss, 20 * tuning.repairMaxLoss)
		t.eq(result.maxDurability, 60 - 20 * tuning.repairMaxLoss)
		t.eq(result.pointsUsed, 20)
	end)

	t.test("đồ sửa cao cấp hơn giáp tính như cùng cấp", function()
		local same = Armor.repair({ tier = 2, durability = 10, maxDurability = 40 }, 2, 15, tuning)
		local higher = Armor.repair({ tier = 2, durability = 10, maxDurability = 40 }, 6, 15, tuning)
		assert(same and higher, "phải sửa được")
		t.eq(higher.restored, same.restored)
		t.eq(higher.maxLoss, same.maxLoss)
	end)

	t.test("đồ sửa thấp hơn 1 cấp: hồi giảm 1/3, phần mất tăng 1/3", function()
		local result = Armor.repair({ tier = 5, durability = 10, maxDurability = 70 }, 4, 30, tuning)
		assert(result, "phải sửa được")
		t.eq(result.restored, 20)
		t.ok(math.abs(result.maxLoss - 20 * tuning.repairMaxLoss * 4 / 3) <= 0.005, "làm tròn 2 chữ số")
		t.eq(result.pointsUsed, 30)
	end)

	t.test("đồ sửa thấp hơn 2 cấp: hồi 1/3, phần mất tăng 2/3", function()
		local result = Armor.repair({ tier = 5, durability = 10, maxDurability = 70 }, 3, 30, tuning)
		assert(result, "phải sửa được")
		t.eq(result.restored, 10)
		t.ok(math.abs(result.maxLoss - 10 * tuning.repairMaxLoss * 5 / 3) <= 0.005, "làm tròn 2 chữ số")
	end)

	t.test("đồ sửa thấp hơn từ 3 cấp không sửa được", function()
		t.eq(Armor.repair({ tier = 5, durability = 10, maxDurability = 70 }, 2, 30, tuning), nil)
		t.eq(Armor.repair({ tier = 7, durability = 10, maxDurability = 90 }, 1, 30, tuning), nil)
		t.eq(Armor.kitFactors(4, 1, tuning), nil)
	end)

	t.test("giáp hết hẳn độ bền rồi mới sửa thì mất gấp đôi", function()
		local worn = Armor.repair({ tier = 3, durability = 1, maxDurability = 50 }, 3, 20, tuning)
		local broken = Armor.repair({ tier = 3, durability = 0, maxDurability = 50 }, 3, 20, tuning)
		assert(worn and broken, "phải sửa được")
		t.eq(broken.restored, 20)
		t.eq(broken.maxLoss, worn.maxLoss * 2)
	end)

	t.test("sửa không vượt độ bền tối đa mới, chỉ dùng phần điểm cần", function()
		local result = Armor.repair({ tier = 3, durability = 45, maxDurability = 50 }, 3, 40, tuning)
		assert(result, "phải sửa được")
		t.eq(result.restored, 4.5, "hồi 5 nhưng độ bền tối đa đã giảm 0,5")
		t.eq(result.durability, 49.5)
		t.eq(result.maxDurability, 49.5)
		t.eq(result.pointsUsed, 5)
	end)

	t.test("giáp còn nguyên, hết điểm sửa, độ bền tối đa bằng 0: không sửa", function()
		t.eq(Armor.repair({ tier = 3, durability = 50, maxDurability = 50 }, 3, 20, tuning), nil)
		t.eq(Armor.repair({ tier = 3, durability = 10, maxDurability = 50 }, 3, 0, tuning), nil)
		t.eq(Armor.repair({ tier = 3, durability = 0, maxDurability = 0 }, 3, 20, tuning), nil)
	end)

	t.test("sửa nhiều lần thì giáp cũ dần, độ bền tối đa chỉ giảm", function()
		local state = { tier = 4, durability = 0, maxDurability = 60 }
		local lastMax = state.maxDurability
		for _ = 1, 30 do
			state.durability = 0
			local result = Armor.repair(state, 4, 100, tuning)
			if result == nil then
				break
			end
			t.ok(result.maxDurability < lastMax)
			state.durability, state.maxDurability = result.durability, result.maxDurability
			lastMax = result.maxDurability
		end
		t.ok(lastMax < 60 * 0.25, "sau nhiều lần sửa từ 0 giáp còn rất ít độ bền tối đa")
	end)

	t.test("số tạm trong Config hợp luật D-019", function()
		t.ok(tuning.equalPass < 1 and tuning.equalPass > tuning.belowPass[1])
		for i = 2, #tuning.belowPass do
			t.ok(tuning.belowPass[i] < tuning.belowPass[i - 1], "lọt qua giảm dần theo số cấp chênh")
		end
		t.ok(tuning.belowPass[#tuning.belowPass] > 0, "giáp chặn phần lớn nhưng vẫn lọt một ít")
		t.ok(tuning.belowPass[1] > 0.5, "kém một cấp thì bắn giỏi vẫn thắng (Tuán 26/12)")
		t.ok(tuning.belowPass[2] < 0.5, "kém từ hai cấp thì giáp chặn phần lớn")
		t.eq(#tuning.wearPerDamage, 7)
		t.eq(tuning.brokenRepairMul, 2)
		t.eq(tuning.kitMaxGap, 3)
		t.ok(Config.meleePenTier >= 1 and Config.meleePenTier <= 2, "cận chiến chung một cấp xuyên thấp")
	end)

	t.test("giáp cấp 4 gặp đạn cấp 2: mòn hết rồi mới mất máu như thường", function()
		local piece = { tier = 4, durability = 60 }
		local health = 100
		local hits = 0
		while health > 0 and hits < 100 do
			local hit = Armor.resolve(25, 2, piece, false, HEAD, tuning)
			health -= hit.damage
			piece.durability = hit.durability or 0
			hits += 1
		end
		-- 6 viên làm giáp hết độ bền (mỗi viên mòn 10), mỗi viên lọt 8,75; rồi 2 viên nữa (25 mỗi viên).
		t.eq(hits, 8)
	end)
end
