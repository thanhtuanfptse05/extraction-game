--!strict
-- D-117 / D-118: bỏ hệ thống đèn và ban đêm. Giữ API `beamRange()` (luôn nil) để VisionController không lỗi
-- và tắt hành động "light" để ẩn nút cảm ứng.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InputActions = require(ReplicatedStorage.Shared.View.InputActions)

local LightController = { Places = { "base", "raid" } }

function LightController.beamRange(): number?
	return nil
end

function LightController:Start()
	InputActions.setAvailable("light", false)
end

return LightController
