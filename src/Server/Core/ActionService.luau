--!strict
-- Việc tốn thời gian của người chơi: mở vật chứa (1,5 giây), dùng đồ (kế hoạch A6).
--   * Mỗi người chỉ làm một việc một lúc. Máy người chơi hiện thanh tiến trình dưới tâm ngắm.
--   * Bị ngắt khi chạy nhanh, lăn né, bắn, đổi vũ khí (câu hỏi 6, Tuán duyệt). Bị trúng đòn không ngắt.
--   * `tick` gọi mỗi nhịp trong lúc làm; trả về false là hủy (ví dụ mở rương mà bước đi).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Events = require(script.Parent.Events)

export type Spec = {
	kind: string, -- "open" | "use"
	labelKey: string, -- khóa chuỗi hiện trên thanh tiến trình
	labelArgs: { [string]: any }?,
	duration: number,
	onTick: ((dt: number, elapsed: number) -> boolean)?,
	onDone: () -> (),
	onCancel: (() -> ())?,
}

type Running = Spec & { startedAt: number, elapsed: number }

local ActionService = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local running: { [Player]: Running } = {}

local function send(player: Player, action: Running?)
	if action then
		Net.event("ActionProgress"):FireClient(player, {
			kind = action.kind,
			labelKey = action.labelKey,
			labelArgs = action.labelArgs,
			duration = action.duration,
			elapsed = action.elapsed,
		})
	else
		Net.event("ActionProgress"):FireClient(player, nil)
	end
end

function ActionService.current(player: Player): string?
	local action = running[player]
	return if action then action.kind else nil
end

-- Bắt đầu một việc; việc cũ (nếu có) bị hủy.
function ActionService.start(player: Player, spec: Spec)
	ActionService.cancel(player)
	local action: Running = table.clone(spec) :: any
	action.startedAt = os.clock()
	action.elapsed = 0
	running[player] = action
	local character = player.Character
	if character then
		character:SetAttribute("Busy", spec.kind)
	end
	send(player, action)
end

local function finish(player: Player)
	running[player] = nil
	local character = player.Character
	if character then
		character:SetAttribute("Busy", nil)
	end
	send(player, nil)
end

function ActionService.cancel(player: Player)
	local action = running[player]
	if action == nil then
		return
	end
	finish(player)
	if action.onCancel then
		task.spawn(action.onCancel)
	end
end

-- Gọi `callback(player)` khi người chơi bấm hủy (nút hủy hay phím X, Remote CancelAction; bản vẽ GĐ1.6-9e), sau khi
-- việc đang chạy ở đây đã hủy. Các việc có thanh tiến độ ở chỗ khác (thay đạn) tự hủy trong callback.
function ActionService.onCancelRequest(callback: (Player) -> ())
	Events.on("ActionCancelRequested", function(info: any)
		callback(info.player)
	end)
end

function ActionService:Init()
	Net.event("ActionProgress")
end

function ActionService:Start()
	Net.on("CancelAction", function(player: Player)
		ActionService.cancel(player)
		Events.emit("ActionCancelRequested", { player = player })
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		running[player] = nil
	end)

	RunService.Heartbeat:Connect(function(dt: number)
		for player, action in running do
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid == nil or humanoid.Health <= 0 then
				ActionService.cancel(player)
				continue
			end
			action.elapsed += dt
			if action.onTick and not action.onTick(dt, action.elapsed) then
				ActionService.cancel(player)
				continue
			end
			if action.elapsed >= action.duration then
				finish(player)
				task.spawn(action.onDone)
			end
		end
	end)
end

return ActionService
