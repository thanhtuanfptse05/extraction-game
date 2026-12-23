--!strict
-- HUD đồng đội trong trận (bản vẽ GĐ3.1-3, D-025): thẻ đồng đội (UI/MateCards), tên và máu trên đầu
-- (UI/MateTag). Chấm trên bản đồ do MinimapController vẽ theo UI/MateRoster. Danh sách đồng đội theo MateList (DownController).
-- PC: báo ngắn nằm ngay dưới các thẻ (Toast.setTop). Đi một mình thì không có thẻ nào.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local MateView = require(ReplicatedStorage.Shared.Util.MateView)
local DownController = require(script.Parent.DownController)
local HudSwap = require(script.Parent.Parent.UI.HudSwap)
local MateCards = require(script.Parent.Parent.UI.MateCards)
local MateRoster = require(script.Parent.Parent.UI.MateRoster)
local MateTag = require(script.Parent.Parent.UI.MateTag)
local Toast = require(script.Parent.Parent.UI.Toast)

local MateController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local REFRESH = 0.1 -- giây giữa hai lần cập nhật thẻ (đếm giây, máu)
local TOAST_GAP = 8

function MateController:Start()
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")
	local cards = HudSwap.wrap(function()
		return MateCards.create(playerGui)
	end, function(old)
		old.destroy()
	end)

	type Tagged = { model: Model, tag: MateTag.MateTag }
	local tags: { [number]: Tagged } = {}
	local lastBottom = -1

	local function dropTag(userId: number)
		local tagged = tags[userId]
		if tagged then
			tagged.tag.destroy()
			tags[userId] = nil
		end
	end

	local function refresh()
		local entries: { MateCards.Entry } = {}
		local now = workspace:GetServerTimeNow()
		local seen: { [number]: boolean } = {}
		local roster: { Player } = {}
		for _, mate in DownController.mates() do
			if mate.userId ~= player.UserId then
				local other = Players:GetPlayerByUserId(mate.userId)
				local model = if other then other.Character else nil
				local humanoid = model and model:FindFirstChildOfClass("Humanoid")
				local health = if humanoid then MateView.health(humanoid.Health, humanoid.MaxHealth) else 0
				local seconds = if model and mate.state == "down" then DownController.bleedLeft(model, now) else nil
				table.insert(entries, {
					userId = mate.userId,
					name = mate.name,
					card = MateView.card(mate.state, seconds),
					health = health,
				})
				-- Tên và máu trên đầu: chỉ khi đồng đội còn trong trận (sống hay gục).
				local head = model and model:FindFirstChild("Head")
				local inRaid = mate.state == "alive" or mate.state == "down"
				if other and inRaid then
					table.insert(roster, other)
				end
				if model and head and head:IsA("BasePart") and inRaid then
					seen[mate.userId] = true
					local tagged = tags[mate.userId]
					if tagged == nil or tagged.model ~= model then
						dropTag(mate.userId)
						tagged = { model = model, tag = MateTag.create(playerGui, head) }
						-- Chạy thử 23/12: tên mặc định của Roblox chồng dưới tên đồng đội; tắt ở máy mình.
						if humanoid then
							humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
						end
						tags[mate.userId] = tagged
					end
					(tagged :: Tagged).tag.set(mate.name, health, true)
				end
			end
		end
		for userId in tags do
			if not seen[userId] then
				dropTag(userId)
			end
		end
		MateRoster.set(roster)
		cards.render(entries)
		local bottom = cards.bottom()
		if bottom ~= lastBottom then
			lastBottom = bottom
			Toast.setTop(if bottom > 0 then bottom + TOAST_GAP else Hud.toast.top)
		end
	end

	DownController.onMates(function()
		refresh()
	end)
	local elapsed = 0
	RunService.RenderStepped:Connect(function(dt: number)
		elapsed += dt
		if elapsed >= REFRESH then
			elapsed = 0
			refresh()
		end
	end)
end

return MateController
