--!strict
-- Dịch vụ Kinh nghiệm, Cấp độ, Sách XP & Khung Cây kỹ năng (GĐ4.3, CX-023).
-- Chạy ở cả hai place (base và raid). Riêng móc hạ địch trong trận nằm ở ProgressionRaidService (PlaceRole.spec).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Progression)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local Progression = require(ReplicatedStorage.Shared.Systems.Progression)

local DataService = require(script.Parent.Parent.Core.DataService)
local Events = require(script.Parent.Parent.Core.Events)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)

local ProgressionService = {}

-- XP kiếm được trong trận hiện tại của từng người chơi (hiện ở SummaryScreen; chết vẫn giữ theo D-017).
local raidXpEarned: { [Player]: number } = {}

local function notice(player: Player, key: string, args: { [string]: any }?)
	Net.event("Notice"):FireClient(player, { key = key, args = args })
end

function ProgressionService.sync(player: Player)
	if Place.role() ~= "base" then
		return -- trong trận không có màn nào nghe ProgressState (D-193)
	end
	local data = DataService.get(player)
	if data == nil then
		return
	end
	local progress = Progression.ensure(data.progress)
	local inv = InventoryService.get(player)
	local books = if inv then Progression.countBooksInBag(inv) else {}
	Net.event("ProgressState"):FireClient(player, {
		xp = progress.xp,
		level = progress.level,
		maxLevel = Config.maxLevel,
		needXp = Progression.xpNeeded(progress.level),
		skillPoints = progress.skillPoints,
		skills = table.clone(progress.skills),
		money = data.money,
		isBase = Place.role() == "base",
		respecCost = Progression.respecCost(progress),
		books = books,
	})
end

function ProgressionService.resetRaidXp(player: Player)
	raidXpEarned[player] = 0
end

function ProgressionService.getRaidXp(player: Player): number
	return raidXpEarned[player] or 0
end

-- Cộng XP vào hồ sơ (gọi từ nhiệm vụ, trận đấu, hoặc Sách XP). Trả về số XP thực nhận.
function ProgressionService.awardXp(player: Player, amount: number, fromRaid: boolean?, xpMultiplier: number?): number
	local data = DataService.get(player)
	if data == nil then
		return 0
	end
	local progress = Progression.ensure(data.progress)
	local gained, levelsGained = Progression.addXp(progress, amount, xpMultiplier)
	if gained > 0 then
		if fromRaid then
			raidXpEarned[player] = (raidXpEarned[player] or 0) + gained
		end
		if levelsGained > 0 then
			notice(player, "skills.notice.level_up", {
				level = progress.level,
				points = levelsGained,
			})
		end
		ProgressionService.sync(player)
	end
	return gained
end

local function handleAllocate(player: Player, nodeId: any)
	if type(nodeId) ~= "string" then
		return
	end
	if Place.role() ~= "base" then -- D-193
		notice(player, "skills.err.base_only")
		return
	end
	local data = DataService.get(player)
	if data == nil then
		return
	end
	local ok, err = Progression.allocate(data.progress, nodeId)
	if not ok then
		if err then
			notice(player, err)
		end
		return
	end
	local node = Config.nodeById[nodeId]
	if node then
		notice(player, "skills.notice.allocated", {
			rank = Progression.rankOf(data.progress, nodeId),
			max = node.maxRank,
		})
	end
	ProgressionService.sync(player)
end

local function handleRespec(player: Player)
	if Place.role() ~= "base" then
		notice(player, "skills.err.base_only")
		return
	end
	local data = DataService.get(player)
	if data == nil then
		return
	end
	local ok, err = Progression.canRespec(data.progress, data.money)
	if not ok then
		if err then
			notice(player, err)
		end
		return
	end
	local cost = Progression.respecCost(data.progress)
	local committed = TransactionService.run(player, "skills_respec", {}, function(tx)
		if data.money < cost then
			return false
		end
		data.money -= cost
		tx:money(-cost, "respec")

		return true
	end, data)
	if committed then
		local refunded = Progression.applyRespec(data.progress)
		notice(player, "skills.notice.respec_done", { points = refunded })
		ProgressionService.sync(player)
	end
end

local function handleUseBook(player: Player, itemId: any)
	if type(itemId) ~= "string" then
		return
	end
	if Place.role() ~= "base" then
		notice(player, "skills.err.base_only")
		return
	end
	local xpValue = Progression.bookXp(itemId)
	if xpValue == nil then
		return
	end
	local data = DataService.get(player)
	local inv = InventoryService.get(player)
	if data == nil or inv == nil then
		return
	end
	local progress = Progression.ensure(data.progress)
	if progress.level >= Config.maxLevel then
		notice(player, "skills.err.max_level")
		return
	end
	local cell = Progression.findBookInBag(inv, itemId)
	if cell == nil then
		notice(player, "skills.err.no_book")
		return
	end
	local committed = TransactionService.run(
		player,
		"skills_xp_book",
		{ TransactionService.body(player, inv) },
		function(tx)
			local stack = inv.cells[cell]
			if stack == nil or stack.id ~= itemId or stack.count < 1 then
				return false
			end
			if stack.count == 1 then
				inv.cells[cell] = nil
			else
				stack.count -= 1
			end
			tx:destroy(itemId, 1, "xp_book")
			return true
		end
	)
	if not committed then
		return
	end
	InventoryService.changed(player)
	local gained = ProgressionService.awardXp(player, xpValue, false)
	if gained > 0 then
		notice(player, "skills.notice.book_used", { xp = gained })
	end
end

function ProgressionService:Init()
	-- Tính năng khác thưởng kinh nghiệm (gói khởi đầu): cộng ở đây.
	Events.onStep("XpReward", function(info: { player: Player, amount: number })
		ProgressionService.awardXp(info.player, info.amount)
	end)
	-- Tính năng khác vừa đổi tiến độ trong hồ sơ (nhận thưởng nhiệm vụ): gửi lại cho người chơi.
	Events.onStep("ProgressChanged", function(info: { player: Player })
		ProgressionService.sync(info.player)
	end)
	Net.event("ProgressAction")
	Net.event("ProgressState")
end

function ProgressionService:Start()
	Net.on("ProgressAction", function(player: Player, action: any, arg: any)
		if type(action) ~= "string" then
			return
		end
		if DataService.isTraveling(player) then
			return
		end
		if action == "sync" then
			ProgressionService.sync(player)
		elseif action == "allocate" then
			handleAllocate(player, arg)
		elseif action == "respec" then
			handleRespec(player)
		elseif action == "use_book" then
			handleUseBook(player, arg)
		end
	end)

	local function onPlayer(player: Player)
		if DataService.waitFor(player) == nil then
			return
		end
		ProgressionService.sync(player)
	end
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		raidXpEarned[player] = nil
	end)
end

return ProgressionService
