--!strict
-- Bảng điều khiển ở bãi xe (phiếu GĐ3.2, GĐ3.3, GĐ3.4; bản vẽ GĐ3.1-1a PC, 1b điện thoại; thay bảng "Vào trận" một
-- nút của GĐ2). Đi một mình hay tổ đội đều dùng bảng này (D-013).
--   * PC: ba cột 300 | còn lại | 340: Bản đồ; Mức độ, Chế độ, Điều kiện vào trận, khung đỏ khi thiếu; Tổ đội và nút
--     Vào trận ở đáy. Bảng rộng 1120.
--   * Điện thoại (máy chỉ cảm ứng): hai cột bằng nhau, bảng rộng 756: trái Bản đồ, Mức độ, Chế độ; phải Điều kiện
--     (khung đỏ thay chỗ khi thiếu), Tổ đội, nút. Nút Rời tổ đội nằm trên đầu khung Tổ đội.
--   * Nội dung tính ở Util/SquadPanel (logic thuần, có test); ở đây chỉ vẽ và nối nút. Chữ đã dịch sẵn, tên người
--     không dịch. ScreenGui tắt AutoLocalize.
--   * Phím (PC): F bấm nút lớn (Vào trận hay Sẵn sàng); Esc mở menu Roblox nên bảng đóng như bấm ✕.
--   * Chữ dài (tiếng Đức...) xuống dòng: mọi dòng chữ dài đặt wrap, khung cao theo chữ.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SquadPanel = require(ReplicatedStorage.Shared.Util.SquadPanel)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local InputMode = require(script.Parent.InputMode)
local Panel = require(script.Parent.Kit.Panel)
local RedButton = require(script.Parent.RedButton)
local Scale = require(script.Parent.Kit.Scale)
local SquadBits = require(script.Parent.SquadBits)
local Tokens = require(script.Parent.Kit.Tokens)

local ACTION = "GameRaidPanel"

export type Handlers = {
	pick: (Types.RaidPick) -> (),
	ready: (boolean) -> (),
	enter: () -> (),
	invite: () -> (),
	giveLead: (number) -> (),
	leave: () -> (),
	closed: () -> (),
}

export type RaidPanel = {
	open: (handlers: Handlers) -> (),
	close: () -> (),
	isOpen: () -> boolean,
	-- Vẽ lại theo nội dung mới (Util/SquadPanel.build). `pick` là lựa chọn hiện tại để tính lựa chọn mới khi bấm.
	render: (model: SquadPanel.Model, pick: Types.RaidPick, catalog: any) -> (),
	-- Khung ngoài của bảng (danh sách mời đặt cạnh đó).
	frame: () -> Frame,
}

-- Số theo bản vẽ (docs/design/GD3/nguon/gd3.html: .cp, .cp.pho và các mảnh bên trong).
type Dims = {
	width: number,
	padTop: number,
	padX: number,
	padBottom: number,
	title: number,
	sub: number,
	close: number,
	headGap: number,
	gridGap: number,
	colGap: number,
	left: number?, -- cột trái cố định (PC)
	right: number?, -- cột phải cố định (PC)
	secPadX: number,
	secPadY: number,
	secRadius: number,
	h3: number,
	h3Gap: number,
	mapPad: number,
	mapGap: number,
	mapStroke: number,
	mapRadius: number,
	thumbW: number,
	thumbH: number,
	mapName: number,
	mapNote: number,
	tag: number,
	tagH: number,
	segH: number,
	segStroke: number,
	segRadius: number,
	segText: number,
	segSmall: number,
	note: number,
	rule: number,
	rulePad: number,
	dot: number,
	memberPadX: number,
	memberPadY: number,
	memberStroke: number,
	memberMin: number,
	memberRadius: number,
	avatar: number,
	memberName: number,
	role: number,
	pillH: number,
	pillText: number,
	sbtnH: number,
	sbtnText: number,
	footGap: number,
	footLine: number,
	footH: number,
	footText: number,
}

local PC: Dims = {
	width = 1120,
	padTop = 16,
	padX = 18,
	padBottom = 18,
	title = 24,
	sub = 14,
	close = 36,
	headGap = 12,
	gridGap = 16,
	colGap = 12,
	left = 300,
	right = 340,
	secPadX = 12,
	secPadY = 10,
	secRadius = 12,
	h3 = 13,
	h3Gap = 8,
	mapPad = 8,
	mapGap = 10,
	mapStroke = 3,
	mapRadius = 12,
	thumbW = 76,
	thumbH = 54,
	mapName = 16,
	mapNote = 12,
	tag = 11,
	tagH = 20,
	segH = 40,
	segStroke = 3,
	segRadius = 10,
	segText = 15,
	segSmall = 11,
	note = 12,
	rule = 13,
	rulePad = 5,
	dot = 18,
	memberPadX = 8,
	memberPadY = 7,
	memberStroke = 3,
	memberMin = 44,
	memberRadius = 12,
	avatar = 30,
	memberName = 15,
	role = 11,
	pillH = 22,
	pillText = 11,
	sbtnH = 28,
	sbtnText = 12,
	footGap = 8,
	footLine = 13,
	footH = 52,
	footText = 21,
}

local PHONE: Dims = {
	width = 756,
	padTop = 8,
	padX = 10,
	padBottom = 10,
	title = 16,
	sub = 11,
	close = 32,
	headGap = 6,
	gridGap = 8,
	colGap = 6,
	left = nil,
	right = nil,
	secPadX = 8,
	secPadY = 5,
	secRadius = 9,
	h3 = 10,
	h3Gap = 4,
	mapPad = 5,
	mapGap = 8,
	mapStroke = 2,
	mapRadius = 9,
	thumbW = 44,
	thumbH = 30,
	mapName = 13,
	mapNote = 10,
	tag = 10,
	tagH = 18,
	segH = 30,
	segStroke = 2,
	segRadius = 8,
	segText = 12,
	segSmall = 9,
	note = 10,
	rule = 11,
	rulePad = 3,
	dot = 14,
	memberPadX = 6,
	memberPadY = 3,
	memberStroke = 2,
	memberMin = 36,
	memberRadius = 9,
	avatar = 24,
	memberName = 12,
	role = 9,
	pillH = 18,
	pillText = 9,
	sbtnH = 30,
	sbtnText = 11,
	footGap = 4,
	footLine = 11,
	footH = 44,
	footText = 17,
}

local LINE = Color3.fromHex(Tokens.color.frameLine)
local LINE_T = Tokens.color.frameLineTransparency

local RaidPanel = {}

function RaidPanel.create(): RaidPanel
	local gui = Instance.new("ScreenGui")
	gui.Name = "RaidPanel"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	-- Vùng an toàn: không nằm dưới thanh trên và các nút của Roblox (chạy thử 23/12: nút ✕ trên điện thoại nằm trong
	-- dải thanh Roblox, không bấm được). Đặt sau IgnoreGuiInset vì IgnoreGuiInset đổi luôn ScreenInsets.
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 20
	gui.Enabled = false
	Scale.attach(gui)

	local root = Instance.new("Frame")
	root.Name = "ControlPanel"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.BackgroundTransparency = 1
	root.AutomaticSize = Enum.AutomaticSize.Y
	root.Active = true
	root.Parent = gui
	-- Bảng cao hơn màn (điện thoại, chữ dịch dài) thì thu nhỏ cho vừa, nút lớn luôn trong màn (chạy thử 23/12, P1).
	SquadBits.fitToScreen(gui, root, 6)

	local handlers: Handlers? = nil
	local current: SquadPanel.Model? = nil
	local currentPick: Types.RaidPick? = nil
	local currentCatalog: any = nil
	local body: Frame? = nil

	local function close()
		if not gui.Enabled then
			return
		end
		gui.Enabled = false
		ContextActionService:UnbindAction(ACTION)
		local h = handlers
		handlers = nil
		if h then
			h.closed()
		end
	end

	local function pressMain()
		local h, model = handlers, current
		if h == nil or model == nil or not model.footer.enabled then
			return
		end
		if model.footer.button == "enter" then
			h.enter()
		else
			h.ready(model.footer.button == "ready")
		end
	end

	-- Khung một mục (.sec): nền trắng 55%, viền 2 màu viền 35%, tiêu đề chữ hoa nhỏ.
	local function section(
		d: Dims,
		parent: Instance,
		order: number,
		title: string,
		red: boolean?,
		extra: ((header: Frame) -> ())?
	): Frame
		local sec = SquadBits.box({
			name = "Section",
			parent = parent,
			order = order,
			color = if red then SquadBits.RED_BG else SquadBits.WHITE,
			transparency = if red then 0 else 0.45,
			stroke = if red then SquadBits.RED else SquadBits.OUTLINE,
			strokeWidth = 2,
			strokeTransparency = if red then 0 else 0.65,
			radius = d.secRadius,
			padX = d.secPadX,
			padY = d.secPadY,
			list = "v",
			gap = d.h3Gap,
		})
		local header = SquadBits.box({ name = "Header", parent = sec, order = 0, list = "h", gap = 6 })
		local list = header:FindFirstChildOfClass("UIListLayout") :: UIListLayout
		list.HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween
		SquadBits.text({
			name = "Title",
			text = title, -- không viết hoa: string.upper làm hỏng chữ có dấu (chạy thử 23/12)
			px = d.h3,
			weight = 800,
			color = if red then SquadBits.RED else SquadBits.DIM,
			order = 1,
			parent = header,
		})
		if extra then
			extra(header)
		end
		return sec
	end

	-- Ô chọn (.seg > span): on nền trắng có bóng, off nền tối 10%, dis mờ nét đứt.
	local function segment(
		d: Dims,
		parent: Instance,
		order: number,
		text: string,
		state: SquadPanel.Choice,
		soon: string?,
		clickable: boolean,
		onClick: () -> ()
	)
		local cell = Instance.new("TextButton")
		cell.Name = "Choice"
		cell.Text = ""
		cell.AutoButtonColor = false
		cell.LayoutOrder = order
		cell.Size = UDim2.fromOffset(0, d.segH)
		cell.BorderSizePixel = 0
		cell.BackgroundColor3 = if state == "on" then SquadBits.WHITE else Color3.new(0, 0, 0)
		cell.BackgroundTransparency = if state == "on" then 0 elseif state == "off" then 0.9 else 0.95
		cell.Interactable = clickable and state == "off"
		local flex = Instance.new("UIFlexItem")
		flex.FlexMode = Enum.UIFlexMode.Fill
		flex.Parent = cell
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, d.segRadius)
		corner.Parent = cell
		if state == "dis" then
			SquadBits.dashed(cell, SquadBits.OUTLINE, d.segStroke, 0.5)
		else
			local rim = Instance.new("UIStroke")
			rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner
			rim.Color = SquadBits.OUTLINE
			rim.Thickness = d.segStroke
			rim.Parent = cell
		end
		if state == "on" then
			local shadow = Instance.new("Frame")
			shadow.Name = "Shadow"
			shadow.BackgroundColor3 = SquadBits.OUTLINE
			shadow.BorderSizePixel = 0
			shadow.Size = UDim2.fromScale(1, 1)
			shadow.Position = UDim2.fromOffset(0, 3)
			shadow.ZIndex = 0
			local shadowCorner = Instance.new("UICorner")
			shadowCorner.CornerRadius = UDim.new(0, d.segRadius)
			shadowCorner.Parent = shadow
			shadow.Parent = cell
		end
		local row = SquadBits.box({ name = "Row", parent = cell, list = "h", gap = 6, padX = 8 })
		row.Size = UDim2.fromScale(1, 1)
		row.AutomaticSize = Enum.AutomaticSize.None
		local rowList = row:FindFirstChildOfClass("UIListLayout") :: UIListLayout
		rowList.HorizontalAlignment = Enum.HorizontalAlignment.Center
		local dim = state ~= "on"
		local label = SquadBits.text({
			name = "Label",
			text = text,
			px = d.segText,
			weight = 800,
			color = if dim then SquadBits.DIM else SquadBits.TEXT,
			order = 1,
			parent = row,
		})
		if state == "dis" then
			label.TextTransparency = 0.5
		end
		if soon then
			local lock = SquadBits.lock(row, math.floor(d.segText * 0.9 + 0.5), SquadBits.DIM, 0)
			for _, piece in lock:GetDescendants() do
				if piece:IsA("Frame") and piece.Name == "Body" then
					piece.BackgroundTransparency = 0.5
				elseif piece:IsA("UIStroke") then
					piece.Transparency = 0.5
				end
			end
			local small = SquadBits.text({
				name = "Soon",
				text = soon,
				px = d.segSmall,
				weight = 700,
				color = SquadBits.DIM,
				order = 2,
				parent = row,
			})
			small.TextTransparency = 0.5
		end
		cell.Activated:Connect(onClick)
		cell.Parent = parent
	end

	-- Ảnh nhỏ của map (bản vẽ: hình vẽ tay đơn giản; map đầu tiên đồi xanh, map thử khối xám). TẠM tới khi có ảnh map.
	local function thumb(d: Dims, parent: Instance, id: string)
		local frame = SquadBits.box({
			name = "Thumb",
			parent = parent,
			order = 1,
			color = Color3.fromHex(if id == "test" then "#D9DDE6" else "#BFE3A6"),
			stroke = SquadBits.OUTLINE,
			strokeWidth = 2,
			radius = 8,
			width = UDim.new(0, d.thumbW),
			height = d.thumbH,
		})
		frame.ClipsDescendants = true
		local function block(x: number, y: number, w: number, h: number, color: string)
			local part = Instance.new("Frame")
			part.BorderSizePixel = 0
			part.BackgroundColor3 = Color3.fromHex(color)
			part.Position = UDim2.fromScale(x, y)
			part.Size = UDim2.fromScale(w, h)
			part.Parent = frame
		end
		if id == "test" then
			block(0.1, 0.15, 0.26, 0.19, "#9AA3B2")
			block(0.58, 0.48, 0.13, 0.37, "#9AA3B2")
			block(0.18, 0.6, 0.21, 0.22, "#9AA3B2")
		else
			block(0, 0.7, 1, 0.3, "#8FBF7A")
			block(0.39, 0.55, 0.16, 0.15, "#6F7F6A")
		end
	end

	local function mapCard(d: Dims, parent: Instance, order: number, card: SquadPanel.MapCard, clickable: boolean)
		local button = Instance.new("TextButton")
		button.Name = `Map_{card.id}`
		button.Text = ""
		button.AutoButtonColor = false
		button.LayoutOrder = order
		button.BorderSizePixel = 0
		button.BackgroundColor3 = SquadBits.WHITE
		button.Size = UDim2.fromScale(1, 0)
		button.AutomaticSize = Enum.AutomaticSize.Y
		button.Interactable = clickable and card.state == "off"
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, d.mapRadius)
		corner.Parent = button
		local rim = Instance.new("UIStroke")
		rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner
		rim.Color = SquadBits.OUTLINE
		rim.Thickness = d.mapStroke
		rim.Parent = button
		if card.state == "on" then
			-- Viền đỏ ngoài (.mapc.on outline 4).
			local outline = Instance.new("UIStroke")
			outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			outline.BorderStrokePosition = Enum.BorderStrokePosition.Outer
			outline.Color = SquadBits.ACCENT
			outline.Thickness = 4
			outline.Parent = button
		end
		local pad = Instance.new("UIPadding")
		local inset = UDim.new(0, d.mapPad + d.mapStroke)
		pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = inset, inset, inset, inset
		pad.Parent = button
		local list = Instance.new("UIListLayout")
		list.FillDirection = Enum.FillDirection.Horizontal
		list.VerticalAlignment = Enum.VerticalAlignment.Center
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0, d.mapGap)
		list.Parent = button
		thumb(d, button, card.id)
		local info = SquadBits.box({ name = "Info", parent = button, order = 2, list = "v", gap = 3 })
		info.Size = UDim2.fromScale(0, 0)
		info.AutomaticSize = Enum.AutomaticSize.Y
		local flex = Instance.new("UIFlexItem")
		flex.FlexMode = Enum.UIFlexMode.Fill
		flex.Parent = info
		SquadBits.text({ name = "Name", text = card.name, px = d.mapName, weight = 800, wrap = true, parent = info })
		local tags = SquadBits.box({ name = "Tags", parent = info, order = 2, list = "h", gap = 5 })
		local tagsList = tags:FindFirstChildOfClass("UIListLayout") :: UIListLayout
		tagsList.Wraps = true
		if card.tag and card.tagLevel then
			local tag = SquadBits.box({
				name = "Level",
				parent = tags,
				order = 1,
				color = SquadBits.LEVEL[card.tagLevel],
				stroke = SquadBits.OUTLINE,
				strokeWidth = 2,
				radius = math.floor(d.tagH / 2),
				padX = 6,
				list = "h",
				width = UDim.new(0, 0),
				height = d.tagH,
			})
			tag.AutomaticSize = Enum.AutomaticSize.X
			SquadBits.text({
				name = "Text",
				text = card.tag,
				px = d.tag,
				weight = 800,
				color = SquadBits.WHITE,
				parent = tag,
			})
		end
		if card.note then
			SquadBits.text({
				name = "Note",
				text = card.note,
				px = d.mapNote,
				color = SquadBits.DIM,
				order = 2,
				parent = tags,
			})
		end
		button.Activated:Connect(function()
			local h, pick = handlers, currentPick
			if h and pick then
				local nextPick = SquadPanel.pickMap(currentCatalog, pick, card.id)
				if nextPick then
					h.pick(nextPick)
				end
			end
		end)
		button.Parent = parent
	end

	local function ruleRow(
		d: Dims,
		parent: Instance,
		order: number,
		kind: "ok" | "bad" | "none",
		text: string,
		you: string?
	)
		local row =
			SquadBits.box({ name = "Rule", parent = parent, order = order, list = "h", gap = 8, padY = d.rulePad })
		local list = row:FindFirstChildOfClass("UIListLayout") :: UIListLayout
		list.VerticalAlignment = Enum.VerticalAlignment.Top
		if order > 2 then
			-- Vạch ngăn giữa hai dòng (.cr border-top), đứng trước dòng trong cùng danh sách.
			local line = Instance.new("Frame")
			line.Name = "Line"
			line.BorderSizePixel = 0
			line.BackgroundColor3 = LINE
			line.BackgroundTransparency = LINE_T
			line.Size = UDim2.new(1, 0, 0, 1)
			line.LayoutOrder = order - 1
			line.Parent = parent
		end
		local color = if kind == "bad" then SquadBits.RED else SquadBits.TEXT
		SquadBits.dot(row, kind, d.dot, 1)
		local label = SquadBits.text({
			name = "Text",
			text = text,
			px = d.rule,
			color = color,
			wrap = true,
			order = 2,
			parent = row,
		})
		label.Size = UDim2.fromScale(0, 0)
		local flex = Instance.new("UIFlexItem")
		flex.FlexMode = Enum.UIFlexMode.Fill
		flex.Parent = label
		if you then
			SquadBits.text({
				name = "You",
				text = you,
				px = d.rule,
				weight = 800,
				color = color,
				order = 3,
				parent = row,
			})
		end
	end

	local function pill(d: Dims, parent: Instance, kind: SquadPanel.Pill, text: string)
		local colors = {
			ready = { "#C9F2C0", "#1D5A1F" },
			not_ready = { "#E7E9EE", Tokens.color.frameTextDim },
			blocked = { "#FFD0CA", "#A31515" },
			away = { "#E7E9EE", Tokens.color.frameTextDim },
		}
		local pair = colors[kind]
		local box = SquadBits.box({
			name = "Pill",
			parent = parent,
			order = 3,
			color = Color3.fromHex(pair[1]),
			stroke = SquadBits.OUTLINE,
			strokeWidth = 2,
			radius = math.floor(d.pillH / 2),
			padX = 6,
			list = "h",
			gap = 3,
			width = UDim.new(0, 0),
			height = d.pillH,
		})
		box.AutomaticSize = Enum.AutomaticSize.X
		local textColor = Color3.fromHex(pair[2])
		if kind == "ready" then
			local holder = Instance.new("Frame")
			holder.BackgroundTransparency = 1
			holder.Size = UDim2.fromOffset(d.pillText, d.pillText)
			holder.Parent = box
			SquadBits.glyph(holder, "check", d.pillText, textColor)
		end
		SquadBits.text({
			name = "Text",
			text = text,
			px = d.pillText,
			weight = 800,
			color = textColor,
			order = 2,
			parent = box,
		})
	end

	local function memberRow(d: Dims, parent: Instance, order: number, row: SquadPanel.MemberRow, you: string)
		local card = SquadBits.box({
			name = "Member",
			parent = parent,
			order = order,
			color = if row.bad then SquadBits.RED_BG else SquadBits.WHITE,
			stroke = if row.bad then SquadBits.RED else SquadBits.OUTLINE,
			strokeWidth = d.memberStroke,
			radius = d.memberRadius,
			padX = d.memberPadX,
			padY = d.memberPadY,
			list = "h",
			gap = 8,
		})
		local size = Instance.new("UISizeConstraint")
		size.MinSize = Vector2.new(0, d.memberMin)
		size.Parent = card
		SquadBits.avatar(card, row.userId, row.name, d.avatar, 1)
		local info = SquadBits.box({ name = "Info", parent = card, order = 2, list = "v", gap = 1 })
		info.Size = UDim2.fromScale(0, 0)
		local flex = Instance.new("UIFlexItem")
		flex.FlexMode = Enum.UIFlexMode.Fill
		flex.Parent = info
		-- "Khoa_21 (Bạn)": tên người (không dịch) và chữ "(Bạn)" (dịch) là hai nhãn cạnh nhau, không nối chuỗi.
		local line = SquadBits.box({ name = "NameLine", parent = info, order = 1, list = "h", gap = 4 })
		local name = SquadBits.text({
			name = "Name",
			text = row.name,
			px = d.memberName,
			weight = 800,
			order = 1,
			parent = line,
		})
		name.TextTruncate = Enum.TextTruncate.AtEnd
		local nameSize = Instance.new("UIFlexItem")
		nameSize.FlexMode = Enum.UIFlexMode.Shrink
		nameSize.Parent = name
		if row.you then
			SquadBits.text({
				name = "You",
				text = you,
				px = d.memberName,
				color = SquadBits.DIM,
				order = 2,
				parent = line,
			})
		end
		if row.role then
			-- "♛ Trưởng tổ đội" (.rl): vương miện và chữ.
			local roleLine = SquadBits.box({ name = "RoleLine", parent = info, order = 2, list = "h", gap = 3 })
			SquadBits.crown(roleLine, d.role + 2, 1)
			SquadBits.text({
				name = "Role",
				text = row.role,
				px = d.role,
				color = SquadBits.DIM,
				order = 2,
				parent = roleLine,
			})
		end
		if row.pill and row.pillText then
			pill(d, card, row.pill, row.pillText)
		end
	end

	local function emptySlot(d: Dims, parent: Instance, order: number, text: string, invite: string?)
		-- Khung ngoài cao cố định mang viền nét đứt; hàng chữ và nút nằm trong khung con có bố cục. Viền nét đứt không
		-- được nằm chung với UIListLayout: bố cục xếp nó như một phần tử (chạy thử 23/12: ô cao gần hết cột, chữ và nút
		-- lòi ra mép phải bảng).
		local outer = SquadBits.box({
			name = "Empty",
			parent = parent,
			order = order,
			color = SquadBits.WHITE,
			transparency = 0.6,
			radius = d.memberRadius,
			height = math.max(d.memberMin, d.sbtnH + 2 * (d.memberPadY + d.memberStroke)),
		})
		SquadBits.dashed(outer, SquadBits.OUTLINE, d.memberStroke)
		local slot = SquadBits.box({
			name = "Row",
			parent = outer,
			padX = d.memberPadX + d.memberStroke,
			list = "h",
			gap = 8,
		})
		slot.Size = UDim2.fromScale(1, 1)
		slot.AutomaticSize = Enum.AutomaticSize.None
		local list = slot:FindFirstChildOfClass("UIListLayout") :: UIListLayout
		list.HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween
		SquadBits.text({
			name = "Text",
			text = text,
			px = d.memberName,
			color = SquadBits.DIM,
			order = 1,
			parent = slot,
		})
		if invite then
			local button = SquadBits.button({
				name = "Invite",
				text = invite,
				variant = "secondary",
				height = d.sbtnH,
				px = d.sbtnText,
				radius = 9,
				glyph = "plus",
				order = 2,
				parent = slot,
			})
			button.activated:Connect(function()
				local h = handlers
				if h then
					h.invite()
				end
			end)
		end
	end

	local function smallButton(d: Dims, parent: Instance, order: number, text: string, onClick: () -> ())
		local button = SquadBits.button({
			name = "Action",
			text = text,
			variant = "neutral",
			height = if parent:IsA("Frame") and parent.Name == "Header" then d.pillH else d.sbtnH,
			px = if parent:IsA("Frame") and parent.Name == "Header" then d.pillText else d.sbtnText,
			radius = 9,
			order = order,
			parent = parent,
		})
		button.activated:Connect(onClick)
	end

	local function build(model: SquadPanel.Model, t: (string, { [string]: any }?) -> string)
		local old = body
		if old then
			old:Destroy()
		end
		local phone = InputMode.touchOnly()
		local d = if phone then PHONE else PC
		root.Size = UDim2.fromOffset(d.width, 0)

		local made = Instance.new("Frame")
		made.Name = "Body"
		made.Size = UDim2.fromScale(1, 0)
		made.AutomaticSize = Enum.AutomaticSize.Y
		made.ZIndex = 1
		Panel.decorate(made, if phone then 14 else Tokens.size.panelCorner)
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, d.padTop + Tokens.size.stroke)
		pad.PaddingBottom = UDim.new(0, d.padBottom + Tokens.size.stroke)
		pad.PaddingLeft = UDim.new(0, d.padX + Tokens.size.stroke)
		pad.PaddingRight = UDim.new(0, d.padX + Tokens.size.stroke)
		pad.Parent = made
		local list = Instance.new("UIListLayout")
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0, d.headGap)
		list.Parent = made

		-- Đầu bảng: tiêu đề, chữ phụ, nút ✕.
		local head = SquadBits.box({ name = "Head", parent = made, order = 1, list = "h", gap = 12 })
		SquadBits.text({
			name = "Title",
			text = t("squad.panel_title"),
			px = d.title,
			weight = 800,
			order = 1,
			parent = head,
		})
		local sub = SquadBits.text({
			name = "Sub",
			text = t("squad.panel_sub"),
			px = d.sub,
			color = SquadBits.DIM,
			wrap = true,
			order = 2,
			parent = head,
		})
		sub.Size = UDim2.fromScale(0, 0)
		local subFlex = Instance.new("UIFlexItem")
		subFlex.FlexMode = Enum.UIFlexMode.Fill
		subFlex.Parent = sub
		local closeButton = RedButton.create("Close", d.close, nil, head)
		closeButton.instance.LayoutOrder = 3
		closeButton.onClick(close)
		-- Vùng chạm 44 quanh nút ✕ (nút vẽ 32 trên điện thoại, nhỏ hơn nữa khi bảng thu nhỏ).
		local hit = Instance.new("TextButton")
		hit.Name = "CloseHit"
		hit.Text = ""
		hit.BackgroundTransparency = 1
		hit.AnchorPoint = Vector2.new(0.5, 0.5)
		hit.Position = UDim2.fromScale(0.5, 0.5)
		hit.Size = UDim2.fromOffset(math.max(44, d.close + 12), math.max(44, d.close + 12))
		hit.ZIndex = 5
		hit.Activated:Connect(close)
		hit.Parent = closeButton.instance

		-- Lưới cột; các cột cao bằng nhau để nút lớn nằm ở đáy cột phải.
		local grid = SquadBits.box({ name = "Grid", parent = made, order = 2, list = "h", gap = d.gridGap })
		local gridList = grid:FindFirstChildOfClass("UIListLayout") :: UIListLayout
		gridList.VerticalAlignment = Enum.VerticalAlignment.Top
		gridList.ItemLineAlignment = Enum.ItemLineAlignment.Stretch
		local function column(order: number, fixed: number?): Frame
			local col =
				SquadBits.box({ name = `Column{order}`, parent = grid, order = order, list = "v", gap = d.colGap })
			if fixed then
				col.Size = UDim2.fromOffset(fixed, 0)
			else
				col.Size = UDim2.fromScale(0, 0)
				local flex = Instance.new("UIFlexItem")
				flex.FlexMode = Enum.UIFlexMode.Fill
				flex.Parent = col
			end
			return col
		end

		local leader = model.leader
		local function mapsSection(parent: Instance, order: number)
			local sec = section(d, parent, order, t("squad.map"))
			for index, card in model.maps do
				mapCard(d, sec, index, card, leader)
			end
		end
		local function levelSection(parent: Instance, order: number)
			local sec = section(d, parent, order, t("squad.level"))
			local seg = SquadBits.box({ name = "Choices", parent = sec, order = 1, list = "h", gap = 6 })
			for index, cell in model.levels do
				segment(d, seg, index, cell.text, cell.state, nil, leader, function()
					local h, pick = handlers, currentPick
					if h and pick then
						local nextPick = SquadPanel.pickLevel(currentCatalog, pick, cell.level)
						if nextPick then
							h.pick(nextPick)
						end
					end
				end)
			end
			if model.levelNote then
				SquadBits.text({
					name = "Note",
					text = model.levelNote,
					px = d.note,
					color = SquadBits.DIM,
					wrap = true,
					order = 2,
					parent = sec,
				})
			end
		end
		local function modeSection(parent: Instance, order: number)
			local sec = section(d, parent, order, t("squad.mode"))
			local seg = SquadBits.box({ name = "Choices", parent = sec, order = 1, list = "h", gap = 6 })
			for index, cell in model.modes do
				segment(d, seg, index, cell.text, cell.state, cell.soon, leader, function()
					local h, pick = handlers, currentPick
					if h and pick then
						local nextPick = SquadPanel.pickMode(pick, cell.mode)
						if nextPick then
							h.pick(nextPick)
						end
					end
				end)
			end
		end
		local function rulesSection(parent: Instance, order: number)
			local sec = section(d, parent, order, t("squad.rules"))
			local rows = SquadBits.box({ name = "Rows", parent = sec, order = 1, list = "v" })
			for index, rule in model.rules do
				ruleRow(d, rows, index * 2, rule.state, rule.text, rule.you)
			end
		end
		local function failsSection(parent: Instance, order: number)
			if #model.fails == 0 then
				return
			end
			local sec = section(d, parent, order, t("squad.blocked"), true)
			local rows = SquadBits.box({ name = "Rows", parent = sec, order = 1, list = "v" })
			for index, fail in model.fails do
				ruleRow(d, rows, index * 2, "bad", fail.text, nil)
			end
		end
		local function squadSection(parent: Instance, order: number)
			local sec = section(d, parent, order, model.squadTitle, false, function(header: Frame)
				if phone and model.canLeave then
					smallButton(d, header, 2, t("squad.leave_squad"), function()
						local h = handlers
						if h then
							h.leave()
						end
					end)
				end
			end)
			local you = t("squad.you_tag")
			for index, row in model.members do
				memberRow(d, sec, index, row, you)
			end
			for index = 1, model.empty do
				emptySlot(
					d,
					sec,
					#model.members + index,
					t("squad.empty_slot"),
					if model.canInvite then t("squad.invite") else nil
				)
			end
			-- Nút dưới khung (PC): trưởng có Trao quyền trưởng; ai trong tổ đội cũng có Rời tổ đội.
			local giveTo = model.giveLeadTo
			local showGive = giveTo ~= nil
			local showLeave = model.canLeave and not phone
			if showGive or showLeave then
				local acts = SquadBits.box({ name = "Actions", parent = sec, order = 99, list = "h", gap = 6 })
				local actsList = acts:FindFirstChildOfClass("UIListLayout") :: UIListLayout
				actsList.HorizontalAlignment = Enum.HorizontalAlignment.Right
				actsList.Wraps = true
				if showGive then
					smallButton(d, acts, 1, t("squad.give_lead"), function()
						local h = handlers
						if h and giveTo then
							h.giveLead(giveTo)
						end
					end)
				end
				if showLeave then
					smallButton(d, acts, 2, t("squad.leave_squad"), function()
						local h = handlers
						if h then
							h.leave()
						end
					end)
				end
			end
		end
		local function footer(parent: Instance, order: number)
			local spacer = Instance.new("Frame")
			spacer.Name = "Spacer"
			spacer.BackgroundTransparency = 1
			spacer.LayoutOrder = order
			spacer.Size = UDim2.fromScale(1, 0)
			local flex = Instance.new("UIFlexItem")
			flex.FlexMode = Enum.UIFlexMode.Fill
			flex.Parent = spacer
			spacer.Parent = parent
			local foot =
				SquadBits.box({ name = "Foot", parent = parent, order = order + 1, list = "v", gap = d.footGap })
			local f = model.footer
			if f.line then
				SquadBits.text({
					name = "Line",
					text = f.line,
					px = d.footLine,
					weight = 700,
					color = if f.bad then SquadBits.RED else SquadBits.DIM,
					xAlign = Enum.TextXAlignment.Center,
					wrap = true,
					order = 1,
					parent = foot,
				})
			end
			local variant: SquadBits.ButtonVariant = if not f.enabled
				then "disabled"
				elseif f.button == "unready" then "neutral"
				else "primary"
			local button = SquadBits.button({
				name = "Main",
				text = f.text,
				variant = variant,
				height = d.footH,
				px = d.footText,
				radius = 12,
				lip = 4,
				stroke = 3,
				width = UDim.new(1, 0),
				keyName = if phone then nil else "F",
				order = 2,
				parent = foot,
			})
			button.activated:Connect(pressMain)
		end

		if phone then
			local left = column(1, nil)
			local right = column(2, nil)
			mapsSection(left, 1)
			levelSection(left, 2)
			modeSection(left, 3)
			if #model.fails > 0 then
				failsSection(right, 1)
			else
				rulesSection(right, 1)
			end
			squadSection(right, 2)
			footer(right, 3)
		else
			local left = column(1, d.left)
			local middle = column(2, nil)
			local right = column(3, d.right)
			mapsSection(left, 1)
			levelSection(middle, 1)
			modeSection(middle, 2)
			rulesSection(middle, 3)
			failsSection(middle, 4)
			squadSection(right, 1)
			footer(right, 2)
		end

		-- Gờ dưới của bảng như bộ khung (Panel.lip), nằm sau mặt.
		local oldLip = root:FindFirstChild("Lip")
		if oldLip then
			oldLip:Destroy()
		end
		Panel.lip(root, if phone then 14 else Tokens.size.panelCorner, Tokens.size.panelLip)
		made.Parent = root
		body = made
	end

	-- Roblox giữ phím Esc để mở menu, game không nhận được phím đó: menu mở thì bảng đóng như bấm ✕.
	GuiService.MenuOpened:Connect(close)

	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	return {
		open = function(h: Handlers)
			if gui.Enabled then
				handlers = h
				return
			end
			handlers = h
			gui.Enabled = true
			ContextActionService:BindActionAtPriority(
				ACTION,
				function(_: string, state: Enum.UserInputState, _input: InputObject): Enum.ContextActionResult
					if state ~= Enum.UserInputState.Begin then
						return Enum.ContextActionResult.Pass
					end
					pressMain()
					return Enum.ContextActionResult.Sink
				end,
				false,
				Enum.ContextActionPriority.High.Value + 10,
				Enum.KeyCode.F
			)
		end,
		close = close,
		isOpen = function(): boolean
			return gui.Enabled
		end,
		render = function(model: SquadPanel.Model, pick: Types.RaidPick, catalog: any)
			current = model
			currentPick = pick
			currentCatalog = catalog
			build(model, Text.get)
		end,
		frame = function(): Frame
			return root
		end,
	}
end

return RaidPanel
