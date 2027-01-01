--!strict
-- Dựng một người đang ngồi ghế hay nằm giường đứng lên đúng chỗ (D-181). Không phải service, TradeService và RoomService
-- cùng dùng.
-- Chạy thử 01/01/2027: gỡ ghế rồi PivotTo ngay thì khoảng 0,25 giây sau nhân vật lại nằm ở chỗ cũ, vì máy người chơi lấy
-- lại quyền vật lý với vị trí cũ của nó. Nên: neo thân ở server, đặt chỗ, chờ máy người chơi nhận chỗ mới rồi mới thả.
-- Thuộc tính tư thế (Seated, Resting) giữ tới lúc thả để CameraController không ghi đè vị trí trong lúc chờ.

local SETTLE = 0.3 -- giây chờ trước khi thả thân

local StandUp = {}

function StandUp.at(character: Model, humanoid: Humanoid, root: BasePart, place: CFrame, attribute: string)
	root.Anchored = true
	humanoid.Sit = false
	humanoid.PlatformStand = false
	character:PivotTo(place)
	task.delay(SETTLE, function()
		root.Anchored = false
		character:SetAttribute(attribute, nil)
	end)
end

return StandUp
