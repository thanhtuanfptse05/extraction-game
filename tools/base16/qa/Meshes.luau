--!nonstrict
-- Studio Play / Client / QA16B-Local only
assert(
	game.PlaceId == 0
		and workspace:GetAttribute("StudioTestNoSave")
		and game.ReplicatedStorage:FindFirstChild("Measure16B"),
	"Use QA16B only"
)
local cp = game:GetService("ContentProvider")
local files, keys = {}, {}
for _, o in workspace.BaseMap:GetDescendants() do
	if o:IsA("MeshPart") and not keys[o.MeshId] then
		keys[o.MeshId] = true
		table.insert(files, o)
	end
end
local n, bad = 0, {}
cp:PreloadAsync(files, function(uri, status)
	if status == Enum.AssetFetchStatus.Success then
		n += 1
	else
		table.insert(bad, uri)
	end
end)
local preload = { ok = n, failed = #bad, first = bad[1], total = #files }
local zero, wrong, status = 0, 0, {}
n = 0
keys = {}
local first
for _, o in workspace.BaseMap:GetDescendants() do
	if o:IsA("MeshPart") then
		n += 1
		if o.MeshSize.Magnitude == 0 then
			zero += 1
		end
		if (o.Size - o.MeshSize).Magnitude > 0.02 then
			wrong += 1
			first = first or o.Name
		end
		if not keys[o.MeshId] then
			keys[o.MeshId] = true
			local s = cp:GetAssetFetchStatus(o.MeshId).Name
			status[s] = (status[s] or 0) + 1
		end
	end
end
return {
	preload = preload,
	zero = zero,
	wrong = wrong,
	count = n,
	first = first,
	loaded = status,
	place = game.PlaceId,
	locations = #workspace.BaseMap.Locations:GetChildren(),
}
