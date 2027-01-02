--!strict
-- Dựng một người đang ngồi ghế hay nằm giường đứng lên đúng chỗ (D-181). Không phải service, TradeService và RoomService
-- cùng dùng.
-- Chạy thử 01/01/2027 (đo ở 5 ghế): gỡ mối hàn của ghế và PivotTo trong cùng một nhịp thì máy người chơi không nhận chỗ
-- mới, khi thả ra nó kéo nhân vật về mặt ghế. Tách hai việc ra một quãng thì về đúng chỗ. Nên: neo thân và gỡ ghế, chờ,
-- đặt chỗ, chờ, rồi mới thả. Thuộc tính tư thế (Seated, Resting) giữ tới lúc thả để CameraController không ghi đè.

local BEFORE_MOVE = 0.15 -- giây từ lúc gỡ ghế tới lúc đặt chỗ mới
local BEFORE_RELEASE = 0.3 -- giây từ lúc đặt chỗ mới tới lúc thả thân
local MOVED = 1 -- stud: trong lúc chờ mà thân đã được đưa đi xa hơn chừng này thì không kéo về nữa

local Relocate = require(script.Parent.Relocate)

local StandUp = {}

function StandUp.at(character: Model, humanoid: Humanoid, root: BasePart, place: CFrame, attribute: string)
	local from = root.Position
	Relocate.mark(character, BEFORE_MOVE)
	root.Anchored = true
	humanoid.Sit = false
	humanoid.PlatformStand = false
	task.delay(BEFORE_MOVE, function()
		if humanoid.Health > 0 and (root.Position - from).Magnitude <= MOVED then
			Relocate.pivot(character, place)
			task.wait(BEFORE_RELEASE)
		end
		root.Anchored = false
		character:SetAttribute(attribute, nil)
	end)
end

return StandUp
