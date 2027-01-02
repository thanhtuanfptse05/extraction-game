--!strict
-- Cổng vào trận ở place căn cứ: xe ở bãi xe (GĐ0.5, GĐ2.1), bảng điều khiển (GĐ3.3) và nút Vào trận của cả tổ đội.
-- Cổng là mọi ProximityPrompt có tag Config.gate.tag (Util/RaidGate).
--   * RaidPanelOpen: người chơi bấm F ở xe; server kiểm đứng gần cổng rồi mở bảng (SquadService.setPanel).
--   * NewRaid: trưởng (hay người đi một mình) bấm Vào trận. Server không tin client: kiểm trưởng đứng gần cổng, mọi
--     người trong tổ đội đang ở server này, còn sống, không đang chuyển place, đã sẵn sàng (Util/Squad.canStart),
--     lựa chọn trận còn hợp lệ, và cả tổ đội đủ điều kiện vào map (Util/EntryRules, đọc túi đồ thật ở server).
--   * Rồi: ghi túi đồ và máu, đói, khát của từng người vào hồ sơ, ghi thông tin trận (RaidTicketService.issue) và
--     đưa cả tổ đội vào cùng một server trận riêng (một ReservedServerId chung).
--   * Đi một mình vẫn qua đúng đường này (tổ đội một người), như GĐ2.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Players = game:GetService("Players")
local RaidGate = require(ReplicatedStorage.Shared.Util.RaidGate)
local RaidPick = require(ReplicatedStorage.Shared.Util.RaidPick)
local Squad = require(ReplicatedStorage.Shared.Util.Squad)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local BaseRegistryService = require(script.Parent.BaseRegistryService)
local DataService = require(script.Parent.DataService)
local InventoryService = require(script.Parent.InventoryService)
local PlaceService = require(script.Parent.PlaceService)
local PvpQueueService = require(script.Parent.PvpQueueService)
local RaidTicketService = require(script.Parent.RaidTicketService)
local SquadService = require(script.Parent.SquadService)
local VitalsService = require(script.Parent.VitalsService)

local RaidGateService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local starting: { [string]: boolean } = {} -- tổ đội đang được đưa đi (chặn bấm hai lần)

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return nil
	end
	return root
end

local function nearGate(player: Player): boolean
	local root = rootOf(player)
	if root == nil then
		return false
	end
	if RaidGate.near(root.Position) then
		return true
	end
	local distance = RaidGate.nearest(root.Position)
	if distance < math.huge then
		Log.warn(`{player.Name}: bấm ở xe từ xa {math.floor(distance)} stud, bỏ qua`)
	end
	return false
end

local function notify(player: Player, key: string)
	Net.event("Notice"):FireClient(player, { key = key })
end

local function onPanelOpen(player: Player)
	if DataService.get(player) == nil or PlaceService.isSending(player) or not nearGate(player) then
		return
	end
	SquadService.setPanel(player, true)
end

-- Mọi người của tổ đội, đúng thứ tự, nếu ai cũng đang ở server này, còn sống, có hồ sơ và không đang chuyển place.
local function present(squad: Types.Squad): { Player }?
	local list: { Player } = {}
	for _, userId in squad.members do
		local member = Players:GetPlayerByUserId(userId)
		if
			member == nil
			or SquadService.get(member) ~= squad
			or rootOf(member) == nil
			or DataService.get(member) == nil
			or PlaceService.isSending(member)
			or DataService.isTraveling(member)
		then
			return nil
		end
		table.insert(list, member)
	end
	return list
end

local function onNewRaid(player: Player)
	if DataService.get(player) == nil or PlaceService.isSending(player) or not nearGate(player) then
		return
	end
	local squad = SquadService.get(player)
	if squad == nil or starting[squad.id] then
		return
	end
	local catalog = SquadService.catalog()
	if not RaidPick.validate(catalog, squad.pick, SquadService.isDev()) then
		return
	end
	-- Chế độ PvP đi qua hàng chờ ghép trận (GĐ7.1, D-060, CX-026).
	if squad.pick.mode == "pvp" then
		PvpQueueService.join(player)
		return
	end
	local ok, reason = Squad.canStart(squad, player.UserId, RaidPick.maxSquad(catalog, squad.pick))
	if not ok then
		Log.info(`{player.Name}: chưa vào trận được ({reason})`)
		return
	end
	local members = present(squad)
	if members == nil then
		notify(player, "squad.not_all_here")
		return
	end
	if #SquadService.fails(squad) > 0 then
		SquadService.refresh(squad)
		notify(player, "squad.blocked")
		return
	end

	if not PlaceService.canTravel() then
		-- Studio hay game chưa đủ hai place: không chuyển được, như GĐ2.
		notify(player, "base.raid_failed")
		return
	end
	starting[squad.id] = true
	for _, member in members do
		local inv = InventoryService.get(member)
		if inv then
			DataService.saveBody(member, inv)
		end
		VitalsService.save(member)
	end
	local raid = HttpService:GenerateGUID(false)
	local picked = table.clone(squad.pick)
	if not RaidTicketService.issue(squad, raid, BaseRegistryService.number()) then
		starting[squad.id] = nil
		for _, member in members do
			notify(member, "base.raid_failed")
		end
		return
	end
	-- Ghi thông tin trận có chờ mạng: trong lúc đó có người đổi đồ, bỏ sẵn sàng, rời đi hay thoát thì xét lại từ đầu.
	local again = SquadService.get(player)
	local still = if again and again.id == squad.id then present(again) else nil
	if
		again == nil
		or still == nil
		or #still ~= #members
		or again.pick.map ~= picked.map
		or again.pick.level ~= picked.level
		or again.pick.mode ~= picked.mode
		or not Squad.canStart(again, player.UserId, RaidPick.maxSquad(catalog, again.pick))
		or #SquadService.fails(again) > 0
	then
		starting[squad.id] = nil
		Log.info(`{player.Name}: tổ đội đổi trong lúc chuẩn bị vào trận, dừng`)
		if player.Parent == Players then
			notify(player, if again and #SquadService.fails(again) > 0 then "squad.blocked" else "squad.not_all_here")
		end
		if again then
			SquadService.refresh(again)
		end
		return
	end
	squad, members = again, still
	-- Không chuyển được (Studio, thiếu PlaceId, Roblox từ chối sau mọi lần thử): báo ngắn, người đó ở lại căn cứ.
	local sent = 0
	for _, member in members do
		local function failed()
			notify(member, "base.raid_failed")
			SquadService.back(member)
		end
		if PlaceService.send(member, "raid", { reservedId = raid, raidMap = picked.map, onFail = failed }) then
			sent += 1
		else
			notify(member, "base.raid_failed")
		end
	end
	if sent > 0 then
		SquadService.started(squad)
		Log.info(
			`{player.Name}: tổ đội {squad.id} ({#members} người) vào trận {squad.pick.map} {squad.pick.level}`
		)
	end
	-- Người không đi được thì vẫn ở căn cứ: coi như đã về.
	for _, member in members do
		if not PlaceService.isSending(member) then
			SquadService.back(member)
		end
	end
	starting[squad.id] = nil
end

function RaidGateService:Start()
	Net.on("RaidPanelOpen", onPanelOpen)
	Net.on("NewRaid", onNewRaid)
end

return RaidGateService
