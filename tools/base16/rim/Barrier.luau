--!strict
-- QA16B-Local only. Load Rim16 from review.py into the QA data before running.
local storage = game:GetService("ReplicatedStorage")
local http = game:GetService("HttpService")
local test = storage:FindFirstChild("Measure16B")
assert(test and game.PlaceId == 0 and workspace:GetAttribute("StudioTestNoSave"), "Local QA only")
local rows = http:JSONDecode(test:GetAttribute("Rim16"))
local base = workspace:WaitForChild("BaseMap")
local V = Vector3.new
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { base }
params.RespectCanCollide = true
local result = { checked = 0, fail = {}, towers = {}, samples = 0, miss = {}, gaps = 0 }
local function barrier(p: Vector3, normal: Vector3, id: number)
	for _, h in { 1, 3, 5, 8, 10 } do
		local start = p - normal * 3 + V(0, h, 0)
		local hit = workspace:Raycast(start, normal * 6, params)
		result.samples += 1
		if not hit then
			if #result.miss < 8 then
				table.insert(result.miss, { id, tostring(start), h })
			end
			result.gaps += 1
		end
	end
end
local function blocked(p: Vector3)
	local ground = workspace:Raycast(p + V(0, 1.8, 0), V(0, -3, 0), params)
	if not ground then
		return "no ground"
	end
	local mid = ground.Position + V(0, 2.8, 0)
	local h = workspace:Spherecast(mid - V(0, 1.1, 0), 1.5, V(0, 2.1, 0), params)
	local b = workspace:Blockcast(CFrame.new(mid), V(2.6, 4.8, 2.6), V(0, 0.1, 0), params)
	local near = workspace:GetPartBoundsInBox(CFrame.new(mid), V(2.6, 4.8, 2.6))
	for _, obj in near do
		if obj.CanCollide and obj:IsDescendantOf(base) then
			return obj.Name
		end
	end
	local contact = h or b
	if contact then
		return contact.Instance.Name
	end
	return ""
end
for _, row in rows do
	local id, asset, x, z, nx, nz, key, uid = table.unpack(row)
	local at = V(x, 0, z)
	local normal = V(nx, 0, nz)
	local side = V(nz, 0, -nx)
	local m = base.Locations:FindFirstChild(string.format("%03d_%s", id, asset))
	local part = m and m:FindFirstChild(key)
	if
		not (
			m
			and m:GetAttribute("PlanId") == uid
			and part
			and part:IsA("MeshPart")
			and part.MeshId == "rbxasset://CuaHam16B/" .. key .. ".mesh"
			and part.MeshSize.Magnitude > 0
			and (part.MeshSize - part.Size).Magnitude < 0.002
		)
	then
		table.insert(result.fail, id)
	end
	result.checked += 1
	local half = if asset == "post" then 0 elseif asset == "gate" then 12 else 8
	for u = -half * 4, half * 4 do
		barrier(at + side * (u / 4), normal, id)
	end
	if asset == "tower" then
		local tries = {}
		for d = 12, 32 do
			local p = at - normal * d
			local block = blocked(p)
			if block ~= "" then
				table.insert(tries, { d, block })
			end
		end
		local foot = at - normal * 12
		local ladder = workspace:Raycast(foot + V(0, 2.8, 0), normal * 5, params)
		local deck = workspace:Raycast(at - normal * 4 + V(0, 16.6, 0), V(0, -3, 0), params)
		local tower = {
			id = id,
			blocked = tries,
			ladder = ladder and ladder.Distance or -1,
			deckY = deck and deck.Position.Y or -1,
		}
		table.insert(result.towers, tower)
	end
end
return http:JSONEncode(result)
