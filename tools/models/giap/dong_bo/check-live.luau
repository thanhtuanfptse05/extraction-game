--!strict
-- Run as a temporary ServerScript in guarded local Studio Play. Uses only the mock inventory.
assert(
	game:GetService("RunService"):IsStudio()
		and game.GameId == 0
		and game.PlaceId == 0
		and workspace:GetAttribute("StudioTestNoSave") == true
		and workspace:GetAttribute("StudioUseRealData") == false,
	"Guarded offline place only"
)
local sh = game.ReplicatedStorage.Shared
local function check()
	local sv = game.ServerScriptService.Server.Services
	local items = require(sh.Data.Items).byId
	local shop = require(sh.Data.ShopItems)
	local inv = require(sv.InventoryService)
	local bag = require(sh.Util.Inventory)
	local txs = require(sv.TransactionService)
	local function fit(p, armor, head)
		local body = assert(inv.get(p), "no test inventory")
		local ids = {
			armor = if armor > 0 then shop.itemId("GT" .. armor) else "",
			head = if head > 0 then shop.itemId("MU" .. head) else "",
		}
		assert(
			txs.run(p, "test_qs16", { txs.body(p, body) }, function(tx)
				for slot, id in ids do
					local old = body.equipment[slot]
					if old then
						tx:destroy(old.id, old.count, "qs16")
					end
					body.equipment[slot] = nil
					if id ~= "" then
						body.equipment[slot] = bag.newStack(assert(items[id], id), 1)
						tx:create(id, 1, "qs16")
					end
				end
				return true
			end),
			"test loadout rejected"
		)
		inv.changed(p)
		return ids
	end

	local expected = require(sh.Models.Catalog).byId
	local out = {}
	local function verify(p, ids)
		local model = assert(p.Character, "missing character")
		local deadline = os.clock() + 4
		local function ready()
			local folder = model:FindFirstChild("Gear")
			for slot, id in ids do
				local m = folder and folder:FindFirstChild(id)
				if id ~= "" and not (m and m:GetAttribute("ModelReal") and m:GetAttribute("GearSlot") == slot) then
					return false
				end
			end
			return true
		end
		repeat
			task.wait(0.13)
		until ready() or os.clock() > deadline
		assert(ready(), "real gear timeout")
		local count = 0
		local folder = model:FindFirstChild("Gear")
		if folder then
			for _, m in folder:GetChildren() do
				local slot = m:GetAttribute("GearSlot")
				if ids[slot] then
					assert(m.Name == ids[slot], m.Name)
					local spec = expected[m.Name]
					for _, row in spec.pieces do
						local part = assert(m:FindFirstChild(row.name), row.name)
						assert(
							part:IsA("MeshPart")
								and part.MeshId:match("^rbxassetid://")
								and not part.CanCollide
								and not part.CanTouch
								and not part.CanQuery
								and part.Massless,
							"interaction flags " .. m.Name
						)
						local weld = assert(part:FindFirstChild("ModelAttachWeld"), row.name)
						assert(
							weld.Part0 == model[require(sh.Contracts.Assets).BODY_POINTS[row.bodyPoint]]
								and weld.Part1 == part,
							"wrong anchor " .. row.name
						)
						assert(
							math.abs(part.Transparency - (if part.Name == "Kinh" then 0.35 else 0)) < 0.01,
							"visor transparency"
						)
						assert(
							part.TextureID ~= "" and part:FindFirstChildOfClass("SurfaceAppearance"),
							"finish " .. row.name
						)
						count += 1
					end
				end
			end
		end
		for _, a in model:GetChildren() do
			if a:IsA("Accessory") and a:FindFirstChild("Handle") and a.Handle:FindFirstChild("HairAttachment") then
				if ids.head ~= "" then
					assert(a.Handle.Transparency == 1, "hair through helmet")
				elseif ids.armor == "" then
					assert(a.Handle.Transparency < 1, "hair not restored")
				end
			end
		end
		return count
	end
	assert(#game.Players:GetPlayers() > 0, "No players")
	for _, p in game.Players:GetPlayers() do
		local row = {}
		for i = 1, 12 do
			local ids = fit(p, i, i)
			local n = verify(p, ids)
			assert(n == #expected[ids.armor].pieces + #expected[ids.head].pieces, "missing part")
			table.insert(row, n)
		end
		for _, pair in { { 0, 7 }, { 3, 0 }, { 4, 6 }, { 12, 3 }, { 0, 0 }, { 12, 12 } } do
			local ids = fit(p, pair[1], pair[2])
			table.insert(row, verify(p, ids))
		end
		out[tostring(p.UserId)] = row
	end
	return out
end
local ok, result = pcall(check)
script:SetAttribute("Done", ok)
script:SetAttribute("Result", if ok then game.HttpService:JSONEncode(result) else tostring(result))
