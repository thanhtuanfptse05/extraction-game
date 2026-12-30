--!strict
-- Hình nhỏ của màn phòng riêng (bản vẽ GĐ2.6: rương, bàn, giường, giá, thang máy, hòm nhận đồ, mắt, người, mác khóa).
-- Ảnh lấy ở Config/Room.icons; chưa có mã ảnh thì khung vẫn giữ chỗ (bố cục như bản vẽ) nhưng để trống.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Room)

export type Name = "chest" | "bench" | "bed" | "rack" | "lift" | "mail" | "eye" | "user" | "lock"

return function(name: Name, size: number, parent: Instance?): ImageLabel
	local image = Instance.new("ImageLabel")
	image.Name = `Icon_{name}`
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromOffset(size, size)
	image.ScaleType = Enum.ScaleType.Fit
	if
		name ~= "bench"
		or not game:GetService("RunService"):IsStudio()
		or not require(script.Parent.DevCollectibleIcons).apply(image, "ui_room_bench")
	then
		image.Image = (Config.icons :: any)[name] or ""
	end
	image.Parent = parent
	return image
end
