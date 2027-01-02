--!strict
-- Sảnh căn cứ thay được từng phần (Tuán 22/12): kiểm sảnh theo hợp đồng Contracts/BaseMarkers (docs/base-map.md),
-- chọn khu đang đứng theo khối khu, và không hệ nào ngoài bản dựng khối xám đọc tọa độ trong Config/Base.
local fs = require("@lune/fs")

local BaseMapCheck = require("../src/Shared/Systems/BaseMapCheck")
local BaseMarkers = require("../src/Shared/Contracts/BaseMarkers")
local BaseZone = require("../src/Shared/Systems/BaseZone")
local Places = require("../src/Shared/Config/Places")
local Strings = require("../src/Shared/Localization/Strings")

local Tags = BaseMarkers.Tags

local function part(path: string, tags: { string }, attributes: { [string]: any }?): BaseMapCheck.Marker
	return { path = path, className = "Part", isPart = true, tags = tags, attributes = attributes or {} }
end

-- Sảnh đủ khối, như bản dựng khối xám.
local function fullMap(): { BaseMapCheck.Marker }
	return {
		part("Spawn_carpark", { Tags.Spawn }, { SpawnKind = "carpark" }),
		part("Spawn_starter", { Tags.Spawn }, { SpawnKind = "starter" }),
		{
			path = "Car.EnterRaid",
			className = "ProximityPrompt",
			isPart = false,
			tags = { Tags.RaidGate },
			attributes = {},
		},
		part("Elevator", { Tags.Elevator }),
		part("LobbyExit", { Tags.LobbyExit }),
		part("Npc_starter", { Tags.StarterNpc, Tags.Label }, { NameKey = "npc.starter", LabelKind = "npc" }),
		part("RangeVolume", { Tags.ShootingRange }),
		part("Target1", { Tags.RangeTarget }),
		part("carpark.ZoneVolume", { Tags.Zone }, { ZoneId = "carpark", NameKey = "base.zone.carpark" }),
		part("carpark.Label", { Tags.Label }, { NameKey = "base.zone.carpark", LabelKind = "zone" }),
	}
end

local function hasKey(key: string): boolean
	return (Strings :: any)[key] ~= nil
end

local function without(list: { BaseMapCheck.Marker }, path: string): { BaseMapCheck.Marker }
	local out = {}
	for _, marker in list do
		if marker.path ~= path then
			table.insert(out, marker)
		end
	end
	return out
end

local function texts(problems: { BaseMapCheck.Problem }, level: string): string
	local out = {}
	for _, problem in problems do
		if problem.level == level then
			table.insert(out, problem.text)
		end
	end
	return table.concat(out, " | ")
end

return function(t)
	t.test("sảnh đủ khối: không lỗi, không cảnh báo", function()
		local problems = BaseMapCheck.run(fullMap(), hasKey)
		t.eq(#problems, 0, texts(problems, "error") .. texts(problems, "warn"))
	end)

	t.test("thiếu bãi xe, xe, thang máy, NPC khởi đầu: mỗi thứ một lỗi", function()
		for _, path in { "Spawn_carpark", "Car.EnterRaid", "Elevator", "Npc_starter" } do
			local problems = BaseMapCheck.run(without(fullMap(), path), hasKey)
			t.eq(BaseMapCheck.errors(problems) >= 1, true, path)
		end
	end)

	t.test("thiếu điểm người mới, khu tập bắn, bia, khối khu: chỉ cảnh báo", function()
		for _, path in { "Spawn_starter", "RangeVolume", "Target1", "carpark.ZoneVolume" } do
			local problems = BaseMapCheck.run(without(fullMap(), path), hasKey)
			t.eq(BaseMapCheck.errors(problems), 0, `{path}: {texts(problems, "error")}`)
			t.eq(#problems >= 1, true, path)
		end
	end)

	t.test(
		"khối sai: thuộc tính thiếu, loại điểm hiện lạ, khóa chuỗi không có, tag đặt sai loại",
		function()
			local map = fullMap()
			table.insert(map, part("BadSpawn", { Tags.Spawn }, { SpawnKind = "lobby" }))
			table.insert(map, part("BadZone", { Tags.Zone }, { NameKey = "base.zone.carpark" }))
			table.insert(map, part("BadLabel", { Tags.Label }, { NameKey = "base.zone.nope", LabelKind = "zone" }))
			table.insert(map, part("BadGate", { Tags.RaidGate }))
			table.insert(map, {
				path = "BadElevator",
				className = "Model",
				isPart = false,
				tags = { Tags.Elevator },
				attributes = {},
			})
			local problems = BaseMapCheck.run(map, hasKey)
			t.eq(BaseMapCheck.errors(problems), 5, texts(problems, "error"))
		end
	)

	t.test("điểm hiện và chỗ ra sảnh nhận cả Attachment", function()
		local map = without(fullMap(), "Spawn_carpark")
		table.insert(map, {
			path = "Carpark.Attachment",
			className = "Attachment",
			isPart = false,
			tags = { Tags.Spawn },
			attributes = { SpawnKind = "carpark" },
		})
		t.eq(BaseMapCheck.errors(BaseMapCheck.run(map, hasKey)), 0)
	end)

	t.test(
		"khu đang đứng: khối nhỏ nhất chứa điểm thắng; ngoài mọi khối thì không có",
		function()
			local picked = BaseZone.pick({
				{ zoneId = "traders", nameKey = "a", inside = true, volume = 5000 },
				{ zoneId = "medical", nameKey = "b", inside = true, volume = 800 },
				{ zoneId = "range", nameKey = "c", inside = false, volume = 100 },
			})
			t.eq(picked and picked.zoneId, "medical")
			t.eq(BaseZone.pick({ { zoneId = "x", nameKey = "x", inside = false, volume = 1 } }), nil)
			t.eq(BaseZone.inside({ x = 4.9, y = 0, z = -2 }, { x = 10, y = 10, z = 4 }), true)
			t.eq(BaseZone.inside({ x = 5.1, y = 0, z = 0 }, { x = 10, y = 10, z = 4 }), false)
		end
	)

	t.test("nhắc vào trận dùng tag của hợp đồng", function()
		t.eq(Places.gate.tag, Tags.RaidGate)
	end)

	t.test("chỉ bản dựng khối xám đọc tọa độ của Config/Base", function()
		-- Các file khác chỉ được đọc thông số không phải tọa độ (spawnSpread, respawnDelay, range.headHeight...).
		local allowed: { [string]: boolean } = {
			["src/Server/Systems/BaseMapService.luau"] = true,
			["src/Shared/Systems/BaseLayout.luau"] = true,
			["src/Shared/Config/Base.luau"] = true,
		}
		local layoutWords =
			{ "%.zones", "%.spawns", "%.car%.", "%.elevator%.", "%.floor", "%.loop", "%.spurs", "range%.targets" }
		local function walk(dir: string)
			for _, name in fs.readDir(dir) do
				local path = `{dir}/{name}`
				if fs.isDir(path) then
					walk(path)
				elseif string.match(name, "%.luau$") and not allowed[path] then
					local source = fs.readFile(path)
					local base = string.match(source, "local (%w+) = require%([^\n]*Config%.Base%)")
						or string.match(source, 'local (%w+) = require%("[^"]*Config/Base"%)')
					if base then
						for _, word in layoutWords do
							t.eq(string.find(source, base .. word) == nil, true, `{path} đọc {base}{word}`)
						end
					end
				end
			end
		end
		walk("src")
	end)
end
