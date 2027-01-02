--!strict
-- Controller phía client cho GĐ4.3: mở/đóng màn Cây kỹ năng bằng phím K hay nút trên HUD
-- điện thoại (Contracts/UIActions "skills"), chỉ ở căn cứ (D-193). Nhận ProgressState từ server và gửi lệnh allocate / respec / use_book.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InputActions = require(ReplicatedStorage.Shared.View.InputActions)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local SkillPoints = require(script.Parent.Parent.UI.SkillPoints)
local SkillTreeScreen = require(script.Parent.Parent.UI.SkillTreeScreen)
local UIState = require(script.Parent.Parent.UI.UIState)

local ProgressionController = { Places = { "base" } }

function ProgressionController:Start()
	local latest: SkillTreeScreen.ProgressView? = nil
	local open = false

	local screen = SkillTreeScreen.create(function(action: string, arg: string?)
		Net.event("ProgressAction"):FireServer(action, arg)
	end)

	local function setOpen(value: boolean)
		if open == value then
			return
		end
		if value and UIState.anyOpenExcept({ "skills" }) then
			return
		end
		open = value
		UIState.set("skills", open)
		if open then
			if latest then
				screen.show(latest)
			end
			Net.event("ProgressAction"):FireServer("sync", nil)
		else
			screen.hide()
		end
	end

	UIState.onYield(function()
		setOpen(false)
	end)
	screen.onClose(function()
		setOpen(false)
	end)
	GuiService.MenuOpened:Connect(function()
		setOpen(false)
	end)

	InputActions.bind("skills", function(state: string): boolean
		if state ~= "begin" then
			return false
		end
		setOpen(not open)
		return true
	end)

	Net.event("ProgressState").OnClientEvent:Connect(function(state: SkillTreeScreen.ProgressView)
		latest = state
		SkillPoints.set(state.skillPoints)
		if open then
			screen.show(state)
		end
	end)

	Text.onLanguageChanged(function()
		if open and latest then
			screen.show(latest)
		end
	end)
end

return ProgressionController
