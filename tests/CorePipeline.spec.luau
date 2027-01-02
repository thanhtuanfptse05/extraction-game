--!strict
-- Đường ống thay đổi trạng thái (docs/kien-truc.md nguyên lý 3, phiếu GĐ0.7 đợt 1).
local EventBus = require("../src/Shared/Core/EventBus")
local Pipeline = require("../src/Shared/Core/Pipeline")

type World = { health: { [number]: number }, commits: number }

-- Đường ống sát thương mẫu: trạng thái chỉ bị sửa trong `commit`.
local function damagePipeline(world: World, bus: EventBus.Bus?): Pipeline.Pipeline
	return Pipeline.new({
		name = "Damage",
		event = "Damaged",
		bus = bus,
		validate = function(command): string?
			if world.health[command.target] == nil then
				return "no_target"
			end
			if world.health[command.target] <= 0 then
				return "dead"
			end
			return nil
		end,
		commit = function(command)
			local before = world.health[command.target]
			local after = math.max(0, before - command.amount)
			world.health[command.target] = after
			world.commits += 1
			return { target = command.target, dealt = before - after, health = after }
		end,
	})
end

return function(t)
	t.test("lệnh hợp lệ đi qua: trạng thái đổi, trả về kết quả thật", function()
		local world: World = { health = { [1] = 100 }, commits = 0 }
		local pipeline = damagePipeline(world)
		local ok, result = Pipeline.run(pipeline, { target = 1, amount = 30 })
		t.ok(ok)
		t.eq(result.dealt, 30)
		t.eq(world.health[1], 70)
		t.eq(pipeline.runs, 1)
	end)

	t.test("kết quả là số thật đã ghi, không phải số yêu cầu", function()
		local world: World = { health = { [1] = 20 }, commits = 0 }
		local _, result = Pipeline.run(damagePipeline(world), { target = 1, amount = 50 })
		t.eq(result.dealt, 20)
		t.eq(result.health, 0)
	end)

	t.test("lệnh sai bị từ chối kèm lý do: không đổi trạng thái, không phát tin", function()
		local world: World = { health = { [1] = 0 }, commits = 0 }
		local bus = EventBus.new()
		local heard = 0
		EventBus.on(bus, "Damaged", function()
			heard += 1
		end)
		local pipeline = damagePipeline(world, bus)
		local ok, reason = Pipeline.run(pipeline, { target = 1, amount = 30 })
		t.eq(ok, false)
		t.eq(reason, "dead")
		local ok2, reason2 = Pipeline.run(pipeline, { target = 9, amount = 30 })
		t.eq(ok2, false)
		t.eq(reason2, "no_target")
		t.eq(world.commits, 0)
		t.eq(heard, 0)
		t.eq(pipeline.rejects, 2)
		t.eq(pipeline.runs, 0)
	end)

	t.test("bước điều chỉnh chạy theo ưu tiên cố định, không theo thứ tự thêm", function()
		local world: World = { health = { [1] = 100 }, commits = 0 }
		local pipeline = damagePipeline(world)
		-- Thêm ngược thứ tự: giáp phẳng (ưu tiên 10) phải chạy trước phần trăm (ưu tiên 20).
		Pipeline.addModifier(pipeline, "percent_resist", 20, function(command)
			command.amount *= 0.5
		end)
		Pipeline.addModifier(pipeline, "flat_armor", 10, function(command)
			command.amount -= 10
		end)
		t.eq(table.concat(Pipeline.order(pipeline), ","), "flat_armor,percent_resist")
		local _, result = Pipeline.run(pipeline, { target = 1, amount = 50 })
		t.eq(result.dealt, 20)
	end)

	t.test("cùng ưu tiên thì xếp theo tên, kết quả luôn như nhau", function()
		local world: World = { health = { [1] = 100 }, commits = 0 }
		local pipeline = damagePipeline(world)
		Pipeline.addModifier(pipeline, "zeta", 10, function() end)
		Pipeline.addModifier(pipeline, "alpha", 10, function() end)
		t.eq(table.concat(Pipeline.order(pipeline), ","), "alpha,zeta")
	end)

	t.test("thêm bước điều chỉnh trùng tên thì thay bước cũ", function()
		local world: World = { health = { [1] = 100 }, commits = 0 }
		local pipeline = damagePipeline(world)
		Pipeline.addModifier(pipeline, "armor", 10, function(command)
			command.amount *= 0.5
		end)
		Pipeline.addModifier(pipeline, "armor", 10, function(command)
			command.amount *= 0.1
		end)
		t.eq(#Pipeline.order(pipeline), 1)
		local _, result = Pipeline.run(pipeline, { target = 1, amount = 50 })
		t.eq(result.dealt, 5)
	end)

	t.test("gỡ bước điều chỉnh thì đường ống trở lại như cũ", function()
		local world: World = { health = { [1] = 100 }, commits = 0 }
		local pipeline = damagePipeline(world)
		local off = Pipeline.addModifier(pipeline, "buff", 10, function(command)
			command.amount *= 2
		end)
		Pipeline.run(pipeline, { target = 1, amount = 10 })
		t.eq(world.health[1], 80)
		off()
		Pipeline.run(pipeline, { target = 1, amount = 10 })
		t.eq(world.health[1], 70)
	end)

	t.test(
		"hệ thống vệ tinh thêm được bước kiểm để chặn lệnh (ví dụ vùng an toàn)",
		function()
			local world: World = { health = { [1] = 100 }, commits = 0 }
			local pipeline = damagePipeline(world)
			local safe = true
			local off = Pipeline.addValidator(pipeline, "safe_zone", function(): string?
				return if safe then "safe_zone" else nil
			end)
			local ok, reason = Pipeline.run(pipeline, { target = 1, amount = 10 })
			t.eq(ok, false)
			t.eq(reason, "safe_zone")
			t.eq(world.health[1], 100)
			off()
			t.ok((Pipeline.run(pipeline, { target = 1, amount = 10 })))
			t.eq(world.health[1], 90)
		end
	)

	t.test("bước kiểm gốc chạy trước bước kiểm thêm", function()
		local world: World = { health = {}, commits = 0 }
		local pipeline = damagePipeline(world)
		local extraRan = false
		Pipeline.addValidator(pipeline, "extra", function(): string?
			extraRan = true
			return nil
		end)
		local _, reason = Pipeline.run(pipeline, { target = 1, amount = 10 })
		t.eq(reason, "no_target")
		t.eq(extraRan, false)
	end)

	t.test("check chỉ hỏi, không đổi gì", function()
		local world: World = { health = { [1] = 100 }, commits = 0 }
		local pipeline = damagePipeline(world)
		t.eq(Pipeline.check(pipeline, { target = 1, amount = 10 }), nil)
		t.eq(Pipeline.check(pipeline, { target = 2, amount = 10 }), "no_target")
		t.eq(world.commits, 0)
		t.eq(pipeline.runs, 0)
		t.eq(pipeline.rejects, 0)
	end)

	t.test("phát tin sau khi ghi, kèm đúng bản ghi kết quả", function()
		local world: World = { health = { [1] = 100 }, commits = 0 }
		local bus = EventBus.new()
		local heard: { any } = {}
		EventBus.on(bus, "Damaged", function(result)
			-- Lúc nghe thì trạng thái đã ghi xong.
			table.insert(heard, { dealt = result.dealt, stateNow = world.health[1] })
		end)
		Pipeline.run(damagePipeline(world, bus), { target = 1, amount = 40 })
		t.eq(#heard, 1)
		t.eq(heard[1].dealt, 40)
		t.eq(heard[1].stateNow, 60)
	end)

	t.test("người nghe lỗi không làm hỏng lệnh đã ghi", function()
		local world: World = { health = { [1] = 100 }, commits = 0 }
		local bus = EventBus.new()
		EventBus.on(bus, "Damaged", function()
			error("UI hỏng")
		end)
		local ok, result = Pipeline.run(damagePipeline(world, bus), { target = 1, amount = 40 })
		t.ok(ok)
		t.eq(result.health, 60)
	end)

	t.test("chặng ghi báo lỗi thì lỗi đi ra nơi gọi và không phát tin", function()
		local bus = EventBus.new()
		local heard = 0
		EventBus.on(bus, "Broken", function()
			heard += 1
		end)
		local pipeline = Pipeline.new({
			name = "Broken",
			event = "Broken",
			bus = bus,
			commit = function()
				error("bug")
			end,
		})
		local ok = pcall(Pipeline.run, pipeline, {})
		t.eq(ok, false)
		t.eq(heard, 0)
		t.eq(pipeline.runs, 0)
	end)

	t.test("không có bus hay tên sự kiện thì vẫn chạy, chỉ không phát tin", function()
		local pipeline = Pipeline.new({
			name = "Quiet",
			commit = function(command)
				return command.value * 2
			end,
		})
		local ok, result = Pipeline.run(pipeline, { value = 21 })
		t.ok(ok)
		t.eq(result, 42)
	end)

	t.test(
		"một lệnh kéo theo lệnh ở đường ống khác qua sự kiện (chết thì rơi đồ)",
		function()
			local world: World = { health = { [1] = 10 }, commits = 0 }
			local bus = EventBus.new()
			local dropped: { number } = {}
			local drop = Pipeline.new({
				name = "Drop",
				commit = function(command)
					table.insert(dropped, command.owner)
					return command
				end,
			})
			EventBus.on(bus, "Damaged", function(result)
				if result.health == 0 then
					Pipeline.run(drop, { owner = result.target })
				end
			end)
			Pipeline.run(damagePipeline(world, bus), { target = 1, amount = 50 })
			t.eq(#dropped, 1)
			t.eq(dropped[1], 1)
		end
	)
end
