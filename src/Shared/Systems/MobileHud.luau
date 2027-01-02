--!strict
-- Một hệ tọa độ cho nút thật, trình chỉnh và kiểm dữ liệu lưu. Các bảng con bất biến khi chỉnh.
local C = require("../Config/MobileHud")
local M = {}
export type Button = { x: number, y: number, size: number, fade: number }
export type Layout = { [string]: Button }
export type Profile = { w: number, h: number, buttons: Layout }
export type Box = { x: number, y: number, w: number, h: number }
export type Board = {
	w: number,
	h: number,
	base: { [string]: { number } },
	reserved: { [string]: Box },
	defaults: Layout,
}
function M.scale(w: number, h: number): number
	return math.min(w / 550, h / 250, 1.4, math.max(1, math.min(w / 790, h / 354)))
end
function M.board(w: number, h: number): Board
	local compact = h < 302 or w < 642
	local g = math.min(w - 364, 232)
	local gx = 141 + math.floor((w - 364 - g) / 2)
	local base: { [string]: { number } } = {
		fire = { w - 54, h - 52, 84, 84, 68 },
		aim = { w - 54, h - 132, 64, 64, 50 },
		reload = { w - 129, h - 118, 50, 50, 40 },
		roll = { w - 129, h - 54, 52, 52, 42 },
		crouch = { w - 187, h - 107, 48, 48, 38 },
		quick = { w - 187, h - 49, 50, 50, 40 },
		interact = { w - 187, h - 166, 52, 52, 42 },
		stick = if compact then { 71, h - 68, 100, 100, 88 } else { 71, h - 68, 120, 120, 96 },
		sprintLock = { 71, h - 159, 46, 46, 36 },
		bag = { 31, 29, 54, 54, 44 },
		settings = { 89, 29, 46, 46, 36 },
		quest = if w < 610
			then { 124, 84, 48, 44, 44, 28 }
			elseif compact then { 141, 84, 70, 44, 64, 28 }
			else { 62, 84, 116, 44, 110, 28 },
		-- Cạnh ô nhiệm vụ, chỉ hiện ở căn cứ (D-193).
		skills = { if w < 610 then 176 elseif compact then 204 else 148, 84, 46, 46, 36 },
		map = if compact then { w - 36, 32, 60, 60, 56 } else { w - 41, 38, 72, 72, 68 },
		inspect = { w - 108, 26, 46, 46, 36 },
		ping = { w - 164, 26, 46, 46, 36 },
		gun1 = { gx + (g - 106) / 2, h - 30, g - 106, 46, g - 110, 38 },
		gun2 = { gx + g - 76, h - 30, 48, 46, 44, 38 },
		knife = { gx + g - 24, h - 30, 46, 46, 42, 38 },
	}
	local defaults: Layout = {}
	for k, v in base do
		defaults[k] = { x = v[1], y = v[2], size = 100, fade = 0 }
	end
	return {
		w = w,
		h = h,
		base = base,
		defaults = defaults,
		reserved = {
			target = { x = w / 2, y = h / 2 - 12, w = 50, h = 66 },
			compass = { x = w / 2, y = 14, w = 148, h = 28 },
			hp = { x = gx + g / 2, y = h - 68, w = g, h = 20 },
			alerts = { x = 149, y = 30, w = 60, h = 28 },
		},
	}
end
function M.box(b: Board, k: string, a: Button): Box
	local v = b.base[k]
	local z = a.size / 100
	local function side(hit: number, face: number): number
		return math.ceil(math.max(C.minHit, hit * math.min(1, z + 0.12), face * z + 3))
	end
	return { x = a.x, y = a.y, w = side(v[3], v[5]), h = side(v[4], v[6] or v[5]) }
end
local function overlaps(a: Box, b: Box): boolean
	return math.abs(a.x - b.x) < (a.w + b.w) / 2 + C.gap and math.abs(a.y - b.y) < (a.h + b.h) / 2 + C.gap
end
function M.blocked(b: Board, state: Layout, k: string, a: Button): string?
	local p = M.box(b, k, a)
	if p.x < p.w / 2 or p.y < p.h / 2 or p.x + p.w / 2 > b.w or p.y + p.h / 2 > b.h then
		return "edge"
	end
	for _, r in b.reserved do
		if overlaps(p, r) then
			return "reserved"
		end
	end
	for j, v in state do
		if j ~= k and overlaps(p, M.box(b, j, v)) then
			return "overlap"
		end
	end
	return nil
end
-- Chỗ cho nút mẫu cũ chưa có: chỗ mặc định, vướng thì ô trống gần đó nhất.
local function vacant(b: Board, state: Layout, id: string): Button?
	local a = b.defaults[id]
	if not M.blocked(b, state, id, a) then
		return a
	end
	local best: Button?, near = nil, math.huge
	for x = C.grid, b.w, C.grid do
		for y = C.grid, b.h, C.grid do
			local d = (x - a.x) ^ 2 + (y - a.y) ^ 2
			local spot = { x = x, y = y, size = 100, fade = 0 }
			if d < near and not M.blocked(b, state, id, spot) then
				best, near = spot, d
			end
		end
	end
	return best
end
local function num(x: any, lo: number, hi: number): boolean
	return type(x) == "number" and x >= lo and x <= hi
end
-- Chỉ đọc số mẫu và khóa cho phép, kể cả khi bảng phía máy khách rất lớn.
function M.clean(raw: any): { Profile }
	local out: { Profile } = {}
	if type(raw) ~= "table" then
		return out
	end
	for i = 1, C.profiles do
		local p = raw[i]
		if type(p) ~= "table" or not num(p.w, 550, 8192) or not num(p.h, 250, 8192) or type(p.buttons) ~= "table" then
			continue
		end
		local b = M.board(math.floor(p.w), math.floor(p.h))
		local state: Layout = {}
		local valid = true
		for _, id in C.ids do
			local a = p.buttons[id]
			if a == nil and table.find(C.added, id) then
				a = vacant(b, state, id)
			end
			if
				type(a) ~= "table"
				or not num(a.x, 0, b.w)
				or not num(a.y, 0, b.h)
				or not num(a.size, C.minSize, C.maxSize)
				or not num(a.fade, 0, C.maxFade)
				or M.blocked(b, state, id, a)
			then
				valid = false
				break
			end
			state[id] = { x = a.x, y = a.y, size = a.size, fade = a.fade }
		end
		if valid then
			table.insert(out, { w = b.w, h = b.h, buttons = state })
		end
	end
	return out
end
function M.saved(b: Board, list: { Profile }): Layout
	for _, p in list do
		if p.w == b.w and p.h == b.h then
			return p.buttons
		end
	end
	return b.defaults
end
function M.save(b: Board, list: { Profile }, state: Layout): { Profile }
	local out = { { w = b.w, h = b.h, buttons = state } }
	for _, p in list do
		if #out < C.profiles and (p.w ~= b.w or p.h ~= b.h) then
			table.insert(out, p)
		end
	end
	return out
end
function M.wheel(b: Board, a: Button): (number, number, number)
	local r = math.min(C.wheelRadius, math.floor(b.w / 4 - 21), math.floor(b.h / 2 - 6))
	local l = if a.x < b.w / 2 then r + 6 else b.w / 2 + 33 + r
	local right = if a.x < b.w / 2 then b.w / 2 - 33 - r else b.w - r - 6
	local y = math.clamp(a.y, r + 5, b.h - r - 5)
	local hp = b.reserved.hp
	-- Trên màn hẹp, tâm vòng đồ ở sát thanh máu. Lùi về bên tay đang giữ.
	if y + r >= hp.y - hp.h / 2 - 6 then
		if a.x >= b.w / 2 then
			l = math.min(right, math.max(l, hp.x + hp.w / 2 + r + 7))
		else
			local safe = hp.x - hp.w / 2 - r - 7
			if safe >= l then
				right = math.min(right, safe)
			else
				y = math.max(r + 5, math.min(y, hp.y - hp.h / 2 - r - 7))
			end
		end
	end
	return math.round(math.clamp(a.x, l, right)), y, r
end
function M.sector(dx: number, dy: number, r: number, n: number): number?
	local d = dx * dx + dy * dy
	if n < 1 or d < (r * C.dead) ^ 2 or d > r * r then
		return nil
	end
	return 1 + math.floor(math.atan2(dx, -dy) * n / (2 * math.pi) + 0.5) % n
end
return M
