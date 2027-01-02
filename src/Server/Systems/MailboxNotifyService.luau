--!strict
-- Thông báo Hòm nhận đồ ở căn cứ (D-018, CX-028 A5):
--   * Theo dõi số món trong `data.mailbox` lúc vào căn cứ và sau mỗi giao dịch (TransactionService.onCommit).
--   * Gửi `MailboxCount(count, justAdded)` về client để bật chấm đỏ + số món trên HUD căn cứ và hiện Toast khi có đồ mới.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Util.Net)

local DataService = require(script.Parent.Parent.Core.DataService)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)

local MailboxNotifyService = { Places = { "base" } }

local lastCount: { [Player]: number } = {}

local function push(player: Player, announce: boolean)
	local data = DataService.get(player)
	if data == nil or player.Parent ~= Players then
		return
	end
	local count = #data.mailbox
	local prev = lastCount[player]
	if prev == count then
		return
	end
	local added = if prev ~= nil and count > prev then count - prev else 0
	lastCount[player] = count
	Net.event("MailboxCount"):FireClient(player, count, if announce then added else 0)
end

function MailboxNotifyService:Init()
	Net.event("MailboxCount")
end

function MailboxNotifyService:Start()
	TransactionService.onCommit(function(player: Player)
		push(player, true)
	end)

	local function onPlayer(player: Player)
		task.spawn(function()
			if DataService.waitFor(player) then
				push(player, false)
			end
		end)
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		lastCount[player] = nil
	end)
end

return MailboxNotifyService
