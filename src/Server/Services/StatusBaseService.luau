--!strict
-- Trạng thái xấu ở căn cứ (phiếu docs/demos/GD1.4-trang-thai-xau.md; D-021, D-033).
-- Ở căn cứ trạng thái vẫn còn nhưng mọi hậu quả tạm dừng: chỉ đọc từ hồ sơ và gửi cho máy người chơi để hiện
-- icon có dấu tạm dừng. Không trừ máu, không đếm choáng, không đặt thuộc tính hậu quả. Vào trận thì StatusService
-- của place trận chạy lại.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Status = require(ReplicatedStorage.Shared.Util.Status)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local DataService = require(script.Parent.DataService)

local StatusBaseService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local function onPlayer(player: Player)
	if DataService.waitFor(player) == nil or player.Parent == nil then
		return
	end
	-- Đọc qua Util/Status để bỏ trạng thái lạ hay dữ liệu hỏng, như place trận.
	local state = Status.unpack(DataService.getStatuses(player))
	if Status.isEmpty(state) then
		return
	end
	local list: { Types.StatusEntry } = {}
	for _, item in Status.pack(state) do
		table.insert(list, { id = item.id, left = item.left })
	end
	local stunLeft = if state.stunLeft > 0 then state.stunLeft else nil
	Net.event("StatusState"):FireClient(player, list, stunLeft)
end

function StatusBaseService:Init()
	Net.event("StatusState")
end

function StatusBaseService:Start()
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
end

return StatusBaseService
