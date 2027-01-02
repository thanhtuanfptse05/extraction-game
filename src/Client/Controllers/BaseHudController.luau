--!strict
-- Nhãn khu vực ở căn cứ (bản vẽ GĐ2.6 bảng 4a chú thích 1, bảng 4b ô 4): góc trên trái ghi "Căn cứ" và tên khu đang
-- đứng (khối có tag BaseZone, Shared/Systems/BaseSites.zoneAt; docs/base-map.md), trong khu tập bắn ghi "Khu tập bắn · Bắn bia không tốn đạn" (thuộc tính InShootingRange do
-- server đặt, GĐ2.7). Ngoài các khu chỉ còn "Căn cứ". Trong phòng riêng (thuộc tính RoomOwner khác 0) nhãn ẩn: luồng
-- phòng riêng vẽ nhãn phòng ở cùng góc (bản vẽ 3b). Báo ngắn (UI/Toast) dời xuống ngay dưới nhãn.
-- GĐ3.2: thẻ tổ đội (UI/SquadChip) đứng dưới nhãn, báo ngắn dưới thẻ.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local BaseSites = require(ReplicatedStorage.Shared.Systems.BaseSites)
local SquadPanel = require(ReplicatedStorage.Shared.View.SquadPanel)
local BaseHud = require(script.Parent.Parent.UI.BaseHud)
local SquadChip = require(script.Parent.Parent.UI.SquadChip)
local Toast = require(script.Parent.Parent.UI.Toast)

local SquadController = require(script.Parent.SquadController)

local CHECK_EVERY = 0.25 -- giây giữa hai lần xét nhân vật đang ở khu nào
local TOAST_GAP = 8 -- px giữa nhãn và báo ngắn

local BaseHudController = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

-- Đang đứng trong một phòng riêng (nhãn phòng của luồng phòng riêng thay nhãn này).
local function inRoom(character: Model?): boolean
	local owner = if character then character:GetAttribute(Attributes.RoomOwner) else nil
	return type(owner) == "number" and owner ~= 0
end

-- Chữ đậm và chữ nhạt của nhãn theo chỗ nhân vật đang đứng.
local function labelFor(character: Model?): (string, string?)
	if character == nil then
		return "base.title", nil
	end
	if character:GetAttribute(Attributes.InShootingRange) == true then
		return "base.zone.range", "base.range.no_ammo"
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		local _, nameKey = BaseSites.zoneAt(root.Position)
		if nameKey then
			return "base.title", nameKey
		end
	end
	return "base.title", nil
end

function BaseHudController:Start()
	local player = Players.LocalPlayer :: Player
	local hud = BaseHud.create()

	-- Thẻ tổ đội (GĐ3.2, bản vẽ GĐ3.1-2 mục 4) ngay dưới nhãn khu; báo ngắn dưới thẻ khi có tổ đội.
	local chip = SquadChip.create()
	local function placeToasts()
		chip.setTop(hud.bottom() + TOAST_GAP)
		Toast.setTop((chip.bottom() or hud.bottom()) + TOAST_GAP)
	end
	hud.onResized(placeToasts)
	chip.onResized(placeToasts)
	local shownMates = ""
	SquadController.onView(function(view)
		local mates = SquadPanel.mates(view, player.UserId)
		local parts = {}
		for _, mate in mates do
			table.insert(parts, `{mate.userId}:{mate.name}:{mate.leader}`)
		end
		local key = table.concat(parts, ",")
		if key ~= shownMates then
			shownMates = key
			chip.set(mates)
		end
	end)

	local shownTitle: string? = nil
	local shownNote: string? = nil
	local function refresh()
		local character = player.Character
		hud.setVisible(not inRoom(character))
		local title, note = labelFor(character)
		if title ~= shownTitle or note ~= shownNote or shownTitle == nil then
			shownTitle, shownNote = title, note
			hud.set(title, note)
		end
	end
	refresh()
	placeToasts()

	task.spawn(function()
		while hud.gui.Parent do
			refresh()
			task.wait(CHECK_EVERY)
		end
	end)
end

return BaseHudController
