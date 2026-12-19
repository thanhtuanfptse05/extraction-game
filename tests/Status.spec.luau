--!strict
-- Trạng thái xấu (GĐ1.4, D-021, D-033, D-043, D-069).
local Config = require("../src/Shared/Config/Status")
local Status = require("../src/Shared/Util/Status")

type Trait = Status.Trait

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-6
end

-- Bốc thăm cố định: luôn trả `value`.
local function always(value: number): () -> number
	return function()
		return value
	end
end

local function config(overrides: { [string]: any }?): Status.Config
	local copy = table.clone(Config) :: any
	if overrides then
		for key, value in overrides do
			copy[key] = value
		end
	end
	return copy
end

local ALL: { Trait } = {
	{ status = "bleeding", chance = 1 },
	{ status = "fracture", chance = 1 },
	{ status = "trauma", chance = 1 },
}

return function(t)
	t.test("người mới không có trạng thái nào", function()
		local s = Status.new()
		t.eq(#Status.list(s), 0)
		t.ok(Status.isEmpty(s))
	end)

	t.test("đòn bị giáp chặn không gây trạng thái, kể cả tỉ lệ 100%", function()
		local got = Status.fromHit({ penetrated = false, damage = 50, traits = ALL }, always(0), Config)
		t.eq(#got, 0)
	end)

	t.test("đòn xuyên hoặc trúng chỗ không giáp thì bốc thăm theo từng đặc tính", function()
		local got = Status.fromHit({ penetrated = true, damage = 10, traits = ALL }, always(0), Config)
		t.eq(#got, 3)
		t.eq(got[1], "bleeding")
		t.eq(got[2], "fracture")
		t.eq(got[3], "stun")
		-- Số bốc thăm bằng hoặc lớn hơn tỉ lệ thì không dính.
		local traits: { Trait } = { { status = "bleeding", chance = 0.3 } }
		t.eq(#Status.fromHit({ penetrated = true, damage = 10, traits = traits }, always(0.3), Config), 0)
		t.eq(#Status.fromHit({ penetrated = true, damage = 10, traits = traits }, always(0.29), Config), 1)
	end)

	t.test("vũ khí không có đặc tính, hoặc đòn không gây sát thương, thì không gây gì", function()
		t.eq(#Status.fromHit({ penetrated = true, damage = 30, traits = nil }, always(0), Config), 0)
		t.eq(#Status.fromHit({ penetrated = true, damage = 0, traits = ALL }, always(0), Config), 0)
	end)

	t.test("đòn quyết định mức: nhẹ choáng, vừa đau, nặng vết thương nặng", function()
		t.eq(Status.traumaLevel(Config.traumaPainAt - 0.1, Config), "stun")
		t.eq(Status.traumaLevel(Config.traumaPainAt, Config), "pain")
		t.eq(Status.traumaLevel(Config.traumaHeavyAt - 0.1, Config), "pain")
		t.eq(Status.traumaLevel(Config.traumaHeavyAt, Config), "heavy_wound")
		local trauma: { Trait } = { { status = "trauma", chance = 1 } }
		local heavy = Status.fromHit({ penetrated = true, damage = 80, traits = trauma }, always(0), Config)
		t.eq(#heavy, 1)
		t.eq(heavy[1], "heavy_wound")
	end)

	t.test("trúng thêm không leo mức: choáng rồi lại dính đòn nhẹ vẫn chỉ choáng", function()
		local s = Status.new()
		Status.apply(s, "stun", Config)
		local trauma: { Trait } = { { status = "trauma", chance = 1 } }
		for _, id in Status.fromHit({ penetrated = true, damage = 5, traits = trauma }, always(0), Config) do
			Status.apply(s, id, Config)
		end
		t.ok(Status.has(s, "stun"))
		t.ok(not Status.has(s, "pain"))
		t.ok(not Status.has(s, "heavy_wound"))
	end)

	t.test("chanceTestMul chỉ để thử: nhân tỉ lệ, không vượt 100%", function()
		local traits: { Trait } = { { status = "bleeding", chance = 0.2 } }
		local boosted = config({ chanceTestMul = 10 })
		t.eq(#Status.fromHit({ penetrated = true, damage = 10, traits = traits }, always(0.99), boosted), 1)
		t.eq(#Status.fromHit({ penetrated = true, damage = 10, traits = traits }, always(0.99), Config), 0)
	end)

	t.test("không cộng dồn; dính lại choáng thì tính lại thời gian từ đầu", function()
		local s = Status.new()
		t.ok(Status.apply(s, "bleeding", Config))
		t.ok(not Status.apply(s, "bleeding", Config))
		t.ok(Status.apply(s, "stun", Config))
		Status.step(s, 2, true, Config)
		t.ok(near(s.stunLeft, Config.stunDuration - 2))
		t.ok(not Status.apply(s, "stun", Config))
		t.ok(near(s.stunLeft, Config.stunDuration))
	end)

	t.test("chảy máu mất máu đều và không tự hết; không chữa thì chết", function()
		local s = Status.new()
		Status.apply(s, "bleeding", Config)
		t.ok(near(Status.step(s, 2, true, Config), Config.bleedPerSecond * 2))
		local health = 100
		for _ = 1, 1000 do
			health -= Status.step(s, 0.5, true, Config)
		end
		t.ok(Status.has(s, "bleeding"))
		t.ok(health <= 0)
	end)

	t.test("choáng tự hết sau stunDuration giây", function()
		local s = Status.new()
		Status.apply(s, "stun", Config)
		Status.step(s, Config.stunDuration - 0.5, true, Config)
		t.ok(Status.has(s, "stun"))
		Status.step(s, 1, true, Config)
		t.ok(not Status.has(s, "stun"))
		t.eq(s.stunLeft, 0)
	end)

	t.test("hậu quả trong trận: gãy xương, choáng, đau, vết thương nặng", function()
		local s = Status.new()
		Status.apply(s, "fracture", Config)
		local e = Status.effects(s, true, Config)
		t.eq(e.speedMul, Config.fractureSpeedMul)
		t.eq(e.canSprint, false)
		t.eq(e.canRoll, false)
		Status.apply(s, "stun", Config)
		Status.apply(s, "pain", Config)
		Status.apply(s, "heavy_wound", Config)
		e = Status.effects(s, true, Config)
		t.ok(e.stunned)
		t.eq(e.spreadMul, Config.stunSpreadMul)
		t.eq(e.staminaMul, Config.painStaminaMul)
		t.eq(e.maxHealthCut, Config.heavyWoundMaxHealthCut)
		t.eq(Status.maxHealth(100, e), 100 - Config.heavyWoundMaxHealthCut)
	end)

	t.test("máu tối đa không bao giờ dưới 1 vì vết thương nặng", function()
		local s = Status.new()
		Status.apply(s, "heavy_wound", Config)
		local e = Status.effects(s, true, config({ heavyWoundMaxHealthCut = 500 }))
		t.eq(Status.maxHealth(100, e), 1)
	end)

	t.test(
		"ở căn cứ hậu quả tạm dừng: không mất máu, chạy và lăn được, choáng dừng đếm",
		function()
			local s = Status.new()
			for _, id in Status.ORDER do
				Status.apply(s, id, Config)
			end
			Status.step(s, 1, true, Config)
			local left = s.stunLeft
			t.eq(Status.step(s, 60, false, Config), 0)
			t.eq(s.stunLeft, left)
			local e = Status.effects(s, false, Config)
			t.eq(e.bleedPerSecond, 0)
			t.eq(e.speedMul, 1)
			t.eq(e.staminaMul, 1)
			t.eq(e.spreadMul, 1)
			t.ok(e.canSprint and e.canRoll)
			t.eq(e.maxHealthCut, 0)
			t.ok(not e.stunned)
			-- Trạng thái vẫn còn đó, vào trận là chạy lại.
			t.eq(#Status.list(s), 5)
			t.ok(Status.step(s, 1, true, Config) > 0)
		end
	)

	t.test(
		"món rẻ chữa đúng trạng thái của nó; thuốc giảm đau không chữa vết thương nặng",
		function()
			local s = Status.new()
			Status.apply(s, "bleeding", Config)
			Status.apply(s, "pain", Config)
			Status.apply(s, "heavy_wound", Config)
			local cured = Status.cure(s, { "pain" })
			t.eq(#cured, 1)
			t.eq(cured[1], "pain")
			t.ok(Status.has(s, "heavy_wound"))
			t.ok(Status.has(s, "bleeding"))
			-- Dùng món chữa trạng thái không có thì không chữa gì.
			t.eq(#Status.cure(s, { "fracture" }), 0)
		end
	)

	t.test("món đắt chữa hết mọi trạng thái trong một lần dùng", function()
		local s = Status.new()
		for _, id in Status.ORDER do
			Status.apply(s, id, Config)
		end
		t.eq(#Status.cureAll(s), 5)
		t.ok(Status.isEmpty(s))
	end)

	t.test("chết thì xóa hết", function()
		local s = Status.new()
		Status.apply(s, "bleeding", Config)
		Status.apply(s, "stun", Config)
		Status.clear(s)
		t.ok(Status.isEmpty(s))
	end)

	t.test("lưu và đọc lại khi về căn cứ giữ đúng trạng thái và thời gian choáng", function()
		local s = Status.new()
		Status.apply(s, "bleeding", Config)
		Status.apply(s, "heavy_wound", Config)
		Status.apply(s, "stun", Config)
		Status.step(s, 1, true, Config)
		local back = Status.unpack(Status.pack(s))
		t.eq(table.concat(Status.list(back), ","), "bleeding,stun,heavy_wound")
		t.ok(near(back.stunLeft, Config.stunDuration - 1))
	end)

	t.test("trạng thái lạ (của map khác, chưa có trong tầng game) thì bỏ qua", function()
		local s = Status.new()
		t.ok(not Status.apply(s, "poison", Config))
		t.ok(not Status.has(s, "poison"))
		t.ok(Status.isEmpty(s))
		local traits: { Trait } = { { status = "poison", chance = 1 } }
		t.eq(#Status.fromHit({ penetrated = true, damage = 10, traits = traits }, always(0), Config), 0)
	end)

	t.test("dữ liệu hỏng trong hồ sơ thì bỏ qua, không lỗi", function()
		t.ok(Status.isEmpty(Status.unpack(nil)))
		t.ok(Status.isEmpty(Status.unpack("x")))
		local s = Status.unpack({ { id = "poison" }, 5, { id = "stun", left = -3 }, { id = "pain" } })
		t.eq(table.concat(Status.list(s), ","), "pain")
	end)
end
