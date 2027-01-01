--!strict
-- Client, QA16B-Local. Walk into each static ladder, then both gate panels and their joint.
local m = game.ReplicatedStorage:WaitForChild("Measure16B")
assert(game.PlaceId == 0 and workspace:GetAttribute("StudioTestNoSave"), "QA only")
local http = game:GetService("HttpService")
local run = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local char = player.Character
assert(char, "Missing rig")
local root = char:WaitForChild("HumanoidRootPart") :: BasePart
local v = Vector3.new
local records = {}
local move = Vector3.zero
local function attempt(id: number, at: Vector3, normal: Vector3, stop: number)
	local place = at - normal * (stop + 3.25) + v(0, 3.6, 0)
	char:PivotTo(CFrame.lookAt(place, place + normal))
	root.AssemblyLinearVelocity = Vector3.zero
	task.wait(0.26)
	local first = (at - root.Position):Dot(normal)
	move = normal
	task.wait(0.58)
	move = Vector3.zero
	task.wait(0.12)
	local last = (at - root.Position):Dot(normal)
	table.insert(records, {
		id = id,
		first = first,
		stop = stop,
		last = last,
		pass = first > stop + 2 and last > stop and last < stop + 2.6,
	})
	m:SetAttribute("Press", http:JSONEncode(records))
end
m:SetAttribute("PressDone", false)
task.spawn(function()
	run:BindToRenderStep("Press16", 2001, function()
		player:Move(move, false)
	end)
	for _, r in http:JSONDecode(m:GetAttribute("Rim16")) do
		local id, k, x, z, nx, nz = table.unpack(r)
		if k == "tower" then
			attempt(id, v(x, 0, z), v(nx, 0, nz), 9.05)
		end
	end
	for _, x in { -5, 0, 5 } do
		attempt(460 + x, v(x, 0, 368.18685), v(0, 0, 1), 0.37)
	end
	run:UnbindFromRenderStep("Press16")
	m:SetAttribute("PressDone", true)
end)
return "running"
