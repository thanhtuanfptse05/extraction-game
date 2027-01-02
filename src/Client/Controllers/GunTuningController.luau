--!strict
-- Menu chỉnh súng của bản Dev, phía máy người chơi (GĐ4-SÚNG phần 3). F2 trên PC. Thiết bị cảm ứng chỉ đồng bộ thông số.
--   * Mọi máy ở game Dev nhận số đang dùng (TuneState) và đặt vào LiveGuns, để bắn, giật, ngắm khớp với server.
--   * Chỉ người được server cho phép mới có menu. Game chính: controller không làm gì, F4 không có tác dụng.
--   * Mở menu thì chọn sẵn khẩu đang cầm. Mọi thao tác gửi lên server; bảng vẽ lại theo trạng thái server gửi về.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local DevMenuController = require(script.Parent.DevMenuController)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local LiveGuns = require(ReplicatedStorage.Shared.Core.LiveGuns)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local PlacesConfig = require(ReplicatedStorage.Shared.Config.Places)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Travel = require(ReplicatedStorage.Shared.Core.Travel)
local TuningSets = require(ReplicatedStorage.Shared.Core.TuningSets)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)

local CombatController = require(script.Parent.CombatController)
local DevMenu = require(script.Parent.Parent.UI.DevMenu)
local GunTuningPanel = require(script.Parent.Parent.UI.GunTuningPanel)

local GunTuningController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

type State = {
	allowed: boolean,
	enabled: boolean,
	loaded: boolean,
	canSave: boolean,
	guns: { [string]: TuningSets.Sets },
}

local view: GunTuningPanel.View = {
	enabled = true,
	loaded = false,
	canSave = true,
	gun = Weapons.order[1],
	tab = "general",
	all = {},
}
local heldGun: string? = nil -- khẩu thật đang cầm (mã mẫu cũ đã đổi sang khẩu mang model của nó)
local menu: DevMenu.Menu? = nil

local function send(action: string, id: any?, value: number?)
	Net.event("TuneGun"):FireServer(action, view.gun, id, value)
end

local function apply(gunId: string)
	local sets = view.all[gunId]
	LiveGuns.setPreset(gunId, if view.enabled and sets then sets.draft else nil)
end

local function refreshTag()
	local current = menu
	if current == nil then
		return
	end
	if heldGun then
		current.setTag(GunTuningPanel.tag(heldGun, view.all[heldGun], view.enabled))
	else
		current.setTag(nil)
	end
end

local function createMenu()
	local made: DevMenu.Menu
	made = DevMenuController.authorize({
		key = "guns",
		titleKey = "dev.guns",
		build = function(host: DevMenu.Host): DevMenu.Built
			return GunTuningPanel.build(host, {
				selectGun = function(id: string)
					view.gun = id
					made.refresh()
				end,
				setTab = function(tab: string)
					view.tab = tab
					made.refresh()
				end,
				send = send,
				enable = function(on: boolean)
					send("enable", on)
				end,
			}, function(): GunTuningPanel.View
				return view
			end)
		end,
	}, function()
		if heldGun then
			view.gun = heldGun
		end
	end)
	menu = made
	Text.onLanguageChanged(refreshTag)
	refreshTag()
end

local function onState(state: State)
	local toggled = view.enabled ~= state.enabled
	view.enabled = state.enabled
	view.loaded = state.loaded
	view.canSave = state.canSave
	for id, sets in state.guns do
		view.all[id] = sets
		apply(id)
	end
	if toggled then
		for id in view.all do
			apply(id)
		end
	end
	-- Check hardware, since a paired keyboard can change PreferredInput.
	if state.allowed and menu == nil and not UserInputService.TouchEnabled then
		createMenu()
	end
	local current = menu
	if current then
		current.refresh()
	end
	refreshTag()
end

function GunTuningController:Start()
	if not Travel.isDev(PlacesConfig, game.PlaceId, RunService:IsStudio()) then
		return
	end
	CombatController.onState(function(incoming)
		local def = if incoming.item then Items.byId[incoming.item] else nil
		local weapon = def and def.weapon
		heldGun = if weapon and Weapons.guns[weapon] then weapon else nil
		refreshTag()
	end)
	Net.event("TuneState").OnClientEvent:Connect(onState)
	Net.event("TuneGun"):FireServer("hello")
end

return GunTuningController
