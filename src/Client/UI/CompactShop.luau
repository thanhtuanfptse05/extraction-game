--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Items = require(Shared.Data.Items)
local Text = require(Shared.Util.Text)
local Shop = require(Shared.Systems.Shop)
local U = require(script.Parent.UIComponents)
local T = require(script.Parent.UITheme)
local Stats = require(script.Parent.ShopGunStats)
local Bag = require(script.Parent.BagScreen)
local B, P = T.Button, T.Palette
local stockWidth = 364
local Compact = { stockWidth = stockWidth, width = stockWidth + 2 * (8 + 236) }
local function tr(k: string)
	return Text.get(`shop.{k}`)
end
function Compact.draw(
	root: Frame,
	view: any,
	row: any,
	amount: number,
	close: () -> (),
	request: (string, any?, number?) -> (),
	change: (number) -> ()
)
	local sale = view.id == "buyer"
	local function panel(name: string, key: string, x: number, withClose: boolean)
		local host = U.Frame(root, name, x, 0, 236, 392, P.ChassisBg)
		host.BackgroundTransparency = 1
		local head, body = U.Window(host, 236, 392, 56)
		local title =
			U.Label(head, 14, 6, if withClose then 148 else 205, 48, tr(key), 22, P.TextLight, T.Typography.Title)
		title.TextXAlignment = Enum.TextXAlignment.Left
		if withClose then
			U.Button(head, "Close", 172, 10, 48, 40, "×", B.Danger, close, 26, 52)
		end
		return body
	end
	local body = panel("Details", "details", stockWidth + 8, false)
	local cart = panel("Cart", if sale then "tray" else "cart", stockWidth + 8 + 236 + 8, true)
	local wallet = U.HeaderPill(body, "Wallet", 9, 7, 202, 31)
	U.Label(wallet, 4, 0, 80, 31, tr("wallet"), 16, P.TextLight)
	U.Money(wallet, 84, 0, 113, 31, view.money, 18, P.BtnSecondary, Enum.TextXAlignment.Right)
	if view.message then
		U.Label(body, 4, 39, 212, 22, tr(view.message), 15)
	end
	local top = if view.message then 67 else 51
	do
		local list = Instance.new("ScrollingFrame")
		list.Name = "Lines"
		list.Position = UDim2.fromOffset(5, 5)
		local stride = 66
		local height = 3 * stride
		local content = #view.tray * stride
		list.Size = UDim2.fromOffset(210, height)
		list.BackgroundTransparency = 1
		list.BorderSizePixel = 0
		list.ScrollBarThickness = 4
		list.CanvasSize = UDim2.fromOffset(0, content)
		list.ScrollingDirection = Enum.ScrollingDirection.Y
		list.Parent = cart
		list.CanvasPosition = Vector2.new(0, math.max(0, content - height))
		if #view.tray == 0 then
			U.Label(list, 5, 40, 195, 50, tr(if sale then "sale_empty" else "cart_empty"), 17)
		end
		local prices = {}
		for _, entry in view.rows do
			prices[entry.stack.id] = entry.price
		end
		for i, stack in view.tray do
			local line = U.Card(list, 4, 3 + (i - 1) * stride, 196, 60)
			local def = Items.byId[stack.id]
			local art = U.ItemSlot(line, 3, 5, 50, Bag.viewOf(stack), 0, false, true)
			art.Name = "CartIcon"
			local edge = art:FindFirstChildOfClass("UIStroke")
			if edge then
				edge.Enabled = false
			end
			U.Label(line, 55, 2, 85, 29, Text.get(def.nameKey), 15)
			local quantity = "×" .. Text.number(stack.count)
			if def.kind == "ammo" then
				U.Label(line, 54, 30, 85, 25, quantity, 16)
			else
				U.Label(line, 52, 30, 29, 25, quantity, 16)
				U.Money(
					line,
					81,
					30,
					59,
					26,
					if sale then Shop.offer(stack) else (prices[stack.id] or 0) * stack.count,
					16,
					P.TextDark
				)
			end
			U.Button(line, "Remove", 144, 10, 44, 40, "×", B.Neutral, function()
				request("remove", i)
			end, 23, 52)
		end
		U.Label(cart, 6, 204, 105, 31, tr(if sale then "receive" else "pay"), 17)
		U.Money(cart, 111, 204, 101, 31, view.total, 18, P.TextDark)
		U.Button(
			cart,
			"Buy",
			9,
			245,
			202,
			46,
			tr(if sale then "sell" else "buy"),
			if view.total > 0 then B.Confirm else B.Neutral,
			function()
				if view.total > 0 then
					request("confirm")
				end
			end,
			18,
			52
		)
	end
	if not row then
		U.Label(body, 8, 105, 204, 60, tr("empty"), 18)
		return
	end
	local def = Items.byId[row.stack.id]
	local gun = def.kind == "gun" and not sale and not row.locked and def.stack == 1
	local card = U.Card(body, 9, top, 202, (if gun then 207 else 179) - top)
	local bottom = if gun then 179 else 151
	if gun then
		Stats.draw(card, row.stack, true, 74 - top)
	end
	local preview =
		U.ItemSlot(card, if gun then 6 else 71, 73 - top, if gun then 78 else 60, Bag.viewOf(row.stack), 0, false, true)
	local border = preview:FindFirstChildOfClass("UIStroke")
	if border then
		border.Enabled = false
	end
	U.Label(card, 4, bottom - 21 - top, 194, 22, Text.get(def.nameKey), 17)
	U.Label(card, 4, bottom - top, 92, 26, tr("tier") .. " " .. Text.number(def.rank or 1), 15)
	U.Money(
		card,
		96,
		bottom - top,
		100,
		26,
		if not sale and def.kind == "ammo" then Shop.price(def, amount) else row.price,
		17,
		P.TextDark
	)
	if sale then
		U.Label(body, 5, 178, 210, 52, tr("amount") .. " " .. Text.number(row.stack.count), 18)
		if row.stack.magAmmo and (row.stack.mag or 0) > 0 then
			U.Button(body, "Unload", 9, 245, 202, 46, tr("empty_gun"), B.Secondary, function()
				request("unload", row.stack.uid)
			end, 17, 52)
		elseif row.canStage or row.price > 0 then
			U.Button(body, "Stage", 9, 245, 202, 46, tr("stage"), B.Secondary, function()
				request("add", row.stack.uid, row.stack.count)
			end, 17, 52)
		else
			U.Label(
				body,
				6,
				240,
				208,
				52,
				tr(if row.stack.attachments or (row.stack.mag or 0) > 0 then "unload" else "blocked"),
				16
			)
		end
	elseif row.locked then
		U.Label(body, 6, 179, 208, 32, tr("standing"), 16)
		U.Label(body, 6, 216, 208, 33, Text.get("shop.current_standing", { rank = tr("level" .. view.level) }), 16)
		U.Label(
			body,
			6,
			252,
			208,
			40,
			Text.get("shop.required_standing", { rank = tr("level" .. Shop.required(def.id)) }),
			16
		)
	else
		if not gun then
			U.Button(body, "Minus", 9, 189, 50, 40, "−", B.Neutral, function()
				change(math.max(1, amount - 1))
			end, 24, 52)
			U.Label(body, 69, 189, 82, 40, Text.number(amount), 20)
			U.Button(body, "Plus", 161, 189, 50, 40, "+", B.Neutral, function()
				change(math.min(def.stack, amount + 1))
			end, 24, 52)
		end
		U.Button(body, "Add", 9, 245, 202, 46, tr("add"), B.Secondary, function()
			request("add", row.stack.id, amount)
		end, 19, 52)
	end
end
return Compact
