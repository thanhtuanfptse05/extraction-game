--!strict
-- Ô chữ phím nhỏ (nền trắng, viền 2 màu viền, bo 5) cạnh nút: X trên nút hủy, M trên nút đóng bản đồ và dưới bản đồ
-- nhỏ (bản vẽ GĐ1.6-9e, 9f). Chữ theo bàn phím người chơi (UI/KeyLabel); chỉ hiện khi chơi bằng bàn phím.

local InputMode = require(script.Parent.InputMode)
local KeyLabel = require(script.Parent.KeyLabel)
local Label = require(script.Parent.Kit.Label)
local Tokens = require(script.Parent.Kit.Tokens)

local OUTLINE = Color3.fromHex(Tokens.color.outline)
local KEY_TEXT = Color3.fromHex(Tokens.color.frameText)

-- `keyName`: tên phím trong Enum.KeyCode, ví dụ "X". Trả về khung để bên gọi đặt chỗ (AnchorPoint, Position).
return function(keyName: string, parent: Instance): Frame
	local chip = Instance.new("Frame")
	chip.Name = "KeyChip"
	chip.Size = UDim2.fromOffset(20, 20)
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.BackgroundColor3 = Color3.new(1, 1, 1)
	chip.BorderSizePixel = 0
	chip.ZIndex = 3
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 5)
	round.Parent = chip
	local rim = Instance.new("UIStroke")
	rim.Color = OUTLINE
	rim.Thickness = 2
	rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rim.Parent = chip
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 5)
	padding.PaddingRight = UDim.new(0, 5)
	padding.Parent = chip
	local label = Label.create({ name = "Key", style = "tiny", bold = true, color = KEY_TEXT, parent = chip })
	label.instance.AnchorPoint = Vector2.new(0, 0.5)
	label.instance.Position = UDim2.fromScale(0, 0.5)
	label.instance.ZIndex = 4
	local function refresh()
		chip.Visible = not InputMode.touchOnly()
		label.setValue(KeyLabel((Enum.KeyCode :: any)[keyName]))
	end
	refresh()
	-- Bảng dựng lại nhiều lần: ô phím bị xóa thì thôi nghe.
	chip.Destroying:Once(InputMode.onChanged(function()
		refresh()
	end))
	chip.Parent = parent
	return chip
end
