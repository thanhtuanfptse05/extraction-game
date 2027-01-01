local compare = false
local offset = 0
local p = game.Players.LocalPlayer
local g = p.PlayerGui
local ui = p.PlayerScripts.Client.UI
local U = require(ui.UIComponents)
local A = require(ui.DevCollectibleIcons)
local rs = game.ReplicatedStorage
local enc = game:GetService("EncodingService")
if g:FindFirstChild("IconProof") then
	g.IconProof:Destroy()
end
local gui = Instance.new("ScreenGui")
gui.Name = "IconProof"
gui.DisplayOrder = 1000
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
gui.Parent = g
local f = Instance.new("Frame", gui)
f.Size = UDim2.fromScale(1, 1)
f.BackgroundColor3 = Color3.fromHex("272e39")
f.BorderSizePixel = 0
task.wait(0.1)
local ids = string.split(
	"item_fabric item_duct_tape item_scrap_metal item_cash_bundle item_bolts item_hide item_copper_wire item_batteries item_meat item_nu2 med_ct1 item_nm2_frag_grenade gear_armor_t1 gear_helmet_t1 gear_backpack_bl5 gear_rig_tn1a gear_repair_armor_t1 ammo_pistol_t1 wpn_knife item_att_sight_small_dot item_bp_bv1 item_quest_beacon item_gd4_dt28 item_gd4_mn28",
	" "
)
local phone = gui.AbsoluteSize.X < 900
local gap = phone and 6 or 9
local cols = compare and 6 or 6
local side = math.floor(
	math.min((gui.AbsoluteSize.Y - gap * 5) / 4, (gui.AbsoluteSize.X - gap * 7 - (compare and 68 or 0)) / cols)
)
local x0 = math.floor((gui.AbsoluteSize.X - 6 * (side + gap) + gap + (compare and 68 or 0)) / 2)
local y0 = math.floor((gui.AbsoluteSize.Y - 4 * (side + gap) + gap) / 2)
local count = 0
for j = 0, 3 do
	local old = compare and j % 2 == 0
	if compare then
		local label = Instance.new("TextLabel", f)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.fromHex(old and "D1D6DF" or "FFCE66")
		label.Font = Enum.Font.BuilderSansBold
		label.TextSize = phone and 16 or 20
		label.Text = old and "Trước" or "Mẫu"
		label.Size = UDim2.fromOffset(64, side)
		label.Position = UDim2.fromOffset(x0 - 68, y0 + j * (side + gap))
	end
	for i = 0, 5 do
		local id = ids[1 + i + (compare and math.floor(j / 2) * 6 + offset or j * 6)]
		local a = A.forItem(id, false, side > 72)
		if not old then
			local data = enc:DecompressBuffer(
				enc:Base64Decode(buffer.fromstring(rs.Proof95[id].Value)),
				Enum.CompressionAlgorithm.Zstd
			)
			local src = buffer.tostring(data)
			local function opaque(i)
				return (string.byte(src, i * 4 + 4) or 0) > 120
			end
			for y = 2, 205 do
				for x = 2, 205 do
					local i = y * 208 + x
					local a = string.byte(src, i * 4 + 4)
					if
						a > 0
						and (
							a < 255
							or not opaque(i - 1)
							or not opaque(i + 1)
							or not opaque(i + 208)
							or not opaque(i - 208)
						)
					then
						local cnt = 0
						for u = -2, 2 do
							for v = -2, 2 do
								if opaque(i + u * 208 + v) then
									cnt += 1
								end
							end
						end
						if cnt < 8 then
							buffer.writeu8(data, i * 4 + 3, 0)
						end
					end
				end
			end
			local size = Vector2.new(208, 208)
			if side <= 96 then
				local n = side <= 60 and 64 or 96
				local dst = buffer.create(n * n * 4)
				for y = 0, n - 1 do
					for x = 0, n - 1 do
						local a, r, b, g, k, peak = 0, 0, 0, 0, 0, 0
						for j = math.floor(y * 208 / n), math.floor((y + 1) * 208 / n) - 1 do
							for i = math.floor(x * 208 / n), math.floor((x + 1) * 208 / n) - 1 do
								local o = (j * 208 + i) * 4
								local alpha = buffer.readu8(data, o + 3)
								a += alpha
								r += alpha * buffer.readu8(data, o)
								g += alpha * buffer.readu8(data, o + 1)
								b += alpha * buffer.readu8(data, o + 2)
								peak = math.max(peak, alpha)
								k += 1
							end
						end
						if a > 0 then
							local o = (y * n + x) * 4
							local mix = if n == 64 then 0.7 else 0.42
							local op = a / k + (peak - a / k) * mix
							local function v(c, ink)
								return math.round((c / k + ink * (op - a / k)) / op)
							end
							buffer.writeu8(dst, o, v(r, 26))
							buffer.writeu8(dst, o + 1, v(g, 28))
							buffer.writeu8(dst, o + 2, v(b, 34))
							buffer.writeu8(dst, o + 3, math.round(op))
						end
					end
				end
				data = dst
				size = Vector2.new(n, n)
			end
			local img = assert(game:GetService("AssetService"):CreateEditableImage({ Size = size }))
			img:WritePixelsBuffer(Vector2.zero, size, data)
			a = { size = size, offset = Vector2.zero, content = Content.fromObject(img) }
		end
		local slot = U.ItemSlot(f, x0 + i * (side + gap), y0 + j * (side + gap), side, { atlasArt = a }, 0, false, true)
		if slot.Icon.ImageRectSize.X > 0 then
			count += 1
		end
	end
end
task.wait(0.5)
return { count, side, gui.AbsoluteSize }
