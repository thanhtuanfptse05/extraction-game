--!strict
-- Nội dung bảng điều khiển ở bãi xe (phiếu GĐ3.2, GĐ3.3, GĐ3.4; bản vẽ GĐ3.1-1a, 1b, 2). Logic thuần, test bằng
-- tests/SquadPanel.spec.luau: từ bản tổ đội server gửi (SquadView) và số của chính người chơi, ra mọi thứ bảng cần
-- hiện. UI/RaidPanel chỉ vẽ theo kết quả này. Server vẫn kiểm lại mọi nút (không tin client).
--
-- Luật hiện (theo phiếu GĐ3 và GD3-can-quyet-dinh.md):
--   * Trưởng (hay người đi một mình) chọn map, mức độ, chế độ; thành viên chỉ xem và bấm Sẵn sàng (T3).
--   * Mức map không có: viền nét đứt, mờ. Map chỉ có một mức: dòng "Map này chỉ có mức ...".
--   * PvP hiện nhưng khóa ("Sắp có", GĐ7).
--   * Điều kiện vào trận: mỗi luật một dòng kèm số của chính mình; dấu đỏ khi có người trong tổ đội thiếu luật đó.
--     Giới hạn dưới về cấp chỉ xét giáp thân (Tuán 23/12) nên tách thành dòng riêng, không ghép "cấp 3 đến 5" như
--     bản vẽ (luật thắng bản vẽ; T13).
--   * Có người thiếu: khung đỏ nói rõ ai thiếu gì; thẻ người đó đỏ; nút Vào trận khóa.
--   * Nút Vào trận của trưởng mở khi mọi người ở căn cứ này, đã về từ trận, đã sẵn sàng và đủ điều kiện.

local RaidPick = require("../Systems/RaidPick")
local Types = require("../Contracts/Types")

-- Dịch khóa chuỗi (Util/Text.get ở máy người chơi; test truyền hàm giả).
export type Translate = (key: string, args: { [string]: any }?) -> string

-- Số của chính người chơi, tính ở máy người chơi từ túi đồ (Shared/Systems/EntryRules).
export type Mine = {
	tier: number, -- cấp cao nhất mang theo (EntryRules.maxTier)
	armorTier: number, -- cấp giáp thân đang mặc, 0 là không mặc (EntryRules.armorTier)
	worn: number, -- giá trị đồ đang mặc và cầm (sàn)
	carried: number, -- giá trị mọi món tính giá mang theo (trần)
}

export type Options = {
	view: Types.SquadView,
	me: number,
	catalog: RaidPick.Catalog,
	isDev: boolean,
	mine: Mine,
	t: Translate,
	itemName: (id: string) -> string,
	number: (n: number) -> string, -- Util/Text.number
}

export type Choice = "on" | "off" | "dis" -- đang chọn, chọn được, không có (nét đứt)

export type MapCard = {
	id: string,
	name: string,
	tagLevel: Types.RaidLevel?, -- mức đầu tiên map có (nhãn màu cạnh tên)
	tag: string?,
	note: string?, -- "Chỉ có ở game Dev"
	state: Choice,
}

export type LevelCell = { level: Types.RaidLevel, text: string, state: Choice }
export type ModeCell = { mode: Types.RaidMode, text: string, state: Choice, soon: string? }

export type RuleState = "ok" | "bad" | "none"
export type RuleRow = { text: string, you: string?, state: RuleState }

export type Pill = "ready" | "not_ready" | "blocked" | "away"
export type MemberRow = {
	userId: number,
	name: string,
	you: boolean,
	leader: boolean,
	role: string?, -- "Trưởng tổ đội"
	pill: Pill?,
	pillText: string?,
	bad: boolean, -- thẻ đỏ (người này thiếu điều kiện)
}

export type FailRow = { text: string }

export type Footer = {
	line: string?,
	bad: boolean,
	button: "enter" | "ready" | "unready",
	text: string,
	enabled: boolean,
}

export type Model = {
	leader: boolean, -- người xem chọn được trận (trưởng hay đi một mình)
	maps: { MapCard },
	levels: { LevelCell },
	levelNote: string?,
	modes: { ModeCell },
	rules: { RuleRow },
	fails: { FailRow },
	squadTitle: string,
	members: { MemberRow },
	empty: number, -- số chỗ trống
	canInvite: boolean,
	giveLeadTo: number?, -- trưởng trao quyền cho người này (tổ đội 2 người: người còn lại)
	canLeave: boolean,
	footer: Footer,
}

local SquadPanel = {}

local LEVELS: { Types.RaidLevel } = { "easy", "normal", "hard" }
local MODES: { Types.RaidMode } = { "pve", "pvp" }

local function levelText(t: Translate, level: Types.RaidLevel): string
	return t(`squad.level_{level}`)
end

local function hasKind(fails: { Types.EntryFail }, kind: Types.EntryFailKind): boolean
	for _, fail in fails do
		if fail.kind == kind then
			return true
		end
	end
	return false
end

local function failedUsers(fails: { Types.EntryFail }): { [number]: boolean }
	local result: { [number]: boolean } = {}
	for _, fail in fails do
		result[fail.userId] = true
	end
	return result
end

-- Lý do của một dòng thiếu điều kiện ("Giáp thân cấp 5, map này tối đa cấp 3").
function SquadPanel.reason(fail: Types.EntryFail, options: Options): string
	local t, number = options.t, options.number
	if fail.kind == "tier" then
		local args = {
			item = if fail.item then options.itemName(fail.item) else "",
			tier = fail.tier or 0,
			max = fail.limit,
		}
		return t(if fail.safe then "squad.fail_tier_safe" else "squad.fail_tier", args)
	elseif fail.kind == "armor_min" then
		if fail.item == nil or (fail.tier or 0) <= 0 then
			return t("squad.fail_no_armor", { min = fail.limit })
		end
		return t("squad.fail_armor_min", { tier = fail.tier, min = fail.limit })
	elseif fail.kind == "cap" then
		local value = fail.value or 0
		return t("squad.fail_cap", { value = number(value), over = number(math.max(value - fail.limit, 0)) })
	end
	local value = fail.value or 0
	return t("squad.fail_floor", { value = number(value), under = number(math.max(fail.limit - value, 0)) })
end

local function memberOf(view: Types.SquadView, userId: number): Types.SquadMemberView?
	for _, member in view.members do
		if member.userId == userId then
			return member
		end
	end
	return nil
end

local function rulesRows(rules: Types.LevelRules?, options: Options): { RuleRow }
	local t, number, mine, fails = options.t, options.number, options.mine, options.view.fails
	local rows: { RuleRow } = {}
	if rules == nil then
		return rows
	end
	local function you(value: string): string
		return t("squad.you_have", { value = value })
	end
	local function state(kind: Types.EntryFailKind): RuleState
		return if hasKind(fails, kind) then "bad" else "ok"
	end
	if rules.tierMax then
		table.insert(rows, {
			text = t("squad.rule_tier", { max = rules.tierMax }),
			you = you(t("squad.tier_n", { n = mine.tier })),
			state = state("tier"),
		})
	end
	if rules.tierMin then
		table.insert(rows, {
			text = t("squad.rule_armor_min", { min = rules.tierMin }),
			you = you(t("squad.tier_n", { n = mine.armorTier })),
			state = state("armor_min"),
		})
	end
	if rules.valueCap then
		table.insert(rows, {
			text = t("squad.rule_cap", { max = number(rules.valueCap) }),
			you = you(number(mine.carried)),
			state = state("cap"),
		})
	end
	if rules.valueFloor then
		table.insert(rows, {
			text = t("squad.rule_floor", { min = number(rules.valueFloor) }),
			you = you(number(mine.worn)),
			state = state("floor"),
		})
	else
		table.insert(rows, { text = t("squad.rule_no_floor"), state = "none" })
	end
	return rows
end

local function footerFor(view: Types.SquadView, options: Options, leader: boolean): Footer
	local t, me = options.t, options.me
	local fails = view.fails
	local away: Types.SquadMemberView? = nil
	local missing = false
	local notReady: Types.SquadMemberView? = nil
	for _, member in view.members do
		if member.where == "raid" then
			away = away or member
		elseif member.where ~= "here" then
			missing = true
		elseif member.userId ~= view.leader and not member.ready then
			notReady = notReady or member
		end
	end
	local line: string? = nil
	local bad = false
	if away then
		line = t("squad.wait_back", { name = (away :: Types.SquadMemberView).name })
	elseif missing then
		line = t("squad.not_all_here")
		bad = true
	elseif #fails > 0 then
		line = t("squad.blocked_hint")
		bad = true
	end
	if leader then
		if line == nil and notReady then
			line = t("squad.wait_ready", { name = (notReady :: Types.SquadMemberView).name })
		elseif line == nil and #view.members > 1 then
			line = t("squad.all_ready")
		end
		return {
			line = line,
			bad = bad,
			button = "enter",
			text = t("squad.enter"),
			enabled = away == nil and not missing and #fails == 0 and notReady == nil,
		}
	end
	local self = memberOf(view, me)
	local ready = self ~= nil and self.ready
	local leaderView = memberOf(view, view.leader)
	local leaderName = if leaderView then leaderView.name else ""
	if line == nil then
		line = if ready
			then t("squad.leader_starts", { name = leaderName })
			else t("squad.leader_picks", { name = leaderName })
	end
	return {
		line = line,
		bad = bad,
		button = if ready then "unready" else "ready",
		text = t(if ready then "squad.unready" else "squad.ready"),
		enabled = true,
	}
end

function SquadPanel.build(options: Options): Model
	local view, me, t, catalog = options.view, options.me, options.t, options.catalog
	local pick = view.pick
	local leader = view.leader == me
	local blocked = failedUsers(view.fails)

	local maps: { MapCard } = {}
	for _, id in RaidPick.visible(catalog, options.isDev) do
		local entry = catalog.maps[id]
		local levels = RaidPick.levelsOf(catalog, id)
		local first: Types.RaidLevel? = levels[1]
		table.insert(maps, {
			id = id,
			name = t(entry.nameKey),
			tagLevel = first,
			tag = if first then levelText(t, first) else nil,
			note = if entry.devOnly then t("squad.dev_only") else nil,
			state = if id == pick.map then "on" else "off",
		})
	end

	local has = RaidPick.levelsOf(catalog, pick.map)
	local levels: { LevelCell } = {}
	for _, level: Types.RaidLevel in LEVELS do
		local state: Choice = if level == pick.level then "on" elseif table.find(has, level) then "off" else "dis"
		table.insert(levels, { level = level, text = levelText(t, level), state = state })
	end
	local only: Types.RaidLevel? = if #has == 1 then has[1] else nil
	local levelNote = if only then t("squad.level_only", { level = levelText(t, only) }) else nil

	local modes: { ModeCell } = {}
	for _, mode: Types.RaidMode in MODES do
		local locked = RaidPick.LOCKED_MODES[mode] == true
		local state: Choice = if locked then "dis" elseif mode == pick.mode then "on" else "off"
		table.insert(modes, {
			mode = mode,
			text = t(`squad.mode_{mode}`),
			state = state,
			soon = if locked then t("squad.soon") else nil,
		})
	end

	local fails: { FailRow } = {}
	for _, fail in view.fails do
		local member = memberOf(view, fail.userId)
		local name = if fail.userId == me then t("squad.you") elseif member then member.name else ""
		table.insert(fails, { text = t("squad.fail_who", { name = name, reason = SquadPanel.reason(fail, options) }) })
	end

	local members: { MemberRow } = {}
	local giveLeadTo: number? = nil
	for _, member in view.members do
		local isLeader = member.userId == view.leader
		local pill: Pill? = nil
		local pillText: string? = nil
		if member.where == "raid" then
			pill, pillText = "away", t("squad.where_raid")
		elseif member.where == "off" then
			pill, pillText = "away", t("squad.where_off")
		elseif blocked[member.userId] then
			pill, pillText = "blocked", t("squad.blocked")
		elseif not isLeader then
			pill = if member.ready then "ready" else "not_ready"
			pillText = t(if member.ready then "squad.ready" else "squad.not_ready")
		end
		if leader and not isLeader and giveLeadTo == nil then
			giveLeadTo = member.userId
		end
		table.insert(members, {
			userId = member.userId,
			name = member.name,
			you = member.userId == me,
			leader = isLeader,
			role = if isLeader then t("squad.leader") else nil,
			pill = pill,
			pillText = pillText,
			bad = blocked[member.userId] == true,
		})
	end

	local max = math.max(view.maxSquad, #view.members)
	return {
		leader = leader,
		maps = maps,
		levels = levels,
		levelNote = levelNote,
		modes = modes,
		rules = rulesRows(RaidPick.rules(catalog, pick), options),
		fails = fails,
		squadTitle = t("squad.title", { n = #view.members, max = max }),
		members = members,
		empty = max - #view.members,
		canInvite = leader and #view.members < max,
		giveLeadTo = giveLeadTo,
		canLeave = #view.members > 1,
		footer = footerFor(view, options, leader),
	}
end

-- Lựa chọn mới khi trưởng bấm một ô: đổi map thì giữ mức nếu map mới có, không thì lấy mức đầu tiên của map đó.
-- nil khi ô đó không chọn được (không có, đang chọn, khóa).
function SquadPanel.pickMap(catalog: RaidPick.Catalog, pick: Types.RaidPick, map: string): Types.RaidPick?
	if map == pick.map then
		return nil
	end
	local levels = RaidPick.levelsOf(catalog, map)
	if #levels == 0 then
		return nil
	end
	local level: Types.RaidLevel = if table.find(levels, pick.level) then pick.level else levels[1]
	return { map = map, level = level, mode = pick.mode }
end

function SquadPanel.pickLevel(catalog: RaidPick.Catalog, pick: Types.RaidPick, level: Types.RaidLevel): Types.RaidPick?
	if level == pick.level or not table.find(RaidPick.levelsOf(catalog, pick.map), level) then
		return nil
	end
	return { map = pick.map, level = level, mode = pick.mode }
end

function SquadPanel.pickMode(pick: Types.RaidPick, mode: Types.RaidMode): Types.RaidPick?
	if mode == pick.mode or RaidPick.LOCKED_MODES[mode] then
		return nil
	end
	return { map = pick.map, level = pick.level, mode = mode }
end

-- Danh sách mời (bản vẽ GĐ3.1-2): thẻ Bạn bè (mọi bạn bè, ở đâu cũng hiện) và Cùng căn cứ (mọi người ở căn cứ này).
export type InviteTab = "friends" | "base"
export type InviteRow = {
	userId: number,
	name: string,
	where: string, -- "Đang ở căn cứ này", "Đang ở Căn cứ 7", "Đang trong trận"...
	state: "invite" | "invited" | "off", -- off: không mời được (trong trận, không mở game, đã có tổ đội), mờ
	invited: string?, -- "Đã mời · 24 s"
}
export type InviteList = {
	tab: InviteTab,
	friends: string, -- "Bạn bè (4)"
	base: string, -- "Cùng căn cứ (6)"
	rows: { InviteRow },
}

-- `until`: giờ hết hạn lời mời mình đã gửi (theo đồng hồ `now`), máy người chơi tự đếm từ lúc bấm Mời.
function SquadPanel.inviteList(
	targets: { Types.InviteTarget },
	tab: InviteTab,
	now: number,
	sentUntil: { [number]: number },
	t: Translate
): InviteList
	local friends, here = 0, 0
	local rows: { InviteRow } = {}
	for _, target in targets do
		if target.friend then
			friends += 1
		end
		if target.where == "here" then
			here += 1
		end
		local show = if tab == "friends" then target.friend else target.where == "here"
		if not show then
			continue
		end
		local where: string
		if target.where == "here" then
			where = t("squad.where_here")
		elseif target.where == "other" then
			where = t("squad.where_other", { base = t("squad.base_name", { n = target.base or 0 }) })
		elseif target.where == "raid" then
			where = t("squad.where_raid")
		elseif target.where == "squad" then
			where = t("squad.where_squad")
		else
			where = t("squad.where_off")
		end
		local state: "invite" | "invited" | "off" = "off"
		local invited: string? = nil
		if target.where == "here" or target.where == "other" then
			local left = (sentUntil[target.userId] or 0) - now
			if target.invited or left > 0 then
				state = "invited"
				invited = t("squad.invited", { seconds = math.max(math.ceil(left), 0) })
			else
				state = "invite"
			end
		end
		table.insert(
			rows,
			{ userId = target.userId, name = target.name, where = where, state = state, invited = invited }
		)
	end
	return {
		tab = tab,
		friends = t("squad.tab_friends", { n = friends }),
		base = t("squad.tab_base", { n = here }),
		rows = rows,
	}
end

-- Phần còn lại của thời hạn lời mời (0 đến 1) cho vạch thời gian trên thẻ lời mời.
function SquadPanel.inviteLeft(expiresAt: number, now: number, seconds: number): number
	if seconds <= 0 then
		return 0
	end
	return math.clamp((expiresAt - now) / seconds, 0, 1)
end

-- Thẻ tổ đội ở căn cứ (bản vẽ GĐ3.1-2 mục 4): mọi đồng đội trừ mình, theo thứ tự vào; rỗng khi đi một mình.
export type Mate = { userId: number, name: string, leader: boolean }
function SquadPanel.mates(view: Types.SquadView?, me: number): { Mate }
	local result: { Mate } = {}
	if view == nil then
		return result
	end
	for _, member in view.members do
		if member.userId ~= me then
			table.insert(result, { userId = member.userId, name = member.name, leader = member.userId == view.leader })
		end
	end
	return result
end

-- Tỉ lệ thu nhỏ mới của bảng. Đổi tỉ lệ làm chữ xuống dòng khác đi nên chiều cao tự nhiên cũng đổi nhẹ; cần nhỏ hơn thì
-- theo ngay, chỉ to ra khi dư rõ, nếu không bảng nhảy qua lại giữa hai tỉ lệ (chạy thử 23/12: 0,867 và 0,875).
function SquadPanel.fitScale(current: number, wanted: number): number
	if wanted < current - 0.001 or wanted > current + 0.03 then
		return wanted
	end
	return current
end

return SquadPanel
