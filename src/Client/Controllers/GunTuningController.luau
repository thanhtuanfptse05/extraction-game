--!strict
-- Menu chỉnh súng của bản Dev, phía máy người chơi (GĐ4-SÚNG phần 3). F4 hay nút nhỏ trên điện thoại để bật, tắt.
--   * Mọi máy ở game Dev nhận số đang dùng (TuneState) và đặt vào LiveGuns, để bắn, giật, ngắm khớp với server.
--   * Chỉ người được server cho phép mới có menu. Game chính: controller không làm gì, F4 không có tác dụng.
--   * Mở menu thì chọn sẵn khẩu đang cầm. Mọi thao tác gửi lên server; bảng vẽ lại theo trạng thái server gửi về.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GunTuning = require(ReplicatedStorage.Shared.Util.GunTuning)
local InputActions = require(ReplicatedStorage.Shared.Util.InputActions)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local LiveGuns = require(ReplicatedStorage.Shared.Util.LiveGuns)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local PlacesConfig = require(ReplicatedStorage.Shared.Config.Places)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Travel = require(ReplicatedStorage.Shared.Util.Travel)
local TuningSets = require(ReplicatedStorage.Shared.Util.TuningSets)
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
	local gun, look = nil, nil
	if view.enabled and sets then
		gun, look = GunTuning.build(gunId, sets.draft)
	end
	LiveGuns.set(gunId, gun, look)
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
	local made = DevMenu.create(function()
		if heldGun then
			view.gun = heldGun
		end
	end)
	menu = made
	made.addSection({
		key = "guns",
		titleKey = "tune.title",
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
	})
	InputActions.bind("dev_menu", function(state)
		if state == "begin" then
			made.setOpen(not made.isOpen())
		end
	end)
	Text.onLanguageChanged(function()
		made.refresh()
		refreshTag()
	end)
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
	if state.allowed and menu == nil then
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
		heldGun = if weapon and Weapons.guns[weapon] then LiveGuns.real(weapon) else nil
		refreshTag()
	end)
	Net.event("TuneState").OnClientEvent:Connect(onState)
	Net.event("TuneGun"):FireServer("hello")
end

return GunTuningController
