--!strict
-- Gục, cứu và xem đồng đội trong trận PvE (phiếu GĐ3.5, GĐ3.6; luật Tuán chốt 23/12: D-101, D-102). Chỉ ở place trận.
--   * Logic ở Shared/Core/Downed và Shared/Core/Watch (đã test bằng Lune); service này giữ một Downed.Squad cho mỗi tổ đội có mặt
--     trong server, áp sự kiện của module lên nhân vật, thuộc tính, máy người chơi.
--   * Tổ đội theo thông tin trận (RaidTicketService.get(player).squad); chưa có thì người đó đi một mình. Đi một mình:
--     hết máu là chết như GĐ2.
--   * Hết máu: CombatService hỏi qua setLethalGuard. Gục thì máu giữ ở Config/Downed.downedHealth, thuộc tính Downed
--     bật ngay (đòn sau trong cùng nhịp không trúng), nhân vật nằm xuống (PlatformStand), không đi, không bắn, không
--     dùng đồ, không đụng túi đồ (Net.gate, Config/Downed.blockedRemotes), địch bỏ qua
--     (CombatService.isTargetable), không rút được (RaidService).
--   * Cứu: ReviveHold (giữ F hay nút tương tác). Server kiểm cùng tổ đội, khoảng cách, đứng yên mỗi nhịp.
--   * Bỏ cuộc: GiveUpHold. Xem đồng đội: WatchMate, server đặt ReplicationFocus.
--   * Chết hẳn: server đặt máu 0, RaidService.finish lo phần còn lại (mất đồ, tổng kết) như mọi cái chết.
-- Hợp đồng: Remotes MateList, ReviveHold, GiveUpHold, WatchMate; thuộc tính nhân vật Downed, DownEndsAt, DownLeft,
-- DownCount, ReviveBy, ReviveEndsAt; thuộc tính Player MateState (GĐ3.0, docs/CHANGELOG-contracts.md).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Downed)
local Downed = require(ReplicatedStorage.Shared.Core.Downed)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Watch = require(ReplicatedStorage.Shared.Core.Watch)

local ActionService = require(script.Parent.ActionService)
local CombatService = require(script.Parent.CombatService)
local Events = require(script.Parent.Events)
local States = require(ReplicatedStorage.Shared.Core.States)
local ContainerService = require(script.Parent.ContainerService)
local HealthService = require(script.Parent.HealthService)
local RaidTicketService = require(script.Parent.RaidTicketService)

-- Một lần giữ F của người cứu: cứu ai, đứng ở đâu lúc bắt đầu.
type Hold = { target: Player, start: Vector3 }

local RULES: Downed.Rules = Config
local TICK = 0.1 -- giây giữa hai nhịp đếm giờ và kiểm người cứu

local DownService = { Places = { "raid" } }

local squads: { [string]: Downed.Squad } = {}
local keyOf: { [Player]: string } = {} -- tổ đội của người đã vào trận
local byId: { [string]: Player } = {} -- id trong Downed (userId dạng chuỗi) -> Player, kể cả người đã rời server
local lifeSeen: { [string]: Downed.State } = {} -- trạng thái đã báo lần gần nhất của từng người (publishLife)
local holds: { [Player]: Hold } = {}
local giving: { [Player]: boolean? } = {}
local watching: { [Player]: Player } = {}

local function idOf(player: Player): string
	return tostring(player.UserId)
end

local function rootOf(model: Model?): BasePart?
	local root = model and model:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function squadOf(player: Player): Downed.Squad?
	local key = keyOf[player]
	return if key then squads[key] else nil
end

local function wantedKey(player: Player): string
	local ticket = RaidTicketService.get(player)
	return if ticket then ticket.squad else `solo_{player.UserId}`
end

-- Thẻ đồng đội (bản vẽ GĐ3.1-3) cho mọi người còn trong server của tổ đội, và thuộc tính MateState.
local function broadcast(squad: Downed.Squad)
	for _, id in squad.order do
		local player: Player? = byId[id]
		if player == nil or player.Parent ~= Players then
			continue
		end
		local member = squad.members[id]
		player:SetAttribute(Attributes.MateState, Downed.mateState(member.state))
		local mates = {}
		for _, otherId in squad.order do
			local other = byId[otherId]
			if otherId ~= id and other then
				table.insert(mates, {
					userId = other.UserId,
					name = other.DisplayName,
					state = Downed.mateState(squad.members[otherId].state),
				})
			end
		end
		Net.event("MateList"):FireClient(player, mates)
	end
end

-- Người đang xem: giữ người đang xem nếu còn trong trận, không thì sang người kế, hết người thì thôi.
local function refreshWatch(squad: Downed.Squad)
	for viewer, current in watching do
		if squadOf(viewer) ~= squad then
			continue
		end
		local nextId = Watch.follow(squad, idOf(viewer), idOf(current))
		local nextPlayer = if nextId then byId[nextId] else nil
		if nextPlayer and nextPlayer.Parent == Players then
			watching[viewer] = nextPlayer
			viewer.ReplicationFocus = rootOf(nextPlayer.Character)
		else
			watching[viewer] = nil
			viewer.ReplicationFocus = nil
		end
	end
end

local function setClock(character: Model, member: Downed.Member)
	local paused = member.reviver ~= nil
	character:SetAttribute(Attributes.DownLeft, member.bleed)
	character:SetAttribute(Attributes.DownEndsAt, if paused then 0 else workspace:GetServerTimeNow() + member.bleed)
end

-- Nằm ngửa tại chỗ, đầu theo hướng đang nhìn (không bò, D-101).
local function lieDown(character: Model)
	local humanoid = CombatService.humanoidOf(character)
	local root = rootOf(character)
	if humanoid == nil or root == nil then
		return
	end
	humanoid.PlatformStand = true
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local pos = root.Position
	local hit = workspace:Raycast(pos, Vector3.new(0, -12, 0), params)
	local groundY = if hit then hit.Position.Y else pos.Y - (humanoid.HipHeight + root.Size.Y / 2)
	local flat = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if flat.Magnitude < 1e-3 then
		flat = Vector3.new(0, 0, -1)
	end
	local at = Vector3.new(pos.X, groundY + root.Size.Z / 2 + 0.1, pos.Z)
	root.CFrame = CFrame.lookAt(at, at + Vector3.yAxis, flat.Unit)
end

-- Đứng dậy tại chỗ, mặt theo hướng đầu lúc nằm.
local function standUp(character: Model)
	local humanoid = CombatService.humanoidOf(character)
	local root = rootOf(character)
	if humanoid == nil or root == nil then
		return
	end
	local flat = root.CFrame.UpVector * Vector3.new(1, 0, 1)
	if flat.Magnitude < 1e-3 then
		flat = Vector3.new(0, 0, -1)
	end
	local at = root.Position + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0)
	humanoid.PlatformStand = false
	root.CFrame = CFrame.lookAt(at, at + flat.Unit)
end

local function clearDownAttributes(character: Model)
	character:SetAttribute(Attributes.Downed, nil)
	character:SetAttribute(Attributes.DownEndsAt, 0)
	character:SetAttribute(Attributes.DownLeft, 0)
	character:SetAttribute(Attributes.ReviveBy, 0)
	character:SetAttribute(Attributes.ReviveEndsAt, 0)
end

-- Báo `StateChanged` đúng một lần cho mỗi lần một người đổi trạng thái đứng, gục, chết, đã rút. Luật đổi nằm ở
-- `Shared/Core/Downed` (theo `States.life`); ở đây chỉ so với lần báo trước để phát bản tin.
local function publishLife(squad: Downed.Squad)
	for _, id in squad.order do
		local member = squad.members[id]
		local seen: Downed.State? = lifeSeen[id]
		if seen == member.state then
			continue
		end
		local state: Downed.State = member.state
		lifeSeen[id] = state
		if seen ~= nil then
			Events.emit(
				"StateChanged",
				{ machine = States.life.name, subject = byId[id], from = seen, to = state, at = os.clock() }
			)
		end
	end
end

local function apply(squad: Downed.Squad, events: { Downed.Event })
	publishLife(squad)
	if #events == 0 then
		return
	end
	for _, event in events do
		local player = byId[event.id]
		local character = if player then player.Character else nil
		local member = squad.members[event.id]
		if event.kind == "down" then
			if player then
				holds[player] = nil
				giving[player] = nil
				ActionService.cancel(player)
				ContainerService.close(player)
			end
			if character and member then
				character:SetAttribute(Attributes.Downed, true)
				character:SetAttribute(Attributes.DownCount, member.downs)
				character:SetAttribute(Attributes.ReviveBy, 0)
				character:SetAttribute(Attributes.ReviveEndsAt, 0)
				setClock(character, member)
				lieDown(character)
			end
			Log.info(`{if player then player.Name else event.id} gục lần {if member then member.downs else "?"}`)
		elseif event.kind == "revived" then
			local by = if event.by then byId[event.by] else nil
			if by then
				holds[by] = nil
			end
			if character then
				clearDownAttributes(character)
				local humanoid = CombatService.humanoidOf(character)
				if humanoid then
					character:SetAttribute("CombatDefeat", nil)
					HealthService.set(humanoid, Downed.reviveHealth(humanoid.MaxHealth, RULES), "revive")
				end
				standUp(character)
			end
			Log.info(`{if player then player.Name else event.id} được {if by then by.Name else "?"} cứu dậy`)
		elseif event.kind == "revive_stopped" then
			local by = if event.by then byId[event.by] else nil
			if by then
				holds[by] = nil
			end
			if character and member and member.state == "down" then
				character:SetAttribute(Attributes.ReviveBy, 0)
				character:SetAttribute(Attributes.ReviveEndsAt, 0)
				setClock(character, member)
			end
		elseif event.kind == "dead" then
			if player then
				holds[player] = nil
				giving[player] = nil
			end
			if character then
				character:SetAttribute(Attributes.Downed, nil)
				character:SetAttribute(Attributes.DownEndsAt, 0)
				local humanoid = CombatService.humanoidOf(character)
				-- Hết máu theo đường thường thì máu đã là 0; các lý do khác (hết giờ, bỏ cuộc, đồng đội ra) đặt ở đây,
				-- Humanoid.Died báo RaidService.
				if humanoid and humanoid.Health > 0 then
					HealthService.set(humanoid, 0, "down_dead")
				end
			end
			Log.info(`{if player then player.Name else event.id} chết hẳn ({event.reason or "?"})`)
		end
	end
	broadcast(squad)
	refreshWatch(squad)
end

-- Đưa người chơi vào đúng tổ đội theo thông tin trận. `fresh` = vào trận mới (đứng, chưa gục lần nào).
local function place(player: Player, fresh: boolean)
	local key = wantedKey(player)
	local id = idOf(player)
	local old = keyOf[player]
	local member: Downed.Member? = nil
	if old and old ~= key and squads[old] then
		member = Downed.remove(squads[old], id)
		if #squads[old].order == 0 then
			squads[old] = nil
		else
			broadcast(squads[old])
		end
	elseif old == key and squads[key] and not fresh then
		return
	end
	local squad = squads[key]
	if squad == nil then
		squad = Downed.new({})
		squads[key] = squad
	end
	Downed.add(squad, id, if fresh then nil else member)
	keyOf[player] = key
	byId[id] = player
	-- Vào trận mới hay đổi tổ đội là điểm bắt đầu để so, không phải một lần đổi trạng thái.
	lifeSeen[id] = squad.members[id].state
	broadcast(squad)
end

-- RaidService: người chơi bắt đầu một trận (đứng, chưa gục lần nào).
function DownService.join(player: Player)
	holds[player] = nil
	giving[player] = nil
	if watching[player] then
		watching[player] = nil
		player.ReplicationFocus = nil
	end
	place(player, true)
end

-- RaidService: rút thành công.
function DownService.extracted(player: Player)
	local squad = squadOf(player)
	if squad then
		local events = Downed.extracted(squad, idOf(player))
		-- Rút khi cả tổ đội còn đứng thì không có sự kiện nào, nhưng thẻ đồng đội vẫn phải thành "Đã rút"
		-- (lỗi P2 chạy thử 23/12: apply thoát sớm khi không có sự kiện nên không gửi MateList).
		if #events == 0 then
			publishLife(squad)
			broadcast(squad)
			refreshWatch(squad)
		else
			apply(squad, events)
		end
	end
end

-- RaidService: chết (mọi đường; đã chết thì không có gì xảy ra).
function DownService.died(player: Player)
	local squad = squadOf(player)
	if squad then
		apply(squad, Downed.die(squad, idOf(player), "killed"))
	end
end

-- RaidService: thoát game giữa trận là chết; người gục thoát game cũng chết (D-102).
function DownService.left(player: Player)
	local squad = squadOf(player)
	if squad then
		apply(squad, Downed.die(squad, idOf(player), "left"))
	end
end

local function stopHold(reviver: Player)
	local hold = holds[reviver]
	holds[reviver] = nil
	if hold == nil then
		return
	end
	local squad = squadOf(hold.target)
	if squad then
		apply(squad, Downed.stopRevive(squad, idOf(hold.target)))
	end
end

local function onReviveHold(player: Player, on: any, target: any)
	if type(on) ~= "boolean" then
		return
	end
	if not on then
		stopHold(player)
		return
	end
	if type(target) ~= "number" or holds[player] ~= nil then
		return
	end
	local mate = Players:GetPlayerByUserId(target)
	local squad = squadOf(player)
	if mate == nil or squad == nil or squadOf(mate) ~= squad then
		return
	end
	local root, mateRoot = rootOf(player.Character), rootOf(mate.Character)
	if root == nil or mateRoot == nil or not CombatService.isTargetable(player.Character) then
		return
	end
	local flat = (root.Position - mateRoot.Position) * Vector3.new(1, 0, 1)
	if flat.Magnitude > Config.reviveRange or math.abs(root.Position.Y - mateRoot.Position.Y) > Config.reviveHeight then
		return
	end
	if not Downed.startRevive(squad, idOf(player), idOf(mate)) then
		return
	end
	holds[player] = { target = mate, start = root.Position }
	ActionService.cancel(player)
	local character = mate.Character :: Model
	local member = squad.members[idOf(mate)]
	character:SetAttribute(Attributes.ReviveBy, player.UserId)
	character:SetAttribute(Attributes.ReviveEndsAt, workspace:GetServerTimeNow() + Config.reviveTime)
	setClock(character, member)
end

local function onGiveUpHold(player: Player, on: any)
	if type(on) ~= "boolean" then
		return
	end
	local squad = squadOf(player)
	if squad and Downed.state(squad, idOf(player)) == "down" then
		giving[player] = if on then true else nil
	end
end

local function onWatchMate(player: Player, target: any)
	local squad = squadOf(player)
	if squad == nil then
		return
	end
	if target == nil then
		watching[player] = nil
		player.ReplicationFocus = nil
		return
	end
	if type(target) ~= "number" then
		return
	end
	local mate = Players:GetPlayerByUserId(target)
	if mate == nil or table.find(Watch.candidates(squad, idOf(player)), idOf(mate)) == nil then
		return
	end
	watching[player] = mate
	player.ReplicationFocus = rootOf(mate.Character)
end

local function point(v: Vector3): Downed.Point
	return { x = v.X, y = v.Y, z = v.Z }
end

local function tick(dt: number)
	-- Người cứu nhích đi, ra xa, hay không còn đứng: dừng, lần sau cứu lại từ đầu.
	for reviver, hold in holds do
		local root, mateRoot = rootOf(reviver.Character), rootOf(hold.target.Character)
		local ok = root ~= nil
			and mateRoot ~= nil
			and CombatService.isTargetable(reviver.Character)
			and Downed.reviveHolds(point(hold.start), point(root.Position), point(mateRoot.Position), RULES)
		if not ok then
			stopHold(reviver)
		end
	end
	for _, squad in squads do
		local events: { Downed.Event } = {}
		for _, id in table.clone(squad.order) do
			local player: Player? = byId[id]
			local holding = player ~= nil and giving[player] == true
			for _, event in Downed.holdGiveUp(squad, id, holding, dt, RULES) do
				table.insert(events, event)
			end
		end
		for _, event in Downed.step(squad, dt, RULES) do
			table.insert(events, event)
		end
		apply(squad, events)
	end
end

function DownService:Init()
	Net.event("MateList")
end

function DownService:Start()
	CombatService.setLethalGuard(function(character: Model): boolean
		local player = Players:GetPlayerFromCharacter(character)
		local squad = if player then squadOf(player) else nil
		if player == nil or squad == nil then
			return false
		end
		local events = Downed.zeroHealth(squad, idOf(player), RULES)
		local down = Downed.state(squad, idOf(player)) == "down"
		if down then
			-- Bật ngay: đòn tiếp theo trong cùng nhịp không trúng, địch thôi nhắm.
			character:SetAttribute(Attributes.Downed, true)
		end
		task.defer(apply, squad, events)
		return down
	end)

	Net.gate(Config.blockedRemotes, function(player: Player): boolean
		return not CombatService.isDowned(player.Character)
	end)
	Net.on("ReviveHold", onReviveHold)
	Net.on("GiveUpHold", onGiveUpHold)
	Net.on("WatchMate", onWatchMate)

	-- Thông tin trận tới muộn hơn lúc vào trận, hay tổ đội đổi (thử hai người trong Studio): chuyển tổ đội, giữ trạng thái.
	RaidTicketService.onTicket(function(player: Player)
		if keyOf[player] ~= nil and player.Parent == Players then
			place(player, false)
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		stopHold(player)
		giving[player] = nil
		watching[player] = nil
		for viewer, current in watching do
			if current == player then
				watching[viewer] = nil
				viewer.ReplicationFocus = nil
			end
		end
		-- RaidService báo DownService.left trong cùng sự kiện này (thứ tự nối không chắc): bỏ tổ đội sau nhịp đó.
		-- byId giữ lại: đồng đội vẫn thấy thẻ "Đã chết" của người đã thoát.
		task.defer(function()
			keyOf[player] = nil
		end)
	end)

	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(TICK)
			local now = os.clock()
			tick(now - last)
			last = now
		end
	end)
end

return DownService
