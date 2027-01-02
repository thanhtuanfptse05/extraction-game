--!strict
-- All vendors share the same shell. The server owns rows, wallet, transaction and tray.
local Materials = require(script.Parent.MaterialsShop)
local ScreenDim = require(script.Parent.ScreenDim)
local T = require(script.Parent.UITheme)
local Filter = require(game:GetService("ReplicatedStorage").Shared.View.ShopFilter)
local Input = game:GetService("UserInputService")
local Screen = {}
function Screen.create(request: (string, any?, number?) -> ())
	local gui = Instance.new("ScreenGui")
	gui.Name = "MerchantShop"
	gui.AutoLocalize = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 65
	gui.ResetOnSpawn = false
	gui.Enabled = false
	gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	local shade = Instance.new("TextButton")
	shade.Name = "Backdrop"
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = T.Palette.ChassisBorder
	shade.BackgroundTransparency = 0.24
	shade.AutoButtonColor = false
	shade.Modal = true
	shade.Text = ""
	shade.Parent = gui
	ScreenDim.cover(shade)
	local split = Instance.new("Frame")
	split.Name = "Materials"
	split.BackgroundTransparency = 1
	split.Size = UDim2.fromOffset(Materials.width, Materials.height)
	split.AnchorPoint = Vector2.new(0.5, 0.5)
	split.Position = UDim2.fromScale(0.5, 0.5)
	split.Parent = shade
	local splitScale = Instance.new("UIScale")
	splitScale.Parent = split
	local surface = Instance.new("Frame")
	surface.BackgroundTransparency = 1
	surface.Size = UDim2.fromScale(1, 1)
	surface.Parent = split

	local compact = false
	local current: any = nil
	local function resize()
		local touch = Input.PreferredInput == Enum.PreferredInput.Touch
		local inset = if touch or shade.AbsoluteSize.X < 900
			then Enum.ScreenInsets.DeviceSafeInsets
			else Enum.ScreenInsets.CoreUISafeInsets
		if gui.ScreenInsets ~= inset then
			gui.ScreenInsets = inset
		end
		local size = shade.AbsoluteSize
		local scale = math.min(size.X / (Materials.width + 32), size.Y / (Materials.height + 30))
		compact = scale < 0.70 or (touch and scale < 1.25)
		local width = if compact then Materials.smallWidth else Materials.width
		local height = if compact then Materials.smallHeight else Materials.height
		split.Size = UDim2.fromOffset(width, height)
		if compact then
			splitScale.Scale = math.max(0.01, math.min((size.X - 8) / width, (size.Y - 8) / height))
			return
		end
		splitScale.Scale =
			math.min(shade.AbsoluteSize.X / (Materials.width + 32), shade.AbsoluteSize.Y / (Materials.height + 30))
	end

	local filters = Filter.new()
	local menu = ""
	local scroll = { y = 0 } -- chỗ đang cuộn của danh sách hàng
	local selected, amount = 1, 1
	local activeId: string? = nil
	local close = function() end
	local function render(view: any)
		current = view
		surface:ClearAllChildren()
		Materials.render(
			surface,
			view,
			selected,
			amount,
			filters,
			compact,
			menu,
			scroll,
			close,
			request,
			function(index: number, quantity: number, nextMenu: string?)
				menu = nextMenu or ""
				selected = index
				amount = quantity
				render(view)
			end
		)
	end
	local function layout()
		local old = compact
		resize()
		if current and old ~= compact then
			menu = ""
			render(current)
		end
	end
	shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	Input:GetPropertyChangedSignal("PreferredInput"):Connect(layout)
	return {
		onClose = function(fn)
			close = fn
		end,
		hide = function()
			gui.Enabled = false
			activeId = nil
			current = nil

			surface:ClearAllChildren()
		end,
		show = function(view)
			if activeId ~= view.id then
				filters = Filter.new()
				menu = ""
				scroll.y = 0
				selected = 1
			end
			activeId = view.id
			amount = 1
			selected = math.clamp(selected, 1, math.max(1, #view.rows))

			gui.Enabled = true
			resize()
			render(view)
		end,
	}
end
return Screen
