--!strict
-- Thẻ lời mời vào tổ đội ở máy người được mời (phiếu GĐ3.2, bản vẽ GĐ3.1-2): server gửi lời mời đang nhận
-- (SquadController), thẻ hiện giữa mép trên; Nhận lời hay Từ chối gửi SquadAnswer. Server kiểm lời mời còn hạn và
-- chuyển người nhận lời sang căn cứ của người mời khi khác căn cứ.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local SquadInviteCard = require(script.Parent.Parent.UI.SquadInviteCard)

local SquadController = require(script.Parent.SquadController)

local SquadInviteController = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

function SquadInviteController:Start()
	local card = SquadInviteCard.create()
	local function show(invite: Types.SquadInviteView?)
		card.show(invite, function(accept: boolean)
			if invite then
				Net.event("SquadAnswer"):FireServer(invite.from, accept)
			end
			-- Ẩn ngay; server gửi lời mời kế tiếp (nếu có) sau khi nhận câu trả lời.
			card.show(nil, function() end)
		end)
	end
	SquadController.onInvite(show)
	show(SquadController.invite())
end

return SquadInviteController
