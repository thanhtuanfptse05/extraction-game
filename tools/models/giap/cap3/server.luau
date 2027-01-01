-- Only inserted in the isolated Studio preview. Inventory and combat are unchanged.
local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
if
	not RunService:IsStudio()
	or not workspace:GetAttribute("DesertFitQA")
	or not workspace:GetAttribute("StudioTestNoSave")
	or workspace:GetAttribute("StudioUseRealData") ~= false
then
	return
end
local lib = Storage:WaitForChild("DesertFit")
local Spawner = require(Storage.Shared.Models.Spawner)
local full = workspace:GetAttribute("DesertFitFull")
local states = {}
local function update(state)
	local char = state.char
	if not state.ready or not char.Parent then
		return
	end
	local old = char:FindFirstChild("DesertPreview")
	if old then
		old:Destroy()
	end
	-- Detached until the bare head can safely show the original hairstyle.
	local head = char.Head
	for _, hair in state.hairs do
		local handle = hair:FindFirstChild("Handle")
		local weld = handle and handle:FindFirstChild("AccessoryWeld")
		if weld then
			weld:Destroy()
		end
		hair.Parent = nil
	end
	local pack = Instance.new("Folder")
	pack.Name = "DesertPreview"
	for _, key in { "GT", "MU" } do
		if state[key] ~= 0 then
			local model = lib[key .. state[key]]:Clone()
			model:SetAttribute("GearSlot", if key == "GT" then "armor" else "head")
			model.Parent = pack
			assert(Spawner.attach(model, char), model.Name)
		end
	end
	pack.Parent = char
	if state.MU == 0 then
		for _, hair in state.hairs do
			local h = hair:FindFirstChild("Handle")
			if not h then
				continue
			end
			h.CanCollide, h.CanTouch, h.CanQuery, h.Massless = false, false, false, true
			local a = h:FindFirstChild("HairAttachment")
			local b = head:FindFirstChild("HairAttachment")
			if not (a and b) then
				continue
			end
			local rel = b.CFrame * a.CFrame:Inverse()
			local half = h.Size * 0.5
			local reach = math.abs(rel.RightVector.Y) * half.X
				+ math.abs(rel.UpVector.Y) * half.Y
				+ math.abs(rel.LookVector.Y) * half.Z
			local uncertain = h:FindFirstChildOfClass("WrapLayer") or h:FindFirstChildOfClass("SpecialMesh")
			if state.GT == 0 or (not uncertain and rel.Y - reach > -0.26) then
				char.Humanoid:AddAccessory(hair)
			end
		end
	end
	char:SetAttribute("DesertArmor", state.GT)
	char:SetAttribute("DesertHelmet", state.MU)
end
local function restoreStyle(p, state)
	if p.UserId <= 0 then
		return
	end
	local look = Players:GetHumanoidDescriptionFromUserIdAsync(p.UserId)
	if states[p] ~= state then
		return
	end
	local choice = Instance.new("HumanoidDescription")
	choice.Shirt, choice.Pants, choice.GraphicTShirt = look.Shirt, look.Pants, look.GraphicTShirt
	local list = {}
	for _, item in look:GetAccessories(true) do
		if item.AccessoryType == Enum.AccessoryType.Hair and not item.IsLayered then
			table.insert(list, item)
		end
	end
	choice:SetAccessories(list, true)
	local mannequin = Players:CreateHumanoidModelFromDescriptionAsync(choice, Enum.HumanoidRigType.R15)
	if states[p] ~= state then
		mannequin:Destroy()
		return
	end
	local char = state.char
	for _, v in mannequin:GetChildren() do
		if v:IsA("Clothing") or v:IsA("ShirtGraphic") then
			v.Parent = char
		elseif v:IsA("Accessory") and v:FindFirstChild("Handle") then
			local w = v.Handle:FindFirstChild("AccessoryWeld")
			if w then
				w:Destroy()
			end
			v.Handle.CanCollide, v.Handle.CanTouch, v.Handle.CanQuery, v.Handle.Massless = false, false, false, true
			v.Parent = nil
			table.insert(state.hairs, v)
		end
	end
	mannequin:Destroy()
	local colors = char:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors")
	for _, prefix in { "Head", "LeftArm", "LeftLeg", "RightArm", "RightLeg", "Torso" } do
		colors[prefix .. "Color3"] = look[prefix .. "Color"]
	end
	colors.Parent = char
	update(state)
end
local function spawn(p, char)
	local state = { char = char, GT = 3, MU = 3, selected = 3, hairs = {}, ready = false, last = 0 }
	states[p] = state
	for _, name in { "Humanoid", "Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm" } do
		if not char:WaitForChild(name, 12) then
			return
		end
	end
	if states[p] ~= state then
		return
	end
	state.ready = true
	local function hideOld(v)
		if
			v:IsA("Accessory")
			and v.Parent == char
			and v:FindFirstChild("Handle")
			and v.Handle:FindFirstChild("HairAttachment")
			and not table.find(state.hairs, v)
		then
			table.insert(state.hairs, v)
			task.defer(function()
				if states[p] == state then
					update(state)
				end
			end)
			return
		end
		if not v:IsA("BasePart") then
			return
		end
		local m = v:FindFirstAncestorOfClass("Model")
		if m and m.Parent and m.Parent.Name == "Gear" then
			local slot = m:GetAttribute("GearSlot")
			if slot == "head" or slot == "armor" then
				v.Transparency = 1
			end
		end
	end
	char.DescendantAdded:Connect(hideOld)
	for _, v in char:GetDescendants() do
		hideOld(v)
	end
	update(state)
	local ok, err = pcall(restoreStyle, p, state)
	if not ok then
		warn("DesertFit avatar", err)
	end
end
local function clear(p)
	local state = states[p]
	if state then
		for _, h in state.hairs do
			h:Destroy()
		end
		states[p] = nil
	end
end
local function bind(p)
	p.CharacterRemoving:Connect(function()
		clear(p)
	end)
	p.CharacterAdded:Connect(function(c)
		spawn(p, c)
	end)
	if p.Character then
		task.spawn(spawn, p, p.Character)
	end
end
Players.PlayerAdded:Connect(bind)
Players.PlayerRemoving:Connect(clear)
for _, p in Players:GetPlayers() do
	bind(p)
end
lib.TryOn.OnServerEvent:Connect(function(p, key)
	local s = states[p]
	if not s or not s.ready or s.char ~= p.Character or os.clock() - s.last < 0.1 then
		return
	end
	s.last = os.clock()
	if full and (key == "Minus" or key == "Equals") then
		local id = (s.selected - 1 + (if key == "Equals" then 1 else -1)) % 12 + 1
		s.GT, s.MU = id, id
	elseif full and key == "G" and game.PlaceId == 0 then
		local weapons = require(game.ServerScriptService.Server.Services.WeaponService)
		local id
		for k, name in require(Storage.Shared.Config.Guns).byItem do
			if name == "m4a1" then
				id = k
				break
			end
		end
		s.trial = not s.trial
		weapons.setTrial(
			p,
			if s.trial
				then { id = assert(id, "Missing M4A1 trial item"), uid = "desert-test", count = 1, mag = 7 }
				else nil
		)
		return
	elseif key == "LeftBracket" then
		s.GT, s.MU = 3, 3
	elseif key == "RightBracket" then
		s.GT, s.MU = 4, 4
	elseif key == "BackSlash" or key == "U" then
		local slot = if key == "BackSlash" then "MU" else "GT"
		s[slot] = if full then (if s[slot] == 0 then s.selected else 0) else ({ [3] = 4, [4] = 0, [0] = 3 })[s[slot]]
	else
		return
	end
	s.selected = if s.GT > 0 then s.GT elseif s.MU > 0 then s.MU else s.selected
	update(s)
end)
