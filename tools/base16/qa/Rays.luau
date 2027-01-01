--!nonstrict
-- Studio Play / Server / QA16B-Local only
assert(
	game.PlaceId == 0
		and workspace:GetAttribute("StudioTestNoSave")
		and game.ReplicatedStorage:FindFirstChild("Measure16B"),
	"Use QA16B only"
)
local json = game:GetService("HttpService")
local routes = json:JSONDecode(game.ReplicatedStorage.Measure16B.Value).routes
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { workspace.BaseMap }
local V = Vector3.new
local checks = { samples = 0, camera = 0, missing = 0, body = 0, ceiling = 0, peak = 0, cameraHits = 0, examples = {} }
local function bad(kind, pt, hit, index)
	checks[kind] += 1
	if #checks.examples < 10 then
		table.insert(checks.examples, { kind, index, tostring(pt), hit and hit.Instance:GetFullName() })
	end
end
for index, road in routes do
	for j = 2, #road.points do
		local a, b = road.points[j - 1], road.points[j]
		local start = V(a[1], 0, a[2])
		local delta = V(b[1], 0, b[2]) - start
		local n = math.ceil(delta.Magnitude)
		local last
		for k = 0, n do
			local pos = start + delta * k / n
			local hit = workspace:Raycast(pos + V(0, 2, 0), V(0, -4, 0), params)
			checks.samples += 1
			if not hit then
				bad("missing", pos, nil, index)
				continue
			end
			local pt = hit.Position
			if last then
				checks.peak = math.max(checks.peak, math.abs(last.Y - pt.Y))
			end
			last = pt
			local up = workspace:Raycast(pt + V(0, 0.1, 0), V(0, 5.25, 0), params)
			if up then
				bad("ceiling", pos, up, index)
			end
			local body = workspace:Spherecast(pt + V(0, 1.65, 0), 1.5, V(0, 2.25, 0), params)
			if body then
				bad("body", pos, body, index)
			end
			if k % 2 == 0 or k == n then
				for _, angle in { 0, -30, 30, 150, 180, 210 } do
					local rot = CFrame.lookAt(Vector3.zero, delta.Unit) * CFrame.Angles(0, math.rad(angle), 0)
					local focus = pt + V(0, 5, 0) + rot.RightVector * 1.25
					for _, pitch in { 0, -15 } do
						local offset = (rot * CFrame.Angles(math.rad(pitch), 0, 0)).LookVector * -4
						local obj = workspace:Spherecast(focus, 0.4, offset, params)
							or workspace:Raycast(focus, offset, params)
						if obj then
							bad("cameraHits", pt, obj, index)
						end
						checks.camera += 1
					end
				end
			end
		end
	end
end
return json:JSONEncode(checks)
