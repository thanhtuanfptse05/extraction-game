--!strict
-- Hai thẻ giáp trên thanh máu (bản vẽ GĐ1.6 bản 8): đọc ô đội đầu và ô giáp thân trong túi đồ rồi vẽ lại mỗi
-- khi túi đồ đổi (giáp mòn khi trúng đạn cũng là một lần đổi). Hàng thẻ gắn vào khung "ArmorSlot" mà HUD trạng
-- thái (StatusHud, luồng trạng thái xấu) chừa sẵn giữa hàng icon trạng thái và dòng máu; chưa có khung đó thì
-- hàng thẻ tự đứng ở góc dưới trái, phía trên khung trạng thái.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local HudView = require(ReplicatedStorage.Shared.Util.HudView)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local InventoryController = require(script.Parent.InventoryController)
local ArmorPills = require(script.Parent.Parent.UI.ArmorPills)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local Scale = require(script.Parent.Parent.UI.Kit.Scale)

local ArmorHudController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local SLOT_WAIT = 15 -- giây chờ StatusHud chừa chỗ

local function iconOf(id: string?): string?
	local def = if id then Items.byId[id] else nil
	return if def then Spawner.icon(def.model or def.id) else nil
end

local function viewOf(stack: Types.Stack?, ghostId: string, emptyKey: string): ArmorPills.PillView
	local pill = HudView.armorPill(stack, Items.byId, Hud.armorPill.lowFraction)
	local def = if pill.item then Items.byId[pill.item] else nil
	return {
		pill = pill,
		image = iconOf(pill.item),
		nameKey = if def then def.nameKey else nil,
		ghost = iconOf(ghostId),
		emptyKey = emptyKey,
	}
end

function ArmorHudController:Start()
	local playerGui = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")
	-- Máy chỉ có cảm ứng: hai ô giáp nhỏ trong dải giữa đáy (GĐ2.8, bản vẽ GĐ1.6-9b ô 9).
	local pills = if InputMode.touchOnly() then ArmorPills.createMini(nil) else ArmorPills.create(nil)

	local function render()
		local inv = InventoryController.get()
		local ghosts = Hud.armorPill.ghosts
		pills.set(
			viewOf(inv.equipment.head, ghosts.head, "hud.no_helmet"),
			viewOf(inv.equipment.armor, ghosts.armor, "hud.no_armor")
		)
	end
	InventoryController.onChanged(render)
	render()

	-- Chỗ gắn: khung ArmorSlot của HUD trạng thái, chỉ tới qua StatusHud.ArmorSlotRef (khung có thể nằm trong cột
	-- giữa đáy trên điện thoại). Chờ một lúc vì StatusHud do controller khác tạo.
	local statusGui = playerGui:WaitForChild("StatusHud", SLOT_WAIT)
	local ref = if statusGui then statusGui:WaitForChild("ArmorSlotRef", SLOT_WAIT) else nil
	local slot = if ref and ref:IsA("ObjectValue") then ref.Value else nil
	local panel = if slot then slot.Parent else nil
	if slot and slot:IsA("GuiObject") then
		pills.instance.Parent = slot
		return
	end
	Log.warn("thẻ giáp: StatusHud chưa có khung ArmorSlot, đặt tạm ở góc dưới trái")
	local gui = Instance.new("ScreenGui")
	gui.Name = "ArmorHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 10
	local scale = Scale.attach(gui)
	pills.instance.AnchorPoint = Vector2.new(0, 1)
	pills.instance.Parent = gui
	gui.Parent = playerGui
	local function place()
		-- Ngay trên khung trạng thái (khung neo đáy trái, cao theo số dòng đang hiện).
		local height = if panel and panel:IsA("GuiObject") then panel.AbsoluteSize.Y / scale.Scale else 150
		pills.instance.Position = UDim2.new(0, 14, 1, -(14 + height + 8))
	end
	if panel and panel:IsA("GuiObject") then
		panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	end
	place()
end

return ArmorHudController
