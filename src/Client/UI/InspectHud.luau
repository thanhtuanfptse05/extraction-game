--!strict
local player = game:GetService("Players").LocalPlayer
local InspectHud = {}
local screens: { [ScreenGui]: boolean } = {}

function InspectHud.hide()
	for _, name in { "Dock", "CombatHud" } do
		local gui = player.PlayerGui:FindFirstChild(name)
		if gui and gui:IsA("ScreenGui") and screens[gui] == nil then
			screens[gui] = gui.Enabled
			gui.Enabled = false
		end
	end
end
function InspectHud.restore()
	for gui, value in screens do
		if gui.Parent then
			gui.Enabled = value
		end
	end
	table.clear(screens)
end
return InspectHud
