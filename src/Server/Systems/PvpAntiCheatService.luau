--!strict
-- Nhật ký mất đồ mỗi trận PvP & hoàn đồ khi kẻ gian lận bị khóa (GĐ7.4, D-029, D-064, CX-026).
--   * Place trận: ghi bản ghi mất đồ khi bị người chơi khác hạ trong trận PvP.
--   * Place căn cứ: khi quản trị khóa kẻ gian lận (`banAndQueueRefunds`), gom mọi món nạn nhân mất trong cửa sổ
--     7 ngày gần nhất (TẠM), đánh dấu `refunded = true` chống hoàn trùng 2 lần, rồi phát vào Hòm nhận đồ
--     (`data.mailbox`) qua `TransactionService.run`.

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local PvpAntiCheat = require(ReplicatedStorage.Shared.Systems.PvpAntiCheat)
local PvpConfig = require(ReplicatedStorage.Shared.Config.Pvp)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local DataService = require(script.Parent.Parent.Core.DataService)
local Events = require(script.Parent.Parent.Core.Events)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)

local PvpAntiCheatService = { Places = { "base", "raid" } }

local ledger: { Types.PvpLossRecord } = {}
local store: DataStore? = nil
local function getStore(): DataStore?
	if RunService:IsStudio() then
		return nil
	end
	if store == nil then
		local ok, ds = pcall(function()
			return DataStoreService:GetDataStore(PvpConfig.antiCheatStoreName)
		end)
		if ok then
			store = ds
		end
	end
	return store
end

-- Ghi bản ghi mất đồ PvP (GĐ7.4) khi người chơi bị người chơi đội khác hạ (bước "PvpLoss" của RaidService).
function PvpAntiCheatService.recordPvpDeath(
	matchId: string,
	victimId: number,
	killerId: number,
	lostItems: { Types.Stack }
): boolean
	if #lostItems == 0 or victimId == killerId then
		return false
	end
	local rec: Types.PvpLossRecord = {
		id = HttpService:GenerateGUID(false),
		matchId = matchId,
		victimId = victimId,
		killerId = killerId,
		items = lostItems,
		at = os.time(),
		refunded = false,
	}
	if not PvpAntiCheat.recordLoss(ledger, rec, PvpConfig.antiCheatMaxLogEntries) then
		return false
	end
	local ds = getStore()
	if not ds then
		return RunService:IsStudio()
	end
	local snapshot = ledger[#ledger]
	task.spawn(function()
		for i = 1, 3 do
			local ok = pcall(function()
				ds:UpdateAsync(`killer_{killerId}`, function(old: any)
					local list = if type(old) == "table" then old else {}
					for _, r in list do
						if r.id == snapshot.id then
							return nil
						end
					end
					PvpAntiCheat.recordLoss(list, snapshot, PvpConfig.antiCheatMaxLogEntries)
					return list
				end)
			end)
			if ok then
				return
			end
			task.wait(i)
		end
		Log.warn(`PvP: không lưu được bản ghi {snapshot.id}`)
	end)
	return true
end

-- Biên nhận và vật phẩm nằm trong cùng hồ sơ. Chỉ xác nhận sau khi giao dịch thành công.
local function deliver(player: Player, msg: any, ack: () -> ())
	if type(msg) ~= "table" or msg.kind ~= "pvp_refund" or type(msg.id) ~= "string" or type(msg.items) ~= "table" then
		return
	end
	local data = DataService.get(player)
	if not data or DataService.isTraveling(player) then
		return
	end
	local receipts = data.pvpRefunds or {}
	if receipts[msg.id] then
		ack()
		return
	end
	local ok = TransactionService.run(
		player,
		"pvp_anticheat_refund",
		{ TransactionService.stacks("mailbox", data.mailbox) },
		function(tx)
			for _, original in msg.items do
				local stack = Inventory.copyStack(original)
				stack.uid = Inventory.newUid()
				for _, part in (stack.attachments or {}) :: { [string]: Types.MountedAttachment } do
					part.uid = Inventory.newUid()
					tx:create(part.id, 1, "hoàn phụ kiện PvP")
				end
				table.insert(data.mailbox, stack)
				tx:create(stack.id, stack.count, "hoàn đồ PvP")
			end
			return true
		end
	)
	if not ok then
		return
	end
	DataService.update(player, "pvp_refund", function(profile)
		local list = profile.pvpRefunds or {}
		list[msg.id] = os.time()
		profile.pvpRefunds = list
	end)
	ack()
	Net.event("Notice"):FireClient(player, { key = "pvp.refund_delivered", args = { count = #msg.items } })
end

-- Chỉ gọi từ quản trị máy chủ. UpdateAsync có thể gọi callback lại nên không gửi thư trong callback.
function PvpAntiCheatService.banAndQueueRefunds(cheaterId: number): number
	local ds = getStore()
	local key = `killer_{cheaterId}`
	local records = ledger
	if ds then
		local ok, stored = pcall(function()
			return ds:GetAsync(key)
		end)
		if not ok or type(stored) ~= "table" then
			return 0
		end
		records = stored
	elseif not RunService:IsStudio() then
		return 0
	end
	local sent: { [string]: boolean } = {}
	local count = 0
	for _, rec in records do
		local _, eligible =
			PvpAntiCheat.collectRefunds({ table.clone(rec) }, cheaterId, os.time(), PvpConfig.antiCheatRefundWindowDays)
		if eligible == 0 or sent[rec.id] then
			continue
		end
		local ok, queued =
			pcall(DataService.postMessage, rec.victimId, { kind = "pvp_refund", id = rec.id, items = rec.items })
		if ok and queued then
			sent[rec.id] = true
			count += 1
			if not ds then
				rec.refunded = true
			end
		else
			Log.warn(`PvP: chưa gửi được hoàn đồ {rec.id}`)
		end
	end
	if ds and count > 0 then
		local ok = pcall(function()
			ds:UpdateAsync(key, function(old: any)
				if type(old) ~= "table" then
					return nil
				end
				for _, rec in old do
					if sent[rec.id] then
						rec.refunded = true
					end
				end
				return old
			end)
		end)
		if not ok then
			Log.warn("PvP: chưa lưu được trạng thái hoàn, biên nhận trong hồ sơ ngăn phát trùng")
		end
	end
	return count
end

function PvpAntiCheatService:Init()
	-- Một người chơi mất đồ vì bị người chơi khác hạ: ghi phần được hoàn vào sổ.
	Events.onStep(
		"PvpLoss",
		function(info: { matchId: string, victimId: number, killerId: number, stacks: { Types.Stack } })
			local refund = PvpAntiCheat.refundable(info.stacks)
			if #refund > 0 then
				PvpAntiCheatService.recordPvpDeath(info.matchId, info.victimId, info.killerId, refund)
			end
		end
	)
end

function PvpAntiCheatService:Start()
	if Place.role() ~= "base" then
		return
	end
	local function onPlayer(player: Player)
		if DataService.waitFor(player) then
			DataService.onMessage(player, function(msg, ack)
				deliver(player, msg, ack)
			end)
		end
	end
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerAdded:Connect(onPlayer)
end
return PvpAntiCheatService
