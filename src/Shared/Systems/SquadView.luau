--!strict
-- Dựng dữ liệu bảng điều khiển gửi xuống máy người chơi (Types.SquadView, Types.InviteTarget; hợp đồng GĐ3.0). Logic
-- thuần, test bằng tests/SquadView.spec.luau. Server gọi với dữ liệu thật; máy người chơi chỉ hiện.

local Types = require("../Contracts/Types")

local SquadView = {}

-- Thông tin một người mà server căn cứ biết: tên và đang ở đâu.
export type Person = {
	name: string,
	where: Types.SquadWhere,
}

-- Bảng của một tổ đội. `people[userId]` thiếu thì tên rỗng và "off".
function SquadView.build(
	squad: Types.Squad,
	people: { [number]: Person },
	maxSquad: number,
	fails: { Types.EntryFail },
	base: number?
): Types.SquadView
	local members: { Types.SquadMemberView } = {}
	for _, userId in squad.members do
		local person = people[userId]
		local where: Types.SquadWhere = if squad.away[userId] then "raid" elseif person then person.where else "off"
		table.insert(members, {
			userId = userId,
			name = if person then person.name else "",
			ready = squad.ready[userId] == true,
			where = where,
		})
	end
	return {
		id = squad.id,
		leader = squad.leader,
		maxSquad = maxSquad,
		pick = table.clone(squad.pick),
		members = members,
		fails = table.clone(fails),
		base = base,
	}
end

-- Một người có thể hiện trong danh sách mời.
export type Candidate = {
	userId: number,
	name: string,
	friend: boolean,
	where: Types.SquadWhere,
	squadSize: number, -- số người trong tổ đội hiện tại của họ (1 = một mình); không biết thì 1
	base: number?,
}

local WHERE_ORDER: { [string]: number } = { here = 1, other = 2, squad = 3, raid = 4, off = 5 }

-- Danh sách mời của `viewer`: bỏ chính mình và người đã cùng tổ đội; người đã có tổ đội khác hiện "squad". Người mời
-- được (cùng căn cứ, căn cứ khác) lên trước, rồi theo tên. `invited[userId]` = đã mời, đang chờ trả lời.
function SquadView.targets(
	viewer: number,
	squad: Types.Squad,
	candidates: { Candidate },
	invited: { [number]: boolean }
): { Types.InviteTarget }
	local seen: { [number]: boolean } = {}
	local result: { Types.InviteTarget } = {}
	for _, candidate in candidates do
		local userId = candidate.userId
		if userId == viewer or seen[userId] or table.find(squad.members, userId) then
			continue
		end
		seen[userId] = true
		local where: Types.InviteTargetWhere = candidate.where
		if (where == "here" or where == "other") and candidate.squadSize > 1 then
			where = "squad"
		end
		table.insert(result, {
			userId = userId,
			name = candidate.name,
			friend = candidate.friend,
			where = where,
			base = candidate.base,
			invited = if invited[userId] then true else nil,
		})
	end
	table.sort(result, function(a: Types.InviteTarget, b: Types.InviteTarget): boolean
		local oa, ob = WHERE_ORDER[a.where] or 9, WHERE_ORDER[b.where] or 9
		if oa ~= ob then
			return oa < ob
		end
		if a.name ~= b.name then
			return a.name < b.name
		end
		return a.userId < b.userId
	end)
	return result
end

return SquadView
