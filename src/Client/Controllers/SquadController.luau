--!strict
-- Tổ đội ở máy người chơi (phiếu GĐ3.2, GĐ3.3): giữ bản mới nhất server gửi (bảng điều khiển, danh sách mời, lời mời
-- đang nhận) để UI đọc. Server quyết mọi thứ; ở đây chỉ nhận và báo cho UI.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local SquadController = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local view: Types.SquadView? = nil
local panelOpen = false
local targets: { Types.InviteTarget }? = nil
local invite: Types.SquadInviteView? = nil

local viewListeners: { (Types.SquadView?, boolean) -> () } = {}
local targetListeners: { ({ Types.InviteTarget }?) -> () } = {}
local inviteListeners: { (Types.SquadInviteView?) -> () } = {}

-- Bảng mới nhất và server có đang coi bảng là mở không.
function SquadController.view(): (Types.SquadView?, boolean)
	return view, panelOpen
end

function SquadController.invite(): Types.SquadInviteView?
	return invite
end

function SquadController.targets(): { Types.InviteTarget }?
	return targets
end

function SquadController.onView(callback: (Types.SquadView?, boolean) -> ())
	table.insert(viewListeners, callback)
end

function SquadController.onTargets(callback: ({ Types.InviteTarget }?) -> ())
	table.insert(targetListeners, callback)
end

function SquadController.onInvite(callback: (Types.SquadInviteView?) -> ())
	table.insert(inviteListeners, callback)
end

function SquadController:Start()
	Net.event("SquadState").OnClientEvent:Connect(function(value: any, open: any)
		view = if type(value) == "table" then value else nil
		panelOpen = open == true
		for _, callback in viewListeners do
			task.spawn(callback, view, panelOpen)
		end
	end)
	Net.event("InviteList").OnClientEvent:Connect(function(value: any)
		targets = if type(value) == "table" then value else nil
		for _, callback in targetListeners do
			task.spawn(callback, targets)
		end
	end)
	Net.event("SquadInviteShow").OnClientEvent:Connect(function(value: any)
		invite = if type(value) == "table" then value else nil
		for _, callback in inviteListeners do
			task.spawn(callback, invite)
		end
	end)
end

return SquadController
