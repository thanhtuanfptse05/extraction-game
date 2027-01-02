--!strict
-- Owner-only crafting and construction. All item mutations are part of one transaction.
local RS = game:GetService("ReplicatedStorage").Shared
local Http = game:GetService("HttpService")
local Studio = game:GetService("RunService")
local BenchRepair = require(RS.Systems.BenchRepair)
local Blueprints = require(RS.Systems.Blueprints)
local BlueprintsConfig = require(RS.Config.Blueprints)
local CombatConfig = require(RS.Config.Combat)
local Craft = require(RS.Systems.Crafting)
local Config = require(RS.Config.Crafting)
local Net = require(RS.Util.Net)
local Grid = require(RS.Systems.RoomGrid)
local Items = require(RS.Data.Items)
local Objects = require(RS.Data.RoomObjects)
local Places = require(RS.Config.Places)
local Profile = require(RS.Core.Profile)
local Travel = require(RS.Core.Travel)
local Room = require(script.Parent.Parent.Core.StationHost)
local Data = require(script.Parent.Parent.Core.DataService)
local Bags = require(script.Parent.Parent.Core.InventoryService)
local Container = require(script.Parent.Parent.Core.ContainerService)
local Tx = require(script.Parent.Parent.Core.TransactionService)

type Station = { level: number, mission: { [string]: boolean }? }

local Service = { Places = { "base" } }

type Placement = { x: number, y: number, turn: number }
local function action(
	player: Player,
	mode: any,
	target: any,
	command: any,
	selection: any,
	count: any,
	placement: Placement?
)
	local data = Data.get(player)
	local bag = Bags.get(player)
	local char = player.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if
		not (data and bag and char and humanoid and humanoid.Health > 0 and Room.canUse(player))
		or Data.isTraveling(player)
	then
		return
	end
	if type(target) ~= "string" or #target > 64 then
		return
	end
	if mode ~= "build" and mode ~= "upgrade" and mode ~= "craft" then
		return
	end
	local building = mode == "build"
	if building and not placement then
		return
	end
	local object = if building then nil else Grid.find(data.room, target)
	local kind = if object then object.kind elseif building then target else ""
	if
		not Config.extras[kind]
		or (building and kind == "bench_basic")
		or (not building and kind == "bench_upgrade")
	then
		return
	end
	if mode == "craft" then
		local part = Room.part(player, target)
		if not part or (char:GetPivot().Position - part.Position).Magnitude > Config.closeDistance then
			Net.event("CraftView"):FireClient(player, nil)
			Net.event("Notice"):FireClient(player, { key = "interact.notice.far" })
			return
		end
	end

	-- Sửa dòng trạng thái của trạm này trong hồ sơ. Mọi lần ghi đi qua cửa hồ sơ (DataService.update); dòng chưa có
	-- thì tạo dòng đầu (`first`, mặc định cấp 1).
	local function editStation(reason: string, edit: ((entry: Station) -> ())?, first: Station?)
		Data.update(player, reason, function(profile)
			local list = profile.room.stations or {}
			profile.room.stations = list
			local entry = list[kind] or first or { level = 1, mission = nil }
			list[kind] = entry
			if edit then
				edit(entry)
			end
		end)
	end
	local function saved(): Station?
		local current = Data.get(player)
		local all = if current then current.room.stations else nil
		return if all then all[kind] else nil
	end
	-- Trạm đã đặt mà hồ sơ chưa có dòng trạng thái: ghi dòng đầu. Đang đặt trạm mới thì chưa ghi gì.
	if not building and saved() == nil then
		editStation("craft_station")
	end
	local rooms = data.room
	local state: Station = saved() or { level = 1, mission = nil }
	local level = state.level
	local recipes: { Craft.Recipe } = if mode == "craft" then Craft.catalog(kind) else {}
	if kind ~= "bench_salvage" then
		for _, recipe in recipes do
			recipe.blueprintLocked = not Blueprints.canCraft(recipe.id, data.blueprints)
		end
	end
	local size = Grid.size(rooms.level)
	local validPlacement = placement ~= nil
		and Grid.fits(rooms, Objects.byId, size, kind, placement.x, placement.y, placement.turn)
	local installed = false
	for _, other in rooms.objects do
		if other.kind == kind then
			installed = true
			break
		end
	end

	local sources: { Craft.Cells } = { bag.cells }
	local locations = { Tx.body(player, bag), Tx.stacks("mailbox", data.mailbox) }
	local chestIds = {}
	for uid in data.chests do
		table.insert(chestIds, uid)
	end
	table.sort(chestIds)
	for _, uid in chestIds do
		local chest = data.chests[uid]
		table.insert(sources, chest.cells)
		table.insert(locations, Tx.stacks("chest:" .. uid, chest.cells))
	end
	local function progress(): number
		local n = 0
		for _ in (state.mission or {}) :: { [string]: boolean } do
			n += 1
		end
		return math.min(n, 3)
	end
	local function status(): (Craft.Cost, boolean, string?)
		local nextLevel = if building then 1 else state.level + 1
		if nextLevel > 3 then
			return {}, false, "max_level"
		end
		local needed = Craft.requirements(kind, nextLevel)
		if building and installed then
			return needed, false, "installed"
		end
		if building and not validPlacement then
			return needed, false, "no_space"
		end
		if not building and not Craft.roomReady(rooms.level, nextLevel) then
			return needed, false, "room_locked"
		end
		if nextLevel == 3 and progress() < 3 then
			return needed, false, "mission_locked"
		end
		if Craft.max(needed, sources) < 1 then
			return needed, false, "materials"
		end
		return needed, true, nil
	end
	local function send(message: string?)
		local cost, enabled, reason = status()
		if building then
			Net.event("RoomBuildResult"):FireClient(player, message or reason or "changed")
			return
		end
		local owned = {}
		local function include(items: Craft.Cost)
			for id in items do
				if owned[id] == nil then
					local stored = 0
					for i = 2, #sources do
						stored += Craft.count(sources[i], id)
					end
					owned[id] = { bag = Craft.count(bag.cells, id), chest = stored }
				end
			end
		end
		include(cost)
		for _, recipe in recipes do
			include(recipe.cost)
		end
		Net.event("CraftView"):FireClient(player, {
			mode = mode,
			target = target,
			kind = kind,
			level = state.level,
			recipes = recipes,
			cost = cost,
			owned = owned,
			enabled = enabled,
			reason = reason,
			progress = progress(),
			accepted = state.mission ~= nil,
			roomReady = Craft.roomReady(rooms.level, state.level + 1),
			roomLevel = rooms.level,
			roomNeeded = Craft.roomNeeded(state.level + 1),
			message = message,
			-- Thẻ Sửa của Bàn trang bị: giáp, mũ bị hỏng kèm báo giá, và số tiền đang có (BenchRepairService sửa).
			repair = if kind == "bench_gear" and mode == "craft"
				then {
					money = data.money,
					-- Inventory và ItemDef có thêm trường; BenchRepair chỉ đọc mã món, độ bền, loại và cấp.
					rows = BenchRepair.rows(
						bag :: any,
						Items.byId :: any,
						64,
						CombatConfig.armor,
						BlueprintsConfig.benchRepair
					),
				}
				else nil,
		})
	end

	if command == "view" then
		send(nil)
		return
	end
	if command == "mission" and mode == "upgrade" and level == 2 and kind ~= "bench_basic" then
		if not state.mission then
			editStation("craft_mission", function(entry)
				entry.mission = entry.mission or {}
			end)
		end
		send(nil)
		return
	end
	local chosen: Craft.Recipe? = nil
	local cost: Craft.Cost
	local batches = 1
	if
		mode == "craft"
		and command == "submit"
		and type(selection) == "string"
		and Net.isInt(count, 1, Config.batchLimit)
	then
		for _, recipe in recipes do
			if recipe.code == selection and recipe.level <= level then
				chosen = recipe
				break
			end
		end
		if not chosen then
			send("changed")
			return
		end
		if chosen.blueprintLocked then
			Net.event("Notice"):FireClient(player, { key = "blueprint.locked" })
			send(nil)
			return
		end
		cost = chosen.cost
		batches = count
	elseif mode ~= "craft" and command == "submit" and count == level then
		local needed, enabled = status()
		if not enabled then
			send(nil)
			return
		end
		cost = needed
	else
		return
	end
	Container.close(player)
	local mailed = 0
	local done = Tx.run(player, "craft_" .. mode, locations, function(tx)
		if not Craft.consume(tx, cost, sources, batches) then
			return false, "materials"
		end
		if chosen then
			mailed = Craft.deliver(tx, chosen.output, bag, data.mailbox, batches)
		end
		return true, nil
	end)
	if done then
		if chosen then
			if state.mission and progress() < 3 and chosen.level == 2 then
				local code = chosen.code
				editStation("craft_mission", function(entry)
					if entry.mission then
						entry.mission[code] = true
					end
				end)
			end
		elseif building and placement then
			local placed: Profile.RoomObject =
				{ uid = Http:GenerateGUID(false), kind = kind, x = placement.x, y = placement.y, turn = placement.turn }
			Data.update(player, "craft_build", function(profile)
				assert(Grid.place(profile.room, Objects.byId, size, placed))
			end)
			editStation("craft_build", nil, state)
			Room.added(player, placed)
			installed = true
		else
			editStation("craft_upgrade", function(entry)
				entry.level += 1
			end)
			Room.changed(player)
		end
		Data.saveBody(player, bag)
		Bags.changed(player)
	end
	send(if not done then "materials" elseif mailed > 0 then "mailed" else "complete")
end

function Service:Init()
	Net.event("CraftView")
	Net.event("RoomBuildResult")
end
function Service:Start()
	if Travel.isDev(Places, game.PlaceId, Studio:IsStudio()) then
		Net.on("CraftAction", function(player, mode, target, command, selection, count)
			action(player, mode, target, command, selection, count)
		end)
		Net.on("RoomBuildStation", function(player, kind, x, y, turn)
			if Net.isInt(x, 1, 100) and Net.isInt(y, 1, 100) and Net.isInt(turn, 0, 3) then
				action(player, "build", kind, "submit", nil, 1, { x = x, y = y, turn = turn })
			end
		end)
	end
end
return Service
