--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage").Shared
local Schema = require(Shared.Config.DevSchema)
local Text = require(Shared.Util.Text)

local Bits = require(script.Parent.DevBits)
local ConfigPanel = require(script.Parent.DevConfigPanel)
local MiniInput = require(script.Parent.DevMiniInput)
local UIState = require(script.Parent.UIState)

local Hud = {}

function Hud.create(view: ConfigPanel.View, apply: (Schema.Field, number, number) -> ())
	local gui = Instance.new("ScreenGui")
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.Name = "DevMiniHud"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 20
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local panel = Instance.new("Frame")
	panel.AnchorPoint = Vector2.new(1, 0)
	panel.Position = UDim2.new(1, -12, 0, 138)
	panel.Size = UDim2.fromOffset(220, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.BackgroundColor3 = Color3.fromRGB(18, 26, 29)
	panel.BackgroundTransparency = 0.25
	panel.Parent = gui
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 4)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = panel

	local function label(parent: Instance, order: number, tall: number): TextLabel
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.TextColor3 = Color3.fromRGB(240, 242, 237)
		l.TextWrapped = true
		l.TextSize = 13
		l.Font = Enum.Font.BuilderSansBold
		l.LayoutOrder = order
		l.Size = UDim2.new(1, 0, 0, tall)
		l.Parent = parent
		return l
	end

	local heading = label(panel, 0, 30)
	local telemetry = label(gui, 0, 40)
	telemetry.Position = UDim2.new(0, 12, 0.28, 0)
	telemetry.Size = UDim2.fromOffset(200, 40)
	telemetry.BackgroundColor3 = Color3.fromRGB(19, 24, 26)
	telemetry.BackgroundTransparency = 0.25
	local enabled = false
	local damage: number? = nil
	local range: number? = nil
	type Pin = {
		field: Schema.Field,
		row: Frame,
		text: TextLabel,
		track: TextButton,
		fill: Frame,
	}
	local pins: { Pin } = {}
	local drag: { pin: Pin, input: InputObject, draft: number, low: number, high: number, revision: number }? = nil

	local function value(field: Schema.Field): number
		local number = view.diff[field.key]
		return if type(number) == "number" then number else field.base
	end

	local lastRevision = -1
	local lastRecoil = -1
	local lastEditing = false
	local function update()
		panel.Visible = #pins > 0 and not UIState.anyOpen()
		MiniInput.ready = panel.Visible
		lastRevision = view.revision
		lastRecoil = MiniInput.lastRecoil
		lastEditing = MiniInput.editing()
		heading.Text = Text.get("dev.hud_hint", { key = MiniInput.key.Name })
		telemetry.Visible = enabled and not UIState.anyOpen()
		if telemetry.Visible then
			telemetry.Text = Text.get("dev.telemetry_reading", {
				damage = if damage then Text.fixed(damage, 1) else "—",
				distance = if range then Text.fixed(range, 1) else "—",
				recoil = if MiniInput.lastRecoil > 0 then Text.fixed(MiniInput.lastRecoil, 2) else "—",
			})
		end
		for _, pin in pins do
			local current = if drag and drag.pin == pin then drag.draft else value(pin.field)
			pin.text.Text = Text.get(pin.field.label)
				.. " · "
				.. Text.fixed(current, 3)
				.. " · "
				.. Text.get(if pin.field.mode == "Live" then "dev.hud_live" else "dev.hud_spawn")
			pin.fill.Size = UDim2.fromScale(
				if drag and drag.pin == pin
					then math.clamp((drag.draft - drag.low) / math.max(drag.high - drag.low, pin.field.step), 0, 1)
					else 0.5,
				1
			)
			pin.track.AutoButtonColor = lastEditing or UserInputService.TouchEnabled
		end
	end

	local function move(x: number)
		if not drag then
			return
		end
		local field = drag.pin.field
		local track = drag.pin.track
		local ratio = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		drag.draft = math.clamp(
			math.round((drag.low + ratio * (drag.high - drag.low)) / field.step) * field.step,
			field.min,
			field.max
		)
		update()
	end

	local function begin(pin: Pin, pointer: InputObject)
		if drag or not panel.Visible then
			return
		end
		local field = pin.field
		local center = value(field)
		MiniInput.touching = pointer.UserInputType == Enum.UserInputType.Touch
		drag = {
			pin = pin,
			input = pointer,
			draft = center,
			revision = view.revision,
			low = math.max(field.min, center - 10 * field.step),
			high = math.min(field.max, center + 10 * field.step),
		}
		move(pointer.Position.X)
	end

	local function finish(input: InputObject)
		if not drag or input ~= drag.input then
			return
		end
		local finished = drag
		drag = nil
		MiniInput.touching = false
		if
			input.UserInputState ~= Enum.UserInputState.Cancel
			and panel.Visible
			and (input.UserInputType == Enum.UserInputType.Touch or MiniInput.editing())
		then
			apply(finished.pin.field, finished.draft, finished.revision)
		end
		update()
	end

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui
	UserInputService.TouchStarted:Connect(function(input)
		if drag or not panel.Visible then
			return
		end
		local position = input.Position
		local controls = playerGui:GetGuiObjectsAtPosition(position.X, position.Y)
		for _, pin in pins do
			if table.find(controls, pin.track) then
				begin(pin, input)
				return
			end
		end
	end)
	UserInputService.TouchMoved:Connect(function(input: InputObject)
		if drag and drag.input == input then
			move(input.Position.X)
		end
	end)
	UserInputService.TouchEnded:Connect(finish)
	UserInputService.InputChanged:Connect(function(input)
		if
			drag
			and drag.input.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement
		then
			move(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			finish(input)
		end
	end)
	UIState.onChanged(function()
		if UIState.anyOpen() then
			drag = nil
			MiniInput.touching = false
		end
		update()
	end)
	UserInputService.WindowFocusReleased:Connect(function()
		drag = nil
		MiniInput.touching = false
		update()
	end)
	Text.onLanguageChanged(update)
	RunService.RenderStepped:Connect(function()
		if
			(panel.Visible and (lastRevision ~= view.revision or lastEditing ~= MiniInput.editing()))
			or (telemetry.Visible and lastRecoil ~= MiniInput.lastRecoil)
		then
			update()
		end
	end)
	update()

	return {
		toggle = function(field: Schema.Field): string
			for i, pin in pins do
				if pin.field.key == field.key then
					pin.row:Destroy()
					table.remove(pins, i)
					update()
					return "unpinned"
				end
			end
			if #pins >= 3 then
				return "pin_limit"
			end
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 58)
			row.BackgroundTransparency = 1
			row.LayoutOrder = #pins + 1
			row.Parent = panel
			local title = label(row, 0, 25)
			local track = Instance.new("TextButton")
			track.Text = ""
			track.AutoButtonColor = false
			track.Selectable = false
			track.Size = UDim2.new(1, -62, 0, 29)
			track.Position = UDim2.fromOffset(6, 26)
			track.BackgroundColor3 = Color3.fromRGB(53, 66, 68)
			track.Parent = row
			local fill = Instance.new("Frame")
			fill.BackgroundColor3 = Color3.fromRGB(219, 167, 93)
			fill.BorderSizePixel = 0
			fill.Parent = track
			local pin = { field = field, row = row, text = title, track = track, fill = fill }
			table.insert(pins, pin)
			local remove = Bits.chip({
				name = "Unpin",
				key = "dev.unpin",
				height = 29,
				order = 0,
				parent = row,
				onPress = function()
					local index = table.find(pins, pin)
					if index then
						table.remove(pins, index)
						row:Destroy()
						update()
					end
				end,
			})
			remove.instance.Size = UDim2.fromOffset(49, 29)
			remove.instance.Position = UDim2.new(1, -52, 0, 26)
			track.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 and MiniInput.editing() then
					begin(pin, input)
				end
			end)
			update()
			return "pinned"
		end,
		setTelemetry = function(on: boolean)
			enabled = on
			if not on then
				damage, range = nil, nil
			end
			update()
		end,
		hit = function(d: number, r: number)
			damage, range = d, r
			update()
		end,
	}
end

return Hud
