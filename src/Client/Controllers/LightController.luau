--!strict
-- Đèn phía máy người chơi (phiếu docs/demos/GD1.5-phan-con-lai.md mục 9 đến 11; bản vẽ GĐ1.6 bản 3 mục 4, 5).
--   * Hành động light (phím L, nút đèn trên điện thoại; GĐ2.8) bật tắt đèn (Remote ToggleLight): đang cầm đèn pin thì đèn pin, không thì mũ có đèn. Server kiểm hết.
--   * Chỉ báo đèn trên HUD (UI/LightHud): loại đèn, bật tắt, độ bền (từ túi đồ server gửi), phím.
--   * Đèn bật thì vùng nhìn rõ ban đêm dài theo chùm đèn: VisionController hỏi `beamRange`.
-- Đèn nào đang dùng: Util/Light.activeSource trên túi đồ và thuộc tính Held, HeldItem, LightOn của nhân vật.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local InputActions = require(ReplicatedStorage.Shared.Util.InputActions)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Keys = require(ReplicatedStorage.Shared.Config.Keys)
local Light = require(ReplicatedStorage.Shared.Util.Light)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Util.Place)

local InventoryController = require(script.Parent.InventoryController)
local HudSwap = require(script.Parent.Parent.UI.HudSwap)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local LightHud = require(script.Parent.Parent.UI.LightHud)
local UIState = require(script.Parent.Parent.UI.UIState)

local TOGGLE_KEY = (Enum.KeyCode :: any)[Keys.inputFor("light") or "L"] :: Enum.KeyCode -- chữ phím trên ô đèn (Config/Keys)

local LightController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local source: Light.Source? = nil
local lightOn = false

-- Tầm chùm đèn đang bật (stud); nil khi đèn tắt.
function LightController.beamRange(): number?
	if lightOn and source then
		return source.light.range
	end
	return nil
end

-- Chữ trên ô phím theo bàn phím của người chơi (AZERTY...). nil khi chơi bằng cảm ứng (UI/InputMode).
local function keyName(code: Enum.KeyCode): string?
	if InputMode.touchOnly() then
		return nil
	end
	local name = UserInputService:GetStringForKeyCode(code)
	return if name ~= "" then string.upper(name) else code.Name
end

function LightController:Start()
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")
	local hud = HudSwap.wrap(function()
		return LightHud.create(playerGui)
	end, function(old)
		old.destroy()
	end)

	local function refresh()
		local character = player.Character
		local inv = InventoryController.get()
		source = if character
			then Light.activeSource(
				inv,
				character:GetAttribute(Attributes.Held),
				character:GetAttribute(Attributes.HeldItem),
				Items.byId
			)
			else nil
		InputActions.setAvailable("light", source ~= nil)
		lightOn = character ~= nil and character:GetAttribute(Attributes.LightOn) == true
		-- Căn cứ không hiện chỉ báo đèn (bản vẽ GĐ1.6-9d).
		if source == nil or Place.role() == "base" then
			hud.set(nil)
			return
		end
		hud.set({
			where = source.where,
			on = lightOn,
			fraction = Light.fraction(source.stack.durability, source.stack.maxDurability or source.def.durability),
			key = keyName(TOGGLE_KEY),
		})
	end

	local connections: { RBXScriptConnection } = {}
	local function onCharacter(character: Model)
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		for _, name in { Attributes.Held, Attributes.HeldItem, Attributes.LightOn } do
			table.insert(connections, character:GetAttributeChangedSignal(name):Connect(refresh))
		end
		refresh()
	end
	if player.Character then
		onCharacter(player.Character)
	end
	player.CharacterAdded:Connect(onCharacter)
	InventoryController.onChanged(refresh)

	local toggle = Net.event("ToggleLight")
	-- Hành động light (GĐ2.8): phím L, nút đèn trên điện thoại. Không mang đèn thì không dùng được (nút ẩn).
	InputActions.bind("light", function()
		if UIState.anyOpen() or source == nil then
			return
		end
		toggle:FireServer()
	end)
	InputActions.setAvailable("light", source ~= nil)
end

return LightController
