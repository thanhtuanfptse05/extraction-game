--!strict
-- Chỉ chạm Color của mặt cỏ và lề, đối chiếu tâm mặt thay vì thứ tự nhận instance.
local function paint(pack: { [string]: { any } }, apply: boolean)
	assert(game.GameId == 10788644661 and game.PlaceId == 78227367823729 and game.CreatorId == 12054910019, "Sai place")
	assert(
		not game:GetService("RunService"):IsRunning() and workspace:GetAttribute("RaidMap") == "marlow2",
		"Chỉ chạy Edit"
	)
	local map = workspace:FindFirstChild("Map08") :: Instance
	local root = map:FindFirstChild("Relief04R") :: Instance
	assert(
		root and root:GetAttribute("Build") == "M2_04R_V10" and root:GetAttribute("BuildState") == "Ready",
		"Sai nền"
	)
	local changes: { { p: WedgePart, c: Color3 } } = {}
	local missing, far, unchanged = 0, 0, 0
	local function cell(x: number, z: number): number
		return 4096 * math.floor(x) + math.floor(z)
	end
	for name, rows in pack do
		local block = root:FindFirstChild(name)
		assert(block and block:GetAttribute("Build") == "M2_04R_V10", "Sai gói địa hình")
		local label = if name:sub(1, 4) == "hill" then "Go" else "Le"
		local bins: { [number]: { any } } = {}
		local n = 0
		for _, v in rows do
			local k = cell(v[1], v[2])
			bins[k] = bins[k] or {}
			table.insert(bins[k], v)
		end
		for _, p in block:GetDescendants() do
			if not p:IsA("WedgePart") or p.Name ~= label then
				continue
			end
			assert(p.Anchored and p.CanCollide and p.MaterialVariant == "DatSet", "Mặt đã đổi")
			n += 1
			local side = if p.CFrame.RightVector.Y > 0 then 0.5 else -0.5
			local q = p.CFrame:PointToWorldSpace(Vector3.new(p.Size.X * side, -p.Size.Y / 6, p.Size.Z / 6))
			local best = math.huge
			local candidate = nil
			for i = math.floor(q.X - 0.025), math.floor(q.X + 0.025) do
				for j = math.floor(q.Z - 0.025), math.floor(q.Z + 0.025) do
					local list = bins[cell(i, j)]
					if list then
						for _, v in list do
							local d = (v[1] - q.X) ^ 2 + (v[2] - q.Z) ^ 2
							if d < best and not v[4] then
								best = d
								candidate = v
							end
						end
					end
				end
			end
			if not candidate or best > 0.025 ^ 2 then
				missing += 1
				continue
			end
			candidate[4] = true
			far = math.max(far, math.sqrt(best))
			local c = Color3.fromHex(candidate[3])
			if c:ToHex() == p.Color:ToHex() then
				unchanged += 1
			end
			table.insert(changes, { p = p, c = c })
		end
		assert(n == #rows, name .. " sai số lượng mặt")
	end
	if apply then
		assert(missing == 0, "Chưa khớp hết mặt")
		for i, v in changes do
			v.p.Color = v.c
			if i % 600 == 0 then
				task.wait()
			end
		end
	end
	return game:GetService("HttpService")
		:JSONEncode({ matched = #changes, missing = missing, far = far, unchanged = unchanged })
end
return paint
