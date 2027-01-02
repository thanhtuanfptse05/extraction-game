--!strict
-- Chọn người ngoại cảnh nào hiện trên máy này: những người gần camera nhất, không quá `limit` người và không xa quá
-- `range` stud. Người đang hiện được ưu tiên thêm `keep` stud để không chớp tắt ở ranh giới. Logic thuần, test bằng Lune.

local NpcCrowdPick = {}

export type View = { limit: number, range: number }

-- `distances`: stud từ camera tới từng người. Trả về tập chỉ số được hiện.
function NpcCrowdPick.pick(
	distances: { number },
	shown: { [number]: boolean },
	view: View,
	keep: number
): { [number]: boolean }
	local list: { { index: number, score: number } } = {}
	for index, distance in distances do
		local score = distance - (if shown[index] then keep else 0)
		if score <= view.range then
			table.insert(list, { index = index, score = score })
		end
	end
	table.sort(list, function(a, b)
		if a.score == b.score then
			return a.index < b.index
		end
		return a.score < b.score
	end)
	local out: { [number]: boolean } = {}
	for place = 1, math.min(#list, view.limit) do
		out[list[place].index] = true
	end
	return out
end

return NpcCrowdPick
