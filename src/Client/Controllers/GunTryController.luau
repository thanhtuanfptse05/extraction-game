--!strict
-- Chỉ trong Studio: thử cầm bất kỳ khẩu nào trong 20 khẩu với mọi phụ kiện, không cần có món đó trong túi. Cầm một khẩu
-- súng bất kỳ rồi bấm:
--   . khẩu sau, dấu phẩy khẩu trước      K đổi kính      N đổi đầu nòng
--   H chọn khe khác (báng, băng đạn...)  J đổi món ở khe đang chọn
--   R xem thay đạn (không cần đạn)       I Inspect       V nấc của kính hai nấc     P thôi thử
-- Chỉ đổi hình và hoạt ảnh, chỉ số bắn vẫn của món súng thật. Ngoài Studio controller này không làm gì.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local GunLoadout = require(ReplicatedStorage.Shared.Models.GunLoadout)
local GunModels = require(ReplicatedStorage.Shared.Models.GunModels)
local Guns = require(ReplicatedStorage.Shared.Config.Guns)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local GunAnimController = require(script.Parent.GunAnimController)

local GunTryController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local gun: string? = nil
local loadout: GunLoadout.Loadout = {}
local slotIndex = 1
local label: TextLabel? = nil

local function show()
	local gui = (Players.LocalPlayer :: Player):FindFirstChildOfClass("PlayerGui")
	if label == nil and gui then
		local screen = Instance.new("ScreenGui")
		screen.Name = "GunTry"
		screen.AutoLocalize = false
		screen.ResetOnSpawn = false
		screen.Parent = gui
		local text = Instance.new("TextLabel")
		text.AnchorPoint = Vector2.new(0.5, 0)
		text.Position = UDim2.new(0.5, 0, 0, 8)
		text.AutomaticSize = Enum.AutomaticSize.XY
		text.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
		text.BackgroundTransparency = 0.3
		text.TextColor3 = Color3.fromRGB(240, 240, 240)
		text.TextSize = 15
		text.FontFace = Font.fromEnum(Enum.Font.RobotoMono)
		text.Parent = screen
		label = text
	end
	local text = label
	if text == nil then
		return
	end
	text.Visible = gun ~= nil
	if gun then
		local parts = GunModels.parts(gun)
		local lines = `[Studio] {table.find(Guns.order, gun)}/{#Guns.order} {gun}   , .\n`
		for index, name in parts.order do
			lines ..= `{if index == slotIndex then ">" else " "}{name}={loadout[name] or "-"}  `
		end
		text.Text = lines .. "\nK kinh  N dau  H/J khe  R  I  V  P" -- i18n-ignore: bảng thử chỉ có trong Studio
	end
end

local function send()
	local current = gun
	if current then
		Net.event("GunTry"):FireServer(current, GunLoadout.encode(GunModels.parts(current), loadout))
	else
		Net.event("GunTry"):FireServer(nil, nil)
	end
	show()
end

local function pick(id: string)
	gun = id
	loadout = GunLoadout.clean(GunModels.parts(id), nil)
	slotIndex = 1
	send()
end

local function step(by: number)
	local current = gun or GunAnimController.current()
	local index = if current then (table.find(Guns.order, current) or 1) else 1
	pick(Guns.order[(index - 1 + (if gun then by else 0)) % #Guns.order + 1])
end

local function cycle(slot: string)
	if gun and GunModels.parts(gun).slots[slot] then
		loadout = GunLoadout.cycle(GunModels.parts(gun), loadout, slot)
		send()
	end
end

function GunTryController:Start()
	if not RunService:IsStudio() then
		return
	end
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if processed then
			return
		end
		local key = input.KeyCode
		if key == Enum.KeyCode.Period then
			step(1)
		elseif key == Enum.KeyCode.Comma then
			step(-1)
		elseif gun == nil then
			return
		elseif key == Enum.KeyCode.K then
			cycle("kinh")
		elseif key == Enum.KeyCode.N then
			cycle("dau")
		elseif key == Enum.KeyCode.H then
			slotIndex = slotIndex % #GunModels.parts(gun).order + 1
			show()
		elseif key == Enum.KeyCode.J then
			cycle(GunModels.parts(gun).order[slotIndex])
		elseif key == Enum.KeyCode.R then
			GunAnimController.previewReload()
		elseif key == Enum.KeyCode.P then
			gun = nil
			send()
		end
	end)
	-- Hồi sinh thì nhân vật mới chưa có thuộc tính thử: gửi lại.
	local player = Players.LocalPlayer :: Player
	player.CharacterAdded:Connect(function(character: Model)
		if gun and character:GetAttribute(Attributes.TryGun) == nil then
			task.delay(1, send)
		end
	end)
end

return GunTryController
