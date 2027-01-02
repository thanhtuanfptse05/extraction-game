--!strict
-- Danh mục model và logic thuần của Models (phiếu GĐ1.7). Chạy bằng `lune run tests/run`.
local fs = require("@lune/fs")

local Assets = require("../src/Shared/Contracts/Assets")
local Items = require("../src/Shared/Data/Items")
local Catalog = require("../src/Shared/Models/Catalog")
local Shape = require("../src/Shared/Models/Shape")

local function close(a: number, b: number, eps: number?): boolean
	return math.abs(a - b) <= (eps or 1e-6)
end

return function(t)
	t.test("model: mọi món có model đều có mục danh mục đúng loại, không mục nào thừa", function()
		local used: { [string]: boolean } = {}
		for id, def in Items.byId do
			local model = def.model
			if model then
				used[model] = true
				local entry = Catalog.byId[model]
				t.ok(entry ~= nil, `{id}: danh mục thiếu model {model}`)
				if entry then
					t.eq(entry.kind, Assets.KIND_BY_ITEM[def.kind], `{id}: loại model`)
				end
			end
		end
		for _, entry in Catalog.list do
			t.ok(used[entry.id] == true, `danh mục có {entry.id} nhưng không món nào dùng`)
		end
	end)

	t.test(
		"model: mục danh mục dựng được (tâm mảnh, điểm trong mảnh, Grip, điểm thân)",
		function()
			for _, entry in Catalog.list do
				t.ok(Catalog.centers[entry.id] ~= nil, `{entry.id}: thiếu bảng tâm mảnh`)
				local problems = Shape.problems(entry, Catalog.centers[entry.id])
				t.eq(#problems, 0, table.concat(problems, "; "))
			end
		end
	)

	t.test("model: mảnh nằm trong hộp bao cả model, mảnh đầu của giáp là thân", function()
		for _, entry in Catalog.list do
			for _, piece in entry.pieces do
				for axis = 1, 3 do
					t.ok(piece.size[axis] <= entry.size[axis] + 1e-3, `{entry.id}.{piece.name}: mảnh to hơn model`)
				end
			end
			if #entry.pieces > 1 then
				local socket = if string.match(entry.id, "^gear_helmet_")
					then "HatAttachment"
					elseif string.match(entry.id, "^gear_backpack_") then "BodyBackAttachment"
					else "BodyFrontAttachment"
				t.eq(entry.pieces[1].bodyPoint, socket, `{entry.id}: mảnh đầu`)
			end
		end
	end)

	t.test(
		"model: súng chĩa -Z (đầu nòng trước chỗ cầm), súng trường dài 3 stud, súng bắn tỉa 4 stud",
		function()
			for _, entry in Catalog.list do
				local muzzle = entry.points[Assets.HELD_POINTS.muzzle]
				if muzzle then
					local grip = entry.points[Assets.HELD_POINTS.grip]
					t.ok(muzzle.pos[3] < grip.pos[3], `{entry.id}: đầu nòng phải ở phía -Z của chỗ cầm`)
					t.ok(close(muzzle.pos[3], -entry.size[3] / 2, 0.01), `{entry.id}: đầu nòng ở mút trước`)
				end
			end
			t.ok(close(Catalog.byId.wpn_rifle_sample.size[3], 3.0, 0.01), "súng trường 3 stud")
			t.ok(close(Catalog.byId.wpn_sniper_sample.size[3], 4.0, 0.01), "súng bắn tỉa 4 stud")
		end
	)

	t.test("model: mỗi mục có tệp FBX và icon đã xuất (khi đã xuất vào repo)", function()
		-- Tệp xuất là Git LFS, sinh trên máy chạy Blender rồi đưa lên git; chưa có thư mục thì bỏ qua.
		if not fs.isDir("assets/export/models") then
			return
		end
		for _, entry in Catalog.list do
			if entry.source and string.sub(entry.source, -4) == ".glb" then
				local key = require("../src/Shared/Models/Icons").itemKey(entry.id)
				t.ok(fs.isFile(entry.source), `{entry.id}: thiếu GLB`)
				local pack = string.match(entry.id, "^gear_backpack_bl(%d+)$")
				local icon = if pack
					then string.format("balo/bl%02d", tonumber(pack) :: number)
					else `giap-mu/quan-su-v2/{key}`
				t.ok(fs.isFile(`assets/export/icons/{icon}.png`), `{entry.id}: thiếu icon`)
			else
				t.ok(fs.isFile(`assets/export/models/{entry.id}.fbx`), `{entry.id}: thiếu FBX`)
				t.ok(fs.isFile(`assets/export/icons/{entry.id}.png`), `{entry.id}: thiếu icon`)
			end
		end
	end)

	t.test("model: tỉ lệ co khi cỡ nạp về lệch danh mục", function()
		t.ok(close(Shape.scaleFactor({ 1, 2, 3 }, { 1, 2, 3 }) :: number, 1), "đúng cỡ")
		t.ok(close(Shape.scaleFactor({ 1, 2, 3 }, { 0.28, 0.56, 0.84 }) :: number, 1 / 0.28, 1e-4), "đơn vị mét")
		t.ok(close(Shape.scaleFactor({ 1, 2, 3 }, { 1.01, 2.01, 3 }) :: number, 0.995, 1e-3), "sai số nhỏ")
		t.eq(Shape.scaleFactor({ 1, 2, 3 }, { 3, 2, 1 }), nil, "đổi trục")
		t.eq(Shape.scaleFactor({ 1, 2, 3 }, { 1, 3, 2 }), nil, "xoay 90 độ")
		t.ok(close(Shape.scaleFactor({ 0, 2, 3 }, { 0, 1, 1.5 }) :: number, 2), "mảnh phẳng")
		t.eq(Shape.scaleFactor({ 0, 2, 3 }, { 1, 1, 1.5 }), nil, "mảnh phẳng mà nạp về dày")
	end)

	t.test("model: món không có model nguồn nhận khối xám dự phòng đúng điểm gắn", function()
		local light = Shape.fallback("light", "x_light")
		t.ok(light ~= nil and light.kind == "held" and light.points.Grip ~= nil, "đèn pin cầm tay có Grip")
		local hat = Shape.fallback("headgear", "x_hat")
		t.ok(hat ~= nil and hat.points.HatAttachment ~= nil, "mũ đèn có HatAttachment")
		local gun = Shape.fallback("gun", "x_gun")
		t.ok(gun ~= nil and gun.points.Muzzle ~= nil, "súng dự phòng có đầu nòng")
		t.eq(Shape.fallback("ammo", "x_ammo"), nil, "đạn không có model")
		-- Khối giáp bọc quanh thân: điểm mặt trước ngực nằm trong khối, không phải ở tâm khối.
		local armor = Shape.fallback("armor", "x_armor") :: any
		local front = armor.points.BodyFrontAttachment.pos
		t.ok(front[3] < 0 and front[3] > -armor.size[3] / 2, "giáp xám bọc quanh thân")
		local pack = Shape.fallback("backpack", "x_pack") :: any
		t.ok(close(pack.points.BodyBackAttachment.pos[3], -pack.size[3] / 2), "balo xám áp vào lưng")
		for kind in Assets.KIND_BY_ITEM do
			local entry = Shape.fallback(kind, "x_test")
			t.ok(entry ~= nil, `nhóm {kind} có khối dự phòng`)
			if entry then
				t.eq(#Shape.problems(entry, nil), 0, `nhóm {kind}: khối dự phòng dựng được`)
			end
		end
		for id, def in Items.byId do
			local entry, fallback = Shape.entryFor(def, Catalog.byId)
			if def.model then
				t.ok(entry ~= nil and not fallback, `{id}: dùng mục danh mục`)
			elseif Assets.KIND_BY_ITEM[def.kind] then
				t.ok(entry ~= nil and fallback, `{id}: dùng khối dự phòng`)
			end
		end
	end)

	t.test("model: tên MeshPart trong gói nạp về", function()
		t.eq(Shape.meshName(Catalog.byId.wpn_rifle_sample, "Main"), "wpn_rifle_sample")
		t.eq(Shape.meshName(Catalog.byId.gear_armor_t5, "Than"), "Than")
		t.eq(Shape.meshName(Catalog.byId.gear_armor_gt8, "VaiT"), "VaiT")
		local shell = Catalog.byId.gear_helmet_t4
		local visor = Shape.wornPoint(shell, shell.pieces[2], Catalog.centers[shell.id])
		t.ok(visor and visor.piece == "Kinh" and close(visor.pos[3], 0.6764, 0.0002))
	end)

	t.test("model: 21 balo đã duyệt, hai mảnh Tui và Quai cùng gắn vào lưng (D-216)", function()
		for index = 1, 21 do
			local id = `gear_backpack_bl{index}`
			local entry = Catalog.byId[id]
			t.eq(Items.byId[id].model, id, "món dùng đúng model của mình")
			t.eq(entry.pieces[1].name, "Tui")
			t.eq(entry.pieces[2].name, "Quai")
			-- Điểm gắn của hai mảnh là cùng một chỗ trên lưng.
			local centers = Catalog.centers[id]
			for axis = 1, 3 do
				local bag = Shape.wornPoint(entry, entry.pieces[1], centers) :: any
				local strap = Shape.wornPoint(entry, entry.pieces[2], centers) :: any
				t.ok(close(bag.pos[axis] + centers.Tui[axis], strap.pos[axis] + centers.Quai[axis], 0.0002), id)
			end
			t.ok(centers.Tui[3] > centers.Quai[3], "túi ở sau lưng")
		end
	end)
end
