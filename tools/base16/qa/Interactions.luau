--!nonstrict
-- Studio Play / Server / QA16B-Local only
assert(
	game.PlaceId == 0
		and workspace:GetAttribute("StudioTestNoSave")
		and game.ReplicatedStorage:FindFirstChild("Measure16B"),
	"Use QA16B only"
)
local B = workspace.BaseMap
local p = RaycastParams.new()
p.FilterType = Enum.RaycastFilterType.Include
p.FilterDescendantsInstances = { B }
p.RespectCanCollide = true
local result = {}
for _, a in B.Interaction:GetChildren() do
	local prompts = {}
	for _, v in a:GetDescendants() do
		if v:IsA("ProximityPrompt") then
			table.insert(prompts, v.Name .. ":" .. v.MaxActivationDistance)
		end
	end
	if a:GetAttribute("NpcId") or #prompts > 0 or a.Name == "LobbyExit" or a:GetAttribute("SpawnKind") then
		local dist = 999
		local f
		for _, dir in { Vector3.zAxis, -Vector3.zAxis, Vector3.xAxis, -Vector3.xAxis } do
			for d = 0, 8 do
				local pt = a.Position * Vector3.new(1, 0, 1) + dir * d
				local ray = workspace:Raycast(pt + Vector3.new(0, 7, 0), Vector3.new(0, -8, 0), p)
				local test = workspace:Spherecast(pt + Vector3.new(0, 1.99, 0), 1.5, Vector3.new(0, 2, 0), p)
				if ray and ray.Position.Y < 1 and not test and d < dist then
					dist = d
					f = tostring(pt)
					break
				end
			end
		end
		result[a.Name] = { dist, f, table.concat(prompts, ",") }
	end
end
return game.HttpService:JSONEncode(result)
