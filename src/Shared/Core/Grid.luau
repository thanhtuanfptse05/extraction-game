--!strict
-- Lưới ô có món chiếm 2 ô (D-178): súng lớn (mọi súng trừ súng lục) nằm ngang 2 × 1, hoặc xoay dọc 1 × 2 (`Stack.rot`).
-- Logic thuần, test bằng tests/Grid.spec.luau. Server, client và hồ sơ dùng chung để xếp giống hệt nhau.
--   * Một món chỉ có một bản ghi, ở ô neo của nó (ô trên cùng bên trái). Ô thứ hai là nil trong bảng nhưng đã bị phủ,
--     nên tìm ô trống phải hỏi qua đây, không tự xét `cells[i] == nil`.
--   * Số ô đánh theo hàng: ô i ở cột (i - 1) % cols. Balo `Config.columns` cột, rương và vật chứa `Config.boxColumns`.
--   * `first`: ô nhỏ nhất được dùng (phần balo trên giá treo bắt đầu sau các ô gốc). Thiếu là 1.

local Config = require("../Config/Inventory")
local Types = require("../Contracts/Types")

type Stack = Types.Stack
type ItemDef = Types.ItemDef
type Defs = { [string]: ItemDef }
type List = { [number]: Stack }

local Grid = {}

Grid.BAG = Config.columns
Grid.BOX = Config.boxColumns

function Grid.big(def: ItemDef?): boolean
	return def ~= nil and def.big == true
end

function Grid.span(def: ItemDef?): number
	return if Grid.big(def) then 2 else 1
end

-- Các ô một món phủ khi neo ở `index`: (ô neo, ô thứ hai hoặc nil). Trả về nil khi tràn khỏi lưới.
function Grid.cover(
	index: number,
	big: boolean,
	rot: boolean?,
	cols: number,
	limit: number,
	first: number?
): (number?, number?)
	if index < (first or 1) or index > limit then
		return nil, nil
	end
	if not big then
		return index, nil
	end
	local second = if rot then index + cols else index + 1
	if second > limit or (not rot and index % cols == 0) then
		return nil, nil
	end
	return index, second
end

-- Ô đã phủ -> ô neo của món phủ nó. Bỏ qua món ở ô neo `except`. Lưới đang sai (món đè nhau) thì món neo ở đúng ô thắng.
function Grid.map(list: List, defs: Defs, cols: number, except: number?): { [number]: number }
	local map: { [number]: number } = {}
	for index, stack in list do
		if index ~= except and Grid.big(defs[stack.id]) then
			map[if stack.rot then index + cols else index + 1] = index
		end
	end
	for index in list do
		if index ~= except then
			map[index] = index
		end
	end
	return map
end

local function open(
	map: { [number]: number },
	index: number,
	big: boolean,
	rot: boolean?,
	cols: number,
	limit: number,
	first: number?
): boolean
	local a, b = Grid.cover(index, big, rot, cols, limit, first)
	return a ~= nil and map[a] == nil and (b == nil or map[b] == nil)
end

function Grid.fits(
	list: List,
	defs: Defs,
	cols: number,
	limit: number,
	index: number,
	def: ItemDef,
	rot: boolean?,
	first: number?
): boolean
	return open(Grid.map(list, defs, cols), index, Grid.big(def), rot, cols, limit, first)
end

-- Chỗ trống đầu tiên cho một món: (ô neo, có xoay dọc không). Thử hướng `rot` trước (thiếu là nằm ngang), rồi hướng kia.
function Grid.find(
	list: List,
	defs: Defs,
	cols: number,
	limit: number,
	def: ItemDef,
	rot: boolean?,
	first: number?
): (number?, boolean?)
	local map = Grid.map(list, defs, cols)
	local big = Grid.big(def)
	local turns: { boolean } = if big then { rot == true, rot ~= true } else { false }
	for _, turn in turns do
		for index = first or 1, limit do
			if open(map, index, big, turn, cols, limit, first) then
				return index, if turn then true else nil
			end
		end
	end
	return nil, nil
end

-- Đặt món vào chỗ trống đầu tiên. false: không có chỗ (không đổi gì).
function Grid.place(list: List, defs: Defs, cols: number, limit: number, stack: Stack, first: number?): boolean
	local index, rot = Grid.find(list, defs, cols, limit, defs[stack.id], stack.rot, first)
	if index == nil then
		return false
	end
	stack.rot = rot
	list[index] = stack
	return true
end

-- Kéo ô neo về trong lưới khi con trỏ ở cột cuối (nằm ngang) hay hàng cuối (xoay dọc).
function Grid.clamp(index: number, big: boolean, rot: boolean?, cols: number, limit: number): number
	if big then
		if rot then
			if index + cols > limit and index > cols then
				return index - cols
			end
		elseif (index % cols == 0 or index >= limit) and index > 1 and (index - 1) % cols ~= 0 then
			return index - 1
		end
	end
	return index
end

-- Ô neo khi thả món ở chỗ con trỏ (x, y tính bằng ô từ góc ô số 1; con trỏ nằm giữa món đang kéo). Món 2 ô neo ở ô
-- gần nửa đầu của nó nhất, nên dời được từng ô một.
function Grid.aim(x: number, y: number, big: boolean, rot: boolean?, cols: number, limit: number): number
	local wide, tall = big and not rot, big and rot == true
	local rows = math.ceil(limit / cols)
	local col = math.clamp(math.floor(if wide then x - 0.5 else x), 0, math.max(0, cols - (if wide then 2 else 1)))
	local row = math.clamp(math.floor(if tall then y - 0.5 else y), 0, math.max(0, rows - (if tall then 2 else 1)))
	return Grid.clamp(math.min(row * cols + col + 1, limit), big, rot, cols, limit)
end

-- Mọi món nằm trọn trong lưới và không đè nhau.
function Grid.valid(list: List, defs: Defs, cols: number, limit: number, first: number?): boolean
	local taken: { [number]: boolean } = {}
	for index, stack in list do
		local a, b = Grid.cover(index, Grid.big(defs[stack.id]), stack.rot, cols, limit, first)
		if a == nil or taken[a] or (b and taken[b]) then
			return false
		end
		taken[a] = true
		if b then
			taken[b] = true
		end
	end
	return true
end

-- Số ô đang bị chiếm trong `limit` ô đầu.
function Grid.used(list: List, defs: Defs, limit: number?): number
	local total = 0
	for index, stack in list do
		if limit == nil or index <= limit then
			total += Grid.span(defs[stack.id])
		end
	end
	return total
end

-- Chỗ vẽ của một mảng liền (vật chứa trong trận, hòm nhận đồ): ô neo của từng món theo thứ tự, và số ô tới món cuối.
-- Mảng liền không giới hạn ô nên món nào cũng có chỗ; giữ hướng của từng món.
function Grid.flow(items: { Stack }, defs: Defs, cols: number): ({ number }, number)
	local taken: { [number]: number } = {}
	local at: { number } = {}
	local last = 0
	for order, stack in items do
		local big = Grid.big(defs[stack.id])
		local index = 1
		while not open(taken, index, big, stack.rot, cols, math.huge) do
			index += 1
		end
		local a, b = Grid.cover(index, big, stack.rot, cols, math.huge)
		taken[a :: number] = order
		if b then
			taken[b] = order
		end
		at[order] = index
		last = math.max(last, b or index)
	end
	return at, last
end

-- Xếp lại một lưới có món đè nhau hay tràn ra ngoài (hồ sơ lưu trước D-178, hay số ô đổi). Món 1 ô được giữ chỗ trước;
-- súng lớn ở yên nếu được, không thì sang chỗ trống, không nữa thì xếp lại cả lưới. Trả về các khẩu không còn chỗ.
function Grid.relayout(list: List, defs: Defs, cols: number, limit: number, first: number?): { Stack }
	if Grid.valid(list, defs, cols, limit, first) then
		return {}
	end
	local keys: { number } = {}
	for index in list do
		table.insert(keys, index)
	end
	table.sort(keys)
	local small: { { at: number, stack: Stack } } = {}
	local guns: { { at: number, stack: Stack } } = {}
	for _, index in keys do
		table.insert(if Grid.big(defs[list[index].id]) then guns else small, { at = index, stack = list[index] })
	end
	local function attempt(keep: number, still: boolean): List?
		local out: List = {}
		if still then
			for _, entry in small do
				if entry.at < (first or 1) or entry.at > limit then
					return nil
				end
				out[entry.at] = entry.stack
			end
		end
		for order = 1, keep do
			local entry = guns[order]
			local def = defs[entry.stack.id]
			if still and Grid.fits(out, defs, cols, limit, entry.at, def, entry.stack.rot, first) then
				out[entry.at] = entry.stack
			elseif not Grid.place(out, defs, cols, limit, entry.stack, first) then
				return nil
			end
		end
		if not still then
			for _, entry in small do
				if not Grid.place(out, defs, cols, limit, entry.stack, first) then
					return nil
				end
			end
		end
		return out
	end
	local result: List? = attempt(#guns, true)
	local kept = #guns
	while result == nil and kept >= 0 do
		result = attempt(kept, false)
		if result == nil then
			kept -= 1
		end
	end
	local left: { Stack } = {}
	table.clear(list)
	if result then
		for index, stack in result do
			list[index] = stack
		end
		for order = kept + 1, #guns do
			table.insert(left, guns[order].stack)
		end
	else
		-- Riêng món 1 ô đã nhiều hơn số ô (bên gọi bỏ món ngoài giới hạn trước nên không xảy ra): trả hết, không mất món nào.
		for _, group in { small, guns } do
			for _, entry in group do
				if not Grid.place(list, defs, cols, limit, entry.stack, first) then
					table.insert(left, entry.stack)
				end
			end
		end
	end
	for _, stack in left do
		stack.rot = nil
	end
	return left
end

return Grid
