--!strict
-- Hồ sơ người chơi (G2.1, GĐ0.4): tên kho, nâng cấp phiên bản, cờ đang trong trận, đồ trên người.
local serde = require("@lune/serde")

local Config = require("../src/Shared/Config/Data")
local InventoryConfig = require("../src/Shared/Config/Inventory")
local Inventory = require("../src/Shared/Util/Inventory")
local Items = require("../src/Shared/Data/Items")
local Profile = require("../src/Shared/Util/Profile")

local defs = Items.byId

-- DataStore lưu JSON: mô phỏng lưu rồi tải lại.
local function viaJson(value: any): any
	return serde.decode("json", serde.encode("json", value))
end

-- Túi đồ mẫu: súng, dao, balo, ô thưa (1 và 5), ô an toàn, ô dùng nhanh.
local function sampleInventory()
	local inv = Inventory.new()
	inv.equipment.gun1 = Inventory.newStack(defs.wpn_rifle_sample, 1, 20)
	inv.equipment.melee = Inventory.newStack(defs.wpn_knife, 1)
	inv.equipment.backpack = Inventory.newStack(defs.gear_backpack_sample, 1)
	inv.cells[1] = Inventory.newStack(defs.ammo_rifle_sample, 90)
	inv.cells[5] = Inventory.newStack(defs.med_bandage, 1)
	inv.safe[2] = Inventory.newStack(defs.item_old_watch, 1)
	inv.quick[2] = Inventory.newStack(defs.med_bandage, 1)
	return inv
end

return function(t)
	-- Hợp đồng GĐ2.0
	t.test(
		"chỗ hiện ở căn cứ: người mới cạnh NPC khởi đầu, sau trận ở bãi xe, vào game lại trong phòng",
		function()
			local data = Profile.template()
			t.eq(Profile.takeSpawnPoint(data), "starter")
			t.eq(
				Profile.takeSpawnPoint(data),
				"starter",
				"người mới chưa nhận gói thì vẫn ở NPC khởi đầu"
			)
			-- Người mới đi trận ngay: về bãi xe, không quay lại NPC khởi đầu.
			data.arrival = "carpark"
			Profile.raidStarted(data)
			Profile.raidEnded(data, "extracted")
			t.eq(Profile.takeSpawnPoint(data), "carpark")
			t.eq(data.arrival, nil, "đọc xong phải xóa dấu")
			t.eq(Profile.takeSpawnPoint(data), "room", "vào game lại thì hiện trong phòng")
			-- Thoát giữa trận: tính là chết, lần sau cũng ở bãi xe (D-043).
			data.arrival = "carpark"
			Profile.raidStarted(data)
			t.ok(Profile.resolveQuitInRaid(viaJson(data), defs))
			local reloaded = viaJson(data)
			Profile.resolveQuitInRaid(reloaded, defs)
			t.eq(Profile.takeSpawnPoint(reloaded), "carpark")
			-- Kết quả trận gần nhất để báo ở bãi xe: thoát giữa trận cũng là chết.
			t.eq(reloaded.lastRaid, "dead")
			local fresh = Profile.template()
			t.eq(fresh.lastRaid, nil)
			Profile.raidStarted(fresh)
			Profile.raidEnded(fresh, "extracted")
			t.eq(fresh.lastRaid, "extracted")
			-- Nhận gói khởi đầu rồi (chưa đánh trận nào) thì không còn là người mới.
			local claimed = Profile.template()
			t.ok(Profile.takeStarterClaim(claimed))
			t.eq(Profile.takeSpawnPoint(claimed), "room")
		end
	)

	t.test(
		"máu, đói, khát: chưa lưu là nil (đầy); lưu, qua JSON, đọc lại đúng; số hỏng bị kẹp về 0",
		function()
			local data = Profile.template()
			t.eq(Profile.getVitals(data), nil)
			Profile.setVitals(data, { health = 62.5, hunger = 40, thirst = 0 })
			local back = Profile.getVitals(viaJson(data))
			t.ok(back ~= nil)
			if back then
				t.eq(back.health, 62.5)
				t.eq(back.hunger, 40)
				t.eq(back.thirst, 0)
				-- Bản sao: sửa bản đọc ra không đụng hồ sơ.
				back.health = 1
			end
			local again = Profile.getVitals(data)
			t.eq(again and again.health, 62.5)
			Profile.setVitals(data, { health = -5, hunger = 0 / 0, thirst = 10 })
			local clean = Profile.getVitals(data)
			t.eq(clean and clean.health, 0)
			t.eq(clean and clean.hunger, 0)
			t.eq(clean and clean.thirst, 10)
			Profile.setVitals(data, nil)
			t.eq(Profile.getVitals(data), nil)
			-- Bản ghi hỏng thì coi như chưa lưu, không lỗi.
			local broken: any = data
			broken.vitals = { health = "x" }
			t.eq(Profile.getVitals(data), nil)
		end
	)

	t.test(
		"ô rương kho: mở ra bảng khóa số, ghi lại khóa chuỗi, qua JSON giữ nguyên ô thưa và uid",
		function()
			local a = Inventory.newStack(defs.ammo_rifle_sample, 90)
			local b = Inventory.newStack(defs.med_bandage, 1)
			local list, orphans = Profile.unpackCells(viaJson({ ["2"] = a, ["17"] = b }), 30)
			t.eq(#orphans, 0)
			t.eq(list[2].uid, a.uid)
			t.eq(list[17].uid, b.uid)
			t.eq(list[1], nil)
			local packed = viaJson(Profile.packCells(list))
			t.eq(packed["2"].uid, a.uid)
			t.eq(packed["2"].count, 90)
			t.eq(packed["17"].uid, b.uid)
			local count = 0
			for _ in packed do
				count += 1
			end
			t.eq(count, 2)
		end
	)

	t.test(
		"ô rương kho: ô khóa sai hoặc ngoài số ô của rương không mất, trả về để cất riêng",
		function()
			local a = Inventory.newStack(defs.item_parts, 1)
			local b = Inventory.newStack(defs.item_bone, 1)
			local c = Inventory.newStack(defs.med_bandage, 1)
			local list, orphans = Profile.unpackCells({ ["3"] = a, ["31"] = b, x = c }, 30)
			t.eq(list[3].uid, a.uid)
			t.eq(#orphans, 2)
			local total = 0
			for _ in list do
				total += 1
			end
			t.eq(total, 1)
		end
	)

	t.test("hồ sơ mới: bản hiện tại, không trong trận, số đếm 0", function()
		local data = Profile.template()
		t.eq(data.version, Profile.VERSION)
		t.eq(data.inRaid, false)
		t.eq(data.stats.extracted, 0)
		t.eq(data.stats.died, 0)
		-- Mỗi lần gọi là một bảng mới, không dùng chung.
		Profile.template().stats.died = 5
		t.eq(Profile.template().stats.died, 0)
	end)

	t.test("hồ sơ mới bản 3: chưa có đồ, tiền 0, còn một lần nhận gói khởi đầu", function()
		local data = Profile.template()
		t.eq(Profile.VERSION, 3)
		t.eq(data.body, nil)
		t.eq(data.money, 0)
		t.eq(data.starter.claim, true)
		t.eq(data.progress.level, 1)
		t.eq(data.progress.xp, 0)
		t.eq(next(data.chests), nil)
		t.eq(#data.room.objects, 0)
		t.eq(#data.mailbox, 0)
		t.eq(next(data.quests.active), nil)
		t.eq(#data.orphans, 0)
	end)

	t.test("nâng hồ sơ bản 1 lên bản hiện tại: giữ số đếm, thêm các trường mới", function()
		local old = { version = 1, inRaid = false, stats = { extracted = 3, died = 4 } } :: any
		local ok, changed = Profile.migrate(old)
		t.eq(ok, true)
		t.eq(changed, true)
		t.eq(old.version, Profile.VERSION)
		t.eq(old.stats.extracted, 3)
		t.eq(old.stats.died, 4)
		t.eq(old.money, 0)
		t.eq(old.starter.claim, true)
		t.eq(old.body, nil)
		t.eq(old.room.level, 1)
		-- Hồ sơ sau nâng cấp có đủ trường như hồ sơ mới.
		for key in Profile.template() :: any do
			if key ~= "body" then
				t.ok(old[key] ~= nil, `thiếu trường {key}`)
			end
		end
	end)

	t.test("hồ sơ bản 1 còn cờ trong trận: nâng cấp rồi tính là chết, không lỗi", function()
		local old = { version = 1, inRaid = true, stats = { extracted = 0, died = 0 } } :: any
		t.eq((Profile.migrate(old)), true)
		local quit, lost = Profile.resolveQuitInRaid(old, defs)
		t.eq(quit, true)
		t.eq(lost, 0)
		t.eq(old.stats.died, 1)
	end)

	t.test(
		"đóng gói túi đồ, qua JSON, mở lại: giữ nguyên từng món, uid, ô thưa, ô an toàn",
		function()
			local inv = sampleInventory()
			local packed = viaJson(Profile.packInventory(inv))
			local back, orphans = Profile.unpackInventory(packed, defs)
			t.eq(#orphans, 0)
			t.eq(#Inventory.validate(back, defs, InventoryConfig.baseCells, InventoryConfig.safeCells), 0)
			for slot, stack in inv.equipment do
				local got = back.equipment[slot]
				t.ok(got ~= nil, `mất ô {slot}`)
				if got then
					t.eq(got.uid, stack.uid)
					t.eq(got.id, stack.id)
					t.eq(got.mag, stack.mag)
				end
			end
			t.eq(back.cells[1].uid, inv.cells[1].uid)
			t.eq(back.cells[1].count, 90)
			t.eq(back.cells[5].uid, inv.cells[5].uid)
			t.eq(back.cells[2], nil)
			t.eq(back.safe[2].uid, inv.safe[2].uid)
			t.eq(back.safe[1], nil)
			t.eq(back.quick[2].uid, inv.quick[2].uid)
			t.eq(back.quick[2].id, "med_bandage")
			local before, after = Inventory.totals(inv), Inventory.totals(back)
			for id, count in before do
				t.eq(after[id], count, id)
			end
		end
	)

	t.test("đóng gói là bản sao: sửa túi đồ sau đó không đụng hồ sơ", function()
		local inv = sampleInventory()
		local packed = Profile.packInventory(inv)
		inv.cells[1].count = 1
		inv.cells[5] = nil
		t.eq(packed.cells["1"].count, 90)
		t.ok(packed.cells["5"] ~= nil)
	end)

	t.test(
		"món đọc lại không được: không vào túi đồ, không mất, trả về để cất riêng",
		function()
			local inv = sampleInventory()
			local packed = viaJson(Profile.packInventory(inv))
			packed.cells["7"] = { uid = "x1", id = "item_da_bi_xoa", count = 1 }
			packed.cells["0"] = { uid = "x2", id = "med_bandage", count = 1 }
			packed.equipment.wings = { uid = "x3", id = "wpn_knife", count = 1 }
			local back, orphans = Profile.unpackInventory(packed, defs)
			t.eq(#orphans, 3)
			t.eq(back.cells[7], nil)
			t.eq(#Inventory.validate(back, defs, InventoryConfig.baseCells, InventoryConfig.safeCells), 0)
		end
	)

	t.test(
		"Data hạ số chồng, độ bền, số ô: túi cũ mở ra vẫn hợp lệ, không mất món nào",
		function()
			local inv = sampleInventory()
			inv.equipment.armor = Inventory.newStack(defs.gear_armor_t4, 1)
			inv.cells[15] = Inventory.newStack(defs.item_old_watch, 1)
			local before = Inventory.totals(inv)
			local packed = viaJson(Profile.packInventory(inv))
			local small = table.clone(defs)
			local function change(id: string, fields: { [string]: any })
				local def: any = table.clone(defs[id])
				for key, value in fields do
					def[key] = value
				end
				small[id] = def
			end
			change("ammo_rifle_sample", { stack = 40 })
			change("gear_armor_t4", { durability = 10 })
			change("gear_backpack_sample", { cells = 4 })
			local back, orphans = Profile.unpackInventory(packed, small)
			local problems = Inventory.validate(back, small, InventoryConfig.baseCells, InventoryConfig.safeCells)
			t.eq(#problems, 0, table.concat(problems, "; "))
			t.eq(#orphans, 0)
			t.eq(back.equipment.armor.maxDurability, 10)
			local after = Inventory.totals(back)
			for id, count in before do
				t.eq(after[id], count, id)
			end
			-- Balo không còn ô nào: phần thừa ra danh sách riêng, tổng vẫn đủ.
			change("gear_backpack_sample", { cells = 0 })
			change("ammo_rifle_sample", { stack = 10 })
			back, orphans = Profile.unpackInventory(packed, small)
			t.eq(#Inventory.validate(back, small, InventoryConfig.baseCells, InventoryConfig.safeCells), 0)
			after = Inventory.totals(back)
			for _, stack in orphans do
				after[stack.id] = (after[stack.id] or 0) + stack.count
			end
			for id, count in before do
				t.eq(after[id], count, id)
			end
		end
	)

	t.test("chưa có đồ: mở ra túi đồ trống", function()
		local back, orphans = Profile.unpackInventory(nil, defs)
		t.eq(next(back.cells), nil)
		t.eq(next(back.equipment), nil)
		t.eq(#orphans, 0)
	end)

	t.test("chưa có game chính: luôn dùng kho Dev", function()
		local config = table.clone(Config)
		config.mainGameId = 0
		t.eq(Profile.storeName(config, 0), "ExtractionGame_Dev_v1")
		t.eq(Profile.storeName(config, 123), "ExtractionGame_Dev_v1")
	end)

	t.test("kho chính chỉ khi đúng GameId của game chính", function()
		local config = table.clone(Config)
		config.mainGameId = 999
		t.eq(Profile.storeName(config, 999), "ExtractionGame_Main_v1")
		t.eq(Profile.storeName(config, 998), "ExtractionGame_Dev_v1")
		t.eq(Profile.storeName(config, 0), "ExtractionGame_Dev_v1")
	end)

	t.test("kho giả chỉ dùng trong Studio, kể cả khi place lưu sẵn StudioTestNoSave (issue 74)", function()
		t.eq(Profile.useMockStore(false, nil, true), false, "server thật luôn dùng kho thật")
		t.eq(Profile.useMockStore(false, nil, nil), false)
		t.eq(Profile.useMockStore(false, true, nil), false)
		t.eq(Profile.useMockStore(false, true, true), false)
	end)

	t.test(
		"trong Studio mặc định dùng kho giả, chỉ lưu thật khi bật StudioUseRealData (issue 77)",
		function()
			t.eq(
				Profile.useMockStore(true, nil, nil),
				true,
				"quên đặt thuộc tính không được ghi kho thật"
			)
			t.eq(Profile.useMockStore(true, "true", nil), true, "chỉ đúng giá trị true mới bật lưu thật")
			t.eq(Profile.useMockStore(true, true, nil), false)
			t.eq(Profile.useMockStore(true, true, true), true, "StudioTestNoSave thắng khi bật cả hai")
			t.eq(Profile.useMockStore(true, nil, true), true)
		end
	)

	t.test("khóa hồ sơ theo UserId", function()
		t.eq(Profile.key(Config, 42), "Player_42")
	end)

	t.test("nâng hồ sơ bản 2 lên bản 3: bỏ phím tắt dùng nhanh cũ, không mất món nào", function()
		local body = Profile.packInventory(sampleInventory()) :: any
		body.quick = { ["1"] = "med_bandage", ["3"] = "item_energy_drink" }
		local old = Profile.template() :: any
		old.version = 2
		old.body = viaJson(body)
		local ok, changed = Profile.migrate(old)
		t.eq(ok, true)
		t.eq(changed, true)
		t.eq(old.version, 3)
		t.eq(next(old.body.quick), nil)
		local back, orphans = Profile.unpackInventory(old.body, defs)
		t.eq(#orphans, 0)
		t.eq(back.cells[5].id, "med_bandage")
		t.eq(next(back.quick), nil)
	end)

	t.test(
		"mở túi đồ: id phím tắt cũ trong ngăn dùng nhanh bị bỏ qua, ngăn ngoài giới hạn vào orphans",
		function()
			local packed = viaJson(Profile.packInventory(sampleInventory())) :: any
			packed.quick["1"] = "med_bandage"
			packed.quick["9"] = packed.quick["2"]
			packed.quick["2"] = nil
			local back, orphans = Profile.unpackInventory(packed, defs)
			t.eq(next(back.quick), nil)
			t.eq(#orphans, 1)
			t.eq(orphans[1].id, "med_bandage")
		end
	)

	t.test("hồ sơ đúng bản: không đổi gì", function()
		local data = Profile.template() :: any
		local ok, changed = Profile.migrate(data)
		t.eq(ok, true)
		t.eq(changed, false)
		t.eq(data.version, Profile.VERSION)
	end)

	t.test("nâng cấp từng bước từ bản cũ lên bản mới", function()
		-- Giả lập server bản 3 với hai bước nâng cấp.
		local saved = Profile.VERSION
		Profile.VERSION = 3
		local steps = {
			[1] = function(d)
				d.coins = 0
			end,
			[2] = function(d)
				d.coins += 10
			end,
		}
		local old = { version = 1 } :: any
		local ok, changed = Profile.migrate(old, steps)
		local mid = { version = 2, coins = 5 } :: any
		local ok2 = Profile.migrate(mid, steps)
		Profile.VERSION = saved
		t.eq(ok, true)
		t.eq(changed, true)
		t.eq(old.version, 3)
		t.eq(old.coins, 10)
		t.eq(ok2, true)
		t.eq(mid.coins, 15)
	end)

	t.test("thiếu bước nâng cấp: báo lỗi, không cho chơi", function()
		local saved = Profile.VERSION
		Profile.VERSION = 2
		local ok, reason = Profile.migrate({ version = 1 } :: any, {})
		Profile.VERSION = saved
		t.eq(ok, false)
		t.ok(type(reason) == "string")
	end)

	t.test("hồ sơ mới hơn server: báo lỗi, không lưu đè", function()
		local data = { version = Profile.VERSION + 1 } :: any
		local ok = Profile.migrate(data)
		t.eq(ok, false)
		t.eq(data.version, Profile.VERSION + 1)
	end)

	t.test("version hỏng: báo lỗi", function()
		t.eq((Profile.migrate({ version = "1" } :: any)), false)
		t.eq((Profile.migrate({ version = 0 } :: any)), false)
		t.eq((Profile.migrate({ version = 1.5 } :: any)), false)
	end)

	t.test("vào trận bật cờ, rút thì tắt cờ và đếm rút", function()
		local data = Profile.template()
		Profile.raidStarted(data)
		t.eq(data.inRaid, true)
		Profile.raidEnded(data, "extracted")
		t.eq(data.inRaid, false)
		t.eq(data.stats.extracted, 1)
		t.eq(data.stats.died, 0)
	end)

	t.test("chết thì tắt cờ và đếm chết", function()
		local data = Profile.template()
		Profile.raidStarted(data)
		Profile.raidEnded(data, "dead")
		t.eq(data.inRaid, false)
		t.eq(data.stats.died, 1)
	end)

	t.test(
		"quyền nhận gói khởi đầu: người mới một lần, chết thì bật, không cộng dồn",
		function()
			local data = Profile.template()
			t.eq(Profile.takeStarterClaim(data), true)
			t.eq(Profile.takeStarterClaim(data), false)
			-- Rút thì không bật.
			Profile.raidStarted(data)
			Profile.raidEnded(data, "extracted")
			t.eq(Profile.takeStarterClaim(data), false)
			-- Chết hai lần chỉ được một lần nhận.
			Profile.raidStarted(data)
			Profile.raidEnded(data, "dead")
			Profile.raidStarted(data)
			Profile.raidEnded(data, "dead")
			t.eq(Profile.takeStarterClaim(data), true)
			t.eq(Profile.takeStarterClaim(data), false)
		end
	)

	t.test("hết trận hai lần chỉ đếm một lần", function()
		local data = Profile.template()
		Profile.raidStarted(data)
		Profile.raidEnded(data, "extracted")
		Profile.raidEnded(data, "dead")
		t.eq(data.stats.extracted, 1)
		t.eq(data.stats.died, 0)
	end)

	t.test("thoát giữa trận: lần vào sau tính là chết, tắt cờ", function()
		local data = Profile.template()
		Profile.raidStarted(data)
		-- Người chơi thoát: hồ sơ được lưu với cờ còn bật.
		t.eq((Profile.resolveQuitInRaid(data, defs)), true)
		t.eq(data.inRaid, false)
		t.eq(data.stats.died, 1)
		-- Gọi lại không đếm thêm.
		t.eq((Profile.resolveQuitInRaid(data, defs)), false)
		t.eq(data.stats.died, 1)
	end)

	t.test(
		"thoát giữa trận: mất đồ như chết, giữ cận chiến và ô an toàn, quyền nhận bật lại",
		function()
			local data = Profile.template()
			Profile.takeStarterClaim(data)
			local inv = sampleInventory()
			local knife = inv.equipment.melee and inv.equipment.melee.uid
			local watch = inv.safe[2].uid
			data.body = viaJson(Profile.packInventory(inv))
			Profile.raidStarted(data)
			local saved = viaJson(data) -- server tắt hay người chơi thoát: hồ sơ lưu với cờ còn bật
			local quit, lost = Profile.resolveQuitInRaid(saved, defs)
			t.eq(quit, true)
			t.eq(lost, 5) -- súng, balo, đạn, băng trong balo, băng trong ngăn dùng nhanh
			t.eq(saved.starter.claim, true)
			local back = Profile.unpackInventory(saved.body, defs)
			t.eq(back.equipment.melee and back.equipment.melee.uid, knife)
			t.eq(back.equipment.gun1, nil)
			t.eq(back.equipment.backpack, nil)
			t.eq(next(back.cells), nil)
			t.eq(next(back.quick), nil)
			t.eq(back.safe[2].uid, watch)
		end
	)

	t.test("vào game bình thường: không tính là chết, đồ giữ nguyên", function()
		local data = Profile.template()
		data.body = Profile.packInventory(sampleInventory())
		t.eq((Profile.resolveQuitInRaid(data, defs)), false)
		t.eq(data.stats.died, 0)
		t.ok(data.body.equipment.gun1 ~= nil)
	end)

	t.test("dung lượng: hồ sơ có túi đồ đầy và 20 rương 60 ô vẫn nhỏ hơn 1 MB", function()
		-- Số rương và số ô ở đây chỉ để ước lượng (docs/data.md), không phải luật.
		local data = Profile.template()
		local inv = sampleInventory()
		for index = 1, 40 do
			inv.cells[index] = Inventory.newStack(defs.ammo_rifle_sample, 120)
		end
		data.body = Profile.packInventory(inv)
		for chest = 1, 20 do
			local cells = {}
			for index = 1, 60 do
				cells[tostring(index)] = Inventory.newStack(defs.ammo_rifle_sample, 120)
			end
			data.chests[`c{chest}`] = { kind = "chest_sample", cells = cells }
		end
		local bytes = #serde.encode("json", data)
		t.ok(bytes < 1024 * 1024, `{bytes} byte`)
	end)
end
