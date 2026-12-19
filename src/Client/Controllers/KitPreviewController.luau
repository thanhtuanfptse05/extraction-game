--!strict
-- Màn xem thử bộ khung UI mẫu C (phiếu GĐ0.6, UI/Kit/Preview). Chỉ chạy trong Studio, khi workspace có
-- thuộc tính KitPreview = true. Bật trước khi Play, ở thanh lệnh Studio:
--   workspace:SetAttribute("KitPreview", true)
-- Đang Play thì đặt lại thuộc tính (phía server) để bật hay tắt; nút Đóng chỉ ẩn màn ở máy này.
-- Game đã publish không bao giờ hiện màn này.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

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

	local function hide()
		if gui then
			gui:Destroy()
			gui = nil
		end
		UIState.set(STATE, false)
	end

	local function show()
		hide()
		local made = Preview.create(hide)
		made.Parent = playerGui
		gui = made
		UIState.set(STATE, true) -- nhả chuột, chặn bắn khi màn đang mở
	end

	local function sync()
		if workspace:GetAttribute(ATTRIBUTE) == true then
			show()
		else
			hide()
		end
	end

	workspace:GetAttributeChangedSignal(ATTRIBUTE):Connect(sync)
	-- Dựng lại khi đổi ngôn ngữ, để số và chữ ghép sẵn (12,5 hay 12.5) theo ngôn ngữ mới.
	Text.onLanguageChanged(function()
		if gui then
			show()
		end
	end)
	sync()
end

return KitPreviewController
