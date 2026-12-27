--!strict
-- Gắn tâm ngắm, dấu trúng, ô vũ khí và bảng chọn cấp đạn (UI/CombatHud) vào màn hình, cập nhật từ CombatController
-- (bản vẽ GĐ1.6-3a, 3b, 4a, 8a).
--   * Thanh ba ô vũ khí (bản vẽ 8, 9): vẽ lại khi món cầm hoặc túi đồ đổi; chạm một ô là hành động weapon, chạm nút
--     chế độ bắn (điện thoại) là fire_mode.
--   * Nhấn T: mở bảng các cấp đạn cùng loại đang có; mỗi lần nhấn sang cấp kế (server đổi); bảng tự ẩn sau
--     Config/Hud.ammoPanel.hideAfter giây không nhấn. Đóng bảng mà cấp sẽ nạp đã khác lúc mở thì báo ngắn.
--     Chỉ có một cấp thì chỉ báo ngắn, không mở bảng. Nhấn Esc (mở menu Roblox) cũng đóng bảng: phím Esc không tới
--     được game, nên bắt bằng GuiService.MenuOpened như các hộp thoại (P3 lượt chụp 23/12).
--   * Thay đạn xong có trả đạn cũ khỏi băng: báo ngắn đạn về balo, hoặc balo đầy và đạn cũ rơi xuống chân.
--   * Căn cứ (bản vẽ GĐ2.6-4a chú thích 4, 4b ô 4): cụm súng và tâm ngắm chỉ hiện trong khu tập bắn (thuộc tính
--     InShootingRange); phần dự trữ ghi ∞ vì tập bắn không tốn đạn.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local CombatMath = require(ReplicatedStorage.Shared.Util.CombatMath)
local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local HudView = require(ReplicatedStorage.Shared.Util.HudView)
local InputActions = require(ReplicatedStorage.Shared.Util.InputActions)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Keys = require(ReplicatedStorage.Shared.Config.Keys)
local Place = require(ReplicatedStorage.Shared.Util.Place)
local LightConfig = require(ReplicatedStorage.Shared.Config.Light)
local LiveGuns = require(ReplicatedStorage.Shared.Util.LiveGuns)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local AimViewController = require(script.Parent.AimViewController)
local CameraController = require(script.Parent.CameraController)
local CombatController = require(script.Parent.CombatController)
local InventoryController = require(script.Parent.InventoryController)
local CombatHud = require(script.Parent.Parent.UI.CombatHud)
local DevCollectibleIcons = require(script.Parent.Parent.UI.DevCollectibleIcons)
local HudSwap = require(script.Parent.Parent.UI.HudSwap)
local Toast = require(script.Parent.Parent.UI.Toast)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local WeaponBar = require(script.Parent.Parent.UI.WeaponBar)
local UIState = require(script.Parent.Parent.UI.UIState)

local CombatHudController = { Places = { "base", "raid" } } -- căn cứ: chỉ trong khu tập bắn (docs/places.md)

local function gunOf(state: CombatController.WeaponState): Types.GunDef?
	local def = if state.item then Items.byId[state.item] else nil
	return if def and def.weapon then LiveGuns.get(def.weapon, state.parts) else nil
end

local function tierOf(ammoId: string?): number?
	local def = if ammoId then Items.byId[ammoId] else nil
	return if def then def.rank or 1 else nil
end

-- Chữ trên ô phím theo bàn phím của người chơi (AZERTY...). nil khi chơi bằng cảm ứng (UI/InputMode).
local function keyName(code: Enum.KeyCode): string?
	if InputMode.touchOnly() then
		return nil
	end
	local name = UserInputService:GetStringForKeyCode(code)
	return if name ~= "" then string.upper(name) else code.Name
end

-- Phím của một hành động theo Config/Keys (GĐ2.8).
local function keyOf(action: string, arg: any?): Enum.KeyCode
	return (Enum.KeyCode :: any)[Keys.inputFor(action, arg) or "Unknown"]
end

local SLOT_KEYS = { keyOf("weapon", "gun1"), keyOf("weapon", "gun2"), keyOf("weapon", "melee") }

local function iconOf(id: string?): string?
	local def = if id then Items.byId[id] else nil
	return if def then Spawner.icon(def.model or def.id) else nil
end

-- Ba ô của thanh vũ khí. Đang cầm đèn thì không ô nào sáng.
local function slotViews(state: CombatController.WeaponState): { WeaponBar.SlotView }
	local heldDef = if state.item then Items.byId[state.item] else nil
	local heldSlot = if heldDef and heldDef.kind == "light" then "" else state.slot
	local views: { WeaponBar.SlotView } = {}
	for index, slot in HudView.weaponSlots(InventoryController.get(), heldSlot, Items.byId) do
		local def = if slot.item then Items.byId[slot.item] else nil
		table.insert(views, {
			image = iconOf(slot.item),
			nameKey = if def then def.nameKey else nil,
			ghost = iconOf(Hud.weaponBar.ghosts[slot.slot]),
			held = slot.held and def ~= nil,
			-- Băng của khẩu đang cầm lấy từ trạng thái bắn (mới hơn túi đồ); ô đang cầm không hiện số.
			mag = slot.mag,
			key = keyName(SLOT_KEYS[index]),
		})
	end
	return views
end

function CombatHudController:Start()
	local player = Players.LocalPlayer :: Player
	-- Dựng lại khi đổi kiểu máy (UI/HudSwap): thanh vũ khí 512 kèm dòng tên súng (máy tính) hay 316 (điện thoại).
	local playerGui = player:WaitForChild("PlayerGui")
	local hud = HudSwap.wrap(function()
		return CombatHud.create(playerGui)
	end, function(old)
		old.destroy()
	end, { "addHit" })

	local panelOpen = false
	local panelUntil = 0
	local panelStartAmmo: string? = nil
	local lastUnloaded: { ammo: string, count: number, dropped: number }? = nil

	-- Các cấp đạn chọn được cho khẩu đang cầm (như server: món trong balo và ngăn dùng nhanh cộng món đang trong băng).
	local function options(state: CombatController.WeaponState, gun: Types.GunDef): { CombatMath.AmmoOption }
		local inv = InventoryController.get()
		return CombatMath.sortAmmo(
			CombatMath.ammoOptions(Inventory.carried(inv), Items.byId, gun.ammoType, state.magAmmo, state.mag)
		)
	end

	local function closePanel()
		if not panelOpen then
			return
		end
		panelOpen = false
		hud.setAmmoPanel(nil, nil)
		local state = CombatController.state()
		local chosen = state.ammo
		if chosen and chosen ~= panelStartAmmo then
			Toast.show("hud.notice.ammo_chosen", { tier = tierOf(chosen) })
		end
	end

	local function refreshPanel()
		if not panelOpen then
			return
		end
		local state = CombatController.state()
		local gun = gunOf(state)
		if gun == nil then
			closePanel()
			return
		end
		local loaded = if (state.mag or 0) > 0 then state.magAmmo else nil
		local rows: { CombatHud.AmmoRow } = {}
		for _, option in options(state, gun) do
			table.insert(rows, {
				tier = option.tier,
				image = Spawner.icon(option.id),
				atlasArt = DevCollectibleIcons.forItem(option.id),
				count = InventoryController.countOf(option.id),
				loaded = option.id == loaded,
				selected = option.id == state.ammo,
			})
		end
		hud.setAmmoPanel({
			titleKey = `hud.ammo_type.{gun.ammoType}`,
			key = keyName(keyOf("ammo_tier")),
			rows = rows,
		}, function(tier: number)
			panelUntil = os.clock() + Hud.ammoPanel.hideAfter
			CombatController.switchAmmo(tier)
		end)
	end

	CombatController.onAmmoKey(function()
		local state = CombatController.state()
		local gun = gunOf(state)
		if gun == nil then
			return
		end
		if #options(state, gun) <= 1 then
			Toast.show("hud.notice.ammo_no_other")
			return
		end
		if not panelOpen then
			panelOpen = true
			panelStartAmmo = state.ammo
		end
		panelUntil = os.clock() + Hud.ammoPanel.hideAfter
		refreshPanel()
	end)

	-- Chạm ô hay nút chế độ trên thanh vũ khí đi qua bảng hành động như phím 1, 2, 3 và B (GĐ2.8).
	hud.onSlotPick(function(index: number)
		InputActions.trigger("weapon", "begin", HudView.WEAPON_SLOTS[index])
	end)
	hud.onModePick(function()
		InputActions.trigger("fire_mode", "begin")
	end)

	local function showState(state: CombatController.WeaponState)
		local gun = gunOf(state)
		local heldDef = if state.item then Items.byId[state.item] else nil
		hud.setWeapon({
			item = state.item,
			mag = if gun then state.mag else nil,
			reserve = state.reserve,
			infinite = Place.role() == "base" and state.devPractice ~= true,
			inMag = if (state.mag or 0) > 0 then tierOf(state.magAmmo) else nil,
			nextTier = tierOf(state.ammo),
			fireMode = if gun then (state.fireMode :: any) or gun.fireModes[1] else nil,
			modeCount = if gun then #gun.fireModes else 0,
			reloadEnds = state.reloadEnds,
			reloadTotal = state.reloadTotal,
			drawEnds = state.drawEnds,
			drawTotal = if gun then gun.drawTime else nil,
			modeKey = keyName(keyOf("fire_mode")),
			tierKey = keyName(keyOf("ammo_tier")),
			lightGlyph = if heldDef and heldDef.kind == "light" then LightConfig.icons.hand.glyph else nil,
			gunKey = keyName(SLOT_KEYS[1]),
			magazine = if gun then gun.magazine else nil,
			slots = slotViews(state),
		})
	end

	CombatController.onState(function(state)
		local gun = gunOf(state)
		showState(state)
		local unloaded = state.unloaded
		if unloaded and unloaded ~= lastUnloaded then
			lastUnloaded = unloaded
			local tier = tierOf(unloaded.ammo)
			if unloaded.dropped > 0 then
				Toast.show("hud.notice.ammo_dropped", { tier = tier })
			else
				Toast.show("hud.notice.ammo_returned", { tier = tier, count = Text.number(unloaded.count) })
			end
		end
		if gun == nil then
			closePanel()
		else
			refreshPanel()
		end
	end)
	InventoryController.onChanged(function()
		refreshPanel()
		showState(CombatController.state()) -- súng ở ô không cầm đổi (nhặt, tháo, đổi chỗ)
	end)

	CombatController.onHit(function(headshot: boolean, killed: boolean, penetrated: boolean)
		local gun = gunOf(CombatController.state())
		local merge = gun ~= nil and (gun.pellets or 1) > 1
		hud.addHit({ headshot = headshot, killed = killed, penetrated = penetrated }, merge)
	end)

	GuiService.MenuOpened:Connect(closePanel)

	local atBase = Place.role() == "base"
	RunService.RenderStepped:Connect(function()
		-- Căn cứ: chỉ trong khu tập bắn, hay đang cầm súng thử của menu dev, mới có cụm súng và tâm ngắm.
		local character = Players.LocalPlayer.Character
		hud.setPresent(
			not atBase
				or CombatController.state().trial == true
				or CombatController.state().devPractice == true
				or (character ~= nil and character:GetAttribute(Attributes.InShootingRange) == true)
		)
		local visible = CameraController.mouseLocked() and not UIState.anyOpen()
		hud.setSpread(CombatController.currentSpread(), visible and not AimViewController.isShown())
		if panelOpen and (os.clock() > panelUntil or UIState.anyOpen()) then
			closePanel()
		end
		hud.tick()
	end)
end

return CombatHudController
