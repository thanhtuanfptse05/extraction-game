--!strict
-- Kiểm thử logic thuần Khu y tế GĐ4.5 (CX-021): NPC Chữa trị (70% giá quầy) và Giường hồi máu 3 cấp.
local InventoryConfig = require("../src/Shared/Config/Inventory")
local MedicalConfig = require("../src/Shared/Config/Medical")
local Items = require("../src/Shared/Data/Items")
local Strings = require("../src/Shared/Localization/Strings")
local Inventory = require("../src/Shared/Core/Inventory")
local Medical = require("../src/Shared/Systems/Medical")
local Profile = require("../src/Shared/Core/Profile")
local Transaction = require("../src/Shared/Core/Transaction")

local function makeContext()
	local data = Profile.template()
	local inv = Inventory.new()
	data.chests["chest_1"] = { kind = "room_chest_small", cells = {} }
	return data, inv
end

local function runTx(
	data: Profile.Data,
	inv: any,
	reason: string,
	apply: (tx: Transaction.Tx) -> (boolean, string?)
): (Transaction.Outcome, string?)
	local places: { Transaction.Place } = {
		{ name = "body", kind = "inventory", ref = inv },
	}
	for uid, chest in data.chests do
		table.insert(places, { name = `chest:{uid}`, kind = "stacks", ref = chest.cells })
	end
	local outcome, why = Transaction.run({
		reason = reason,
		places = places,
		wallet = data,
		apply = apply,
		validate = function(place)
			if place.kind == "inventory" then
				return Inventory.validate(place.ref, Items.byId, InventoryConfig.baseCells, InventoryConfig.safeCells)
			end
			return {}
		end,
	})
	return outcome, why
end

return function(t)
	t.test(
		"cấu hình Khu y tế hợp lệ: 3 cấp giường tăng tốc hồi máu, vật liệu và chuỗi đều có thật",
		function()
			t.eq(MedicalConfig.bedMaxLevel, 3)
			t.eq(MedicalConfig.discountRatio, 0.7)
			for id, cost in { bleeding = 28, fracture = 34, pain = 34, stun = 34, heavy_wound = 168 } do
				t.eq(Medical.statusCost(id), cost)
			end
			local prevRate = 0
			for level = 1, 3 do
				local tier = MedicalConfig.beds[level]
				t.ok(tier ~= nil, `thiếu cấp giường {level}`)
				t.ok(Strings[tier.nameKey] ~= nil, `thiếu chuỗi {tier.nameKey}`)
				t.ok(tier.healthPerSecond > prevRate, `cấp {level} phải hồi nhanh hơn cấp trước`)
				prevRate = tier.healthPerSecond
				if tier.upgradeCost then
					for _, req in tier.upgradeCost do
						t.ok(Items.byId[req.id] ~= nil, `thiếu vật liệu {req.id}`)
						t.ok(req.count >= 1, req.id)
					end
				end
			end
		end
	)

	t.test(
		"NPC Chữa trị: báo giá chọn lẻ, bỏ mục trùng hoặc đang khỏe, trừ tiền nguyên tử",
		function()
			local data, inv = makeContext()
			data.money = 200
			local quote = Medical.quote(
				48,
				100,
				{ "bleeding", "fracture" },
				{ "health", "bleeding", "bleeding", "pain" }
			)
			-- Thiếu 52 HP -> ceil(52 * 1.5) = 78; bleeding = 28; pain không dính nên bỏ qua
			t.eq(quote.healHealth, true)
			t.eq(#quote.statuses, 1)
			t.eq(quote.statuses[1], "bleeding")
			t.eq(quote.total, 78 + 28)

			local outcome = runTx(data, inv, "clinic_treat", function(tx)
				return Medical.payTreatment(tx, data, quote)
			end)
			t.eq(outcome, "ok")
			t.eq(data.money, 200 - 106)

			-- Thiếu tiền thì hủy giao dịch, ví không đổi
			data.money = 50
			local failOut, failWhy = runTx(data, inv, "clinic_treat_poor", function(tx)
				return Medical.payTreatment(tx, data, quote)
			end)
			t.eq(failOut, "aborted")
			t.eq(failWhy, "funds")
			t.eq(data.money, 50)

			-- Đã khỏe mạnh thì không có mục nào để chữa
			local emptyQuote = Medical.quote(100, 100, {}, { "health", "bleeding" })
			t.eq(#emptyQuote.lines, 0)
			t.eq(emptyQuote.total, 0)
			local emptyOut = runTx(data, inv, "clinic_treat_empty", function(tx)
				return Medical.payTreatment(tx, data, emptyQuote)
			end)
			t.eq(emptyOut, "aborted")
		end
	)

	t.test(
		"giường 3 cấp: nâng bằng vật liệu từ balo và rương kho, tính giây hồi máu theo cấp",
		function()
			local data, inv = makeContext()
			t.eq(Medical.bedLevel(data), 1)
			t.eq(Medical.secondsToFull(40, 100, 1), 20) -- 60 / 3 = 20s
			t.eq(Medical.secondsToFull(40, 100, 2), 10) -- 60 / 6 = 10s
			t.eq(Medical.secondsToFull(40, 100, 3), 5) -- 60 / 12 = 5s

			-- Thiếu vật liệu thì không nâng được
			local can1, why1 = Medical.canUpgradeBed(data, inv)
			t.eq(can1, false)
			t.eq(why1, "materials")

			-- Đặt nửa vật liệu cấp 2 trong balo, nửa còn lại trong rương kho
			inv.cells[1] = Inventory.newStack(Items.byId.item_fabric, 10)
			data.chests["chest_1"].cells["1"] = Inventory.newStack(Items.byId.item_fabric, 2)
			inv.cells[2] = Inventory.newStack(Items.byId.item_gd4_m5, 8)
			data.chests["chest_1"].cells["2"] = Inventory.newStack(Items.byId.item_bolts, 6)

			local out2 = runTx(data, inv, "bed_up_2", function(tx)
				local ok, why = Medical.upgradeBed(tx, data, inv)
				return ok, why
			end)
			t.eq(out2, "ok")
			t.eq(Medical.bedLevel(data), 2)
			t.eq(Medical.countMaterial(inv, data.chests, "item_fabric"), 0)
			t.eq(Medical.countMaterial(inv, data.chests, "item_bolts"), 0)
			t.eq(Medical.countMaterial(inv, data.chests, "item_gd4_m5"), 0)

			-- Nâng lên cấp 3
			inv.cells[1] = Inventory.newStack(Items.byId.item_gd4_m9, 10)
			inv.cells[2] = Inventory.newStack(Items.byId.item_duct_tape, 8)
			data.chests["chest_1"].cells["1"] = Inventory.newStack(Items.byId.item_gd4_m13, 8)
			data.chests["chest_1"].cells["2"] = Inventory.newStack(Items.byId.item_gd4_m12, 6)
			local out3 = runTx(data, inv, "bed_up_3", function(tx)
				local ok, why = Medical.upgradeBed(tx, data, inv)
				return ok, why
			end)
			t.eq(out3, "ok")
			t.eq(Medical.bedLevel(data), 3)

			t.eq(Medical.countMaterial(inv, data.chests, "item_gd4_m9"), 0)
			t.eq(Medical.countMaterial(inv, data.chests, "item_gd4_m12"), 0)

			-- Cấp 3 là tối đa
			local canMax, whyMax = Medical.canUpgradeBed(data, inv)
			t.eq(canMax, false)
			t.eq(whyMax, "max_level")
		end
	)
end
