--!strict
-- Màn xem thử bộ khung UI mẫu C (phiếu GĐ0.6, UI/Kit/Preview). Chỉ chạy trong Studio, khi workspace có
-- thuộc tính KitPreview = true. Bật trước khi Play, ở thanh lệnh Studio:
--   workspace:SetAttribute("KitPreview", true)
-- Đang Play thì đặt lại thuộc tính (phía server) để bật hay tắt; nút Đóng chỉ ẩn màn ở máy này.
-- Game đã publish không bao giờ hiện màn này.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Log = require(ReplicatedStorage.Shared.Util.Log)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Preview = require(script.Parent.Parent.UI.Kit.Preview)
local UIState = require(script.Parent.Parent.UI.UIState)

local ATTRIBUTE = "KitPreview"
local STATE = "kit_preview"

local KitPreviewController = {}

function KitPreviewController:Start()
	if not RunService:IsStudio() then
		return
	end
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")
	local gui: ScreenGui? = nil

	-- Ghi lý do mỗi lần đóng, để lần sau màn tự biến mất thì Output cho biết vì sao (lần chụp 19/12).
	local function hide(reason: string)
		local current = gui
		gui = nil
		if current then
			Log.info(`Đóng màn xem thử bộ khung UI: {reason}`)
			current:Destroy()
		end
		UIState.set(STATE, false)
	end

	local function show(reason: string)
		hide(reason)
		local made = Preview.create(function()
			hide("bấm nút Đóng")
		end)
		made.AncestryChanged:Connect(function()
			if gui == made and not made:IsDescendantOf(playerGui) then
				Log.warn(`Màn xem thử bị gỡ khỏi PlayerGui mà không qua controller:\n{debug.traceback()}`)
				gui = nil
				UIState.set(STATE, false)
			end
		end)
		made.Parent = playerGui
		gui = made
		UIState.set(STATE, true) -- nhả chuột, chặn bắn khi màn đang mở
		Log.info(`Mở màn xem thử bộ khung UI ({reason}), ngôn ngữ {Text.language()}`)
	end

	local function sync()
		if workspace:GetAttribute(ATTRIBUTE) == true then
			show("thuộc tính KitPreview bật")
		else
			hide("thuộc tính KitPreview tắt")
		end
	end

	workspace:GetAttributeChangedSignal(ATTRIBUTE):Connect(sync)
	-- Dựng lại khi đổi ngôn ngữ, để số và chữ ghép sẵn (12,5 hay 12.5) theo ngôn ngữ mới.
	Text.onLanguageChanged(function()
		if gui then
			show("đổi ngôn ngữ")
		end
	end)
	sync()
end

return KitPreviewController
