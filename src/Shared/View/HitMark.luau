--!strict
-- Dấu trúng quanh tâm ngắm (D-019, bản vẽ GĐ1.6-3b ô 3). Logic thuần, test bằng Lune (tests/HitMark.spec.luau).
--   * pen: xuyên giáp hoặc không giáp (X trắng); block: bị giáp chặn (X xanh xám có khiên); kill: hạ gục
--     (X đỏ, to hơn). Trúng đầu thêm vòng tròn, kể cả khi giáp đầu chặn.
--   * Súng nhiều viên (súng săn): các viên trúng trong một khoảng ngắn từ viên đầu gộp thành một dấu kèm số
--     viên; dấu lấy loại mạnh nhất (hạ gục, rồi xuyên, rồi bị chặn) và có vòng tròn nếu có viên trúng đầu.

export type Kind = "pen" | "block" | "kill"

export type Hit = {
	headshot: boolean,
	killed: boolean,
	penetrated: boolean,
}

export type Mark = {
	kind: Kind,
	head: boolean,
	count: number, -- số viên trúng gộp trong dấu này
	first: number, -- giờ viên đầu
	last: number, -- giờ viên cuối
}

local HitMark = {}

local RANK: { [Kind]: number } = { block = 1, pen = 2, kill = 3 }

function HitMark.kindOf(hit: Hit): Kind
	local kind: Kind = "block"
	if hit.killed then
		kind = "kill"
	elseif hit.penetrated then
		kind = "pen"
	end
	return kind
end

-- Dấu sau một viên trúng lúc `now`. `merge` = khẩu đang cầm bắn nhiều viên một lần (súng săn): viên trúng trong
-- `window` giây từ viên đầu của dấu hiện tại thì gộp vào dấu đó. Không gộp thì dấu mới thay dấu cũ.
function HitMark.add(current: Mark?, hit: Hit, now: number, window: number, merge: boolean): Mark
	local kind: Kind = HitMark.kindOf(hit)
	if merge and current and now - current.first <= window then
		local strongest: Kind = if RANK[kind] > RANK[current.kind] then kind else current.kind
		local merged: Mark = {
			kind = strongest,
			head = current.head or hit.headshot,
			count = current.count + 1,
			first = current.first,
			last = now,
		}
		return merged
	end
	local fresh: Mark = { kind = kind, head = hit.headshot, count = 1, first = now, last = now }
	return fresh
end

-- Độ trong suốt của dấu lúc `now`: 0 trong `show` giây từ viên cuối, rồi tăng dần tới 1 trong `fade` giây.
-- nil khi không có dấu hoặc dấu đã mờ hẳn (ẩn đi).
function HitMark.transparency(mark: Mark?, now: number, show: number, fade: number): number?
	if mark == nil then
		return nil
	end
	local age = now - mark.last
	if age < show then
		return 0
	end
	if fade <= 0 or age >= show + fade then
		return nil
	end
	return (age - show) / fade
end

return HitMark
