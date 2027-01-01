-- Validate both generated places on disk and all attachment transforms.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local serde = require("@lune/serde")
local version = require("@lune/process").args[1] or "A5"
local full = require("@lune/process").args[2] == "all"
local out = if full then "build/giap-7-cap/" else "build/giap-mu-cap3-r15/"
local pieces = serde.decode("json", fs.readFile(out .. "pieces.json"))
local function verify(role)
	local game = r.deserializePlace(fs.readFile(out .. "ThuGiap-" .. role .. "-" .. version .. ".rbxl"))
	local world = game:GetService("Workspace")
	local rs = game:GetService("ReplicatedStorage")
	local starter = game:GetService("StarterPlayer")
	local rig = starter.StarterCharacter
	assert(
		world:GetAttribute("DesertFitQA") == version and rs.PlaceRole.Value == string.lower(role),
		"Preview identity"
	)
	assert(world:GetAttribute("StudioTestNoSave") and world:GetAttribute("StudioUseRealData") == false, "Save guards")
	assert(not starter.LoadCharacterAppearance and not rig.Humanoid.AutomaticScalingEnabled, "Standard R15")
	if full and (tonumber(version:match("^QS(%d+)$")) or 0) >= 15 then
		local function sameSource(module, path)
			assert(module.Source:gsub("\r", "") == fs.readFile(path):gsub("\r", ""), "Outdated " .. path)
		end
		sameSource(rs.Shared.Util.CameraFade, "src/Shared/Util/CameraFade.luau")
		sameSource(rs.Shared.Config.Movement, "src/Shared/Config/Movement.luau")
		sameSource(
			starter.StarterPlayerScripts.Client.Controllers.CameraController,
			"src/Client/Controllers/CameraController.luau"
		)
	end
	local byId = rs.DesertFit
	local total, blocked = 0, 0
	for _, s in game:GetDescendants() do
		if s:IsA("LuaSourceContainer") then
			assert(not s.Source:find(":GetDataStore%s*%(") and not s.Source:find(":GetOrderedDataStore%s*%("), s.Name)
			if s.Source:find("local function blockedStore", 1, true) then
				blocked += 1
			end
		end
	end
	assert(blocked == 4, "Save guard count")
	local seen = {}
	for id, entry in pieces do
		assert(not seen[id], id)
		seen[id] = true
		local armor = id:sub(1, 2) == "GT"
		assert(
			entry.triangles[1] <= (if armor then 4000 else 2700)
				and entry.triangles[2] <= (if armor then 3800 else 2500),
			id
		)
		for _, spec in entry.parts do
			local p = byId[id][spec.name]
			assert(
				p.MeshId == "rbxasset://DesertR15/" .. version .. "/" .. spec.file
					and fs.isFile(out .. "DesertR15/" .. spec.file),
				id
			)
			assert(
				not p.CanCollide
					and not p.CanTouch
					and not p.CanQuery
					and not p.Anchored
					and p.Massless
					and not p.DoubleSided,
				spec.name
			)
			if full then
				local prefix = "field-" .. p:GetAttribute("FieldSize") .. "-"
				assert(p.TextureID == "rbxasset://DesertR15/" .. version .. "/" .. prefix .. "color.png", id)
				for _, kind in { "color", "metal", "rough" } do
					assert(fs.isFile(out .. "DesertR15/" .. prefix .. kind .. ".png"), id)
				end
			end
			local anchor = rig[spec.bone][spec.point]
			local required = r.CFrame.new(table.unpack(spec.offset))
			local delta = anchor.CFrame * p[spec.point].CFrame:Inverse()
			assert(
				(required.Position - delta.Position).Magnitude < 0.0001
					and required.LookVector:Dot(delta.LookVector) > 0.9999,
				id
			)
			if role == "Base" then
				local dummy = world.Desert_R15["R15_" .. id:sub(3)]
				local mirror = dummy[id][spec.name]
				assert(mirror.MeshId == p.MeshId and mirror.Anchored and mirror.Size == p.Size, id)
				local expected = dummy[spec.bone].CFrame * delta
				assert((expected.Position - mirror.CFrame.Position).Magnitude < 0.0001, id)
			end
			total += 1
		end
	end
	if full then
		for i = 1, 12 do
			assert(seen["GT" .. i] and seen["MU" .. i], i)
		end
		assert(world:GetAttribute("DesertFitFull"))
		assert(starter.StarterPlayerScripts.Client.Gun:FindFirstChild("InspectHold"))
	end
	assert(total == (if full then 62 else 10), "Rigid clusters")
	print(role, version, total, "verified clusters,", blocked, "guarded store modules")
end
verify("Base")
verify("Raid")
