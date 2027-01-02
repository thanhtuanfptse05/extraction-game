--!strict
-- Một lớp chung trong CoreUISafeInsets, cùng hình học khi chơi và chỉnh.
local Shared = game:GetService("ReplicatedStorage").Shared
local M = require(Shared.Systems.MobileHud)
local Space = require(script.Parent.Space)
local Surface = {}
type Entry = { id: string, root: CanvasGroup, face: GuiObject, draw: ((number, number, number, number) -> ())? }
local entries: { [string]: Entry } = {}
local screen: ScreenGui? = nil
local board = M.board(750, 325)
local state = board.defaults
local factor = 1
local profiles: { M.Profile } = {}
local wheel = false
local questProgress = ""
function Surface.setQuestProgress(value: string)
	questProgress = value
	local e = entries.quest
	if e then
		e.face:SetAttribute("Progress", value)
	end
end
function Surface.questProgress(): string
	return questProgress
end
local function apply(entry: Entry)
	local k = entry.id
	local a = state[k]
	local p = M.box(board, k, a)
	local v = board.base[k]
	local z = a.size / 100
	local root = entry.root
	root.Position = UDim2.fromOffset(p.x, p.y)
	root.Size = UDim2.fromOffset(p.w, p.h)
	root.GroupTransparency = a.fade / 100
	local w = math.round(v[5] * z)
	local h = math.round((v[6] or v[5]) * z)
	entry.face.Size = UDim2.fromOffset(w, h)
	if entry.draw then
		entry.draw(w, h, p.w, p.h)
	end
end
local function update()
	state = M.saved(board, profiles)
	for _, entry in entries do
		apply(entry)
	end
end
function Surface.configure(gui: ScreenGui, scale: UIScale)
	screen = gui
	for _, e in entries do
		e.root.Parent = gui
	end
	local size = gui.AbsoluteSize
	if size.X < 1 or size.Y < 1 then
		return
	end
	factor = M.scale(size.X, size.Y)
	scale.Scale = factor
	local w, h = math.round(size.X / factor), math.round(size.Y / factor)
	if board.w ~= w or board.h ~= h then
		board = M.board(w, h)
	end
	local bar = board.reserved.hp
	local left = gui.AbsolutePosition.X + (bar.x - bar.w / 2) * factor
	Space.set(
		if gui.Enabled or game:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Touch
			then { left = left, right = left + bar.w * factor, width = bar.w * factor }
			else nil
	)
	update()
end
function Surface.setProfiles(list: { M.Profile })
	profiles = list
	update()
end
function Surface.layout()
	return board, state, factor
end
function Surface.bind(
	id: string,
	face: GuiObject,
	draw: ((number, number, number, number) -> ())?,
	key: string?
): CanvasGroup
	local name = key or id
	local old = entries[name]
	if old then
		old.root:Destroy()
	end
	local group = Instance.new("CanvasGroup")
	group.Name = "Pad_" .. name
	group.AnchorPoint = Vector2.new(0.5, 0.5)
	group.BackgroundTransparency = 1
	group.BorderSizePixel = 0
	group.Parent = screen
	face.AnchorPoint = Vector2.new(0.5, 0.5)
	face.Position = UDim2.fromScale(0.5, 0.5)
	face.Parent = group
	local e = { id = id, root = group, face = face, draw = draw }
	entries[name] = e
	group.Destroying:Connect(function()
		if entries[name] == e then
			entries[name] = nil
		end
	end)
	apply(e)
	return group
end
function Surface.preview(id: string, parent: Instance): CanvasGroup?
	local e = entries[id]
	if not e then
		return nil
	end
	local clone = e.root:Clone()
	clone.Visible = true
	clone.Interactable = false
	local f = clone:FindFirstChild(e.face.Name)
	if f and f:IsA("GuiObject") then
		f.Visible = true
	end
	clone.Parent = parent
	return clone
end
function Surface.setWheel(open: boolean)
	wheel = open
	for name, e in entries do
		e.root.Visible = not open
			or name == "stick"
			or name == "sprintLock"
			or name == "gun1"
			or name == "gun2"
			or name == "knife"
	end
end
function Surface.inWheel()
	return wheel
end
function Surface.hit(parent: GuiObject): TextButton
	local button = Instance.new("TextButton")
	button.Name = "TouchArea"
	button.Text = ""
	button.BackgroundTransparency = 1
	button.AutoButtonColor = false
	button.Selectable = false
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Position = UDim2.fromScale(0.5, 0.5)
	button.Size = UDim2.fromScale(1, 1)
	button.ZIndex = 20
	button.Parent = parent
	return button
end
-- GuiObject.InputBegan còn phát khi ngón đã rê qua nút. Chỉ nhận đúng điểm đặt ngón ban đầu.
function Surface.began(target: GuiObject, callback: (InputObject) -> ()): RBXScriptConnection
	local connection = game:GetService("UserInputService").InputBegan:Connect(function(input: InputObject)
		if
			input.UserInputType ~= Enum.UserInputType.Touch
			and input.UserInputType ~= Enum.UserInputType.MouseButton1
		then
			return
		end
		local pos = input.Position
		local offset = Vector2.new(pos.X, pos.Y) - target.AbsolutePosition
		if offset.X < 0 or offset.Y < 0 or offset.X >= target.AbsoluteSize.X or offset.Y >= target.AbsoluteSize.Y then
			return
		end
		local pg = target:FindFirstAncestorOfClass("PlayerGui")
		if not pg then
			return
		end
		for _, obj in pg:GetGuiObjectsAtPosition(pos.X, pos.Y) do
			if obj == target then
				callback(input)
				return
			end
			if obj.Active and not obj:IsDescendantOf(target) then
				return
			end
		end
	end)
	target.Destroying:Once(function()
		connection:Disconnect()
	end)
	return connection
end
return Surface
