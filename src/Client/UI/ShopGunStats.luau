--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Text = require(Shared.Util.Text)
local Items = require(Shared.Data.Items)
local LiveGuns = require(Shared.Util.LiveGuns)
local U = require(script.Parent.UIComponents)
local Stats = {}
function Stats.draw(card: Frame, stack: any, small: boolean, y: number)
	local gun = LiveGuns.forStack(Items.byId[stack.id].weapon, stack)
	if not gun then
		return
	end
	local w = if small then 104 else 120
	local step = if small then 22 else 35
	local panel = U.Tray(card, if small then 92 else 140, y, w, step * 3 + 10)
	panel.Name = "WeaponStats"
	local function stat(index: number, label: string, n: number)
		local top = 5 + step * index
		local size = if small then 14 else 17
		U.Label(panel, 5, top, w - 44, step, label, size).TextXAlignment = Enum.TextXAlignment.Left
		U.Label(panel, w - 39, top, 34, step, Text.number(n), size).TextXAlignment = Enum.TextXAlignment.Right
	end
	stat(0, Text.get("shop.stat_damage"), gun.damage)
	stat(1, Text.get("shop.stat_rpm"), gun.rpm)
	stat(2, Text.get("shop.stat_mag"), gun.magazine)
end
return Stats
