--!strict
-- Cùng thân khối R15 trong Base và Raid. Không sửa avatar của tài khoản.
local Players = game:GetService("Players")
local Log = require(game:GetService("ReplicatedStorage").Shared.Util.Log)
local PlayerAppearance = {}
local styles: { [Player]: HumanoidDescription } = {}

local function standard(original: HumanoidDescription?): HumanoidDescription
	local look = Instance.new("HumanoidDescription")
	look.BodyTypeScale = 0
	look.ProportionScale = 0
	look.WidthScale = 1
	look.DepthScale = 1
	look.HeightScale = 1
	look.HeadScale = 1
	if original then
		look.HeadColor = original.HeadColor
		look.LeftArmColor = original.LeftArmColor
		look.RightArmColor = original.RightArmColor
		look.LeftLegColor = original.LeftLegColor
		look.RightLegColor = original.RightLegColor
		look.TorsoColor = original.TorsoColor
		look.Shirt = original.Shirt
		look.Pants = original.Pants
		look.GraphicTShirt = original.GraphicTShirt
		-- Chỉ giữ tóc cứng. Áo nhiều lớp, đầu động và phụ kiện khác có thể xuyên giáp.
		local hair = {}
		for _, accessory in original:GetAccessories(true) do
			if accessory.AccessoryType == Enum.AccessoryType.Hair and not accessory.IsLayered then
				table.insert(hair, accessory)
			end
		end
		look:SetAccessories(hair, true)
	end
	return look
end

function PlayerAppearance.spawn(player: Player)
	local choice = styles[player]
	if not choice then
		if player.UserId > 0 then
			local ok, result = pcall(function()
				local source = Players:GetHumanoidDescriptionFromUserIdAsync(player.UserId)
				local clean = standard(source)
				source:Destroy()
				return clean
			end)
			if ok and player.Parent == Players then
				choice = result
				styles[player] = result
			elseif not ok then
				Log.warn(`Không đọc được ngoại hình của {player.Name}, dùng R15 chuẩn cho lượt này`)
			end
		end
	end
	if player.Parent ~= Players then
		return
	end
	if choice then
		local ok = pcall(function()
			player:LoadCharacterWithHumanoidDescriptionAsync(choice:Clone())
		end)
		if ok or player.Parent ~= Players then
			return
		end
		Log.warn(`Không tải được đồ cá nhân của {player.Name}, thử lại bằng R15 chuẩn`)
	end
	player:LoadCharacterWithHumanoidDescriptionAsync(standard(nil))
end

-- Chỉ ẩn phần tóc trên nhân vật hiện tại. Lưu độ trong suốt gốc của từng Handle.
-- Bảng khóa yếu có thể mất khóa Instance sau khi Luau thu gom bộ nhớ.
local HAIR_TRANSPARENCY = "GearOriginalTransparency"
local function clearsCollar(head: BasePart, handle: BasePart): boolean
	local a = handle:FindFirstChild("HairAttachment")
	local b = head:FindFirstChild("HairAttachment")
	if
		not (a and a:IsA("Attachment") and b and b:IsA("Attachment"))
		or handle:FindFirstChildOfClass("SpecialMesh")
		or handle:FindFirstChildOfClass("WrapLayer")
	then
		return false
	end
	local rel = b.CFrame * a.CFrame:Inverse()
	local half = handle.Size * 0.5
	local reach = math.abs(rel.RightVector.Y) * half.X
		+ math.abs(rel.UpVector.Y) * half.Y
		+ math.abs(rel.LookVector.Y) * half.Z
	return rel.Y - reach > -0.26 -- TẠM theo mép cổ cao nhất QS15
end

function PlayerAppearance.hair(character: Model, helmet: boolean, armor: boolean)
	local head = character:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return
	end
	for _, item in character:GetChildren() do
		if not item:IsA("Accessory") then
			continue
		end
		local handle = item:FindFirstChild("Handle")
		if not handle or not handle:IsA("BasePart") then
			continue
		end
		if item.AccessoryType ~= Enum.AccessoryType.Hair and not handle:FindFirstChild("HairAttachment") then
			continue
		end
		handle.CanCollide = false
		handle.CanTouch = false
		handle.CanQuery = false
		handle.Massless = true
		local original = handle:GetAttribute(HAIR_TRANSPARENCY)
		if helmet or (armor and not clearsCollar(head, handle)) then
			if original == nil then
				handle:SetAttribute(HAIR_TRANSPARENCY, handle.Transparency)
			end
			handle.Transparency = 1
		elseif type(original) == "number" then
			handle.Transparency = original
			handle:SetAttribute(HAIR_TRANSPARENCY, nil)
		end
	end
end

Players.PlayerRemoving:Connect(function(p)
	local look = styles[p]
	styles[p] = nil
	if look then
		look:Destroy()
	end
end)
return PlayerAppearance
