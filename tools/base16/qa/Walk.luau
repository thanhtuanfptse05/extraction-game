--!nonstrict
-- Studio Play / Client / QA16B-Local only
assert(
	game.PlaceId == 0
		and workspace:GetAttribute("StudioTestNoSave")
		and game.ReplicatedStorage:FindFirstChild("Measure16B"),
	"Use QA16B only"
)
local test = game.ReplicatedStorage.Measure16B
local http = game:GetService("HttpService")
local data = http:JSONDecode(test.Value)
local player = game.Players.LocalPlayer
local c = player.Character
local root = c.HumanoidRootPart
local run = game:GetService("RunService")
local V = Vector3.new
local buildings = test:GetAttribute("Buildings") == true
local trips = if buildings
	then {
		{ points = { { 0, 21 }, { 0, -62 }, { 0, -79 } } },
		{ points = { { -151, 88 }, { -201, 88 }, { -215, 88 } } },
		{ points = { { -52, 141 }, { -83, 141 }, { -86, 141 }, { -86, 155 } } },
		{ points = { { -155, 88 }, { -192, 88 }, { -192, 115 }, { -222, 115 }, { -222, 130 }, { -248, 130 } } },
		{ points = { { -195, 88 }, { -195, 53 } } },
		{ points = { { 0, -62 }, { -43, -62 }, { -43, -71 } } },
		{ points = { { -41, -62 }, { -62, -62 }, { -62, -71 } } },
		{ points = { { -52, 141 }, { -84, 141 }, { -86, 138 }, { -96, 137 } } },
	}
	else data.trips
local function vec(p)
	return V(p[1], 0, p[2])
end
local order = if buildings then { 1, 2, 3, 4, 5, 6, 7, 8 } else { 6, 3, 5, 1, 2, 4 }
local results = {}
local move = V(0, 0, 0)
run:BindToRenderStep("Walking16", 2001, function()
	player:Move(move, false)
end)
test:SetAttribute("Finished", false)
test:SetAttribute("Walking", "Started")
task.spawn(function()
	for _, i in order do
		local path = trips[i].points
		local start = vec(path[1]) + V(0, 3.65, 0)
		c:PivotTo(CFrame.lookAt(start, vec(path[2]) + V(0, 3.65, 0)))
		root.AssemblyLinearVelocity = V(0, 0, 0)
		task.wait(0.45)
		local rec = { route = i, passed = true, air = 0, short = 0, frames = 0, minY = 10, actual = 0 }
		local last = root.Position
		local t0 = time()
		for j = 2, #path do
			local target = vec(path[j])
			local remaining = math.huge
			local moved = time()
			test:SetAttribute("Walking", i .. "." .. j)
			repeat
				run.PreSimulation:Wait()
				local p = root.Position
				local delta = target - V(p.X, 0, p.Z)
				local d = delta.Magnitude
				if d < 0.75 then
					break
				end
				if d < remaining - 0.15 then
					moved = time()
					remaining = d
				end
				if time() - moved > 1.8 or time() - t0 > 98 or p.Y < 1 then
					rec.passed = false
					rec.fail = tostring(p)
					rec.at = j
					break
				end
				move = delta.Unit
				if c.Humanoid.FloorMaterial == Enum.Material.Air then
					rec.air += 1
				end
				rec.frames += 1
				rec.minY = math.min(rec.minY, p.Y)
				rec.actual += (last - p).Magnitude
				last = p
				if (workspace.CurrentCamera.CFrame.Position - p).Magnitude < 3 then
					rec.short += 1
				end
			until false
			if not rec.passed then
				break
			end
		end
		move = V(0, 0, 0)
		rec.secs = math.round((time() - t0) * 100) / 100
		rec.last = tostring(root.Position)
		table.insert(results, rec)
		test:SetAttribute(if buildings then "VisitResult" else "WalkResult", http:JSONEncode(results))
		task.wait(0.45)
	end
	run:UnbindFromRenderStep("Walking16")
	test:SetAttribute("Finished", true)
end)
return "Walking"
