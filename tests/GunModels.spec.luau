--!strict
-- Ghép súng theo phụ kiện (Models/GunLoadout) và đọc hoạt ảnh nén (Models/GunClip) cho đủ 20 khẩu.

local fs = require("@lune/fs")

local GunAlign = require("../src/Shared/Models/GunAlign")
local GunClip = require("../src/Shared/Models/GunClip")
local GunIds = require("../src/Shared/Models/GunIds")
local GunLoadout = require("../src/Shared/Models/GunLoadout")
local GunSights = require("../src/Shared/Models/GunSights")
local Guns = require("../src/Shared/Config/Guns")

local shared = require("../src/Shared/Models/GunParts/chung") :: any

local ids = {}
for _, file in fs.readDir("src/Shared/Models/GunClips") do
	table.insert(ids, (string.gsub(file, "%.luau$", "")))
end
table.sort(ids)

local function parts(id: string): GunLoadout.Parts
	return require(`../src/Shared/Models/GunParts/{id}`) :: any
end

local function library(id: string): GunClip.Library
	return require(`../src/Shared/Models/GunClips/{id}`) :: any
end

-- Mọi tên mảnh có thể có của một khẩu, với mọi lựa chọn.
local function everyName(gun: GunLoadout.Parts): { [string]: boolean }
	local names = {}
	for key, mesh in gun.meshes do
		names[mesh.name or key] = true
	end
	return names
end

return function(t: any)
	t.test("đủ 20 khẩu và danh sách trong Config khớp", function()
		t.eq(#ids, 20)
		t.eq(#Guns.order, 20)
		for _, id in ids do
			t.ok(table.find(Guns.order, id), id)
		end
	end)

	t.test(
		"mọi khẩu: lắp mặc định và lần lượt từng món đều ra đúng mảnh, không trùng tên",
		function()
			for _, id in ids do
				local gun = parts(id)
				local base = GunLoadout.clean(gun, nil)
				local tries = { base }
				for _, slot in gun.order do
					for _, option in gun.slots[slot].options do
						local wanted = table.clone(base)
						wanted[slot] = option
						table.insert(tries, GunLoadout.clean(gun, wanted))
					end
				end
				for _, loadout in tries do
					local placed = GunLoadout.place(gun, shared, loadout)
					t.ok(#placed >= 5, `{id}: chỉ có {#placed} mảnh`)
					local seen = {}
					for _, item in placed do
						t.ok(not seen[item.name], `{id}: trùng mảnh {item.name}`)
						seen[item.name] = true
						local source = if item.shared then shared.meshes else gun.meshes
						t.ok(source[item.mesh], `{id}: thiếu lưới {item.mesh}`)
					end
					local muzzle = GunLoadout.muzzle(gun, placed)
					t.ok(muzzle[3] < -0.8, `{id}: đầu nòng ở {muzzle[3]}`)
					t.eq(
						GunLoadout.encode(gun, GunLoadout.decode(gun, GunLoadout.encode(gun, loadout))),
						GunLoadout.encode(gun, loadout)
					)
				end
			end
		end
	)

	t.test("đổi băng đạn thì động tác thay đạn áp cho băng đang lắp", function()
		local gun = parts("m4a1")
		t.eq(GunLoadout.actual(gun, { dan = "trong" }, "dan_nhom"), "dan_trong")
		t.eq(GunLoadout.actual(gun, { dan = "trong" }, "khoa_nong"), "khoa_nong")
		t.eq(GunLoadout.actual(gun, {}, "dan_nhom"), nil)
	end)

	t.test("AUG giữ băng đang lắp khi hoạt ảnh ẩn băng rỗng dự phòng", function()
		local gun = parts("aug")
		for _, choice in gun.slots.dan.options do
			local loadout = { dan = choice }
			t.eq(GunLoadout.actual(gun, loadout, "dan_trong"), "dan_" .. choice)
			t.eq(GunLoadout.actual(gun, loadout, "dan_trong_rong"), nil)
		end
	end)

	t.test("AUG thay đạn lúc hết đạn: băng rơi ra là bản hết đạn của băng đang lắp", function()
		local gun = parts("aug")
		for choice, mesh in
			{
				trong = "dan_trong_rong",
				trong_dai = "dan_trong_dai_rong",
				den = "dan_den",
				trong_rong = "dan_trong_rong",
			}
		do
			local item = assert(GunLoadout.spare(gun, { dan = choice }, "dan_trong_rong"))
			t.eq(item.mesh, mesh)
		end
		t.eq(GunLoadout.spare(gun, {}, "dan_trong_rong"), nil)
		t.eq(GunLoadout.spare(gun, { dan = "trong" }, "dan_trong"), nil)
	end)

	t.test("mọi vật rời trong hoạt ảnh đều vẽ được với bộ phụ kiện mặc định", function()
		for _, id in ids do
			local gun = parts(id)
			local loadout = GunLoadout.clean(gun, nil)
			local seen = {}
			for _, item in GunLoadout.place(gun, shared, loadout) do
				seen[item.name] = true
			end
			for name, clip in library(id).clips do
				for _, prop in clip.props do
					-- Kẹp đạn Kar98k chỉ là khe, không có lưới riêng.
					if type(prop[1]) == "string" and gun.meshes[prop[1]] then
						local known = GunLoadout.actual(gun, loadout, prop[1])
						t.ok(
							if known then seen[known] else GunLoadout.spare(gun, loadout, prop[1]) ~= nil,
							`{id}.{name}: không vẽ được {prop[1]}`
						)
					end
				end
			end
		end
	end)

	t.test("lắp hãm giật thì đầu nòng dài ra", function()
		local gun = parts("m4a1")
		local plain = GunLoadout.muzzle(gun, GunLoadout.place(gun, shared, GunLoadout.clean(gun, nil)))
		local long =
			GunLoadout.muzzle(gun, GunLoadout.place(gun, shared, GunLoadout.clean(gun, { dau = "giam_thanh" })))
		t.ok(long[3] < plain[3] - 0.5)
	end)

	t.test("mọi đoạn hoạt ảnh đọc được, quaternion chuẩn, có đủ rãnh thân người", function()
		local need = { "LT", "UT", "HD", "GN", "HR", "HL", "ER", "EL", "1R", "1L", "2R", "2L", "3R", "3L" }
		for _, id in ids do
			local lib = library(id)
			for _, name in
				{ "stand", "walk", "run", "crouch", "crouchWalk", "roll", "rollBack", "draw", "fire", "inspect" }
			do
				t.ok(lib.clips[name], `{id} thiếu đoạn {name}`)
			end
			t.ok(lib.clips.reload or lib.clips.reloadEmpty, `{id} thiếu thay đạn`)
			for name, clip in lib.clips do
				local seen = {}
				for _, track in clip.body do
					seen[track[1]] = true
					for _, frame in { 0, (clip.n - 1) / 2, clip.n - 1 } do
						local pose = GunClip.sample(lib, track, frame)
						local size = pose.qx ^ 2 + pose.qy ^ 2 + pose.qz ^ 2 + pose.qw ^ 2
						t.ok(math.abs(size - 1) < 1e-3, `{id}.{name}.{track[1]}: quaternion {size}`)
						t.ok(math.abs(pose.x) + math.abs(pose.y) + math.abs(pose.z) < 12, `{id}.{name}.{track[1]}`)
					end
				end
				for _, key in need do
					t.ok(seen[key], `{id}.{name} thiếu rãnh {key}`)
				end
			end
		end
	end)

	t.test("bộ phận chuyển động trong hoạt ảnh đều có trong model", function()
		for _, id in ids do
			local gun, lib = parts(id), library(id)
			local names = everyName(gun)
			for name, clip in lib.clips do
				for _, track in clip.parts do
					t.ok(names[track[1]], `{id}.{name}: không có mảnh {track[1]}`)
				end
				for _, entry in clip.hidden do
					t.ok(names[entry[1]], `{id}.{name}: ẩn mảnh lạ {entry[1]}`)
				end
				for _, prop in clip.props do
					if type(prop[1]) == "string" then
						t.ok(names[prop[1]], `{id}.{name}: vật rời lạ {prop[1]}`)
					end
				end
			end
		end
	end)

	t.test("bắn: phát kế tiếp chạy nối, ngừng bắn thì sang phần hạ súng", function()
		local clip = library("m4a1").clips.fire
		local shots = clip.shots :: { number }
		t.eq(GunClip.fireFrame(clip, 1, 0), shots[1])
		t.eq(GunClip.fireFrame(clip, 3, 0.05), shots[3] + 1.5)
		t.eq(GunClip.fireFrame(clip, 3, 1), math.min(clip.n - 1, shots[#shots] + 30))
		local far = GunClip.shotFrame(clip, 40)
		t.ok(table.find(shots, far))
	end)

	t.test("mỗi kính trên mỗi khẩu có góc ngắm, hoặc là thước ngắm thường", function()
		for _, id in ids do
			local gun = parts(id)
			for _, slot in { "kinh", "hong" } do
				local options = if gun.slots[slot] then gun.slots[slot].options else {}
				for _, option in options do
					t.ok(GunSights.sights[option] or Guns.iron[option], `{id}: kính {option} chưa có góc ngắm`)
				end
			end
		end
	end)

	t.test(
		"nhận ra bộ nhập đã xoay model mấy phần tư vòng, kể cả khi đổi cỡ và dời chỗ",
		function()
			for _, id in ids do
				local expected = {}
				for _, mesh in parts(id).meshes do
					table.insert(expected, mesh.center)
				end
				for turns = 0, 3 do
					local found = {}
					for index, center in expected do
						local v = GunAlign.turn(center, turns)
						found[index] = { v[1] * 3 + 5, v[2] * 3 - 2, v[3] * 3 + 9 }
					end
					local got, err = GunAlign.fit(expected, found)
					t.eq(got, turns, id)
					t.ok(err < 1e-6)
				end
			end
		end
	)

	t.test("Inspect: băng đạn trên súng và băng rời không bao giờ cùng hiện", function()
		local checked = 0
		for _, id in ids do
			local clip = library(id).clips.inspect
			for _, prop in clip.props do
				for _, entry in clip.hidden do
					if entry[1] == prop[1] then
						checked += 1
						for step = 0, clip.n * 4 do
							local both = GunClip.isLoose(prop, step / 4) and not GunClip.isHidden(entry, step / 4)
							t.ok(not both, `{id} {prop[1]} khung {step / 4}`)
						end
					end
				end
			end
		end
		t.ok(checked >= 15, tostring(checked))
	end)

	t.test("mọi khẩu và bộ dùng chung có mã asset", function()
		for _, id in ids do
			t.ok(GunIds[id], id)
		end
		t.ok(GunIds.chung)
		t.ok(GunIds.kinh_ngam)
	end)
end
