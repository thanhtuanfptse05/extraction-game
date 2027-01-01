--!strict
-- The same processed pixels are used on all devices. Uploaded IDs remain fallbacks.
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Icons = require(ReplicatedStorage.Shared.Models.Icons)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local decodeIcon = require(script.Parent.DecodeIcon)
local input = game:GetService("UserInputService")
local mobileKey = require(script.Parent.MobileIconKey)
local pages = script.Parent.IconPixels
type Entry = { number | string }
local index: { [string]: Entry } = require(pages)
export type Art = { key: string?, content: Content, offset: Vector2, size: Vector2 }
local Art = {}
local byName: { [string]: string } = {}
for _, def in Items.list do
	byName[def.nameKey] = def.id
	if def.shortKey then
		byName[def.shortKey] = def.id
	end
end

-- Retain a small working set. Visible labels own their own Content references.
local cache: { [string]: Art } = setmetatable({}, { __mode = "v" }) :: any
local recent: { Art } = {}
local cursor = 1
-- Ảnh súng dựng đứng cho ô 1 × 2 (D-178): xoay điểm ảnh một góc 90 độ ngược chiều kim đồng hồ, nòng lên trên. Không
-- dùng Rotation của ImageLabel vì khung cuộn không cắt được phần tử đã xoay, súng sẽ tràn ra ngoài balo khi cuộn.
local function turn(raw: buffer, w: number, h: number): buffer
	local out = buffer.create(w * h * 4)
	for y = 0, w - 1 do
		for x = 0, h - 1 do
			buffer.copy(out, (y * h + x) * 4, raw, (x * w + w - 1 - y) * 4, 4)
		end
	end
	return out
end
local function decode(entry: Entry, turned: boolean?): Art?
	local w, h = entry[3] :: number, entry[4] :: number
	local key = entry[2] :: string
	local size = if turned then Vector2.new(h, w) else Vector2.new(w, h)
	local image = AssetService:CreateEditableImage({ Size = size })
	if not image then
		return nil
	end
	-- require động: trang dữ liệu icon chọn theo tên lúc chạy, bộ kiểm kiểu không lần theo được.
	local data = (require :: any)(pages[entry[1] :: string]) :: { [string]: string }
	local encoded = data[key]
	local packed = EncodingService:Base64Decode(buffer.fromstring(string.sub(encoded, 2)))
	local bytes = EncodingService:DecompressBuffer(packed, Enum.CompressionAlgorithm.Zstd)
	local raw = decodeIcon(string.sub(encoded, 1, 1), bytes, w * h)
	assert(buffer.len(raw) == w * h * 4, key)
	image:WritePixelsBuffer(Vector2.zero, size, if turned then turn(raw, w, h) else raw)
	return { key = key, content = Content.fromObject(image), offset = Vector2.zero, size = size }
end
local function artFor(code: string, large: boolean?, turned: boolean?): Art?
	local entry = index[code]
	if not entry then
		return nil
	end
	if not large then
		entry = index["small_" .. (entry[2] :: string)] or entry
	end
	local key = (entry[2] :: string) .. (if turned then "|turned" else "")
	if cache[key] then
		return cache[key]
	end
	local ok, result = pcall(decode, entry, turned)
	if not ok or not result then
		return if large then artFor(code, false, turned) else nil
	end
	cache[key] = result
	recent[cursor] = result
	cursor = cursor % 24 + 1
	return result
end

function Art.forItem(id: string, wide: boolean?, large: boolean?): Art?
	if wide and index[id .. "_wide"] then
		return artFor(id .. "_wide", large)
	end
	return artFor(id, large)
end

-- Pre-filtered at the tray's nominal display size. The caller keeps the
-- regular Bag view as fallback if the device cannot allocate this image.
function Art.forTray(id: string, touch: boolean): Art?
	local entry = index[id]
	if not entry then
		return nil
	end
	return artFor((if touch then "touch_" else "tray_") .. (entry[2] :: string))
end

local function paint(label: ImageLabel, art: Art)
	label.ImageRectSize = art.size
	label.ImageRectOffset = art.offset
	label.ImageContent = art.content
end

-- A reusable cell may change items or become empty while a resize is queued.
-- Keep only its current key on the label. Destroying the label disconnects it.
local function fit(label: ImageLabel): boolean
	local key = label:GetAttribute("MobileIcon")
	local box = label.AbsoluteSize
	if type(key) ~= "string" or key == "" or box.X <= 0 or box.Y <= 0 then
		return false
	end
	local selected = mobileKey(index, key, box.X, box.Y)
	local art = artFor(selected, selected == key)
	if not art then
		return false
	end
	paint(label, art)
	return true
end

function Art.display(label: ImageLabel, art: Art?)
	local previous = label:GetAttribute("MobileIcon")
	local key = if art then art.key else nil
	if key and input.TouchEnabled then
		key = string.gsub(key, "^small_", "")
		if index["small_" .. key] then
			if previous == nil then
				label:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
					fit(label)
				end)
			end
			if previous ~= key then
				label:SetAttribute("MobileIcon", key)
			end
			if fit(label) then
				return
			end
		elseif previous then
			label:SetAttribute("MobileIcon", "")
		end
	elseif previous then
		label:SetAttribute("MobileIcon", "")
	end
	if art then
		paint(label, art)
	end
end

function Art.hasTurned(id: string): boolean
	return index[id] ~= nil
end

-- Ảnh đứng của một khẩu súng. Trên máy cảm ứng chọn cỡ ảnh theo ô đang hiện, như `display`.
function Art.displayTurned(label: ImageLabel, id: string)
	local entry = index[id .. "_wide"] or index[id]
	if not entry then
		return
	end
	local key = entry[2] :: string
	local function draw()
		local box = label.AbsoluteSize
		local chosen = if input.TouchEnabled
				and box.X > 0
				and box.Y > 0
			then mobileKey(index, key, box.Y, box.X)
			else "small_" .. key
		if not index[chosen] then
			chosen = key
		end
		local art = artFor(chosen, true, true)
		if art then
			paint(label, art)
		end
	end
	if input.TouchEnabled then
		label:GetPropertyChangedSignal("AbsoluteSize"):Connect(draw)
	end
	draw()
end

function Art.apply(label: ImageLabel, code: string): boolean
	local art = artFor(code)
	if not art then
		return false
	end
	Art.display(label, art)
	return true
end

function Art.equipment(label: ImageLabel, key: string?, fallback: string?, ghostId: string?): boolean
	local id = if key then byName[key] else ghostId
	local art = if id then Art.forItem(id, true) else nil
	local source = (if id then Icons.itemImage(id) else nil) or fallback
	label.Visible = art ~= nil or source ~= nil
	Art.display(label, art)
	if not art then
		label.ImageRectSize = Vector2.zero
		label.ImageRectOffset = Vector2.zero
		label.Image = source or ""
	end
	return label.Visible
end
return Art
