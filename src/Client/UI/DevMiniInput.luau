--!strict
local UserInputService = game:GetService("UserInputService")

local MiniInput = { key = Enum.KeyCode.H, ready = false, touching = false, lastRecoil = 0 }

function MiniInput.editing(): boolean
	return MiniInput.ready
		and (
			MiniInput.touching
			or (UserInputService:IsKeyDown(MiniInput.key) and UserInputService:GetFocusedTextBox() == nil)
		)
end

return MiniInput
