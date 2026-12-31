--!strict
-- Data layout: tools/models/bac7/pack_inspect.py. One mesh per performance, sharing positions across UV seams.
local AssetService = game:GetService("AssetService")
local Encoding = game:GetService("EncodingService")
local Data = script.Parent.InspectData
local Rig = {}
local FPS = 15
local function unpackData(name: string): buffer
	local chunks = require(Data:FindFirstChild(name) :: ModuleScript)
	return Encoding:DecompressBuffer(
		Encoding:Base64Decode(buffer.fromstring(table.concat(chunks))),
		Enum.CompressionAlgorithm.Zstd
	)
end

local function vector(b: buffer, i: number, k: number): Vector3
	return Vector3.new(buffer.readi16(b, i), buffer.readi16(b, i + 2), buffer.readi16(b, i + 4)) / k
end
local function mapped(v: Vector3): Vector3
	return Vector3.new(v.X, v.Z, -v.Y)
end

type Piece = { points: { [number]: Vector3 }, index: number }
type Sample = { camera: CFrame, poses: { CFrame }, sizes: { Vector3 }, fx: number }
export type Scene = {
	model: Model,
	mesh: EditableMesh?,
	part: MeshPart?,
	center: Vector3?,
	sampled: number?,
	started: number?,
	hidden: { [BasePart]: number },
	pieces: { Piece },
	samples: { Sample },
	effects: { Part },
	data: buffer,
	count: number,
}

local function build(scene: Scene, b: buffer, mirror: boolean)
	local offset = 1
	local mesh = assert(scene.mesh, "Missing inspect mesh")
	local palette: { [number]: number } = {}
	for _ = 1, buffer.readu8(b, 0) do
		scene.count += 1
		local n = buffer.readu16(b, offset)
		local faces = buffer.readu16(b, offset + 2)
		offset += 4
		if n == 0 then
			continue
		end
		local verts, colors = {}, {}
		local points: { [number]: Vector3 } = {}
		local byPoint: { [Vector3]: number } = {}
		for j = 1, n do
			local v = vector(b, offset, 10000)
			if mirror then
				v = Vector3.new(-v.X, v.Y, v.Z)
			end
			local id = byPoint[v]
			if not id then
				id = mesh:AddVertex(v)
				byPoint[v] = id
				points[id] = v
			end
			verts[j] = id
			local red, green, blue =
				buffer.readu8(b, offset + 6), buffer.readu8(b, offset + 7), buffer.readu8(b, offset + 8)
			local rgb = red * 65536 + green * 256 + blue
			if not palette[rgb] then
				palette[rgb] = mesh:AddColor(Color3.fromRGB(red, green, blue), 1)
			end
			colors[j] = palette[rgb]
			offset += 9
		end
		for _ = 1, faces do
			local a = buffer.readu16(b, offset) + 1
			local c = buffer.readu16(b, offset + 2) + 1
			local d = buffer.readu16(b, offset + 4) + 1
			offset += 6
			if mirror then
				c, d = d, c
			end
			if verts[a] == verts[c] or verts[c] == verts[d] or verts[a] == verts[d] then
				continue
			end
			local face = mesh:AddTriangle(verts[a], verts[c], verts[d])
			mesh:SetFaceColors(face, { colors[a], colors[c], colors[d] })
		end
		table.insert(scene.pieces, { points = points, index = scene.count })
	end
	assert(offset == buffer.len(b), "Invalid Inspect geometry")
end

local function point(b: buffer, i: number): Vector3
	return mapped(Vector3.new(buffer.readf32(b, i), buffer.readf32(b, i + 4), buffer.readf32(b, i + 8)))
end

function Rig.load(scene: Scene, code: string)
	local mesh = assert(AssetService:CreateEditableMesh(), "EditableMesh budget")
	scene.mesh = mesh
	local hand = unpackData("tay")
	build(scene, unpackData(code), false)
	build(scene, hand, false)
	build(scene, hand, true)
	local part =
		AssetService:CreateMeshPartAsync(Content.fromObject(mesh), { CollisionFidelity = Enum.CollisionFidelity.Box })
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Anchored = true
	part.CastShadow = false
	part.Color = Color3.new(1, 1, 1)
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = scene.model
	scene.center = mesh:GetCenter()
	scene.part = part
	local b = unpackData(code .. "Clip")
	scene.data = b
	local i = 0
	while i < buffer.len(b) do
		local camera = CFrame.lookAt(point(b, i), point(b, i + 12))
		i += 24
		local poses, sizes = {}, {}
		for j = 1, scene.count do
			local p = mapped(vector(b, i, 3000))
			local q = mapped(vector(b, i + 6, 3000))
			poses[j] = CFrame.new(p.X, p.Y, p.Z, q.X, q.Y, q.Z, buffer.readi16(b, i + 12) / 3000)
			sizes[j] = mapped(vector(b, i + 14, 3000)):Abs()
			i += 20
		end
		table.insert(scene.samples, { camera = camera, poses = poses, sizes = sizes, fx = i })
		i += 1 + buffer.readu8(b, i) * 35
	end
	assert(i == buffer.len(b), "Invalid Inspect clip")
end

function Rig.new(): Scene
	local model = Instance.new("Model")
	model.Name = "InspectDisplay"
	return { hidden = {}, model = model, pieces = {}, samples = {}, effects = {}, data = buffer.create(0), count = 0 }
end

function Rig.destroy(scene: Scene)
	for part, value in scene.hidden do
		if part.Parent then
			part.LocalTransparencyModifier = value
		end
	end
	scene.model:Destroy()
	if scene.mesh then
		scene.mesh:Destroy()
	end
end

local function effects(scene: Scene, origin: CFrame, offset: number)
	local b = scene.data
	local count = buffer.readu8(b, offset)
	for j = 1, math.max(#scene.effects, count) do
		local part = scene.effects[j]
		if j > count then
			part.Transparency = 1
			continue
		end
		if not part then
			part = Instance.new("Part")
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Material = Enum.Material.Neon
			part.Parent = scene.model
			scene.effects[j] = part
		end
		local i = offset + 1 + (j - 1) * 35
		local a, z = point(b, i), point(b, i + 12)
		local size = math.max(0.01, buffer.readf32(b, i + 24))
		local line = (z - a).Magnitude > 0.001
		part.Shape = if line then Enum.PartType.Block else Enum.PartType.Ball
		if not line then
			size = math.min(0.12, size * 0.34)
		end
		part.Size = Vector3.new(size, size, if line then (z - a).Magnitude else size)
		part.CFrame = origin * (if line then CFrame.lookAt((a + z) / 2, z) else CFrame.new(a))
		part.Color = Color3.fromRGB(buffer.readu8(b, i + 32), buffer.readu8(b, i + 33), buffer.readu8(b, i + 34))
		part.Transparency = 1 - math.clamp(buffer.readf32(b, i + 28), 0, 1)
	end
end

function Rig.play(scene: Scene, base: CFrame, time: number, firstPerson: boolean): CFrame
	local samples = scene.samples
	local t = math.clamp(time * FPS, 0, #samples - 1)
	local first = math.floor(t) + 1
	local a, b = samples[first], samples[math.min(first + 1, #samples)]
	local alpha = t % 1
	local camera = a.camera:Lerp(b.camera, alpha)
	-- Blender -Y faces the viewer. Face the same way as the player for observers.
	local origin = if firstPerson then base * camera:Inverse() else base * CFrame.Angles(0, math.pi, 0)
	local mesh = scene.mesh
	local part = scene.part
	if not mesh or not part then
		return camera
	end
	local frame = math.floor(t * 2)
	if frame ~= scene.sampled then
		scene.sampled = frame
		for _, piece in scene.pieces do
			local j = piece.index
			local k = a.sizes[j]:Lerp(b.sizes[j], alpha)
			local cf = a.poses[j]:Lerp(b.poses[j], alpha)
			for id, position in piece.points do
				mesh:SetPosition(id, cf * (position * k))
			end
		end
	end
	part.CFrame = origin * CFrame.new(scene.center or Vector3.zero)
	effects(scene, origin, a.fx)
	return camera
end
return Rig
