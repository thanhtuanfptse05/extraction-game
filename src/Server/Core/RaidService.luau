--!strict
-- Một trận từ lúc vào tới lúc rút hoặc chết (bản giao phần 6, D-010; kế hoạch A7).
--   * Vòng rút cố định: đứng trong vòng đủ thời gian thì tự rút; ra khỏi vòng thì đếm lại.
--     Trong lúc chờ vẫn đánh và bị đánh như thường.
--   * Rút: giữ toàn bộ đồ. Chết: mất hết trừ cận chiến và ô an toàn. Thoát game giữa trận tính là chết.
--   * Hết trận: màn tổng kết (số địch đã hạ, giá trị đồ mang về nếu sống, thời gian trận).
--     Bấm nút là vào trận mới ở điểm vào ngẫu nhiên, mang theo đồ đang có trên người (GĐ0.4).
--   * Game có hai place (GĐ0.5 đợt 2, PlaceService): nút sau trận đưa về căn cứ thay vì vào trận mới;
--     người chơi vào thẳng place trận (không qua cổng ở căn cứ) thì bị đưa về căn cứ.
--     Studio và game chưa đủ hai place: như cũ, một place.
--   * Hồ sơ (G2.1, GĐ0.4): cờ đang trong trận bật khi vào, tắt khi rút hoặc chết (DataService);
--     đồ trên người lưu trong hồ sơ; chết thì quyền nhận gói khởi đầu bật lại.
--   * Server tự sinh nhân vật (tắt CharacterAutoLoads) để chết không tự hồi sinh giữa trận.
--   * Máu, đói, khát mang từ căn cứ vào trận, rút thì mang về, chết thì đầy (D-043, GĐ2.3): VitalsService.
--   * Rời trận khi trận chưa xong (thoát, rớt mạng, server sập) là chết (GĐ2.5): mọi dấu của trận (chỗ hiện ở căn
--     cứ, máu đói khát) ghi trước, rồi mới bật cờ trong trận (DataService.raidStarted lưu hồ sơ ngay), nên lần
--     lưu đó đã có đủ. Hết trận ghi một dòng Output: số món lúc vào, lúc ra, số giao dịch trong trận (so nhật ký).
--   * Tổ đội (GĐ3.5): gục và cứu ở DownService. Người gục không rút được; rút, chết, thoát game đều báo DownService
--     (người gục còn lại có thể chết theo).
-- Logic thuần ở Shared/Core/Raid (đã test bằng Lune).

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Raid)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local PvpConfig = require(ReplicatedStorage.Shared.Config.Pvp)
local PvpMatch = require(ReplicatedStorage.Shared.Core.PvpMatch)
local Raid = require(ReplicatedStorage.Shared.Core.Raid)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local ActionService = require(script.Parent.ActionService)
local CombatService = require(script.Parent.CombatService)
local ContainerService = require(script.Parent.ContainerService)
local DataService = require(script.Parent.DataService)
local Events = require(script.Parent.Events)
local Fsm = require(ReplicatedStorage.Shared.Core.Fsm)
local States = require(ReplicatedStorage.Shared.Core.States)
local PlayerAppearance = require(script.Parent.PlayerAppearance)
local DownService = require(script.Parent.DownService)
local LiveConfig = require(script.Parent.LiveConfig)
local InventoryService = require(script.Parent.InventoryService)
local MapService = require(script.Parent.MapService)
local PlaceService = require(script.Parent.PlaceService)
local RaidTicketService = require(script.Parent.RaidTicketService)
local Relocate = require(script.Parent.Relocate)
local TransactionService = require(script.Parent.TransactionService)
local VitalsService = require(script.Parent.VitalsService)

type State = {
	resultId: string?, -- mã của trận này với người chơi này, kèm theo các bước "RaidJoined", "RaidSettling"
	status: Types.RaidStatus,
	startedAt: number,
	kills: number,
	pvpKills: number, -- GĐ7.3 (D-056): số người chơi tổ đội khác đã hạ
	waited: number?, -- giây đã đứng trong vòng rút (nil = ngoài vòng)
	summary: Types.RaidSummary?, -- bảng tổng kết khi hết trận (gửi lại nếu về căn cứ không được)
	commits: number, -- số giao dịch đồ của người chơi trong trận (dòng Output cuối trận, GĐ2.5)
	settling: boolean?, -- đang chốt trận (giao dịch mất đồ, ghi hồ sơ chưa xong): chưa cho vào trận mới hay về căn cứ
}

-- Tổng số món trong một bảng tổng theo loại đồ.
local function countAll(totals: { [string]: number }): number
	local sum = 0
	for _, count in totals do
		sum += count
	end
	return sum
end

local RaidService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local states: { [Player]: State } = {}
local matchId: string = HttpService:GenerateGUID(false)
local raidMode: Types.RaidMode = "pve"
local pvpEndsAt: number? = nil
local pvpPhase: string = States.pvp.initial -- giai đoạn của trận PvP trên server này (Core/States.pvp)

-- Đổi giai đoạn của trận PvP theo bảng mũi tên, rồi phát `StateChanged`. Đang ở đúng giai đoạn đó thì thôi.
local function setPvpPhase(to: string)
	if pvpPhase == to then
		return
	end
	local change, reason = Fsm.change(States.pvp, pvpPhase, to, os.clock())
	if change == nil then
		Log.warn(`RaidService: {reason}`)
		return
	end
	pvpPhase = to
	Events.emit(
		"StateChanged",
		{ machine = change.machine, subject = matchId, from = change.from, to = change.to, at = change.at }
	)
end

-- Móc khung nhiệm vụ & tiến trình PvP (GĐ7.3, D-056): gọi khi `killer` hạ `victim` với mức XP tạm.
function RaidService.onPvpKill(callback: (killer: Player, victim: Player, xp: number) -> ())
	Events.on("PvpKillScored", function(info: any)
		callback(info.killer, info.victim, info.xp)
	end)
end

function RaidService.mode(): Types.RaidMode
	return raidMode
end

local function refreshRaidMode()
	local pick = RaidTicketService.pick()
	local mode: Types.RaidMode = if pick then pick.mode else "pve"
	if RunService:IsStudio() and workspace:GetAttribute("StudioRaidMode") == "pvp" then
		mode = "pvp"
	end
	raidMode = mode
	ReplicatedStorage:SetAttribute(Attributes.RaidMode, mode)
	if mode == "pvp" then
		if pvpEndsAt == nil then
			local mapId = if pick then pick.map else MapService.layout().id
			pvpEndsAt = workspace:GetServerTimeNow() + PvpMatch.matchDurationFor(mapId)
			ReplicatedStorage:SetAttribute(Attributes.PvpEndsAt, pvpEndsAt)
			setPvpPhase("running")
		end
	else
		pvpEndsAt = nil
		ReplicatedStorage:SetAttribute(Attributes.PvpEndsAt, nil)
		setPvpPhase("idle")
	end
end

function RaidService.status(player: Player): Types.RaidStatus?
	local state = states[player]
	return if state then state.status else nil
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function sendExtract(player: Player, waited: number?)
	local endsAt = if waited then workspace:GetServerTimeNow() + (Config.extractTime - waited) else nil
	Net.event("ExtractState"):FireClient(player, endsAt, Config.extractTime)
end

-- PvP: việc phải làm khi một người chơi mất đồ trong trận, dù chết hay thoát game (D-023, D-070 K3): dựng hòm xác
-- cho đội khác lục, ghi sổ hoàn đồ và tính điểm hạ cho người vừa đánh trúng họ.
local function pvpAftermath(player: Player, lostStacks: { Types.Stack }, deathPos: Vector3?)
	local sq = player:GetAttribute(Attributes.Squad)
	local corpseSquad = if type(sq) == "string" and sq ~= "" then sq else ""
	-- Hòm xác chỉ chứa món đội khác được lục: đồ mác khóa mất hẳn, không vào hòm (D-052, D-082).
	local corpseStacks = Raid.corpseLoot(lostStacks)
	if deathPos and #corpseStacks > 0 then
		ContainerService.spawnPlayerCorpse(player, corpseSquad, deathPos, corpseStacks)
	end
	local killerId = CombatService.lastPlayerKiller(player, PvpConfig.killAttributionWindow)
	if killerId and killerId ~= player.UserId then
		-- Sổ hoàn đồ chống gian lận tự ghi (PvpAntiCheatService nghe bước này).
		Events.step(
			"PvpLoss",
			{ matchId = matchId, victimId = player.UserId, killerId = killerId, stacks = lostStacks }
		)
		local killer = Players:GetPlayerByUserId(killerId)
		local kState = killer and states[killer]
		if killer and kState and kState.status == "in_raid" then
			kState.pvpKills += 1
			-- Kinh nghiệm hạ người chơi tự cộng (ProgressionRaidService nghe bước này).
			Events.step("PvpKill", { killer = killer, victim = player, xp = PvpConfig.xpPerPlayerKill })
			Events.emit("PvpKillScored", { killer = killer, victim = player, xp = PvpConfig.xpPerPlayerKill })
		end
	end
	CombatService.clearPlayerKiller(player)
end

-- Kết thúc trận của một người chơi: dừng mọi việc đang làm, gửi màn tổng kết.
local function finish(player: Player, outcome: "extracted" | "dead")
	local state = states[player]
	if state == nil then
		return
	end
	-- Trận của một người kết thúc đúng một lần: đã rút hoặc đã chết thì không còn mũi tên nào (`States.raid`).
	local change = Fsm.change(States.raid, state.status, outcome, os.clock())
	if change == nil then
		return
	end
	state.status = outcome
	Events.emit(
		"StateChanged",
		{ machine = change.machine, subject = player, from = change.from, to = change.to, at = change.at }
	)
	-- Từ đây tới khi hồ sơ ghi xong, túi đồ còn đang đổi: NewRaid và ReturnToBase chờ cờ này tắt.
	state.settling = true
	-- Tổ đội: đồng đội đang gục mà không còn ai đứng thì chết theo (D-102).
	if outcome == "extracted" then
		DownService.extracted(player)
	else
		DownService.died(player)
	end
	-- Kết quả trận của người chơi: nhiệm vụ tự chốt (QuestRaidService nghe bước này) trước khi hồ sơ ghi hết trận.
	-- Rút mà không còn túi đồ thì không phát, như trước.
	if outcome == "extracted" then
		local invNow = InventoryService.get(player)
		if invNow then
			local layout = MapService.layout()
			Events.step("RaidOutcome", {
				player = player,
				outcome = outcome,
				startTotals = InventoryService.startTotals(player),
				totals = Inventory.totals(invNow),
				mapId = if layout then layout.id else nil,
			})
		end
	else
		Events.step("RaidOutcome", { player = player, outcome = outcome })
	end
	DataService.raidEnded(player, outcome)
	if outcome == "extracted" then
		-- Rút: máu, đói, khát giữ như lúc rút (D-043). Chết thì hồ sơ không có bản nào: lần sau đầy.
		VitalsService.save(player)
	end
	if state.waited then
		state.waited = nil
		sendExtract(player, nil)
	end
	ActionService.cancel(player)
	ContainerService.close(player)

	local inv = InventoryService.get(player)
	local value = 0
	if inv then
		if outcome == "dead" then
			local lost = 0
			-- GĐ7.3 & GĐ7.4: trích bản sao món đồ mất TRƯỚC khi xóa để dựng xác người chơi & ghi nhật ký chống gian lận.
			local lostStacks = if raidMode == "pvp" then Raid.lostOnDeath(inv) else {}
			local deathPos = if rootOf(player) then (rootOf(player) :: BasePart).Position else nil
			-- Trạng thái đã đổi sang "dead" ở trên (chặn gọi finish hai lần) nên onCommit không đếm giao dịch này:
			-- đếm tay để dòng Output cuối trận khớp nhật ký (chạy thử GĐ2 ngày 22/12 ghi "0 giao dịch" khi chết).
			local committed = TransactionService.run(
				player,
				"death",
				{ TransactionService.body(player, inv) },
				function(tx)
					local before = Inventory.totals(inv)
					lost = Raid.loseOnDeath(inv)
					local after = Inventory.totals(inv)
					for id, count in before do
						local gone = count - (after[id] or 0)
						if gone > 0 then
							tx:destroy(id, gone, "chết")
						end
					end
					return true
				end
			)
			if committed then
				state.commits += 1
			end
			InventoryService.changed(player)
			if committed and raidMode == "pvp" then
				pvpAftermath(player, lostStacks, deathPos)
			end
			Log.info(`{player.Name} chết, mất {lost} ô đồ (giữ cận chiến và ô an toàn)`)
		else
			value = Raid.gainValue(Inventory.totals(inv), InventoryService.startTotals(player), Items.byId)
		end
		-- Đạn trong băng đổi mỗi phát bắn mà không qua giao dịch: ghi lại túi đồ khi hết trận,
		-- để hồ sơ không giữ số đạn cũ (nhân đôi đạn khi rút rồi thoát game).
		-- Chốt trận: tính năng chấm trận này vào hồ sơ (cứu trợ, ReliefService) trước khi túi đồ được ghi.
		if state.resultId then
			Events.step("RaidSettling", {
				player = player,
				outcome = outcome,
				raidId = state.resultId,
				seconds = os.clock() - state.startedAt,
				inventory = inv,
			})
		end
		DataService.saveBody(player, inv)
	end
	state.settling = nil
	local summary = Raid.summary(outcome, state.kills, os.clock() - state.startedAt, value, state.pvpKills)
	-- Bảng tổng kết: tính năng điền phần của nó (kinh nghiệm cộng điểm rút rồi điền `summary.xp`, ProgressionRaidService).
	Events.step("RaidSummary", { player = player, outcome = outcome, summary = summary })
	state.summary = summary
	-- So tay với nhật ký giao dịch (GĐ2.5): món lúc vào, lúc ra, số giao dịch của trận này.
	local carriedIn = countAll(InventoryService.startTotals(player))
	local carriedOut = if inv then countAll(Inventory.totals(inv)) else 0
	Log.info(
		`{player.Name} đồ trong trận: vào {carriedIn} món, ra {carriedOut} món, {state.commits} giao dịch`
	)
	Log.info(
		`{player.Name} hết trận: {outcome}, hạ {summary.kills}, giá trị {summary.value}, {summary.duration} giây`
	)

	local delay = if outcome == "dead" then Config.deathScreenDelay else Config.extractScreenDelay
	task.delay(delay, function()
		if player.Parent == nil or states[player] ~= state or state.status ~= outcome then
			return
		end
		Net.event("RaidEnded"):FireClient(player, summary)
		-- Rút xong thì nhân vật rời map (kẻ địch không còn đánh được).
		if outcome == "extracted" and player.Character then
			player.Character:Destroy()
		end
	end)
end

local function onCharacter(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	humanoid.Died:Connect(function()
		if player.Character == character then
			finish(player, "dead")
		end
	end)
end

-- Bắt đầu trận cho một người chơi. Dựng lại map khi không còn ai khác đang ở trong trận.
local function startRaid(player: Player)
	-- Đồ mang vào trận có trong hồ sơ trước khi bật cờ trong trận.
	if not InventoryService.prepareRaid(player) then
		Log.warn(`{player.Name}: hồ sơ chưa mở, chưa vào trận được`)
		return
	end
	local someoneInRaid = false
	for other, state in states do
		if other ~= player and state.status == "in_raid" then
			someoneInRaid = true
		end
	end
	if not someoneInRaid and states[player] ~= nil then
		setPvpPhase("idle") -- ván cũ khép lại trước khi đổi mã ván
		matchId = HttpService:GenerateGUID(false)
		pvpEndsAt = nil
		MapService.newRaid()
		-- Ván mới: tính năng theo ván tự đặt lại (giờ trong ngày, DayNightService).
		Events.step("MatchStarted", { matchId = matchId })
		local ground = workspace:FindFirstChild("GroundItems")
		if ground then
			ground:ClearAllChildren()
		end
	end
	refreshRaidMode()
	states[player] = {
		status = States.raid.initial :: Types.RaidStatus,
		startedAt = os.clock(),
		kills = 0,
		pvpKills = 0,
		waited = nil,
		summary = nil,
		commits = 0,
	}
	CombatService.clearPlayerKiller(player)
	-- Đứng, chưa gục lần nào trong trận này (GĐ3.5).
	DownService.join(player)
	-- Về căn cứ lần tới thì hiện ở bãi xe, dù rút, chết hay thoát giữa trận (D-012, D-018, D-043; GĐ2.1).
	DataService.setArrival(player, "carpark")
	-- Máu, đói, khát mang vào trận; bản trong hồ sơ xóa ngay, nên thoát giữa trận thì lần sau đầy (D-010, D-043).
	VitalsService.beginRaid(player)
	-- Bật cờ trong trận sau cùng: raidStarted lưu hồ sơ ngay, lần lưu đó có cả hai dấu trên (server sập giữa trận
	-- thì lần tải sau vẫn tính là chết, về bãi xe, đầy máu; GĐ2.5).
	local raidId = Inventory.newUid()
	states[player].resultId = raidId
	-- Vào trận: tính năng đặt lại phần của nó cho trận mới trước khi hồ sơ lưu (kinh nghiệm trong trận ở
	-- ProgressionRaidService, mốc cứu trợ ở ReliefService).
	Events.step("RaidJoined", { player = player, raidId = raidId })
	DataService.raidStarted(player)
	Net.event("RaidStarted"):FireClient(player)
	-- Nhân vật mới: MapService đặt ở điểm vào trận.
	task.spawn(function()
		PlayerAppearance.spawn(player)
	end)
end

local function checkExtraction(dt: number)
	-- GĐ7.2 (D-023): đồng hồ PvP về 0 -> ai chưa rút tính là chết.
	if raidMode == "pvp" and PvpMatch.isExpired(pvpEndsAt, workspace:GetServerTimeNow()) then
		setPvpPhase("ended")
		for player, state in states do
			if state.status == "in_raid" then
				Net.event("Notice"):FireClient(player, { key = "pvp.time_up" })
				finish(player, "dead")
			end
		end
		return
	end
	for player, state in states do
		if state.status ~= "in_raid" then
			continue
		end
		local root = rootOf(player)
		if raidMode == "pvp" and player.Character then
			local velocity = if root then root.AssemblyLinearVelocity else Vector3.zero
			local sprint = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
					>= (Movement.walkSpeed + Movement.sprintSpeed) * 0.5
				and CombatService.isTargetable(player.Character)
			player.Character:SetAttribute(Attributes.Sprinting, sprint)
		end
		-- Người gục không rút được (D-102).
		local alive = player.Character ~= nil and CombatService.isTargetable(player.Character)
		local inside = false
		if root and alive then
			inside = Raid.insideAny(
				root.Position.X,
				root.Position.Z,
				MapService.extractsFor(player),
				MapService.layout().extractionRadius
			) ~= nil
		end
		local before = state.waited
		local waited, done = Raid.stepExtract(before, inside, dt, Config.extractTime)
		state.waited = waited
		if done then
			finish(player, "extracted")
		elseif (before == nil) ~= (waited == nil) then
			-- Vừa vào hoặc vừa ra khỏi vòng: báo máy người chơi để hiện hay tắt đồng hồ.
			sendExtract(player, waited)
		end
	end
end

function RaidService.devExtract(player: Player, move: boolean): boolean
	local state = states[player]
	local root = rootOf(player)
	local character = player.Character
	if
		not state
		or state.status ~= "in_raid"
		or not root
		or not character
		or not CombatService.isTargetable(character)
	then
		return false
	end
	local points = MapService.extractsFor(player)
	if move then
		local point = points[1]
		if not point then
			return false
		end
		local ray = RaycastParams.new()
		ray.FilterDescendantsInstances = { character }
		local hit = workspace:Raycast(Vector3.new(point.x, 512, point.z), Vector3.new(0, -1024, 0), ray)
		if not hit then
			return false
		end
		Relocate.pivot(character, CFrame.new(hit.Position + Vector3.new(0, 4, 0)))
	elseif Raid.insideAny(root.Position.X, root.Position.Z, points, MapService.layout().extractionRadius) then
		finish(player, "extracted")
	else
		return false
	end
	return true
end

function RaidService:Init()
	-- Server tự sinh nhân vật: chết thì nằm đó tới khi người chơi bấm vào trận mới.
	Players.CharacterAutoLoads = false
	Net.event("ExtractState")
	Net.event("RaidEnded")
	Net.event("RaidStarted")
end

function RaidService:Start()
	LiveConfig.registerRaid(RaidService.devExtract)
	TransactionService.onCommit(function(player: Player)
		local state = states[player]
		if state and state.status == "in_raid" then
			state.commits += 1
		end
	end)
	CombatService.onKilled(function(model: Model, source: Model?)
		if source == nil or CombatService.sideOf(model) ~= "enemy" then
			return
		end
		local killer = Players:GetPlayerFromCharacter(source)
		local state = killer and states[killer]
		if state and state.status == "in_raid" then
			state.kills += 1
		end
	end)

	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function(character: Model)
			onCharacter(player, character)
		end)
		if player.Character then
			task.spawn(onCharacter, player, player.Character)
		end
		-- Chờ hồ sơ tải xong (tải lỗi thì người chơi đã bị đuổi, không vào trận).
		if DataService.waitFor(player) == nil then
			return
		end
		-- Vào thẳng place trận, không qua cổng ở căn cứ: đưa về căn cứ, không vào trận.
		if PlaceService.mustSendHome() then
			Log.info(`{player.Name}: vào server công khai của place trận, đưa về căn cứ`)
			local function stay()
				PlaceService.kick(player, "place.join_from_base")
			end
			if not PlaceService.send(player, "base", { onFail = stay }) then
				stay()
			end
			return
		end
		if not RaidTicketService.await(player) or player.Parent ~= Players then
			return
		end
		-- Trận đầu dùng map MapService đã dựng lúc khởi động.
		if states[player] == nil then
			startRaid(player)
		end
	end
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerAdded:Connect(onPlayer)

	-- Thoát game giữa trận PvP: để lại hòm xác như chết thường, để không ai thoát game mà giữ đồ khỏi tay đội vừa
	-- đánh mình (D-070 K3). Hồ sơ của người thoát không sửa ở đây: lần vào sau DataService tính là chết.
	InventoryService.onLeaving(function(player: Player, inv: Types.Inventory)
		local state = states[player]
		if state and state.status == "in_raid" and raidMode == "pvp" then
			local root = rootOf(player)
			pvpAftermath(player, Raid.lostOnDeath(inv), if root then root.Position else nil)
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		local state = states[player]
		if state and state.status == "in_raid" then
			-- D-010: thoát giữa trận tính là chết. Cờ inRaid còn bật trong hồ sơ được lưu,
			-- lần vào sau DataService tính là chết (Shared/Core/Profile.resolveQuitInRaid).
			Log.info(`{player.Name} thoát giữa trận: tính là chết`)
			DownService.left(player)
		end
		states[player] = nil
	end)

	-- Hết trận rồi thì không bắn nữa: đạn trong băng đổi ngoài giao dịch, hồ sơ đã ghi lúc hết trận (finish), nên bắn
	-- thêm trong lúc chờ màn tổng kết rồi thoát game là được trả lại số đạn đó.
	Net.gate({ "Fire" }, function(player: Player): boolean
		local state = states[player]
		return state ~= nil and state.status == "in_raid"
	end)

	Net.on("NewRaid", function(player: Player)
		local state = states[player]
		if state == nil or state.status == "in_raid" or state.settling or PlaceService.canTravel() then
			return
		end
		startRaid(player)
	end)

	-- Về căn cứ sau màn tổng kết (chỉ khi game có hai place).
	Net.on("ReturnToBase", function(player: Player)
		local state = states[player]
		if state == nil or state.status == "in_raid" or state.settling or not PlaceService.canTravel() then
			return
		end
		if DataService.isTraveling(player) or PlaceService.isSending(player) then
			return
		end
		-- Túi đồ trong hồ sơ phải đúng trước khi khóa đổi đồ và chuyển place.
		local inv = InventoryService.get(player)
		if inv then
			DataService.saveBody(player, inv)
		end
		-- Không về được: hiện lại màn tổng kết để bấm lại.
		local function showAgain()
			if states[player] == state and state.summary then
				Net.event("RaidEnded"):FireClient(player, state.summary)
			end
		end
		if not PlaceService.send(player, "base", { onFail = showAgain }) then
			showAgain()
		end
	end)

	RaidTicketService.onTicket(function()
		refreshRaidMode()
	end)
	refreshRaidMode()

	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(Config.checkInterval)
			local now = os.clock()
			checkExtraction(now - last)
			last = now
		end
	end)
end

return RaidService
