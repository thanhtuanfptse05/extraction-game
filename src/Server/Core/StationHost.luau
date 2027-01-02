--!strict
-- Giao diện của "nơi đặt trạm" ở căn cứ: các trạm (bàn chế tạo, bàn sửa, bản vẽ, giường y tế, rương kho) hỏi ở đây
-- xem người chơi có đang được dùng trạm của mình không, trạm nằm ở đâu, và báo khi một trạm đổi. Phòng riêng
-- (RoomService) là bên cung cấp. Nhờ vậy các tính năng trạm không require thẳng tính năng phòng riêng
-- (docs/kien-truc.md mục 2: hệ thống vệ tinh không gọi thẳng nhau).
-- Chưa có bên cung cấp (place trận, hoặc lúc server vừa mở): không ai được dùng trạm, không có trạm nào.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Profile = require(ReplicatedStorage.Shared.Core.Profile)

export type Provider = {
	-- Người chơi đang đứng trong phòng của chính mình và phòng đang dùng được.
	canUse: (player: Player) -> boolean,
	-- Khối của một trạm trong phòng của người chơi, theo uid của trạm.
	part: (player: Player, uid: string) -> BasePart?,
	-- Một trạm trong phòng của người chơi vừa đổi trạng thái: gửi lại cho những người đang ở trong phòng.
	changed: (player: Player) -> (),
	-- Một trạm mới vừa được đặt vào phòng của người chơi: dựng nó rồi gửi lại trạng thái phòng.
	added: (player: Player, object: Profile.RoomObject) -> (),
}

local provider: Provider? = nil

local StationHost = { Places = { "base", "raid" } }

-- Bên cung cấp đăng ký một lần lúc Init.
function StationHost.provide(by: Provider)
	provider = by
end

function StationHost.canUse(player: Player): boolean
	return provider ~= nil and provider.canUse(player)
end

function StationHost.part(player: Player, uid: string): BasePart?
	return if provider then provider.part(player, uid) else nil
end

function StationHost.changed(player: Player)
	if provider then
		provider.changed(player)
	end
end

function StationHost.added(player: Player, object: Profile.RoomObject)
	if provider then
		provider.added(player, object)
	end
end

return StationHost
