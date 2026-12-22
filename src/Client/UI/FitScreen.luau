--!strict
-- Giữ một bảng nằm trọn trong màn (chạy thử điện thoại 22/12: bảng thang máy cao 600, bảng gói khởi đầu cao 460,
-- màn điện thoại chỉ còn khoảng 330 dưới thanh của Roblox, nút Đóng nằm ngoài màn).
--   * height(panel, gui, kitScale, wanted, margin): bảng có danh sách cuộn được thì đổi chiều cao bảng, chữ giữ cỡ.
--   * shrink(panel, gui, margin): bảng nội dung cố định thì thu nhỏ cả bảng (UIScale riêng) khi cao hơn màn.

local Workspace = game:GetService("Workspace")

local FitScreen = {}

local function watch(gui: ScreenGui, update: () -> ())
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	local function hook()
		local camera = Workspace.CurrentCamera
		if camera then
			camera:GetPropertyChangedSignal("ViewportSize"):Connect(update)
		end
	end
	hook()
	Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hook)
	task.defer(update)
end

-- Chiều cao bảng = nhỏ hơn giữa `wanted` và chỗ còn trong màn (tính ở tỉ lệ của bộ khung `kitScale`).
function FitScreen.height(panel: GuiObject, gui: ScreenGui, kitScale: UIScale, wanted: number, margin: number)
	local function update()
		local scale = math.max(kitScale.Scale, 0.01)
		local room = gui.AbsoluteSize.Y / scale - margin * 2
		local height = if room > 0 then math.min(wanted, room) else wanted
		panel.Size = UDim2.new(panel.Size.X.Scale, panel.Size.X.Offset, 0, height)
	end
	kitScale:GetPropertyChangedSignal("Scale"):Connect(update)
	watch(gui, update)
end

-- Thu nhỏ cả bảng khi bảng cao hơn chỗ còn trong màn.
function FitScreen.shrink(panel: GuiObject, gui: ScreenGui, margin: number)
	local own = Instance.new("UIScale")
	own.Name = "FitScale"
	own.Parent = panel
	local function update()
		local current = math.max(own.Scale, 0.01)
		local natural = panel.AbsoluteSize.Y / current
		local room = gui.AbsoluteSize.Y - margin * 2
		own.Scale = if natural > 0 and room > 0 then math.min(1, room / natural) else 1
	end
	panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		task.defer(update)
	end)
	watch(gui, update)
end

return FitScreen
