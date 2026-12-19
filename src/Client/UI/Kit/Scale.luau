--!strict
-- Co giãn một ScreenGui theo chiều cao màn hình (Style.scaleFor): như các màn chặng A,
-- nhưng trên máy cảm ứng không thu nhỏ dưới Tokens.scale.touchMin để chỗ bấm luôn từ 44 trở lên.

local UserInputService = game:GetService("UserInputService")

local Style = require(script.Parent.Style)
local Tokens = require(script.Parent.Tokens)

local Scale = {}

function Scale.attach(gui: ScreenGui): UIScale
	local uiScale = Instance.new("UIScale")
	uiScale.Name = "KitScale"
	uiScale.Parent = gui

	local function rescale()
		local camera = workspace.CurrentCamera
		local height = if camera then camera.ViewportSize.Y else Tokens.scale.designHeight
		uiScale.Scale = Style.scaleFor(height, UserInputService.TouchEnabled)
	end

	local connection: RBXScriptConnection? = nil
	local function watchCamera()
		if connection then
			connection:Disconnect()
			connection = nil
		end
		local camera = workspace.CurrentCamera
		if camera then
			connection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
		end
		rescale()
	end

	watchCamera()
	local cameraChanged = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
	gui.Destroying:Connect(function()
		cameraChanged:Disconnect()
		if connection then
			connection:Disconnect()
		end
	end)
	return uiScale
end

return Scale
