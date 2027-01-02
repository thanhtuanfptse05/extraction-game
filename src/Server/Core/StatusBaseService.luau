--!strict
-- Trạng thái xấu ở căn cứ (phiếu docs/demos/GD1.4-trang-thai-xau.md; D-021, D-033; GĐ2.1).
-- Ở căn cứ trạng thái vẫn còn nhưng mọi hậu quả tạm dừng: đọc từ hồ sơ và gửi cho máy người chơi để hiện icon có
-- dấu tạm dừng. Không trừ máu, không đếm choáng, không đặt thuộc tính hậu quả. Vào trận thì StatusService của
-- place trận chạy lại.
-- Đồ y tế dùng được ở căn cứ (GĐ2.1): món chữa trạng thái thì chữa luôn trong hồ sơ, cùng luật "món chỉ chữa
-- trạng thái mà không có trạng thái đó thì không dùng" như trong trận (Shared/Core/Status.medUseful).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Status = require(ReplicatedStorage.Shared.Core.Status)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local DataService = require(script.Parent.DataService)
local ItemUseService = require(script.Parent.ItemUseService)

local StatusBaseService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local states: { [Player]: Status.State } = {}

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
	-- Đọc qua Shared/Core/Status để bỏ trạng thái lạ hay dữ liệu hỏng, như place trận.
	local state = Status.unpack(DataService.getStatuses(player))
	states[player] = state
	if not Status.isEmpty(state) then
		send(player, state)
	end
end

local function canUseMed(player: Player, def: Types.ItemDef): boolean
	return Status.medUseful(states[player], def.use)
end

local function onMedDone(player: Player, def: Types.ItemDef)
	local state = states[player]
	if state == nil then
		return
	end
	local cured = Status.applyMed(state, def.use)
	if #cured == 0 then
		return
	end
	DataService.setStatuses(player, Status.pack(state))
	send(player, state)
	Log.info(`{player.Name} chữa ở căn cứ: {table.concat(cured, ", ")}`)
end

-- Danh sách trạng thái xấu đang dính ở căn cứ (GĐ4.5 NPC Chữa trị).
function StatusBaseService.activeIds(player: Player): { string }
	local state = states[player]
	if state == nil then
		return {}
	end
	local out: { string } = {}
	for _, entry in Status.pack(state) do
		table.insert(out, entry.id)
	end
	return out
end

-- Xóa các trạng thái xấu đã chọn sau khi thanh toán tại NPC Chữa trị (GĐ4.5).
function StatusBaseService.cure(player: Player, ids: { string }): { string }
	local state = states[player]
	if state == nil or #ids == 0 then
		return {}
	end
	local cured = Status.applyMed(state, { duration = 0, cures = ids })
	if #cured > 0 then
		DataService.setStatuses(player, Status.pack(state))
		send(player, state)
		Log.info(`{player.Name} chữa tại Khu y tế: {table.concat(cured, ", ")}`)
	end
	return cured
end

function StatusBaseService:Init()
	Net.event("StatusState")
	ItemUseService.setStatusProvider({
		getState = function(player: Player): Status.State?
			return states[player]
		end,
		cure = function(player: Player, ids: { string })
			local state = states[player]
			if state == nil then
				return
			end
			local cured = Status.applyMed(state, { duration = 0, cures = ids })
			if #cured > 0 then
				DataService.setStatuses(player, Status.pack(state))
				send(player, state)
			end
		end,
	})
	ItemUseService.registerUse("med", { canUse = canUseMed, onDone = onMedDone })
end

function StatusBaseService:Start()
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		states[player] = nil
	end)
end

return StatusBaseService
