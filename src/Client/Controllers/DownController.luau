--!strict
-- Gục và cứu phía máy người chơi (phiếu GĐ3.5; bản vẽ GĐ3.1-4). Chỉ ở place trận.
--   * Đọc thuộc tính DownService đặt trên nhân vật (Downed, DownEndsAt, DownLeft, ReviveBy, ReviveEndsAt) và danh
--     sách đồng đội (Remote MateList), vẽ UI/DownHud mỗi khung hình.
--   * Cứu: đứng gần đồng đội gục (Config/Downed.reviveRange) thì giữ F (phím của "interact", bắt ở mức ưu tiên cao
--     chỉ khi có người để cứu) hay giữ nút tương tác trên điện thoại (UI/DownState). Thả là gửi dừng.
--   * Bỏ cuộc: đang gục thì giữ X (phím của "cancel") hay nút đỏ trên điện thoại; server đếm giờ, máy chỉ vẽ vạch.
--   * Báo ngắn: "Đã cứu {name}"; vào vòng rút khi đồng đội đang gục thì "{name} đang gục. Bạn rút thì {name} chết."
-- Server quyết mọi thứ; máy người chơi chỉ gửi giữ và thả.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Downed)
local Downed = require(ReplicatedStorage.Shared.Core.Downed)
local EdgeMark = require(ReplicatedStorage.Shared.View.EdgeMark)
local KeyHint = require(ReplicatedStorage.Shared.View.KeyHint)
local Net = require(ReplicatedStorage.Shared.Util.Net)

local DownHud = require(script.Parent.Parent.UI.DownHud)
local DownState = require(script.Parent.Parent.UI.DownState)
local HudSwap = require(script.Parent.Parent.UI.HudSwap)
local Toast = require(script.Parent.Parent.UI.Toast)

export type Mate = { userId: number, name: string, state: string }

local REVIVE_ACTION = "DownRevive"
local GIVE_UP_ACTION = "DownGiveUp"

local DownController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local mates: { Mate } = {}
local mateListeners: { ({ Mate }) -> () } = {}

-- Đồng đội trong trận theo MateList mới nhất (WatchController, thẻ đồng đội dùng chung).
function DownController.mates(): { Mate }
	return mates
end

function DownController.onMates(listener: ({ Mate }) -> ())
	table.insert(mateListeners, listener)
end

local function readMates(value: any): { Mate }
	local list: { Mate } = {}
	if type(value) ~= "table" then
		return list
	end
	for _, entry in value do
		if type(entry) == "table" and type(entry.userId) == "number" and type(entry.name) == "string" then
			table.insert(list, { userId = entry.userId, name = entry.name, state = tostring(entry.state) })
		end
	end
	return list
end

local function rootOf(model: Model?): BasePart?
	local root = model and model:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function nameOf(userId: number): string?
	for _, mate in mates do
		if mate.userId == userId then
			return mate.name
		end
	end
	local player = Players:GetPlayerByUserId(userId)
	return if player then player.DisplayName else nil
end

local function number(model: Model, name: string): number
	local value = model:GetAttribute(name)
	return if type(value) == "number" then value else 0
end

-- Giây còn cứu được của một nhân vật đang gục (đồng hồ dừng khi đang được cứu: DownEndsAt = 0).
-- Thẻ đồng đội (MateController) dùng chung. now: workspace:GetServerTimeNow().
function DownController.bleedLeft(model: Model, now: number): number
	local endsAt = number(model, Attributes.DownEndsAt)
	return if endsAt > 0 then math.max(0, endsAt - now) else number(model, Attributes.DownLeft)
end
local bleedLeft = DownController.bleedLeft

local function isDowned(model: Model?): boolean
	return model ~= nil and model:GetAttribute(Attributes.Downed) == true
end

function DownController:Start()
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")
	local hud = HudSwap.wrap(function()
		return DownHud.create(playerGui)
	end, function(old)
		old.destroy()
	end)

	local reviving: Player? = nil -- người mình đang giữ F để cứu
	local giveUpStart: number? = nil
	local reviveBound = false
	local giveUpBound = false
	local promptTarget: Player? = nil

	local function stopRevive()
		if reviving then
			reviving = nil
			Net.event("ReviveHold"):FireServer(false)
		end
	end
	local function startRevive()
		local target = promptTarget
		if target == nil or reviving ~= nil then
			return
		end
		reviving = target
		Net.event("ReviveHold"):FireServer(true, target.UserId)
	end
	local function setGiveUp(on: boolean)
		if on and giveUpStart == nil and isDowned(player.Character) then
			giveUpStart = os.clock()
			Net.event("GiveUpHold"):FireServer(true)
		elseif not on and giveUpStart ~= nil then
			giveUpStart = nil
			Net.event("GiveUpHold"):FireServer(false)
		end
	end
	DownState.handle(function(on: boolean)
		if on then
			startRevive()
		else
			stopRevive()
		end
	end, setGiveUp)

	-- PC: F và X chỉ bị giữ ở đây khi có việc (đè hành động interact, cancel ở mức ưu tiên cao, như phím riêng của một
	-- màn; KeyboardController).
	local function keyOf(action: string, fallback: string): Enum.KeyCode
		return (Enum.KeyCode :: any)[KeyHint.inputFor(action) or fallback] :: Enum.KeyCode
	end
	local function bindRevive(on: boolean)
		if on == reviveBound then
			return
		end
		reviveBound = on
		if on then
			ContextActionService:BindActionAtPriority(
				REVIVE_ACTION,
				function(_: string, state: Enum.UserInputState): Enum.ContextActionResult
					if state == Enum.UserInputState.Begin then
						startRevive()
					elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
						stopRevive()
					end
					return Enum.ContextActionResult.Sink
				end,
				false,
				Enum.ContextActionPriority.High.Value + 1,
				keyOf("interact", "F")
			)
		else
			ContextActionService:UnbindAction(REVIVE_ACTION)
		end
	end
	local function bindGiveUp(on: boolean)
		if on == giveUpBound then
			return
		end
		giveUpBound = on
		if on then
			ContextActionService:BindActionAtPriority(
				GIVE_UP_ACTION,
				function(_: string, state: Enum.UserInputState): Enum.ContextActionResult
					if state == Enum.UserInputState.Begin then
						setGiveUp(true)
					elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
						setGiveUp(false)
					end
					return Enum.ContextActionResult.Sink
				end,
				false,
				Enum.ContextActionPriority.High.Value + 1,
				keyOf("cancel", "X")
			)
		else
			ContextActionService:UnbindAction(GIVE_UP_ACTION)
		end
	end

	Net.event("MateList").OnClientEvent:Connect(function(value: any)
		mates = readMates(value)
		for _, listener in mateListeners do
			task.spawn(listener, mates)
		end
	end)

	-- Vào vòng rút khi đồng đội đang gục: cảnh báo (bản vẽ GĐ3.1-4, "Ở điểm rút khi đồng đội đang gục").
	Net.event("ExtractState").OnClientEvent:Connect(function(endsAt: any)
		if type(endsAt) ~= "number" then
			return
		end
		for _, mate in mates do
			local other = Players:GetPlayerByUserId(mate.userId)
			if other and isDowned(other.Character) then
				Toast.show("down.extract_warn", { name = mate.name })
				return
			end
		end
	end)

	RunService.RenderStepped:Connect(function()
		local now = workspace:GetServerTimeNow()
		local character = player.Character
		local root = rootOf(character)
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local alive = humanoid ~= nil and humanoid.Health > 0
		local downed = alive and isDowned(character)

		-- Đồng đội gục: dấu trên màn, và ai đang trong tầm cứu.
		local camera = workspace.CurrentCamera
		local markers: { DownHud.Marker } = {}
		local nearest: Player? = nil
		local nearestDistance = math.huge
		for _, mate in mates do
			local other = Players:GetPlayerByUserId(mate.userId)
			local model = other and other.Character
			local mateRoot = rootOf(model)
			if other == nil or model == nil or mateRoot == nil or not isDowned(model) then
				continue
			end
			local distance = if root then (mateRoot.Position - root.Position).Magnitude else math.huge
			if camera then
				local point = camera:WorldToViewportPoint(mateRoot.Position + Vector3.new(0, 2.5, 0))
				local size = camera.ViewportSize
				local placed = EdgeMark.place(
					point.X,
					point.Y,
					point.Z,
					size.X,
					size.Y,
					DownHud.MARK_MARGIN,
					size.Y * Config.markBottom
				)
				table.insert(markers, {
					id = mate.userId,
					x = placed.x,
					y = placed.y,
					edge = placed.edge,
					angle = placed.angle,
					seconds = bleedLeft(model, now),
					meters = if distance < math.huge then distance * Config.metersPerStud else 0,
				})
			end
			local flat = if root
				then ((mateRoot.Position - root.Position) * Vector3.new(1, 0, 1)).Magnitude
				else math.huge
			-- Cùng một phép đo với server (`DownService` nhận lệnh cứu): gần đủ thì mới hiện nút cứu.
			local at, mateAt = if root then root.Position else nil, mateRoot.Position
			local reach = at ~= nil
				and Downed.reviveReach(
					{ x = at.X, y = at.Y, z = at.Z },
					{ x = mateAt.X, y = mateAt.Y, z = mateAt.Z },
					Config.reviveRange,
					Config.reviveHeight
				)
			if reach and flat < nearestDistance then
				nearest = other
				nearestDistance = flat
			end
		end
		if not alive or downed then
			nearest = nil
		end
		promptTarget = nearest

		-- Đang cứu mà người đó dậy (thuộc tính Downed tắt) thì báo; ra khỏi tầm hay thôi đứng thì thả.
		local target = reviving
		if target then
			local model = target.Character
			if model == nil or not isDowned(model) then
				reviving = nil
				local mateHumanoid = if model then model:FindFirstChildOfClass("Humanoid") else nil
				if alive and mateHumanoid and mateHumanoid.Health > 0 then
					Toast.show("down.saved", { name = nameOf(target.UserId) or target.DisplayName })
				end
			elseif nearest ~= target then
				stopRevive()
			end
		end

		bindRevive(nearest ~= nil)
		bindGiveUp(downed)
		if not downed and giveUpStart then
			setGiveUp(false)
		end
		DownState.set(downed, if nearest then nameOf(nearest.UserId) or nearest.DisplayName else nil)

		local view: DownHud.View = { markers = markers }
		if downed and character then
			local saverId = number(character, Attributes.ReviveBy)
			local mateName: string? = nil
			for _, mate in mates do
				if mate.state == "alive" then
					mateName = mate.name
					break
				end
			end
			local held = if giveUpStart then math.min(os.clock() - giveUpStart, Config.giveUpHold) else nil
			DownState.setGiveUp(if held then held / Config.giveUpHold else 0)
			view.down = {
				mate = mateName,
				left = bleedLeft(character, now),
				total = Config.bleedOut,
				saver = if saverId > 0 then nameOf(saverId) or "" else nil,
				saveLeft = math.max(0, number(character, Attributes.ReviveEndsAt) - now),
				saveTotal = Config.reviveTime,
				giveUp = held,
				giveUpTotal = Config.giveUpHold,
			}
		else
			DownState.setGiveUp(0)
		end
		if nearest and reviving == nil then
			view.prompt = nameOf(nearest.UserId) or nearest.DisplayName
		end
		local saving = reviving
		if saving and saving.Character then
			local model = saving.Character :: Model
			if number(model, Attributes.ReviveBy) == player.UserId then
				view.saving = {
					name = nameOf(saving.UserId) or saving.DisplayName,
					left = math.max(0, number(model, Attributes.ReviveEndsAt) - now),
					total = Config.reviveTime,
				}
			end
		end
		hud.render(view)
	end)
end

return DownController
