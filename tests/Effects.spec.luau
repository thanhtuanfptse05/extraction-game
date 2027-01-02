--!strict
-- Cửa trạng thái xấu, thuốc tăng lực, hồi máu dần (docs/kien-truc.md mục 3.3, phiếu GĐ0.8 phần A).
local Consumables = require("../src/Shared/Config/Consumables")
local Effects = require("../src/Shared/Core/Effects")
local EventBus = require("../src/Shared/Core/EventBus")
local Pipeline = require("../src/Shared/Core/Pipeline")
local Status = require("../src/Shared/Core/Status")
local StatusConfig = require("../src/Shared/Config/Status")

local function stimWith(field: string): Consumables.StimSpec
	for _, spec in Consumables.stims :: { [string]: any } do
		if spec[field] then
			return spec
		end
	end
	error(`không có ống nào mang {field}`)
end

-- Cửa kèm sổ ghi mọi bản tin đã phát, theo thứ tự.
local function setup()
	local bus = EventBus.new()
	local log: { { name: string, payload: any } } = {}
	for _, name in { "EffectChanged", "StatusChanged", "BuffChanged" } do
		EventBus.on(bus, name, function(payload: any)
			table.insert(log, { name = name, payload = payload })
		end)
	end
	local function names(): string
		local out = {}
		for _, item in log do
			table.insert(out, item.name)
		end
		return table.concat(out, ",")
	end
	return Effects.newGate(bus, StatusConfig), log, names
end

local function list(gate: Effects.Gate, subject: any): string
	local state = Effects.status(gate, subject)
	return if state then table.concat(Status.list(state), ",") else "(chưa có)"
end

return function(t)
	t.test("gây trạng thái: ghi, trả về cái vừa thêm, phát EffectChanged rồi StatusChanged", function()
		local gate, log, names = setup()
		local ok, result = Effects.run(gate, { kind = "inflict", subject = "a", ids = { "bleeding", "pain" }, now = 0 })
		t.eq(ok, true)
		t.eq(table.concat(result.ids, ","), "bleeding,pain")
		t.eq(list(gate, "a"), "bleeding,pain")
		t.eq(names(), "EffectChanged,StatusChanged")
		t.eq(table.concat(log[2].payload.ids, ","), "bleeding,pain")
		t.eq(log[2].payload.subject, "a")
	end)

	t.test("dính lại trạng thái đang có: không thêm, không phát StatusChanged", function()
		local gate, _, names = setup()
		Effects.run(gate, { kind = "inflict", subject = "a", ids = { "bleeding" }, now = 0 })
		local ok, result = Effects.run(gate, { kind = "inflict", subject = "a", ids = { "bleeding" }, now = 1 })
		t.eq(ok, true)
		t.eq(#result.ids, 0)
		t.eq(names(), "EffectChanged,StatusChanged,EffectChanged")
	end)

	t.test(
		"choáng: lấy số giây của lệnh, không ngắn hơn phần đang còn; dính lại thì phát tin lại",
		function()
			local gate, _, names = setup()
			Effects.run(gate, { kind = "inflict", subject = "a", ids = { "stun" }, stunSeconds = 1.5, now = 0 })
			t.eq((Effects.status(gate, "a") :: Status.State).stunLeft, 1.5)
			Effects.run(gate, { kind = "inflict", subject = "a", ids = { "stun" }, stunSeconds = 0.5, now = 0 })
			t.eq((Effects.status(gate, "a") :: Status.State).stunLeft, 1.5)
			Effects.run(gate, { kind = "inflict", subject = "a", ids = { "stun" }, now = 0 })
			t.eq((Effects.status(gate, "a") :: Status.State).stunLeft, StatusConfig.stunDuration)
			t.eq(names(), "EffectChanged,StatusChanged,EffectChanged,StatusChanged,EffectChanged,StatusChanged")
		end
	)

	t.test(
		"miễn nhiễm: ống giảm đau chặn đau, ống cầm máu chặn chảy máu, hết giờ thì thôi",
		function()
			local gate = setup()
			local pain, clot = stimWith("painGuard"), stimWith("clotting")
			Effects.run(gate, { kind = "stim", subject = "a", spec = pain, now = 0 })
			Effects.run(gate, { kind = "stim", subject = "a", spec = clot, now = 0 })
			local _, result = Effects.run(
				gate,
				{ kind = "inflict", subject = "a", ids = { "pain", "bleeding", "fracture" }, now = 1 }
			)
			t.eq(table.concat(result.ids, ","), "fracture")
			-- Người khác không có ống thì vẫn dính đủ.
			local _, other =
				Effects.run(gate, { kind = "inflict", subject = "b", ids = { "pain", "bleeding" }, now = 1 })
			t.eq(#other.ids, 2)
			local later = math.max(pain.duration, clot.duration) + 1
			local _, after =
				Effects.run(gate, { kind = "inflict", subject = "a", ids = { "pain", "bleeding" }, now = later })
			t.eq(#after.ids, 2)
		end
	)

	t.test("chữa từng trạng thái và chữa hết", function()
		local gate = setup()
		Effects.run(gate, { kind = "inflict", subject = "a", ids = { "bleeding", "pain", "fracture" }, now = 0 })
		local _, one = Effects.run(gate, { kind = "cure", subject = "a", ids = { "pain", "heavyWound" } })
		t.eq(table.concat(one.ids, ","), "pain")
		local _, all = Effects.run(gate, { kind = "cure", subject = "a" })
		t.eq(#all.ids, 2)
		t.eq(list(gate, "a"), "")
	end)

	t.test("lệnh không hợp lệ bị từ chối: không ghi, không phát tin", function()
		local gate, _, names = setup()
		local cases: { { command: any, reason: string } } = {
			{ command = { kind = "inflict", subject = "a", ids = {}, now = 0 }, reason = "empty" },
			{ command = { kind = "inflict", subject = "a", ids = { "pain" } }, reason = "no_time" },
			{ command = { kind = "inflict", ids = { "pain" }, now = 0 }, reason = "no_subject" },
			{ command = { kind = "cure", subject = "a" }, reason = "nothing" },
			{ command = { kind = "clear_status", subject = "a" }, reason = "nothing" },
			{ command = { kind = "clear_buffs", subject = "a" }, reason = "nothing" },
			{ command = { kind = "stim", subject = "a", now = 0 }, reason = "no_spec" },
			{ command = { kind = "heal_add", subject = "a", amount = 0, rate = 5 }, reason = "no_heal" },
			{ command = { kind = "heal_clear", subject = "a" }, reason = "nothing" },
			{ command = { kind = "lạ", subject = "a" }, reason = "unknown_kind" },
		}
		for _, case in cases do
			local ok, reason = Effects.run(gate, case.command)
			t.eq(ok, false)
			t.eq(reason, case.reason)
		end
		t.eq(names(), "")
		t.eq(list(gate, "a"), "(chưa có)")
	end)

	t.test("service khác thêm bước kiểm vào cửa: bị chặn thì không ghi", function()
		local gate, _, names = setup()
		local remove = Pipeline.addValidator(gate.pipeline, "base", function(command: Effects.Command): string?
			return if command.kind == "inflict" then "base" else nil
		end)
		local ok, reason = Effects.run(gate, { kind = "inflict", subject = "a", ids = { "pain" }, now = 0 })
		t.eq(ok, false)
		t.eq(reason, "base")
		t.eq(names(), "")
		remove()
		t.eq((Effects.run(gate, { kind = "inflict", subject = "a", ids = { "pain" }, now = 0 })), true)
	end)

	t.test("đọc từ hồ sơ rồi xóa khi chết", function()
		local gate = setup()
		Effects.run(gate, { kind = "load_status", subject = "a", list = { { id = "fracture" }, { id = "lạ" } } })
		t.eq(list(gate, "a"), "fracture")
		Effects.run(gate, { kind = "clear_status", subject = "a" })
		t.eq(list(gate, "a"), "")
	end)

	t.test(
		"nhịp thời gian: chảy máu trừ máu khi đang trong trận; choáng hết giờ thì phát StatusChanged một lần",
		function()
			local gate, _, names = setup()
			Effects.run(
				gate,
				{ kind = "inflict", subject = "a", ids = { "bleeding", "stun" }, stunSeconds = 1, now = 0 }
			)
			t.eq(Effects.tickStatus(gate, "a", 0.5, true), StatusConfig.bleedPerSecond * 0.5)
			t.eq(Effects.tickStatus(gate, "a", 0.5, false), 0) -- căn cứ: tạm dừng
			t.eq(names(), "EffectChanged,StatusChanged")
			Effects.tickStatus(gate, "a", 0.6, true)
			t.eq(list(gate, "a"), "bleeding")
			t.eq(names(), "EffectChanged,StatusChanged,StatusChanged")
			Effects.tickStatus(gate, "a", 0.5, true)
			t.eq(names(), "EffectChanged,StatusChanged,StatusChanged")
			t.eq(Effects.tickStatus(gate, "chưa có", 0.5, true), 0)
		end
	)

	t.test(
		"thuốc: gắn thì phát BuffChanged, hệ số đọc lại được, chết thì xóa cả thuốc lẫn bể hồi máu",
		function()
			local gate, log, names = setup()
			local spec = stimWith("painGuard")
			Effects.run(gate, { kind = "stim", subject = "a", spec = spec, now = 0 })
			t.eq(Effects.buffs(gate, "a", 1).painGuard, true)
			Effects.run(gate, { kind = "tonic", subject = "a", now = 1 })
			t.ok(Effects.buffs(gate, "a", 2).staminaCostMul < 1, "buff tăng lực phải giảm thể lực tốn")
			Effects.run(gate, { kind = "heal_add", subject = "a", amount = 40, rate = 10 })
			t.eq(Effects.pendingHeal(gate, "a"), 40)
			Effects.run(gate, { kind = "clear_buffs", subject = "a" })
			t.eq(Effects.buffs(gate, "a", 3).painGuard, false)
			t.eq(Effects.pendingHeal(gate, "a"), 0)
			t.eq(names(), "EffectChanged,BuffChanged,EffectChanged,BuffChanged,EffectChanged,EffectChanged,BuffChanged")
			t.eq(log[2].payload.reason, "stim")
			t.eq(log[4].payload.reason, "tonic")
			t.eq(log[7].payload.reason, "clear")
		end
	)

	t.test(
		"hồi máu dần: nhịp trả về số máu hồi, hủy thì hết; không còn gì thì lệnh hủy bị từ chối",
		function()
			local gate = setup()
			Effects.run(gate, { kind = "heal_add", subject = "a", amount = 30, rate = 10 })
			t.eq(Effects.tickHeal(gate, "a", 1, 50, 100), 10)
			t.eq(Effects.pendingHeal(gate, "a"), 20)
			t.eq((Effects.run(gate, { kind = "heal_clear", subject = "a" })), true)
			t.eq(Effects.tickHeal(gate, "a", 1, 50, 100), 0)
			t.eq((Effects.run(gate, { kind = "heal_clear", subject = "a" })), false)
			t.eq(Effects.tickHeal(gate, "chưa có", 1, 50, 100), 0)
		end
	)

	t.test("bỏ một nhân vật khỏi cửa", function()
		local gate = setup()
		Effects.run(gate, { kind = "inflict", subject = "a", ids = { "pain" }, now = 0 })
		Effects.drop(gate, "a")
		t.eq(list(gate, "a"), "(chưa có)")
	end)
end
