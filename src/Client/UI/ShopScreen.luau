--!strict
-- All vendors share the same shell. The server owns rows, wallet, transaction and tray.
local Materials = require(script.Parent.MaterialsShop)
local T = require(script.Parent.UITheme)
local Filter = require(game:GetService("ReplicatedStorage").Shared.Util.ShopFilter)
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

	local function resize()
		splitScale.Scale =
			math.min(shade.AbsoluteSize.X / (Materials.width + 32), shade.AbsoluteSize.Y / (Materials.height + 30))
	end
	shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	local filters = Filter.new()
	local menu = ""
	local selected, amount = 1, 1
	local activeId: string? = nil
	local close = function() end
	local function render(view: any)
		surface:ClearAllChildren()
		Materials.render(
			surface,
			view,
			selected,
			amount,
			filters,
			menu,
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
	return {
		onClose = function(fn)
			close = fn
		end,
		hide = function()
			gui.Enabled = false
			activeId = nil

			surface:ClearAllChildren()
		end,
		show = function(view)
			if activeId ~= view.id then
				filters = Filter.new()
				menu = ""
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
