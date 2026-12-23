-- Dựng cảnh thử phong cách trong place mới của experience "Test 1". Chạy ở chế độ Edit, một lần hay nhiều lần đều được.
-- Tệp này là khuôn: ghep.py điền ID asset và dữ liệu cảnh rồi ghi ra dung-canh.luau.
local IDS = --[[IDS]] {}
local K = --[[CANH]] {}

assert(game.PlaceId ~= 74101995914623 and game.PlaceId ~= 91723430475993, "Đây là place có sẵn của Test 1, không dựng vào đây")
assert(game.GameId == 10789257016 or game.GameId == 0, "Sai experience: " .. game.GameId)

local Insert = game:GetService("InsertService")
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local CS = game:GetService("CollectionService")
local bao = {}

for _, ten in { "Baseplate", "SpawnLocation", "CanhThu" } do
	local cu = workspace:FindFirstChild(ten)
	if cu then
		cu:Destroy()
	end
end
for _, cha in { RS, game:GetService("ServerScriptService"), game:GetService("StarterPlayer").StarterPlayerScripts } do
	for _, ten in { "MauDo", "MacDo", "BangThu" } do
		local cu = cha:FindFirstChild(ten)
		if cu then
			cu:Destroy()
		end
	end
end

-- 1. Nạp model, đối chiếu kích thước với bảng số đo
local CUA_MAP = { nha_a = true, nha_b = true, cay = true, da = true, rao = true, nui = true, may = true }
local mauDo = Instance.new("Folder")
mauDo.Name = "MauDo"
mauDo.Parent = RS
for ten, ds in K.models do
	local goi = Insert:LoadAsset(IDS[ten])
	local khung = Instance.new("Model")
	khung.Name = ten
	for _, p in goi:GetDescendants() do
		if p:IsA("MeshPart") then
			local laVien = string.find(p.Name, "_Vien", 1, true) ~= nil
			local so = ds[laVien and 2 or 1]
			local dung = Vector3.new(so.size[1], so.size[2], so.size[3])
			if (p.Size - dung).Magnitude > 0.05 then
				table.insert(bao, `{so.name}: cỡ {p.Size}, đúng ra {dung}`)
			end
			p.Size = dung
			p.Name = laVien and "Vien" or "Khoi"
			p.Color = Color3.new(1, 1, 1)
			p.Material = Enum.Material.SmoothPlastic
			p.DoubleSided = false
			p.RenderFidelity = Enum.RenderFidelity.Precise
			p.CollisionFidelity = Enum.CollisionFidelity.Box
			p.CanCollide, p.CanTouch, p.CanQuery, p.Anchored = false, false, false, true
			p.CastShadow = not laVien and ten ~= "nui" and ten ~= "may"
			p:SetAttribute("Tam", Vector3.new(so.center[1], so.center[2], so.center[3]))
			if p.TextureID == "" then
				table.insert(bao, so.name .. ": thiếu texture")
			end
			if laVien then
				p:SetAttribute("CuaMap", CUA_MAP[ten] == true)
				CS:AddTag(p, "Vien")
			end
			p.Parent = khung
		end
	end
	if #khung:GetChildren() ~= #ds then
		table.insert(bao, `{ten}: có {#khung:GetChildren()} mesh, đúng ra {#ds}`)
	end
	khung.Parent = mauDo
	goi:Destroy()
end

-- 2. Đặt cảnh
local canh = Instance.new("Folder")
canh.Name = "CanhThu"
canh.Parent = workspace
local function hop(ten, cf, co, mau)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Anchored = ten, co, cf, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	if mau then
		p.Color = Color3.fromHex(mau)
	else
		p.Transparency, p.CastShadow = 1, false
	end
	p.Parent = canh
	return p
end
hop("San", CFrame.new(0, -0.5, 0), Vector3.new(420, 1, 420), "#9CCB72")
hop("Duong", CFrame.new(0, 0.01, -20), Vector3.new(7.5, 0.06, 110), "#E2CB94").CanCollide = false
for _, b in K.be do
	hop("Be", CFrame.new(b.p[1], b.p[2], b.p[3]), Vector3.new(b.s[1], b.s[2], b.s[3]), "#C2C6C8")
end
for _, c in K.col do
	hop("VaCham", CFrame.new(c.p[1], c.p[2], c.p[3]) * CFrame.Angles(0, math.rad(c.r), 0), Vector3.new(c.s[1], c.s[2], c.s[3]))
end
for _, d in K.place do
	local m = mauDo[d.m]:Clone()
	local goc = CFrame.new(d.p[1], d.p[2], d.p[3]) * CFrame.Angles(0, math.rad(d.r), 0)
	for _, p in m:GetChildren() do
		p.Size *= d.s
		p.CFrame = goc * CFrame.new(p:GetAttribute("Tam") * d.s)
	end
	m.Parent = canh
end
local sp = Instance.new("SpawnLocation")
sp.Name, sp.Size, sp.CFrame = "ChoVao", Vector3.new(6, 1, 6), CFrame.new(0, -0.45, 8)
sp.Anchored, sp.Transparency, sp.CanCollide, sp.Duration, sp.Neutral = true, 1, false, 0, true
sp.Parent = canh

-- 3. Ánh sáng: nắng rõ, nền sáng đều, không phản chiếu
Lighting:ClearAllChildren()
Lighting.ClockTime, Lighting.GeographicLatitude = 14.6, 25
Lighting.Brightness, Lighting.ExposureCompensation = 2, 0
Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(150, 156, 178), Color3.fromRGB(150, 156, 178)
Lighting.ColorShift_Top, Lighting.ColorShift_Bottom = Color3.fromRGB(18, 14, 4), Color3.new()
Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 0, 0
Lighting.GlobalShadows, Lighting.ShadowSoftness = true, 0
Lighting.FogStart, Lighting.FogEnd, Lighting.FogColor = 90, 420, Color3.fromHex("#D2ECFB")
local sky = Instance.new("Sky")
for _, m in { "Bk", "Ft", "Lf", "Rt" } do
	sky["Skybox" .. m] = "rbxassetid://" .. IDS.troi_ben
end
sky.SkyboxUp, sky.SkyboxDn = "rbxassetid://" .. IDS.troi_tren, "rbxassetid://" .. IDS.troi_duoi
sky.SunAngularSize, sky.MoonAngularSize, sky.StarCount = 0, 0, 0
sky.Parent = Lighting
local cc = Instance.new("ColorCorrectionEffect")
cc.Saturation, cc.Contrast = 0.06, 0.04
cc.Parent = Lighting

local SP = game:GetService("StarterPlayer")
SP.CameraMinZoomDistance, SP.CameraMaxZoomDistance = 5, 18
game:GetService("Players").CharacterAutoLoads = false
workspace.StreamingEnabled = false

-- 4. Người chơi mặc đồ mẫu
local macDo = Instance.new("Script")
macDo.Name = "MacDo"
macDo.Source = [==[
--!strict
-- Thay thân R15 bằng khối cùng phong cách rồi hàn mũ, giáp, balo; súng là một Tool.
local Players = game:GetService("Players")
local mauDo = game:GetService("ReplicatedStorage"):WaitForChild("MauDo")
local TAY_CHAN = {
	Head = "p_dau", UpperTorso = "p_than", LowerTorso = "p_hong",
	LeftUpperArm = "p_tay1", RightUpperArm = "p_tay1", LeftLowerArm = "p_tay2", RightLowerArm = "p_tay2",
	LeftHand = "p_ban_tay", RightHand = "p_ban_tay", LeftUpperLeg = "p_dui", RightUpperLeg = "p_dui",
	LeftLowerLeg = "p_chan", RightLowerLeg = "p_chan", LeftFoot = "p_ban_chan", RightFoot = "p_ban_chan",
}
-- tên mẫu, phần thân để hàn, tâm phần thân đó trong hệ tọa độ của mẫu
local DO_MAC = { { "giap", "UpperTorso", Vector3.new(0, 3.2, 0) }, { "balo", "UpperTorso", Vector3.new(0, 3.2, 0) }, { "mu", "Head", Vector3.new(0, 4.6, 0) } }

local function gan(ten: string, vao: BasePart, goc: Vector3, cha: Instance)
	for _, con in mauDo:FindFirstChild(ten):GetChildren() do
		local p = con:Clone() :: MeshPart
		local lech = CFrame.new((p:GetAttribute("Tam") :: Vector3) - goc)
		p.CFrame = vao.CFrame * lech
		p.Anchored, p.Massless = false, true
		local w = Instance.new("Weld")
		w.Part0, w.Part1, w.C0, w.Parent = vao, p, lech, p
		p.Parent = cha
	end
end

local function vao(player: Player)
	player:LoadCharacterWithHumanoidDescription(Instance.new("HumanoidDescription"))
	local char = player.Character
	if not char then
		return
	end
	local hum = char:WaitForChild("Humanoid") :: Humanoid
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	for than, mau in TAY_CHAN do
		local p = char:WaitForChild(than, 5) :: BasePart?
		if p then
			p.Transparency = 1
			for _, d in p:GetChildren() do
				if d:IsA("Decal") then
					d:Destroy()
				end
			end
			gan(mau, p, Vector3.zero, char)
		else
			warn("[Thu] thiếu phần thân", than)
		end
	end
	for _, d in DO_MAC do
		gan(d[1] :: string, char:WaitForChild(d[2] :: string) :: BasePart, d[3] :: Vector3, char)
	end
	local tool = Instance.new("Tool")
	tool.Name, tool.CanBeDropped = "Sung", false
	local tay = Instance.new("Part")
	tay.Name, tay.Size, tay.Transparency, tay.CanCollide, tay.Massless = "Handle", Vector3.new(0.3, 0.3, 0.3), 1, false, true
	tay.Parent = tool
	gan("sung", tay, Vector3.new(0, -0.16, 0.12), tool)
	tool.Parent = player:WaitForChild("Backpack")
	hum:EquipTool(tool)
	hum.Died:Once(function()
		task.wait(2)
		if player.Parent then
			vao(player)
		end
	end)
end
Players.PlayerAdded:Connect(vao)
for _, p in Players:GetPlayers() do
	task.spawn(vao, p)
end
]==]
macDo.Parent = game:GetService("ServerScriptService")

-- 5. Bảng thử: ba nút viền và số đo
local bang = Instance.new("LocalScript")
bang.Name = "BangThu"
bang.Source = [==[
--!strict
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Stats = game:GetService("Stats")
local player = game:GetService("Players").LocalPlayer
local KIEU = { "Không viền", "Viền người và đồ", "Viền mọi thứ" }
local kieu = 2

local function ap(p: Instance)
	local hien = kieu == 3 or (kieu == 2 and not p:GetAttribute("CuaMap"));
	(p :: BasePart).Transparency = if hien then 0 else 1
end
CS:GetInstanceAddedSignal("Vien"):Connect(ap)

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.AutoLocalize = "BangThu", false, false
local khung = Instance.new("Frame")
khung.AnchorPoint, khung.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -16)
khung.AutomaticSize, khung.BackgroundTransparency = Enum.AutomaticSize.XY, 1
khung.Parent = gui
local xep = Instance.new("UIListLayout")
xep.FillDirection, xep.Padding, xep.HorizontalAlignment = Enum.FillDirection.Horizontal, UDim.new(0, 8), Enum.HorizontalAlignment.Center
xep.Parent = khung
local nut: { TextButton } = {}
local function ve()
	for i, b in nut do
		b.BackgroundColor3 = Color3.fromHex(if i == kieu then "#F8B020" else "#FFFFFF")
	end
	for _, p in CS:GetTagged("Vien") do
		ap(p)
	end
end
local function chu(o: TextLabel | TextButton)
	o.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
	o.TextSize, o.TextColor3, o.AutomaticSize = 18, Color3.fromHex("#20243A"), Enum.AutomaticSize.X
	local g = Instance.new("UICorner")
	g.CornerRadius, g.Parent = UDim.new(0, 10), o
	local d = Instance.new("UIPadding")
	d.PaddingLeft, d.PaddingRight, d.Parent = UDim.new(0, 14), UDim.new(0, 14), o
	local v = Instance.new("UIStroke")
	v.Thickness, v.Color, v.ApplyStrokeMode, v.Parent = 2, Color3.fromHex("#20243A"), Enum.ApplyStrokeMode.Border, o
end
for i, ten in KIEU do
	local b = Instance.new("TextButton")
	b.Text, b.Size, b.LayoutOrder, b.AutoButtonColor = ten, UDim2.fromOffset(0, 44), i, false
	chu(b)
	b.Activated:Connect(function()
		kieu = i
		ve()
	end)
	b.Parent = khung
	nut[i] = b
end
local so = Instance.new("TextLabel")
so.AnchorPoint, so.Position, so.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 12), UDim2.fromOffset(0, 32)
so.BackgroundColor3 = Color3.new(1, 1, 1)
chu(so)
so.Parent = gui
gui.Parent = player:WaitForChild("PlayerGui")
ve()
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

local dem, t0 = 0, os.clock()
RunService.RenderStepped:Connect(function()
	dem += 1
	local dt = os.clock() - t0
	if dt >= 0.5 then
		local s = `{math.round(dem / dt)} FPS`
		pcall(function()
			s ..= `   {math.round((Stats :: any).SceneTriangleCount / 1000)} nghìn tam giác   {(Stats :: any).SceneDrawcallCount} lượt vẽ`
		end)
		so.Text = s
		dem, t0 = 0, os.clock()
	end
end)
]==]
bang.Parent = SP.StarterPlayerScripts

local tra = `Dựng xong: {#K.place} model, {#CS:GetTagged("Vien")} vỏ viền. Lỗi: {#bao == 0 and "không" or table.concat(bao, " | ")}`
print(tra)
return tra
