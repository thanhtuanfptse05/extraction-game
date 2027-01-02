--!strict
-- Trạm soát di chuyển của server (D-219, phiếu GĐ0.8 phần D): luật thuần Shared/Systems/MoveGuard chạy trên đúng số
-- trong Config/Movement, và các chỗ server dời người chơi phải đi qua Core/Relocate.
local fs = require("@lune/fs")

local Lib = require("../tools/kien-truc/lib")
local MoveGuard = require("../src/Shared/Systems/MoveGuard")
local MoveStats = require("../src/Shared/Core/MoveStats")
local Movement = require("../src/Shared/Config/Movement")
local Stamina = require("../src/Shared/Core/Stamina")
local SurvivalConfig = require("../src/Shared/Config/Survival")

local guard = Movement.guard
local stamina = Movement.stamina
local STEP = guard.interval

-- Một người đi thẳng theo trục x với tốc độ `speed` trong `count` lần đo; trả về các kết quả.
local function walk(
	state: MoveGuard.State,
	speed: number,
	count: number,
	extra: { [string]: any }?,
	config: MoveGuard.Config?
): { MoveGuard.Verdict }
	local out = {}
	for _ = 1, count do
		local last = state.last
		local x = if last then last.x + speed * STEP else 0
		local sample: MoveGuard.Sample = {
			now = state.at + STEP,
			at = { x = x, y = 3, z = 0 },
			walkLimit = Movement.walkSpeed,
			sprintLimit = Movement.sprintSpeed,
			rollSpeed = nil,
			moved = false,
			sprintCost = Movement.sprintCost,
			stamina = stamina,
		}
		for key, value in extra or {} do
			(sample :: any)[key] = value
		end
		table.insert(out, MoveGuard.measure(state, sample, config or guard))
	end
	return out
end

local function fresh(): MoveGuard.State
	local state = MoveGuard.new(0, stamina)
	walk(state, 0, 1) -- lần đo đầu chỉ lấy mốc
	return state
end

local function times(word: string, count: number): string
	return table.concat(table.create(count, word), " ")
end

local function kinds(list: { MoveGuard.Verdict }): string
	local out = {}
	for _, verdict in list do
		table.insert(out, verdict.kind)
	end
	return table.concat(out, " ")
end

return function(t)
	t.test("lần đo đầu của nhân vật mới chỉ lấy mốc", function()
		local state = MoveGuard.new(0, stamina)
		local first = walk(state, 500, 1)[1]
		t.eq(first.kind, "skip")
		t.eq(state.strikes, 0)
	end)

	t.test("đi bộ và chạy nhanh đúng tốc độ luật cho phép thì không vượt", function()
		local state = fresh()
		t.eq(kinds(walk(state, Movement.walkSpeed, 8)), times("ok", 8))
		local run = walk(state, Movement.sprintSpeed, 8)
		t.eq(kinds(run), times("ok", 8))
		t.eq(run[1].sprinting, true)
		t.eq(state.strikes, 0)
	end)

	t.test("chạy nhanh trừ thể lực đúng như máy người chơi trừ, đi bộ thì hồi", function()
		local state = fresh()
		local client = Stamina.new(stamina)
		walk(state, Movement.sprintSpeed, 12)
		for _ = 1, 12 do
			Stamina.step(client, STEP, true, Movement.sprintCost, 1, stamina)
		end
		t.ok(math.abs(state.stamina - client.value) < 1e-9, "thanh của server lệch thanh của máy người chơi")
		-- Hồi: server dùng nghiệm đúng, máy người chơi cộng từng khung hình nên thấp hơn một chút, không bao giờ cao hơn.
		walk(state, Movement.walkSpeed, 6)
		for _ = 1, 6 * 15 do
			Stamina.step(client, STEP / 15, false, Movement.sprintCost, 1, stamina)
		end
		t.ok(
			state.stamina >= client.value,
			"thanh của server không được thấp hơn thanh của máy người chơi"
		)
		t.ok(state.stamina - client.value < 0.5, "hồi khi đi bộ lệch máy người chơi quá nửa điểm")
	end)

	t.test("chạy gấp đôi tốc độ cho phép bị báo trong 1 giây", function()
		local state = fresh()
		local list = walk(state, Movement.sprintSpeed * 2, guard.strikes)
		t.eq(kinds(list), times("speed", guard.strikes))
		for index = 1, guard.strikes - 1 do
			t.eq(list[index].report, false)
		end
		local last = list[guard.strikes]
		t.eq(last.report, true)
		t.ok(math.abs(last.over - 2) < 1e-9, "over phải là 2")
		t.ok(guard.strikes * guard.interval <= 1, "số lần đo nhân nhịp đo phải trong 1 giây")
		t.eq(last.pull, nil) -- D-219: chỉ ghi lại
	end)

	t.test(
		"nhanh hơn mức cho phép trong phần nới thì không vượt, quá phần nới thì vượt",
		function()
			local state = fresh()
			t.eq(walk(state, Movement.sprintSpeed * (1 + guard.slack) - 0.01, 1)[1].kind, "ok")
			t.eq(walk(state, Movement.sprintSpeed * (1 + guard.slack) + 0.01, 1)[1].kind, "speed")
		end
	)

	t.test("một lần vượt lẻ không bị báo, lần đo sạch kế tiếp xóa số đếm", function()
		local state = fresh()
		for _ = 1, 10 do
			local spike = walk(state, Movement.sprintSpeed * 3, guard.strikes - 1)
			t.eq(spike[#spike].report, false)
			walk(state, Movement.walkSpeed, 1)
			t.eq(state.strikes, 0)
		end
	end)

	t.test("thể lực của server cạn mà vẫn chạy nhanh thì bị báo kiểu stamina", function()
		local state = fresh()
		-- 100 điểm, 15 điểm mỗi giây: cạn sau 6,67 giây.
		local list = walk(state, Movement.sprintSpeed, 60)
		local firstBad, report = nil, nil
		for index, verdict in list do
			if verdict.kind ~= "ok" and firstBad == nil then
				firstBad = index
			end
			if verdict.report and report == nil then
				report = index
			end
		end
		local allowed = stamina.max / Movement.sprintCost
		t.ok(firstBad ~= nil, "phải có lần vượt")
		t.eq(list[firstBad :: number].kind, "stamina")
		t.ok(
			math.abs((firstBad :: number - 1) * STEP - allowed) <= STEP,
			"lần vượt đầu phải ngay sau khi cạn"
		)
		t.eq(report, firstBad :: number + guard.strikes - 1)
		t.eq(state.stamina, 0)
	end)

	t.test("cạn rồi nghỉ tới mức chạy lại thì chạy nhanh tiếp không vượt", function()
		local state = fresh()
		walk(state, Movement.sprintSpeed, 28) -- 7 giây: cạn
		t.eq(state.exhausted, true)
		t.eq(walk(state, Movement.sprintSpeed, 1)[1].kind, "stamina")
		t.ok(
			guard.staminaSlack < stamina.resprintAt,
			"phần cho thiếu phải nhỏ hơn mức chạy lại, không thì cạn rồi vẫn chạy được ngay"
		)
		-- Đứng yên tới khi thanh của server tới mức chạy lại (được thiếu `staminaSlack` điểm).
		local loops = 0
		while state.stamina + guard.staminaSlack < stamina.resprintAt and loops < 200 do
			t.eq(walk(state, 0, 1)[1].kind, "ok")
			loops += 1
		end
		t.ok(loops > 0, "phải cần nghỉ ít nhất một nhịp")
		t.eq(walk(state, Movement.sprintSpeed, 1)[1].kind, "ok")
		t.eq(state.exhausted, false)
	end)

	t.test("ở căn cứ chạy nhanh không tốn thể lực nên không bao giờ cạn", function()
		local state = fresh()
		local list = walk(state, Movement.sprintSpeed, 400, { sprintCost = 0 })
		t.eq(list[#list].kind, "ok")
		t.eq(state.stamina, stamina.max)
	end)

	t.test("server tự dời nhân vật thì bỏ qua lần đo đó", function()
		local state = fresh()
		walk(state, Movement.walkSpeed, 2)
		local jump = walk(state, 4000, 1, { moved = true })[1] -- 1000 stud trong một nhịp
		t.eq(jump.kind, "skip")
		t.eq(state.strikes, 0)
		t.eq(walk(state, Movement.walkSpeed, 1)[1].kind, "ok")
	end)

	t.test("cú lăn server đã nhận được tính tốc độ riêng và không tính là chạy nhanh", function()
		local state = fresh()
		local rollSpeed = Movement.rollDistance / Movement.rollDuration
		t.ok(rollSpeed > Movement.sprintSpeed, "bài test cần cú lăn nhanh hơn chạy nhanh")
		local fast = rollSpeed * (1 + guard.slack) - 0.01
		t.eq(walk(state, fast, 1)[1].kind, "speed") -- không có cú lăn thì là vượt
		walk(state, 0, 1)
		MoveGuard.spend(state, 30)
		local before = state.stamina
		local rolled = walk(state, fast, 2, { rollSpeed = rollSpeed })
		t.eq(kinds(rolled), "ok ok")
		t.eq(rolled[1].sprinting, false)
		t.ok(state.stamina > before, "lúc lăn thanh của server hồi, không bị trừ như chạy nhanh")
		t.eq(walk(state, rollSpeed * 2, 1, { rollSpeed = rollSpeed })[1].kind, "speed")
	end)

	t.test("lần đo có trùng cú lăn hay không", function()
		t.eq(MoveGuard.overlapsRoll(0, 0.25, nil, 0.4, 0.25), false)
		t.eq(MoveGuard.overlapsRoll(1, 1.25, 1.1, 0.4, 0.25), true)
		t.eq(MoveGuard.overlapsRoll(1.5, 1.75, 1.1, 0.4, 0.25), true) -- còn trong phần nới sau cú lăn
		t.eq(MoveGuard.overlapsRoll(1.8, 2.05, 1.1, 0.4, 0.25), false)
		t.eq(MoveGuard.overlapsRoll(0.5, 0.75, 1.1, 0.4, 0.25), false)
	end)

	t.test("giá cú lăn và đồ hồi thể lực đổi thanh của server", function()
		local state = fresh()
		MoveGuard.spend(state, 30)
		t.eq(state.stamina, stamina.max - 30)
		MoveGuard.addStamina(state, 10, stamina)
		t.eq(state.stamina, stamina.max - 20)
		MoveGuard.addStamina(state, 500, stamina)
		t.eq(state.stamina, stamina.max)
		MoveGuard.spend(state, 10000)
		t.eq(state.stamina, 0)
		t.eq(state.exhausted, false) -- lăn không làm cạn
	end)

	t.test(
		"bật enforce thì lần báo kèm chỗ hợp lệ gần nhất để kéo về; tắt thì không",
		function()
			local on = table.clone(guard)
			on.enforce = true
			local state = fresh()
			walk(state, Movement.walkSpeed, 3, nil, on)
			local good = state.good :: MoveGuard.Point
			local list = walk(state, Movement.sprintSpeed * 2, guard.strikes, nil, on)
			local pull = list[#list].pull :: MoveGuard.Point
			t.eq(list[#list].report, true)
			t.eq(pull.x, good.x)
			t.eq(pull.z, good.z)
			t.eq(guard.enforce, false) -- Tuán chọn: chỉ ghi lại (D-219)
		end
	)

	t.test(
		"hệ số tốn thể lực gom từ thuộc tính nhân vật ra đúng số của từng trường hợp",
		function()
			local function read(values: { [string]: any }): (string) -> any
				return function(name: string): any
					return values[name]
				end
			end
			t.eq(MoveStats.staminaCostMul(MoveStats.costInput(nil, 1, 1.2, SurvivalConfig)), 1.2)
			t.eq(MoveStats.staminaCostMul(MoveStats.costInput(read({}), 1, 1, SurvivalConfig)), 1)
			t.eq(MoveStats.staminaCostMul(MoveStats.costInput(read({}), 0, 1, SurvivalConfig)), 0) -- căn cứ
			local hungry = MoveStats.costInput(read({ Hunger = 0, Thirst = 50 }), 1, 1, SurvivalConfig)
			t.eq(MoveStats.staminaCostMul(hungry), SurvivalConfig.emptyStaminaMul)
			local pained = MoveStats.costInput(
				read({ StatusStaminaMul = 1.5, BuffStaminaCostMul = 0.7, Hunger = 80, Thirst = 80 }),
				1,
				1.25,
				SurvivalConfig
			)
			t.ok(
				math.abs(MoveStats.staminaCostMul(pained) - 1.5 * 0.7 * 1.25) < 1e-12,
				"đau, thuốc, balo nhân với nhau"
			)
		end
	)

	-- Lỗi thấy khi chạy thử Studio 02/01/2027: mang nặng, giữ chạy nhanh khoảng 35 giây (cạn, đi bộ, tự chạy lại nhiều
	-- vòng) thì bị ghi nhầm kiểu stamina. Hai bài dưới mô phỏng người chơi đúng luật: máy người chơi chạy Stamina.step
	-- 60 lần mỗi giây; server đo mỗi 0,25 giây, lệch pha. `hold` là giữ chạy nhanh suốt, không thì bấm nhả ngẫu nhiên.
	-- `jitter` là số giây mỗi lần đo tới sớm hoặc muộn (vị trí lệch đi tốc độ nhân với chừng đó).
	local function honest(
		jitter: number,
		hold: boolean,
		count: (
			tierIndex: number,
			extraCost: number,
			run: number,
			flagged: number,
			reports: number
		) -> ()
	)
		local seed = 12345
		local function random(): number
			seed = (seed * 1103515245 + 12345) % 2147483648
			return seed / 2147483648
		end
		local frame = 1 / 60
		for tierIndex, tier in Movement.tiers do
			for _, extraCost in { 1, 1.5, 2 } do
				for run = 1, 4 do
					local client = Stamina.new(stamina)
					local state = MoveGuard.new(0, stamina)
					local walkLimit = Movement.walkSpeed * tier.speed
					local sprintLimit = Movement.sprintSpeed * tier.speed
					local costMul = tier.cost * extraCost
					local x, now = 0, 0
					local nextSample = random() * STEP
					local wants, toggleAt = true, 0
					local flagged, reports = 0, 0
					while now < 600 do
						if not hold and now >= toggleAt then
							wants = not wants
							toggleAt = now + 0.1 + random() * 1.5
						end
						local sprinting = wants and Stamina.canSprint(client)
						Stamina.step(client, frame, sprinting, Movement.sprintCost, costMul, stamina)
						local speed = if sprinting then sprintLimit else walkLimit
						x += speed * frame
						now += frame
						if now >= nextSample then
							nextSample += STEP
							local verdict = MoveGuard.measure(state, {
								now = now,
								at = { x = x + speed * (random() * 2 - 1) * jitter, y = 3, z = 0 },
								walkLimit = walkLimit,
								sprintLimit = sprintLimit,
								rollSpeed = nil,
								moved = false,
								sprintCost = Movement.sprintCost * costMul,
								stamina = stamina,
							}, guard)
							if verdict.kind ~= "ok" and verdict.kind ~= "skip" then
								flagged += 1
							end
							if verdict.report then
								reports += 1
							end
							if jitter == 0 and state.stamina < client.value - 1e-6 then
								flagged += 1 -- thanh của server phải luôn là cận trên
							end
						end
					end
					count(tierIndex, extraCost, run, flagged, reports)
				end
			end
		end
	end

	t.test(
		"người chơi đúng luật chạy nhanh 10 phút ở mọi mức cân nặng: không lần đo nào vượt, thanh server luôn là cận trên",
		function()
			for _, hold in { true, false } do
				local bad = {}
				honest(0, hold, function(tierIndex, extraCost, run, flagged)
					if flagged > 0 then
						table.insert(bad, `bậc {tierIndex} x{extraCost} lượt {run}: {flagged} lần`)
					end
				end)
				t.eq(table.concat(bad, "; "), "")
			end
		end
	)

	t.test(
		"người chơi đúng luật, mạng tới sớm muộn 30 mili giây mỗi lần đo: không bị ghi lần nào",
		function()
			for _, hold in { true, false } do
				local bad = {}
				honest(0.03, hold, function(tierIndex, extraCost, run, _flagged, reports)
					if reports > 0 then
						table.insert(bad, `bậc {tierIndex} x{extraCost} lượt {run}: bị ghi {reports} lần`)
					end
				end)
				t.eq(table.concat(bad, "; "), "")
			end
		end
	)

	t.test(
		"phần chạy nhanh của một lần đo lấy mức thấp nhất giải thích được quãng đường",
		function()
			local walkLimit, sprintLimit = Movement.walkSpeed, Movement.sprintSpeed
			t.eq(MoveGuard.sprintShare(0, walkLimit, sprintLimit, guard), 0)
			t.eq(MoveGuard.sprintShare(walkLimit * (1 + guard.slack), walkLimit, sprintLimit, guard), 0)
			t.eq(MoveGuard.sprintShare(sprintLimit, walkLimit, sprintLimit, guard), 1)
			t.eq(MoveGuard.sprintShare(sprintLimit * 1.2, walkLimit, sprintLimit, guard), 1)
			-- Nửa lần đo chạy nhanh, nửa đi bộ: phần tính được không vượt quá một nửa thật.
			local half = MoveGuard.sprintShare((walkLimit + sprintLimit) / 2, walkLimit, sprintLimit, guard)
			t.ok(half > 0 and half <= 0.5, "phải là cận dưới của phần chạy nhanh thật")
		end
	)

	t.test(
		"máy không bao giờ hết thể lực (chạy nhanh mãi) vẫn bị ghi ở mọi mức cân nặng",
		function()
			for _, tier in Movement.tiers do
				local state = fresh()
				local cost = Movement.sprintCost * tier.cost
				local list = walk(state, Movement.sprintSpeed * tier.speed, 60, {
					walkLimit = Movement.walkSpeed * tier.speed,
					sprintLimit = Movement.sprintSpeed * tier.speed,
					sprintCost = cost,
				})
				local report = nil
				for index, verdict in list do
					if verdict.report then
						report = index
						break
					end
				end
				t.ok(report ~= nil, "phải bị ghi")
				local seconds = (report :: number) * STEP
				t.ok(seconds <= stamina.max / cost + guard.strikes * STEP + STEP, `ghi muộn: {seconds} giây`)
			end
		end
	)

	t.test("server không tự PivotTo nhân vật người chơi ngoài Core/Relocate", function()
		local bad = {}
		for _, path in Lib.listFiles("src/Server") do
			if not string.find(path, "Core/Relocate.luau", 1, true) then
				local code = Lib.stripComments(fs.readFile(path))
				if string.find(code, "character:PivotTo(", 1, true) then
					table.insert(bad, path)
				end
			end
		end
		t.eq(table.concat(bad, ", "), "")
	end)
end
