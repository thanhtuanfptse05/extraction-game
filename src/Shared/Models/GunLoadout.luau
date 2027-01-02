--!strict
-- Tính xem một khẩu súng với bộ phụ kiện đang lắp gồm những mảnh nào, nằm ở đâu. Logic thuần, test bằng Lune.
-- Dữ liệu: Models/GunParts/<khẩu>.luau. Hệ trục của súng: nòng -Z, trên +Y, đơn vị model (nhân `scale` của
-- GunClips/<khẩu> ra stud). Phần dựng MeshPart nằm ở Models/GunModels.luau.

export type Vec3 = { number }
export type Mesh = {
	size: Vec3,
	center: Vec3,
	owner: string?, -- mảnh con đi theo mảnh này (mặt kính, viên đạn trên băng)
	name: string?, -- tên dùng trong hoạt ảnh khi khác khóa
	copy: string?, -- dùng chung lưới với mảnh khác
	glass: boolean?,
}
export type Slot = {
	options: { string },
	default: string?,
	optional: boolean?, -- khe để trống được
	shared: { [string]: string }?, -- lựa chọn lấy lưới từ bộ dùng chung
	scale: { [string]: number }?,
}
export type Shown = { all: boolean?, when: { [string]: { string } } }
export type Parts = {
	id: string,
	meshes: { [string]: Mesh },
	always: { string },
	shown: { [string]: Shown },
	slots: { [string]: Slot },
	order: { string },
	at: { [string]: { number } }, -- vị trí rồi ma trận xoay theo hàng, như CFrame.new(12 số)
	points: { [string]: Vec3 },
	loadout: { [string]: string },
	block: { [string]: { string } },
}
export type Shared = { id: string, meshes: { [string]: Mesh } }
export type Loadout = { [string]: string }
export type Placed = {
	name: string, -- tên mảnh trong hoạt ảnh
	mesh: string, -- khóa lưới
	shared: boolean, -- lưới nằm trong bộ dùng chung
	at: { number }?, -- nil: ngay gốc súng
	scale: number,
	glass: boolean,
	info: Mesh,
}

local GunLoadout = {}

-- Bộ phụ kiện hợp lệ: bỏ khe và lựa chọn lạ, khe bắt buộc thiếu thì lấy mặc định.
function GunLoadout.clean(parts: Parts, wanted: Loadout?): Loadout
	local out: Loadout = {}
	for _, name in parts.order do
		local slot = parts.slots[name]
		local choice = if wanted then wanted[name] else nil
		if choice ~= nil and table.find(slot.options, choice) then
			out[name] = choice
		elseif not slot.optional and slot.default then
			out[name] = slot.default
		end
	end
	return out
end

-- Chuỗi gọn để gửi trong thuộc tính: "bang=hop;kinh=holo".
function GunLoadout.encode(parts: Parts, loadout: Loadout): string
	local list = {}
	for _, name in parts.order do
		if loadout[name] then
			table.insert(list, `{name}={loadout[name]}`)
		end
	end
	return table.concat(list, ";")
end

function GunLoadout.decode(parts: Parts, text: any): Loadout
	local wanted: Loadout = {}
	if type(text) == "string" then
		for name, choice in string.gmatch(text, "([%w_]+)=([%w_]+)") do
			wanted[name :: string] = choice :: string
		end
	end
	return GunLoadout.clean(parts, wanted)
end

local function visible(shown: Shown, loadout: Loadout): boolean
	local any, all = false, true
	for name, options in shown.when do
		if table.find(options, loadout[name] or "") then
			any = true
		else
			all = false
		end
	end
	return if shown.all then all else any
end

-- Chỗ lắp của một lựa chọn: có thể khác nhau theo lựa chọn ở khe khác ("kinh_holo@op_ray").
local function placeOf(parts: Parts, loadout: Loadout, key: string): { number }?
	for name, choice in loadout do
		local special = parts.at[`{key}@{name}_{choice}`]
		if special then
			return special
		end
	end
	return parts.at[key]
end

-- Mọi mảnh của khẩu súng. Thứ tự cố định để hai máy dựng ra như nhau.
function GunLoadout.place(parts: Parts, shared: Shared, loadout: Loadout): { Placed }
	local list: { Placed } = {}
	local function add(name: string, mesh: string, fromShared: boolean, at: { number }?, scale: number)
		local source: { [string]: Mesh } = if fromShared then shared.meshes else parts.meshes
		local info = source[mesh]
		if info == nil then
			return -- khe chỉ có mảnh con (kẹp đạn Kar98k)
		end
		table.insert(list, {
			name = info.name or name,
			mesh = info.copy or mesh,
			shared = fromShared,
			at = at,
			scale = scale,
			glass = info.glass == true,
			info = info,
		})
	end
	local function children(mesh: string, name: string, fromShared: boolean, at: { number }?, scale: number)
		local source: { [string]: Mesh } = if fromShared then shared.meshes else parts.meshes
		local keys = {}
		for key, info in source do
			if info.owner == mesh then
				table.insert(keys, key)
			end
		end
		table.sort(keys)
		for _, key in keys do
			-- Mảnh con của món dùng chung mang tên theo khe của khẩu này.
			local childName = if fromShared then name .. string.sub(key, #mesh + 1) else key
			add(childName, key, fromShared, at, scale)
		end
	end
	local function put(name: string, mesh: string, fromShared: boolean, at: { number }?, scale: number)
		add(name, mesh, fromShared, at, scale)
		children(mesh, name, fromShared, at, scale)
	end

	for _, name in parts.always do
		put(name, name, false, parts.at[name], 1)
	end
	local names = {}
	for name in parts.shown do
		table.insert(names, name)
	end
	table.sort(names)
	for _, name in names do
		if visible(parts.shown[name], loadout) then
			put(name, name, false, parts.at[name], 1)
		end
	end
	for _, name in parts.order do
		local choice = loadout[name]
		if choice then
			local slot = parts.slots[name]
			local key = `{name}_{choice}`
			local common = if slot.shared then slot.shared[choice] else nil
			local scale = if slot.scale then slot.scale[choice] or 1 else 1
			put(key, common or key, common ~= nil, placeOf(parts, loadout, key), scale)
		end
	end
	return list
end

-- Chỗ lắp của món ở một khe đang lắp (góc ngắm tính mắt theo chỗ này).
function GunLoadout.mount(parts: Parts, loadout: Loadout, name: string): { number }?
	local choice = loadout[name]
	return if choice then placeOf(parts, loadout, `{name}_{choice}`) else nil
end

-- Hoạt ảnh làm với bộ phụ kiện mặc định. Đang lắp món khác cùng khe thì động tác áp cho món đó:
-- "dan_nhom" thành "dan_trong" khi lắp băng trống. Trả nil khi khe đang trống.
function GunLoadout.actual(parts: Parts, loadout: Loadout, name: string): string?
	for _, slotName in parts.order do
		local prefix = slotName .. "_"
		if string.sub(name, 1, #prefix) == prefix then
			local rest = string.sub(name, #prefix + 1)
			local best: string? = nil
			for _, option in parts.slots[slotName].options do
				local exact = rest == option or string.sub(rest, 1, #option + 1) == option .. "_"
				if exact and (best == nil or #option > #best) then
					best = option
				end
			end
			if best then
				-- A second authored variant (AUG empty magazine) has its own hide track.
				-- Only the source loadout's piece drives the equipped replacement.
				local original = parts.loadout[slotName] or parts.slots[slotName].default
				if original and original ~= best then
					return nil
				end
				local current = loadout[slotName]
				return if current then prefix .. current .. string.sub(rest, #best + 1) else nil
			end
		end
	end
	return name
end

-- Vật rời mà `actual` không thấy trên khẩu: bản thứ hai của món đang lắp, chỉ hiện lúc rơi ra (băng AUG đã hết đạn).
-- "dan_trong_rong" là bản hết đạn của "dan_trong"; đang lắp băng khác thì lấy bản hết đạn của băng đó, không có thì
-- lấy chính băng đang lắp.
function GunLoadout.spare(parts: Parts, loadout: Loadout, name: string): Placed?
	for _, slotName in parts.order do
		local original, current = parts.loadout[slotName], loadout[slotName]
		local prefix = if original then `{slotName}_{original}` else nil
		if prefix and current and string.sub(name, 1, #prefix + 1) == prefix .. "_" then
			local own = `{slotName}_{current}`
			local key = own .. string.sub(name, #prefix + 1)
			local mesh = if parts.meshes[key] then key else own
			local info = parts.meshes[mesh]
			if info == nil then
				return nil
			end
			return {
				name = mesh,
				mesh = info.copy or mesh,
				shared = false,
				at = parts.at[mesh],
				scale = 1,
				glass = info.glass == true,
				info = info,
			}
		end
	end
	return nil
end

-- Đầu nòng: điểm trước nhất của nòng và món đầu nòng, trên trục nòng.
function GunLoadout.muzzle(parts: Parts, placed: { Placed }): Vec3
	local point = parts.points.MuzzlePoint
	local front = math.huge
	for _, item in placed do
		if string.sub(item.name, 1, 4) == "nong" or string.sub(item.name, 1, 4) == "dau_" then
			local center, size = item.info.center, item.info.size
			local z = center[3] * item.scale
			local half = size[3] / 2 * item.scale
			local at = item.at
			if at then
				z = at[3] + (at[10] * center[1] + at[11] * center[2] + at[12] * center[3]) * item.scale
				half = (math.abs(at[10]) * size[1] + math.abs(at[11]) * size[2] + math.abs(at[12]) * size[3])
					/ 2
					* item.scale
			end
			front = math.min(front, z - half)
		end
	end
	return { point[1], point[2], if front < math.huge then front else point[3] }
end

return GunLoadout
