--!strict
-- Vòng chọn dùng chung. Chỉ ngón bắt đầu trên nút được phép chọn. Không phát hành động trong bản thử.
local UIS = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage").Shared
local Text = require(Shared.Util.Text)
local C = require(Shared.Config.Touch).hold
local M = require(Shared.Systems.MobileHud)
local Surface = require(script.Parent.Surface)
local Art = require(script.Parent.Parent.DevCollectibleIcons)
local Picker = {}
export type Choice = {
	title: string,
	detail: string,
	number: string?,
	count: string,
	view: any?,
	active: boolean?,
	choose: (() -> ())?,
}
local white = Color3.new(1, 1, 1)
local gold = Color3.fromHex("FFCA68")
local function box(
	parent: Instance,
	name: string,
	x: number,
	y: number,
	w: number,
	h: number,
	color: Color3,
	round: boolean?
): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color
	if round then
		Instance.new("UICorner", f).CornerRadius = UDim.new(0.5, 0)
	end
	f.Parent = parent
	return f
end
local function label(
	parent: Instance,
	x: number,
	y: number,
	w: number,
	h: number,
	value: string,
	size: number
): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = "Caption"
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromOffset(x, y)
	l.Size = UDim2.fromOffset(w, h)
	l.BackgroundTransparency = 1
	l.TextColor3 = white
	l.Font = Enum.Font.BuilderSansBold
	l.Text = value
	l.TextScaled = true
	l.TextWrapped = true
	Instance.new("UITextSizeConstraint", l).MaxTextSize = size
	l.Parent = parent
	return l
end
function Picker.draw(parent: Instance, id: string, b: M.Board, a: M.Button, items: { Choice })
	local cx, cy, r = M.wheel(b, a)
	local n = #items
	local ring = box(parent, "Wheel_" .. id, cx, cy, 2 * r, 2 * r, Color3.fromHex("202D3D"), true)
	ring.ZIndex = 85
	local rim = Instance.new("UIStroke")
	rim.Parent = ring
	rim.Thickness = 2
	rim.Color = Color3.fromHex("101A29")
	-- Một khoanh xoay chung giúp giới hạn số phần tử phải tạo khi mở.
	local highlight = box(ring, "Highlight", r, r, r * 2, r * 2, white)
	highlight.BackgroundTransparency = 1
	highlight.Visible = false
	local slices = math.ceil(120 / math.max(1, n))
	for j = 1, slices do
		local angle = ((j - 0.5) / slices - 0.5) * 2 * math.pi / math.max(1, n)
		for _, edge in { false, true } do
			local dist = if edge then r - 3 else r * 0.695
			local f = box(
				highlight,
				"Fill",
				r + math.sin(angle) * dist,
				r - math.cos(angle) * dist,
				5.6,
				if edge then 5 else r * 0.55,
				if edge then gold else Color3.fromHex("505C65")
			)
			f.Rotation = math.deg(angle)
		end
	end
	local titles = {}
	local function ray(angle: number, dist: number, width: number, length: number, color: Color3)
		local f = box(ring, "Ray", r + math.sin(angle) * dist, r - math.cos(angle) * dist, width, length, color)
		f.Rotation = math.deg(angle)
		return f
	end
	for i, v in items do
		local theta = 2 * math.pi * (i - 1) / n
		local x = r + math.sin(theta) * r * 0.70
		local y = r - math.cos(theta) * r * 0.70

		if n > 1 then
			ray(theta - math.pi / n, r * 0.69, 1, r * 0.60, Color3.fromHex("566577"))
		end

		if v.active then
			ray(theta, r * 0.43, 19, 3, Color3.fromHex("89EFCE"))
		end
		if v.view and (v.view.atlasArt or v.view.image) then
			local image = Instance.new("ImageLabel")
			image.Name = "Item"
			image.BackgroundTransparency = 1
			image.AnchorPoint = Vector2.new(0.5, 0.5)
			image.Position = UDim2.fromOffset(x, y - 5)
			image.Size = UDim2.fromOffset(26, 24)
			image.ScaleType = Enum.ScaleType.Fit
			image.Parent = ring
			if v.view.atlasArt then
				Art.display(image, v.view.atlasArt)
			else
				image.Image = v.view.image
			end
		else
			titles[i] = label(ring, x, y - 6, 42, 19, v.number or Text.number(i), 17)
		end
		label(ring, x, y + 10, 40, 12, v.count, 11)
	end
	local center = box(ring, "Hub", r, r, r * 0.81, r * 0.81, Color3.fromHex("101C2A"), true)
	local stroke = Instance.new("UIStroke")
	stroke.Parent = center
	stroke.Color = Color3.fromHex("576479")
	local title = label(ring, r, r - 6, 62, 29, "", 13)
	title.TextColor3 = gold
	local detail = label(ring, r, r + 15, 58, 13, "", 11)
	local selected: number? = nil
	local function selectAt(i: number?)
		if selected then
			highlight.Visible = false
			if titles[selected] then
				titles[selected].TextColor3 = white
			end
		end
		selected = i
		if i then
			highlight.Rotation = 360 * (i - 1) / n
			highlight.Visible = true
			if titles[i] then
				titles[i].TextColor3 = gold
			end
		end
		title.Text = if i
			then items[i].title
			else Text.get(
				if n == 0 then "mobilehud.empty" elseif id == "quick" then "mobilehud.quick" else "mobilehud.ammo"
			)
		detail.Text = if i then items[i].detail else Text.get("mobilehud.cancel")
	end
	selectAt(nil)
	return ring,
		function(pos: Vector2, travel: number): Choice?
			local delta = pos - ring.AbsolutePosition - ring.AbsoluteSize / 2
			local i = if travel < C.dragPixels then nil else M.sector(delta.X, delta.Y, ring.AbsoluteSize.X / 2, n)
			if i ~= selected then
				selectAt(i)
			end
			return if i then items[i] else nil
		end
end
local providers: { [string]: () -> { Choice } } = {}
function Picker.provide(id: string, fn: () -> { Choice })
	providers[id] = fn
end
function Picker.bind(
	gui: ScreenGui,
	buttons: { [string]: GuiButton },
	state: () -> M.Layout,
	tap: (string) -> (),
	visibility: (boolean) -> (),
	preview: boolean,
	enabled: (() -> boolean)?
)
	local owner: InputObject? = nil
	local start = Vector2.zero
	local id = ""
	local wheel: Frame? = nil
	local hover: ((Vector2, number) -> Choice?)? = nil
	local links: { RBXScriptConnection } = {}
	local function cancel()
		owner = nil
		if wheel then
			wheel:Destroy()
			wheel = nil
			hover = nil
			visibility(false)
		end
	end
	local function show()
		if wheel or not owner then
			return
		end
		local b = Surface.layout()
		local options = if providers[id] then providers[id]() else {}
		if preview and #options == 0 then
			for i = 1, 3 do
				table.insert(options, {
					title = Text.get(
						if id == "quick" then "mobilehud.slot" else "mobilehud.tier",
						{ n = Text.number(i) }
					),
					detail = Text.get("mobilehud.try"),
					number = Text.number(i),
					count = "–",
				})
			end
		end
		wheel, hover = Picker.draw(gui, id, b, state()[id], options)
		visibility(true)
	end
	for k, button in buttons do
		table.insert(
			links,
			Surface.began(button, function(input)
				if
					(enabled and not enabled())
					or owner
					or not gui.Enabled
					or not (
						input.UserInputType == Enum.UserInputType.Touch
						or (preview and input.UserInputType == Enum.UserInputType.MouseButton1)
					)
				then
					return
				end
				owner = input
				id = k
				start = Vector2.new(input.Position.X, input.Position.Y)
				task.delay(C.seconds, function()
					if owner == input then
						show()
					end
				end)
			end)
		)
	end
	local function move(input: InputObject): Choice?
		local pos = Vector2.new(input.Position.X, input.Position.Y)
		local travel = (pos - start).Magnitude
		if travel >= C.dragPixels then
			show()
		end
		return if hover then hover(pos, travel) else nil
	end
	table.insert(
		links,
		UIS.InputChanged:Connect(function(input: InputObject)
			if
				owner
				and (
					owner == input
					or (
						owner.UserInputType == Enum.UserInputType.MouseButton1
						and input.UserInputType == Enum.UserInputType.MouseMovement
					)
				)
			then
				move(input)
			end
		end)
	)
	table.insert(
		links,
		UIS.InputEnded:Connect(function(input)
			if input ~= owner then
				return
			end
			if input.UserInputState == Enum.UserInputState.Cancel or not gui.Enabled then
				cancel()
				return
			end
			local choice = move(input)
			local opened = wheel ~= nil
			cancel()
			if not opened then
				tap(id)
			elseif not preview and choice and choice.choose then
				choice.choose()
			end
		end)
	)
	table.insert(links, UIS.WindowFocusReleased:Connect(cancel))
	table.insert(links, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(cancel))
	gui.Destroying:Once(function()
		cancel()
		for _, link in links do
			link:Disconnect()
		end
	end)
	return cancel
end
return Picker
