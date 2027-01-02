--!strict
-- Trạm rút (Shared/Core/RaidLayout.ExtractCamp): phần dùng chung của server (lùm đá, khối va chạm) và máy người chơi (xe, trại,
-- cột sáng), cùng câu hỏi "đội của mình đang có điểm rút nào".

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RaidLayout = require(script.Parent.RaidLayout)
local RaidMaps = require(script.Parent.Parent.Config.RaidMaps)

local ExtractCamp = {
	COVER_TAG = "ExtractCover", -- lùm đá, bụi rậm che chỗ hai chiếc xe
	INDEX_ATTRIBUTE = "ExtractIndex", -- chỉ số điểm rút của lùm
}

function ExtractCamp.origin(spot: RaidLayout.CampSpot, floorY: number): CFrame
	return CFrame.new(spot.x, floorY, spot.z) * CFrame.Angles(0, math.rad(spot.turn), 0)
end

-- Một món của trạm, chỉ để nhìn (không va chạm, tia không trúng). nil khi place thiếu model.
function ExtractCamp.clone(folder: Instance, piece: RaidLayout.CampPiece, origin: CFrame): BasePart?
	local model = folder:FindFirstChild(piece.model)
	if model == nil or not model:IsA("BasePart") then
		return nil
	end
	local copy = model:Clone()
	copy.Anchored = true
	copy.CanCollide = false
	copy.CanQuery = false
	copy.CanTouch = false
	copy:PivotTo(origin * CFrame.new(piece.x, piece.y, piece.z) * CFrame.Angles(0, math.rad(piece.turn), 0))
	return copy
end

-- Chỉ số các điểm rút đang mở cho người chơi của máy này; rỗng khi chưa biết điểm vào của trận. Hiện mỗi trận một đội
-- nên điểm vào ghi chung trên ReplicatedStorage. Khi có PvP (nhiều đội một trận) server phải gửi riêng từng đội: đổi ở
-- đây, ở `changed` và ở MinimapController (bản đồ cũng vẽ điểm rút theo điểm vào), vì ai đọc được dữ liệu của máy mình cũng biết điểm rút của đội khác.
function ExtractCamp.mine(layout: RaidLayout.Layout): { number }
	local spawn = ReplicatedStorage:GetAttribute(RaidMaps.spawnAttribute)
	return if type(spawn) == "number" then RaidLayout.openExtracts(layout, spawn) else {}
end

function ExtractCamp.changed(callback: () -> ()): RBXScriptConnection
	return ReplicatedStorage:GetAttributeChangedSignal(RaidMaps.spawnAttribute):Connect(callback)
end

return ExtractCamp
