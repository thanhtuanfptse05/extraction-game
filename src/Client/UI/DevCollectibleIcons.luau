--!strict
-- The same processed pixels are used on all devices. Uploaded IDs remain fallbacks.
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Icons = require(ReplicatedStorage.Shared.Models.Icons)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local expandThumbnail = require(script.Parent.ExpandThumbnail)
local pages = script.Parent.IconPixels
type Entry = { number | string }
local index: { [string]: Entry } = require(pages)
export type Art = { content: Content, offset: Vector2, size: Vector2 }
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
local function decode(entry: Entry): Art?
	local w, h = entry[3] :: number, entry[4] :: number
	local key = entry[2] :: string
	local size = Vector2.new(w, h)
	local image = AssetService:CreateEditableImage({ Size = size })
	if not image then
		return nil
	end
	local data = require(pages[entry[1] :: string])
	local packed = EncodingService:Base64Decode(buffer.fromstring(data[key]))
	local raw = EncodingService:DecompressBuffer(packed, Enum.CompressionAlgorithm.Zstd)
	if string.sub(key, 1, 5) == "tray_" or string.sub(key, 1, 6) == "touch_" then
		raw = expandThumbnail(raw, w * h)
	end
	assert(buffer.len(raw) == w * h * 4, key)
	image:WritePixelsBuffer(Vector2.zero, size, raw)
	return { content = Content.fromObject(image), offset = Vector2.zero, size = size }
end
local function artFor(code: string, large: boolean?): Art?
	local entry = index[code]
	if not entry then
		return nil
	end
	if not large then
		entry = index["small_" .. (entry[2] :: string)] or entry
	end
	local key = entry[2] :: string
	if cache[key] then
		return cache[key]
	end
	local ok, result = pcall(decode, entry)
	if not ok or not result then
		return if large then artFor(code, false) else nil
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

function Art.apply(label: ImageLabel, code: string): boolean
	local art = artFor(code)
	if not art then
		return false
	end
	label.ImageRectSize = art.size
	label.ImageRectOffset = art.offset
	label.ImageContent = art.content
	return true
end

function Art.equipment(label: ImageLabel, key: string?, fallback: string?, ghostId: string?): boolean
	local id = if key then byName[key] else ghostId
	local art = if id then Art.forItem(id, true) else nil
	local source = (if id then Icons.itemImage(id) else nil) or fallback
	label.Visible = art ~= nil or source ~= nil
	if art then
		label.ImageRectSize = art.size
		label.ImageRectOffset = art.offset
		label.ImageContent = art.content
	else
		label.ImageRectSize = Vector2.zero
		label.ImageRectOffset = Vector2.zero
		label.Image = source or ""
	end
	return label.Visible
end
return Art
