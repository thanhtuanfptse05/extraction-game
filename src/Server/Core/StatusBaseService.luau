--!strict
-- Trạng thái xấu ở căn cứ (phiếu docs/demos/GD1.4-trang-thai-xau.md; D-021, D-033; GĐ2.1).
-- Ở căn cứ trạng thái vẫn còn nhưng mọi hậu quả tạm dừng: đọc từ hồ sơ và gửi cho máy người chơi để hiện icon có
-- dấu tạm dừng. Không trừ máu, không đếm choáng, không đặt thuộc tính hậu quả. Vào trận thì StatusService của
-- place trận chạy lại.
-- Đồ y tế dùng được ở căn cứ (GĐ2.1): món chữa trạng thái thì chữa luôn trong hồ sơ, cùng luật "món chỉ chữa
-- trạng thái mà không có trạng thái đó thì không dùng" như trong trận (Shared/Core/Status.medUseful).
-- Trạng thái nằm ở cửa chung (Server/Core/EffectService, phiếu GĐ0.8): tệp này gửi lệnh vào cửa và chỉ đọc lại; nghe
-- bản tin `EffectChanged` để ghi về hồ sơ và gửi danh sách cho máy người chơi, ai chữa cũng vậy (đồ y tế, ống tăng
-- sức, NPC Chữa trị).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Pipeline = require(ReplicatedStorage.Shared.Core.Pipeline)
local Status = require(ReplicatedStorage.Shared.Core.Status)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local DataService = require(script.Parent.DataService)
local EffectService = require(script.Parent.EffectService)
local Events = require(script.Parent.Events)
local ItemUseService = require(script.Parent.ItemUseService)

local StatusBaseService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local loaded: { [Player]: boolean } = {} -- đã đọc trạng thái từ hồ sơ vào cửa

local function stateOf(player: Player): Status.State?
	return if loaded[player] then EffectService.status(player) else nil
end

local function send(player: Player, state: Status.State)
	local list: { Types.StatusEntry } = {}
	for _, item in Status.pack(state) do
		table.insert(list, { id = item.id, left = item.left })
	end
	local stunLeft = if state.stunLeft > 0 then state.stunLeft else nil
	Net.event("StatusState"):FireClient(player, list, stunLeft)
end

local function onPlayer(player: Player)
	if DataService.waitFor(player) == nil or player.Parent == nil then
		return
	end
	-- Đọc qua Shared/Core/Status (trong cửa) để bỏ trạng thái lạ hay dữ liệu hỏng, như place trận.
	EffectService.run({ kind = "load_status", subject = player, list = DataService.getStatuses(player) })
	loaded[player] = true
	local state = stateOf(player)
	if state and not Status.isEmpty(state) then
		send(player, state)
	end
end

local function canUseMed(player: Player, def: Types.ItemDef): boolean
	return Status.medUseful(stateOf(player), def.use)
end

local function onMedDone(player: Player, def: Types.ItemDef)
	local use = def.use
	if use == nil or not loaded[player] then
		return
	end
	if use.cureAll then
		EffectService.cure(player, nil)
	elseif use.cures then
		EffectService.cure(player, use.cures)
	end
end

-- Danh sách trạng thái xấu đang dính ở căn cứ (GĐ4.5 NPC Chữa trị).
function StatusBaseService.activeIds(player: Player): { string }
	local state = stateOf(player)
	if state == nil then
		return {}
	end
	local out: { string } = {}
	for _, entry in Status.pack(state) do
		table.insert(out, entry.id)
	end
	return out
end

-- Bước kiểm thêm vào cửa: ở căn cứ không ai dính trạng thái mới; chữa thì hồ sơ phải đọc xong.
local function check(command: EffectService.Command): string?
	if command.kind == "inflict" then
		return "base"
	end
	if command.kind == "cure" and not loaded[command.subject] then
		return "loading"
	end
	return nil
end

-- Cửa vừa chữa xong: ghi về hồ sơ và gửi danh sách mới cho máy người chơi.
local function onEffect(result: EffectService.Result)
	local player = result.subject
	if result.kind ~= "cure" or #result.ids == 0 or typeof(player) ~= "Instance" or not player:IsA("Player") then
		return
	end
	local state = stateOf(player)
	if state == nil then
		return
	end
	DataService.setStatuses(player, Status.pack(state))
	send(player, state)
	Log.info(`{player.Name} chữa ở căn cứ: {table.concat(result.ids, ", ")}`)
end

function StatusBaseService:Init()
	Net.event("StatusState")
	Pipeline.addValidator(EffectService.pipeline, "base_status", check)
	Events.on("EffectChanged", onEffect)
	ItemUseService.registerUse("med", { canUse = canUseMed, onDone = onMedDone })
end

function StatusBaseService:Start()
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		loaded[player] = nil
	end)
end

return StatusBaseService
