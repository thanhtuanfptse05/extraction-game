-- One offline Play pass after the client has loaded both finish atlases.
local player = game:GetService("Players").LocalPlayer
local function check()
	assert(
		game:GetService("RunService"):IsStudio()
			and game.PlaceId == 0
			and workspace:GetAttribute("StudioTestNoSave")
			and workspace:GetAttribute("DesertFitFull")
			and workspace:GetAttribute("FieldReady"),
		"Use a loaded offline fitting room"
	)
	local version = workspace:GetAttribute("DesertFitQA")
	local remote = game.ReplicatedStorage.DesertFit.TryOn
	local char = player.Character
	local total = 0
	local worst = 0
	local function wear(key, id)
		remote:FireServer(key)
		local start = os.clock()
		repeat
			task.wait(0.07)
		until char:GetAttribute("DesertArmor") == id and char:GetAttribute("DesertHelmet") == id
			or os.clock() - start > 2
		assert(char:GetAttribute("DesertArmor") == id and char:GetAttribute("DesertHelmet") == id, "slot change failed")
		task.wait(0.23)
	end
	wear("LeftBracket", 3)
	for i = 1, 12 do
		local id = (i + 2) % 12 + 1
		wear("Equals", id)
		local count = 0
		for _, v in char.DesertPreview:GetDescendants() do
			if v:IsA("MeshPart") then
				local map = v:FindFirstChild("FieldFinish")
				assert(map and map:IsA("SurfaceAppearance"), "no map on " .. v.Name)
				assert(v.TextureID:find("/" .. version .. "/field-", 1, true), "stale fallback")
				assert(not v.CanCollide and not v.CanTouch and not v.CanQuery and v.Massless, "physical gear")
				local a = v:FindFirstChildOfClass("Attachment")
				assert(a, "missing gear attachment")
				local best = math.huge
				for _, bone in char:GetChildren() do
					if bone:IsA("BasePart") then
						local ref = bone:FindFirstChild(a.Name)
						if ref and ref:IsA("Attachment") then
							best = math.min(best, (a.WorldPosition - ref.WorldPosition).Magnitude)
						end
					end
				end
				assert(best < 0.001, v.Name .. " " .. a.Name .. " offset " .. best)
				worst = math.max(worst, best)
				count += 1
			end
		end
		local target = workspace.Desert_R15["R15_" .. id]
		assert(count == #target["GT" .. id]:GetChildren() + #target["MU" .. id]:GetChildren(), "wrong count " .. id)
		total += count
	end
	assert(total == 62 and worst < 0.001, "unexpected total or error")
	return string.format("PASS %s 12 kits %d pieces, max %.6f", version, total, worst)
end
local ok, result = pcall(check)
script:SetAttribute("result", if ok then result else "ERROR " .. tostring(result))
