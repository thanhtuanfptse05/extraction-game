local trial = false
local p = game.Players.LocalPlayer
local ui = p.PlayerScripts.Client.UI
local g = p.PlayerGui
if g:FindFirstChild("Grid101") then
	g.Grid101:Destroy()
end
local gui = Instance.new("ScreenGui", g)
gui.Name = "Grid101"
gui.DisplayOrder = 1010
gui.IgnoreGuiInset = true
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
local bg = Instance.new("Frame", gui)
bg.Size = UDim2.fromScale(1, 1)
bg.BackgroundColor3 = Color3.fromHex("272e39")
local A = require(ui.DevCollectibleIcons)
local U = require(ui.UIComponents)
local ids = string.split(
	"item_antique_vase wpn_ak_47 item_att_sight_small_dot item_meat item_cash_bundle item_batteries item_fabric item_duct_tape item_scrap_metal item_bolts item_nu2 med_ct1 gear_armor_t1 gear_helmet_t1 gear_backpack_bl5 gear_rig_tn1a gear_repair_armor_t1 ammo_pistol_t1 wpn_knife wpn_m4a1 item_bp_bv1 item_quest_beacon item_gd4_dt28 item_gd4_mn28",
	" "
)
task.wait(0.2)
local s = math.floor(math.min(bg.AbsoluteSize.X / 6, bg.AbsoluteSize.Y / 4)) - 8
local bytes, hits, boxes = 0, 0, {}
for i, id in ids do
	local x = math.floor((bg.AbsoluteSize.X - 6 * (s + 8)) / 2) + 4 + (i - 1) % 6 * (s + 8)
	local y = 4 + math.floor((i - 1) / 6) * (s + 8)
	local target = s - 10
	local reuse = trial and target > 64 and target <= 96
	local a = assert(if reuse then A.forTray(id, false) else A.forItem(id, false, s > 72), id)
	if reuse then
		assert(a.size.X == 96)
		hits += 1
	end
	bytes += 4 * a.size.X * a.size.Y
	local slot = U.ItemSlot(bg, x, y, s, { atlasArt = a }, 0, false, true)
	table.insert(boxes, slot.Icon)
end
task.wait(0.4)
local loaded = 0
for _, icon in boxes do
	if icon.IsLoaded then
		loaded += 1
	end
	assert(icon.AbsoluteSize == boxes[1].AbsoluteSize)
end
return {
	device = game:GetService("StudioDeviceSimulatorService"):GetDeviceAsync(),
	s = s,
	px = tostring(boxes[1].AbsoluteSize),
	bytes = bytes,
	hits = hits,
	loaded = loaded,
}
