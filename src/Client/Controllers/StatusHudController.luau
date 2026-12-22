--!strict
-- Gắn bảng trạng thái (UI/StatusHud) vào màn hình: máu từ Humanoid, thể lực và trọng lượng từ MovementController,
-- trạng thái xấu từ server (Remote StatusState, GĐ1.4). Trạng thái mới thì báo ở góc trên trái: tên trạng thái và
-- món rẻ nhất chữa được nó (theo dữ liệu đồ y tế).
-- Căn cứ (GĐ2.1, bản vẽ GĐ2.6 bảng 4a): cùng bảng như trong trận; trạng thái xấu hiện xám có dấu tạm dừng và không
-- báo (thay cho StatusBaseController của GĐ1.4).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local CombatConfig = require(ReplicatedStorage.Shared.Config.Combat)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Util.Place)
local Status = require(ReplicatedStorage.Shared.Util.Status)
local SurvivalConfig = require(ReplicatedStorage.Shared.Config.Survival)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local MovementController = require(script.Parent.MovementController)
local HudSwap = require(script.Parent.Parent.UI.HudSwap)
local StatusHud = require(script.Parent.Parent.UI.StatusHud)

local StatusHudController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

-- Tắt thanh máu và bảng người chơi mặc định của Roblox: game có thanh máu riêng, và Tab dùng để mở balo.
local function hideDefaultGui()
	for _ = 1, 10 do
		local ok = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
		end)
		if ok then
			return
		end
		task.wait(0.5)
	end
end

local function attribute(character: Model?, name: string, default: number): number
	local value = if character then character:GetAttribute(name) else nil
	return if type(value) == "number" then value else default
end

-- Món rẻ nhất chữa riêng trạng thái `id` (không tính món chữa hết); nil nếu không có.
local function cheapestCure(id: string): string?
	local best: { nameKey: string, value: number }? = nil
	for _, def in Items.list do
		local cures = def.use and def.use.cures
		if cures and table.find(cures, id) and (best == nil or def.value < best.value) then
			best = { nameKey = def.nameKey, value = def.value }
		end
	end
	return if best then best.nameKey else nil
end

-- Đọc gói StatusState: chỉ giữ trạng thái hợp lệ, theo thứ tự server gửi.
local function idsOf(list: any): { string }
	local ids: { string } = {}
	if type(list) ~= "table" then
		return ids
	end
	for _, entry in list do
		if type(entry) == "table" and Status.isStatus(entry.id) and not table.find(ids, entry.id) then
			table.insert(ids, entry.id)
		end
	end
	return ids
end

function StatusHudController:Start()
	local player = Players.LocalPlayer :: Player
	task.spawn(hideDefaultGui)
	-- Dựng lại khi đổi kiểu máy (UI/HudSwap): bảng trạng thái ở góc trên trái (máy tính) hay trong dải giữa đáy.
	local playerGui = player:WaitForChild("PlayerGui")
	local hud = HudSwap.wrap(function()
		return StatusHud.create(playerGui)
	end, function(old)
		old.destroy()
	end, { "toast" })

	local current: { string } = {}
	local stunEnds = 0
	local atBase = Place.role() == "base"
	-- Ở căn cứ chạy nhanh và lăn không tốn thể lực nên thanh thể lực ẩn (Tuán 22/12).
	hud.setStaminaShown(not atBase)
	Net.event("StatusState").OnClientEvent:Connect(function(list: any, stunLeft: any)
		local ids = idsOf(list)
		local stun = if type(stunLeft) == "number" and stunLeft > 0 then stunLeft else nil
		if atBase then
			-- Ở căn cứ trạng thái tạm dừng: chỉ hiện icon, không báo.
			current = ids
			hud.setStatuses(ids, stun, true)
			return
		end
		-- Báo trạng thái vừa dính (cái mới nhất), và choáng khi dính lại (thời gian choáng được tính lại).
		local newest: string? = nil
		for _, id in ids do
			if not table.find(current, id) then
				newest = id
			end
		end
		local now = os.clock()
		if newest == nil and stun and now + stun > stunEnds + 0.25 then
			newest = "stun"
		end
		stunEnds = if stun then now + stun else 0
		current = ids
		hud.setStatuses(ids, stun)
		if newest then
			local name = Text.get(`status.{newest}`)
			local cure = cheapestCure(newest)
			if cure then
				hud.toast("status.toast_needs", { status = name, item = Text.get(cure) })
			else
				hud.toast("status.toast_wears_off", { status = name })
			end
		end
	end)

	MovementController.onStatus(function(status)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		hud.update({
			health = if humanoid then humanoid.Health else 0,
			healthMax = if humanoid then humanoid.MaxHealth else CombatConfig.maxHealth,
			healthBase = CombatConfig.maxHealth,
			stamina = status.stamina,
			staminaMax = status.staminaMax,
			exhausted = status.exhausted,
			weight = status.weight,
			capacity = status.capacity,
			tierIndex = status.tierIndex,
			tierKey = status.tierKey,
			-- Đói và khát (A8): server ghi vào thuộc tính nhân vật.
			hunger = attribute(character, "Hunger", SurvivalConfig.max),
			thirst = attribute(character, "Thirst", SurvivalConfig.max),
			survivalMax = SurvivalConfig.max,
			rollWait = status.rollWait,
			rollReady = status.rollReady,
			rollBlocked = status.rollBlocked,
		})
	end)
end

return StatusHudController
