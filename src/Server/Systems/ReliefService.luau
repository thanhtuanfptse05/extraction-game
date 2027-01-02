--!strict
-- Cứu trợ cho người chơi thua liên tiếp (CX-049; luật thuần ở Shared/Systems/Relief). Hệ thống vệ tinh: tự nghe các
-- bước của lõi, lõi không gọi tới đây (docs/kien-truc.md mục 3.5).
--   * Trong trận: nhớ túi đồ lúc vào trận và số món đã chuyển ra ngoài, để cuối trận chấm lời lỗ của trận đó.
--   * Ở căn cứ, lúc nạp túi đồ: đủ điều kiện thì gửi gói cứu trợ vào hòm nhận đồ.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local Profile = require(ReplicatedStorage.Shared.Core.Profile)
local Relief = require(ReplicatedStorage.Shared.Systems.Relief)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local ContainerService = require(script.Parent.Parent.Core.ContainerService)
local DataService = require(script.Parent.Parent.Core.DataService)
local Events = require(script.Parent.Parent.Core.Events)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)

local ReliefService = {} -- chạy ở cả hai place: trận thì chấm điểm, căn cứ thì phát gói

type Snapshot = typeof(Relief.snapshot({} :: any))

-- Túi đồ lúc vào trận của từng người.
local baseline: { [Player]: Snapshot } = {}
-- Món đã chuyển ra khỏi túi trong trận (bỏ vào hòm, vứt), theo id: không tính là mất khi chấm.
local removed: { [Player]: { [string]: number } } = {}

-- Vào trận: bỏ lượt xét cứu trợ đang chờ (chơi tiếp ngay trong Studio bỏ qua lần xét ở căn cứ, vẫn giữ lịch sử),
-- rồi chụp túi đồ làm mốc.
local function onRaidJoined(info: { player: Player, raidId: string })
	local player = info.player
	local data = DataService.get(player)
	if data and data.relief then
		DataService.update(player, "relief_seen", function(profile)
			if profile.relief then
				profile.relief.pending = nil
			end
		end)
	end
	removed[player] = nil
	local body = InventoryService.get(player)
	if body then
		baseline[player] = Relief.snapshot(body)
	else
		baseline[player] = nil
	end
end

-- Chốt trận: chấm trận vừa xong vào lịch sử cứu trợ. Chỉ tính trận rút được hoặc chết vì bị đánh.
local function onRaidSettling(info: {
	player: Player,
	outcome: string,
	raidId: string,
	seconds: number,
	inventory: Types.Inventory,
})
	local player = info.player
	local before = baseline[player]
	local character = player.Character
	if before == nil or not (info.outcome == "extracted" or (character and character:GetAttribute("CombatDefeat"))) then
		return
	end
	local moved = removed[player]
	removed[player] = nil
	DataService.update(player, "relief_result", function(profile)
		Relief.finish(profile, info.raidId, info.outcome, info.seconds, before, info.inventory, moved)
	end)
end

-- Nạp túi đồ ở căn cứ: đang có lượt xét thì xét, đủ điều kiện thì gửi gói vào hòm nhận đồ.
local function onInventoryLoaded(info: { player: Player, data: Profile.Data, inventory: Types.Inventory })
	local player, data, loaded = info.player, info.data, info.inventory
	local history = data.relief
	if not (history and history.pending and Place.role() == "base") then
		return
	end
	local now = os.time()
	if not Relief.eligible(data, loaded, now) then
		DataService.update(player, "relief_skip", function(profile)
			if profile.relief then
				profile.relief.pending = nil
			end
		end)
		return
	end
	local sent = TransactionService.run(
		player,
		"relief",
		{ TransactionService.stacks("mailbox", data.mailbox) },
		function(tx)
			for _, stack in Relief.package() do
				table.insert(data.mailbox, stack)
				tx:create(stack.id, stack.count, "relief")
			end
			return true, nil
		end
	)
	if sent then
		DataService.update(player, "relief_sent", function(profile)
			local h = profile.relief
			if h then
				h.pending = nil
				h.sentAt = now
				h.sentRaid = h.raids
			end
		end)
		Net.event("Notice"):FireClient(player, { key = "starter.aid" })
	end
end

function ReliefService:Init()
	Events.onStep("RaidJoined", onRaidJoined)
	Events.onStep("RaidSettling", onRaidSettling)
	Events.onStep("InventoryLoaded", onInventoryLoaded)
	-- Mỗi lần chuyển đồ trong trận: chụp trước, so sau, cộng món đã ra khỏi túi.
	ContainerService.watchMoves(function(player: Player, inv: Types.Inventory): (() -> ())?
		if Place.role() ~= "raid" then
			return nil
		end
		local before = Relief.snapshot(inv)
		return function()
			local counts = removed[player] or {}
			Relief.transfer(counts, before, Relief.snapshot(inv))
			removed[player] = counts
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		baseline[player] = nil
		removed[player] = nil
	end)
end

return ReliefService
