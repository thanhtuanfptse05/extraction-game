--!strict
-- Dựng kho mẫu hòm loot trong Studio: ReplicatedStorage.CrateModels/<hom_xx | the_xx>. Chạy ở chế độ Edit. Không publish.
-- Dùng: require(module này)(HttpService:JSONDecode(hom.json do xuat.py ra), { hom_D1 = <mã asset>, ... })
-- Mỗi mẫu là một Model gốc ở giữa đáy, mặt trước quay về +Z; máy người chơi chép ra (Controllers/CrateController).

local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

type Piece = { ten: string, loai: string, mau: string?, co: { number }, tam: { number } }

-- Nét tối và viền màu cấp là lưới lộn trái bọc ngoài thân: tự sáng để viền đều màu, không đổ bóng để không che thân.
local MATERIAL: { [string]: Enum.Material } = {
	than = Enum.Material.SmoothPlastic,
	toi = Enum.Material.SmoothPlastic,
	sang = Enum.Material.Neon,
	vien = Enum.Material.Neon,
}

-- Neon trong game sáng và lệch sắc hơn màu gốc, nên viền mỗi cấp dùng màu đã bù để ra đúng màu cấp trên màn hình
-- (đo bằng ảnh chụp trong Marlow Lake).
local OUTLINE: { [string]: string } = {
	["5BBF62"] = "6BA050", -- cấp 2: riêng viền hòm ra lục vàng chanh A6FF3D cho nổi trên cỏ (Tuán chọn 26/12)
	["4C9BF0"] = "5266EB", -- cấp 3
	["A66BF0"] = "685AF0", -- cấp 4
	["F5C518"] = "967440", -- cấp 5
	["FF3B3B"] = "C04C4C", -- cấp 6
}

local function vector(v: { number }): Vector3
	return Vector3.new(v[1], v[2], v[3])
end

return function(table_: { [string]: { Piece } }, ids: { [string]: number }): number
	local folder = Instance.new("Folder")
	folder.Name = "CrateModels"
	local count = 0
	for name, pieces in table_ do
		local loaded = InsertService:LoadAsset(assert(ids[name], "Thiếu mã của " .. name))
		local meshes: { [string]: MeshPart } = {}
		for _, item in loaded:GetDescendants() do
			if item:IsA("MeshPart") then
				meshes[item.Name] = item
			end
		end
		local model = Instance.new("Model")
		model.Name = name
		for _, piece in pieces do
			local part = assert(meshes[piece.ten], `{name}: thiếu mảnh {piece.ten}`):Clone()
			for _, child in part:GetChildren() do
				child:Destroy()
			end
			local size = vector(piece.co)
			assert((part.Size - size).Magnitude < 0.05, `{name}/{piece.ten}: cỡ {part.Size}, đúng ra {size}`)
			part.Size = size
			part.PivotOffset = CFrame.identity
			part.CFrame = CFrame.new(vector(piece.tam))
			part.Color = Color3.fromHex(
				if piece.loai == "vien"
					then OUTLINE[piece.mau or ""] or piece.mau or "FFFFFF"
					else piece.mau or "FFFFFF"
			)
			part.Material = MATERIAL[piece.loai]
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = piece.loai == "than"
			part.Parent = model
		end
		model.WorldPivot = CFrame.identity
		model.Parent = folder
		loaded:Destroy()
		count += 1
	end
	local old = ReplicatedStorage:FindFirstChild("CrateModels")
	if old then
		old:Destroy()
	end
	folder.Parent = ReplicatedStorage
	return count
end
