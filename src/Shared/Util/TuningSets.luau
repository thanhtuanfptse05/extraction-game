--!strict
-- Các bản số của một món trong menu dev: bản gốc (không sửa được), tối đa `max` bản đã lưu, và bản đang dùng.
-- Không biết gì về súng, để các phần khác của menu dev dùng lại. Logic thuần, test bằng Lune.
--   * edits: mã chỉ số = số đã sửa. Không có trong bảng là như bản gốc.
--   * parts: chỗ gắn = mã món đang lắp (súng: phụ kiện).
--   * current: bản đang chọn, 0 là bản gốc. draft: số đang dùng, có thể khác bản đang chọn khi chưa lưu.

local TuningSets = {}

export type Preset = { edits: { [string]: number }, parts: { [string]: string } }
export type Sets = { current: number, saved: { Preset }, draft: Preset }

function TuningSets.preset(): Preset
	return { edits = {}, parts = {} }
end

function TuningSets.new(): Sets
	return { current = 0, saved = {}, draft = TuningSets.preset() }
end

function TuningSets.clone(preset: Preset): Preset
	return { edits = table.clone(preset.edits), parts = table.clone(preset.parts) }
end

local function sameMap(a: { [string]: any }, b: { [string]: any }): boolean
	for key, value in a do
		if b[key] ~= value then
			return false
		end
	end
	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

function TuningSets.same(a: Preset, b: Preset): boolean
	return sameMap(a.edits, b.edits) and sameMap(a.parts, b.parts)
end

function TuningSets.isEmpty(preset: Preset): boolean
	return next(preset.edits) == nil and next(preset.parts) == nil
end

-- Số đang dùng có khác bản đang chọn (chưa lưu) không.
function TuningSets.dirty(sets: Sets): boolean
	return not TuningSets.same(sets.draft, sets.saved[sets.current] or TuningSets.preset())
end

-- Chọn một bản: số đang dùng thành số của bản đó. 0 là bản gốc.
function TuningSets.select(sets: Sets, index: number): boolean
	local chosen = sets.saved[index]
	if index ~= 0 and chosen == nil then
		return false
	end
	sets.current = index
	sets.draft = if chosen then TuningSets.clone(chosen) else TuningSets.preset()
	return true
end

-- Lưu số đang dùng thành một bản mới rồi chọn bản đó. false khi đã đủ `max` bản.
function TuningSets.add(sets: Sets, max: number): boolean
	if #sets.saved >= max then
		return false
	end
	table.insert(sets.saved, TuningSets.clone(sets.draft))
	sets.current = #sets.saved
	return true
end

-- Lưu số đang dùng vào bản đang chọn; đang ở bản gốc thì thành bản mới.
function TuningSets.save(sets: Sets, max: number): boolean
	if sets.current == 0 then
		return TuningSets.add(sets, max)
	end
	sets.saved[sets.current] = TuningSets.clone(sets.draft)
	return true
end

-- Đọc lại từ kho. `clean` bỏ phần không hợp lệ của một bản (chỉ số đã đổi tên, số ngoài giới hạn).
function TuningSets.decode(raw: any, max: number, clean: (any) -> Preset): Sets
	local sets = TuningSets.new()
	if type(raw) ~= "table" then
		return sets
	end
	if type(raw.saved) == "table" then
		for index = 1, max do
			local entry = raw.saved[index]
			if entry == nil then
				break
			end
			sets.saved[index] = clean(entry)
		end
	end
	if type(raw.current) == "number" then
		TuningSets.select(sets, raw.current)
	end
	return sets
end

-- Phần ghi vào kho: các bản đã lưu và bản đang chọn (số chưa lưu thì không ghi).
function TuningSets.encode(sets: Sets): any
	return { current = sets.current, saved = sets.saved }
end

return TuningSets
