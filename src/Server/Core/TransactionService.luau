--!strict
-- Lớp giao dịch đồ và tiền ở server (GĐ0.3). Mọi Service đổi đồ hay tiền của người chơi đều gọi
-- `TransactionService.run`, không sửa túi đồ trực tiếp. Logic kiểm ở Shared/Core/Transaction (test bằng Lune).
--   * Xong: ghi nhật ký (giữ các giao dịch gần nhất của mỗi người chơi trong bộ nhớ server),
--     báo các Service đăng ký `onCommit` (hồ sơ người chơi lưu lại đồ ở GĐ0.4).
--   * "aborted": apply tự từ chối (hết chỗ, sai trạng thái...), bình thường, không ghi lỗi.
--   * "error", "invalid": lỗi code. Đồ đã được trả về như cũ; ghi dòng đỏ để bắt bug P0.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Transaction = require(ReplicatedStorage.Shared.Core.Transaction)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local Events = require(script.Parent.Events)
local DataService = require(script.Parent.DataService)

export type Place = Transaction.Place
export type Tx = Transaction.Tx
export type Entry = Transaction.Entry

local TransactionService = {}

local history: { [Player]: { Entry } } = {}

local function validatePlace(place: Place): { string }
	if place.kind == "inventory" then
		return Inventory.validate(place.ref, Items.byId, Config.baseCells, Config.safeCells)
	end
	return {}
end

-- Chỗ chứa là túi đồ trên người.
function TransactionService.body(player: Player, inv: Types.Inventory): Place
	return { name = Transaction.bodyName(player.UserId), kind = "inventory", ref = inv }
end

-- Chỗ chứa là một túi đồ không phải đồ trên người (giá treo bộ đồ, hợp đồng GĐ2.0).
function TransactionService.inventory(name: string, inv: Types.Inventory): Place
	return { name = name, kind = "inventory", ref = inv }
end

-- Chỗ chứa là một bảng các món (vật chứa, rương, đồ vứt ra).
function TransactionService.stacks(name: string, list: { [any]: any }): Place
	return { name = name, kind = "stacks", ref = list }
end

-- Chạy một giao dịch cho người chơi. Trả về true nếu xong.
function TransactionService.run(
	player: Player,
	reason: string,
	places: { Place },
	apply: (tx: Tx) -> (boolean, string?),
	wallet: Transaction.Wallet?,
	partnerWallet: Transaction.Wallet?
): boolean
	if DataService.isTraveling(player) then
		-- Hồ sơ đã lưu để chuyển place: thay đổi lúc này sẽ không theo người chơi sang server mới.
		Log.warn(`giao dịch [{reason}] của {player.Name} bị từ chối: đang chuyển place`)
		return false
	end
	local outcome, why, entry = Transaction.run({
		reason = reason,
		actor = `{player.Name}#{player.UserId}`,
		places = places,
		wallet = wallet,
		partnerWallet = partnerWallet,
		apply = apply,
		validate = validatePlace,
		now = os.time(),
	})
	if outcome == "ok" and entry then
		-- Người gọi, cộng mọi người khác đang ở server có đồ bị giao dịch này đổi (trao đổi hai bên): lịch sử và
		-- `onCommit` chạy cho từng người, để hồ sơ và báo hòm nhận đồ của bên kia cũng được ghi ngay.
		local involved: { Player } = { player }
		for _, userId in Transaction.owners(entry) do
			local other = Players:GetPlayerByUserId(userId)
			if other and table.find(involved, other) == nil then
				table.insert(involved, other)
			end
		end
		for _, who in involved do
			local list = history[who]
			if list == nil then
				list = {}
				history[who] = list
			end
			table.insert(list, entry)
			while #list > Config.historySize do
				table.remove(list, 1)
			end
		end
		if RunService:IsStudio() then
			Log.info(Transaction.describe(entry))
		end
		for _, who in involved do
			Events.emit("TransactionCompleted", { player = who, entry = entry })
		end
		return true
	elseif outcome == "aborted" then
		return false
	end
	Log.error(
		`giao dịch [{reason}] của {player.Name} bị hủy ({outcome}), đồ đã trả về như cũ: {why}`
	)
	return false
end

-- Các giao dịch gần nhất của người chơi trên server này (cũ trước, mới sau).
function TransactionService.history(player: Player): { Entry }
	return history[player] or {}
end

function TransactionService.onCommit(callback: (Player, Entry) -> ())
	Events.on("TransactionCompleted", function(info: any)
		callback(info.player, info.entry)
	end)
end

function TransactionService:Start()
	Players.PlayerRemoving:Connect(function(player: Player)
		history[player] = nil
	end)
end

return TransactionService
