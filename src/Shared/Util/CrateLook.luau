--!strict
-- Hình của hòm loot (Config/CrateLooks): phần dùng chung của server (khối va chạm) và máy người chơi (hình, nắp mở).
-- Mẫu nằm trong ReplicatedStorage.CrateModels/<tên mẫu>, do tools/models/hom/nap_studio.luau dựng: mỗi mẫu là một Model gốc ở
-- giữa đáy, có hai bộ mảnh:
--   * bộ đóng (`Dong`, `Dong_Toi`, `Dong_Sang<n>`, `VienDong`): cả hòm gộp lại, ít mảnh, dùng khi chưa ai lục;
--   * bộ mở (`<Phần>`, `<Phần>_Toi`, `<Phần>_Sang<n>`, `<Phần>_Vien`): từng phần rời, dùng từ lúc nắp mở.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CrateLooks = require(script.Parent.Parent.Config.CrateLooks)

local CrateLook = {
	LOOK = "Look", -- thuộc tính trên khối hòm: tên mẫu
	OPENED = "Opened", -- thuộc tính: đã có người lục, nắp mở
	MODEL = "CrateLook", -- tên hình do máy người chơi đặt trong khối hòm
}

function CrateLook.folder(): Instance?
	return ReplicatedStorage:FindFirstChild("CrateModels")
end

-- Mảnh thuộc bộ đóng hay bộ mở.
function CrateLook.closedPiece(name: string): boolean
	return name == "VienDong" or name == "Dong" or string.sub(name, 1, 5) == "Dong_"
end

-- Tên phần (thân, nắp, chốt) mà mảnh thuộc về.
function CrateLook.partOf(name: string): string
	return string.match(name, "^[^_]+") or name
end

local function vector(v: { number }): Vector3
	return Vector3.new(v[1], v[2], v[3])
end

-- Phần nắp dời đi thế nào khi mở được `alpha` (0 đóng, 1 mở hết), tính trong hệ của hòm.
function CrateLook.lid(lid: CrateLooks.Lid, alpha: number): CFrame
	local cframe = CFrame.identity
	if lid.axis then
		local pivot = vector(lid.pivot)
		cframe = CFrame.new(pivot)
			* CFrame.fromAxisAngle(vector(lid.axis), math.rad(lid.angle) * alpha)
			* CFrame.new(-pivot)
	end
	return if lid.slide then CFrame.new(vector(lid.slide) * alpha) * cframe else cframe
end

return CrateLook
