--!strict
-- Gắn tâm ngắm, dấu trúng, ô vũ khí và bảng chọn cấp đạn (UI/CombatHud) vào màn hình, cập nhật từ CombatController
-- (bản vẽ GĐ1.6-3a, 3b, 4a).
--   * Nhấn T: mở bảng các cấp đạn cùng loại đang có; mỗi lần nhấn sang cấp kế (server đổi); bảng tự ẩn sau
--     Config/Hud.ammoPanel.hideAfter giây không nhấn. Đóng bảng mà cấp sẽ nạp đã khác lúc mở thì báo ngắn.
--     Chỉ có một cấp thì chỉ báo ngắn, không mở bảng.
--   * Thay đạn xong có trả đạn cũ khỏi băng: báo ngắn đạn về balo, hoặc balo đầy và đạn cũ rơi xuống chân.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local CombatMath = require(ReplicatedStorage.Shared.Util.CombatMath)
local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local LightConfig = require(ReplicatedStorage.Shared.Config.Light)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)

local CameraController = require(script.Parent.CameraController)
local CombatController = require(script.Parent.CombatController)
local InventoryController = require(script.Parent.InventoryController)
local CombatHud = require(script.Parent.Parent.UI.CombatHud)
local Toast = require(script.Parent.Parent.UI.Toast)
local UIState = require(script.Parent.Parent.UI.UIState)

local CombatHudController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local function gunOf(state: CombatController.WeaponState): Types.GunDef?
	local def = if state.item then Items.byId[state.item] else nil
	return if def and def.weapon then Weapons.guns[def.weapon] else nil
end

local function tierOf(ammoId: string?): number?
	local def = if ammoId then Items.byId[ammoId] else nil
	return if def then def.rank or 1 else nil
end

-- Chữ trên ô phím theo bàn phím của người chơi (AZERTY...). nil khi máy không có bàn phím.
local function keyName(code: Enum.KeyCode): string?
	if not UserInputService.KeyboardEnabled then
		return nil
	end
	local name = UserInputService:GetStringForKeyCode(code)
	return if name ~= "" then string.upper(name) else code.Name
end

function CombatHudController:Start()
	local player = Players.LocalPlayer :: Player
	local hud = CombatHud.create(player:WaitForChild("PlayerGui"))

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
				count = InventoryController.countOf(option.id),
				loaded = option.id == loaded,
				selected = option.id == state.ammo,
			})
		end
		hud.setAmmoPanel({
			titleKey = `hud.ammo_type.{gun.ammoType}`,
			key = keyName(Enum.KeyCode.T),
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

	CombatController.onState(function(state)
		local gun = gunOf(state)
		local heldDef = if state.item then Items.byId[state.item] else nil
		hud.setWeapon({
			item = state.item,
			mag = if gun then state.mag else nil,
			reserve = state.reserve,
			inMag = if (state.mag or 0) > 0 then tierOf(state.magAmmo) else nil,
			nextTier = tierOf(state.ammo),
			fireMode = if gun then (state.fireMode :: any) or gun.fireModes[1] else nil,
			modeCount = if gun then #gun.fireModes else 0,
			reloadEnds = state.reloadEnds,
			reloadTotal = if gun then gun.reloadTime else nil,
			drawEnds = state.drawEnds,
			drawTotal = if gun then gun.drawTime else nil,
			modeKey = keyName(Enum.KeyCode.B),
			tierKey = keyName(Enum.KeyCode.T),
			lightGlyph = if heldDef and heldDef.kind == "light" then LightConfig.icons.hand.glyph else nil,
			gunKey = keyName(Enum.KeyCode.One),
		})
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
	InventoryController.onChanged(refreshPanel)

	CombatController.onHit(function(headshot: boolean, killed: boolean, penetrated: boolean)
		local gun = gunOf(CombatController.state())
		local merge = gun ~= nil and (gun.pellets or 1) > 1
		hud.addHit({ headshot = headshot, killed = killed, penetrated = penetrated }, merge)
	end)

	RunService.RenderStepped:Connect(function()
		local visible = CameraController.mouseLocked() and not UIState.anyOpen()
		hud.setSpread(CombatController.currentSpread(), visible)
		if panelOpen and (os.clock() > panelUntil or UIState.anyOpen()) then
			closePanel()
		end
		hud.tick()
	end)
end

return CombatHudController
