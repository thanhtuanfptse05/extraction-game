--!strict
-- Data layout: tools/models/bac7/pack_inspect.py. Separate opaque surfaces from translucent glass and sprites.
local AssetService = game:GetService("AssetService")
local Encoding = game:GetService("EncodingService")
local Data = script.Parent.InspectData
local Hands = require(script.Parent.InspectHands)
local Rig = { FOV = 48 } -- góc nhìn của người cầm
local FPS = 15
local function unpackData(name: string): buffer
	-- require động: tên module dữ liệu chỉ biết lúc chạy, bộ kiểm kiểu không lần theo được.
	local chunks = (require :: any)(Data:FindFirstChild(name) :: ModuleScript) :: { string }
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

type Piece = { glass: { [number]: Vector3 }, points: { [number]: Vector3 }, index: number }
type Sample = { camera: CFrame, poses: { CFrame }, sizes: { Vector3 }, fx: number }
export type Scene = {
	model: Model,
	mesh: EditableMesh?,
	translucent: EditableMesh?,
	layer: MeshPart?,
	offset: Vector3?,
	hands: Hands.State?,
	code: string,
	part: MeshPart?,
	center: Vector3?,
	sampled: number?,
	started: number?,
	hidden: { [BasePart]: number },
	pieces: { Piece },
	samples: { Sample },
	effects: { Part },
	quads: { { number } },
	lamps: { number },
	image: EditableImage?,
	screen: buffer?,
	pixels: buffer?,
	lastScreen: number?,
	light: PointLight?,
	dim: number?,
	tint: Color3?,
	data: buffer,
	count: number,
}

local function build(scene: Scene, b: buffer)
	local offset = 1
	local mesh = assert(scene.mesh, "Missing inspect mesh")
	local white = mesh:AddUV(Vector2.new(0.65, 0.85))
	local layer = scene.translucent
	local glass = if layer then layer:AddUV(Vector2.new(0.94, 0.85)) else 0
	local palette: { [number]: number } = {}
	for _ = 1, buffer.readu8(b, 0) do
		scene.count += 1
		local n = buffer.readu16(b, offset)
		local faces = buffer.readu16(b, offset + 2)
		offset += 4
		if n == 0 then
			continue
		end
		local verts, colors, uvs, isGlass = {}, {}, {}, {}
		local points: { [number]: Vector3 } = {}
		local clear: { [number]: Vector3 } = {}
		local byPoint: { [Vector3]: number } = {}
		for j = 1, n do
			local v = vector(b, offset, 10000)
			local id: number
			local known = byPoint[v]
			if known then
				id = known
			else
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
			local tag = buffer.readu8(b, offset + 9)
			uvs[j] = white
			if tag == 255 then
				uvs[j] = mesh:AddUV(
					Vector2.new(
						(1 + 94 * buffer.readu8(b, offset + 10) / 255) / 256,
						(129 + 62 * buffer.readu8(b, offset + 11) / 255) / 192
					)
				)
				if not scene.image then
					colors[j] = mesh:AddColor(Color3.fromHex("123045"), 1)
				end
			elseif tag == 254 then
				uvs[j] = glass
				isGlass[j] = true
				if layer then
					verts[j] = layer:AddVertex(v)
					clear[verts[j]] = v
					colors[j] = layer:AddColor(Color3.fromRGB(red, green, blue), 1)
				end
			elseif tag > 0 then
				scene.lamps[tag] = scene.lamps[tag] or mesh:AddColor(Color3.fromRGB(red, green, blue), 1)
				colors[j] = scene.lamps[tag]
			end
			offset += 12
		end
		for _ = 1, faces do
			local a = buffer.readu16(b, offset) + 1
			local c = buffer.readu16(b, offset + 2) + 1
			local d = buffer.readu16(b, offset + 4) + 1
			offset += 6
			if verts[a] == verts[c] or verts[c] == verts[d] or verts[a] == verts[d] then
				continue
			end
			local surface = if isGlass[a] and layer then layer else mesh
			if not layer and isGlass[a] then
				continue
			end
			local face = surface:AddTriangle(verts[a], verts[c], verts[d])
			surface:SetFaceUVs(face, { uvs[a], uvs[c], uvs[d] })
			surface:SetFaceColors(face, { colors[a], colors[c], colors[d] })
		end
		table.insert(scene.pieces, { points = points, index = scene.count, glass = clear })
	end
	assert(offset == buffer.len(b), "Invalid Inspect geometry")
end

local function point(b: buffer, i: number): Vector3
	return mapped(Vector3.new(buffer.readf32(b, i), buffer.readf32(b, i + 4), buffer.readf32(b, i + 8)))
end

function Rig.load(scene: Scene, code: string)
	local mesh = assert(AssetService:CreateEditableMesh(), "EditableMesh budget")
	scene.mesh = mesh
	scene.code = code
	local b = unpackData(code .. "Clip")
	local peak = buffer.readu8(b, 1)
	local image = AssetService:CreateEditableImage({ Size = Vector2.new(256, 192) })
	if image then
		scene.image = image
		scene.translucent = AssetService:CreateEditableMesh()
		image:WritePixelsBuffer(Vector2.zero, image.Size, unpackData("FxAtlas"))
		if buffer.readu8(b, 2) == 1 then
			scene.screen = unpackData(code .. "Screen")
			scene.pixels = buffer.create(96 * 64 * 4)
		end
	end
	build(scene, unpackData(code))
	scene.count += 2 -- right and left contact transforms
	-- Reuse four vertices per sprite or beam. Geometry outside the active count is collapsed.
	local layer = scene.translucent
	if layer and image then
		for _ = 1, peak do
			local quad = { layer:AddColor(Color3.new(1, 1, 1), 1) }
			for j = 1, 4 do
				quad[j + 1] =
					layer:AddVertex(Vector3.new(if j == 1 or j == 4 then -1 else 1, if j < 3 then -1 else 1, 0))
				quad[j + 5] = layer:AddUV(Vector2.zero)
			end
			for j = 3, 4 do
				local face = layer:AddTriangle(quad[2], quad[j], quad[j + 1])
				layer:SetFaceColors(face, { quad[1], quad[1], quad[1] })
				layer:SetFaceUVs(face, { quad[6], quad[j + 4], quad[j + 5] })
			end
			table.insert(scene.quads, quad)
		end
		local surface = AssetService:CreateMeshPartAsync(
			Content.fromObject(layer),
			{ CollisionFidelity = Enum.CollisionFidelity.Box }
		)
		surface.Transparency = 0.03
		surface.Material = Enum.Material.Neon
		surface.TextureContent = Content.fromObject(image)
		surface.Name = "InspectEffects"
		surface.CanCollide = false
		surface.CanTouch = false
		surface.CanQuery = false
		surface.Anchored = true
		surface.CastShadow = false
		surface.Color = Color3.new(1, 1, 1)
		surface.Parent = scene.model
		scene.layer = surface
		scene.offset = layer:GetCenter()
	end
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
	if image then
		part.TextureContent = Content.fromObject(image)
	end
	assert(#scene.lamps == buffer.readu8(b, 0), "Inspect lamp mapping")
	scene.data = b
	local i = 3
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
		i += #scene.lamps * 3 + 23
		i += 1 + buffer.readu8(b, i) * 29
		i += 1 + buffer.readu8(b, i) * 40
	end
	assert(i == buffer.len(b), "Invalid Inspect clip")
end

function Rig.new(): Scene
	local model = Instance.new("Model")
	model.Name = "InspectDisplay"
	return {
		code = "",
		hidden = {},
		model = model,
		pieces = {},
		samples = {},
		effects = {},
		quads = {},
		lamps = {},
		data = buffer.create(0),
		count = 0,
	}
end

function Rig.destroy(scene: Scene)
	for part, value in scene.hidden do
		if part.Parent then
			part.LocalTransparencyModifier = value
		end
	end
	if scene.hands then
		Hands.release(scene.hands)
	end
	scene.model:Destroy()
	if scene.translucent then
		scene.translucent:Destroy()
	end
	if scene.image then
		scene.image:Destroy()
	end
	if scene.mesh then
		scene.mesh:Destroy()
	end
end

local function rgb(b: buffer, i: number): Color3
	return Color3.fromRGB(buffer.readu8(b, i), buffer.readu8(b, i + 1), buffer.readu8(b, i + 2))
end

local function target(scene: Scene, origin: CFrame, i: number)
	local b = scene.data
	local upper = buffer.readu8(b, i) == 1
	local j = if upper then 1 else 2
	local plate: Part
	local oldPlate: Part? = scene.effects[j]
	if oldPlate then
		plate = oldPlate
	else
		plate = Instance.new("Part")
		plate.Name = if upper then "UpperPlate" else "LowerPlate"
		plate.Anchored = true
		plate.CanTouch = false
		plate.CanQuery = false
		plate.CanCollide = false
		plate.CastShadow = false
		plate.Material = Enum.Material.Metal
		plate.Color = Color3.fromHex("8c98ab")
		plate.Size = Vector3.new(1.7, if upper then 0.56 else 0.62, 0.1)
		plate.Parent = scene.model
		scene.effects[j] = plate
	end
	local p, q = point(b, i + 1), point(b, i + 13)
	plate.CFrame = origin * CFrame.new(p.X, p.Y, p.Z, q.X, q.Y, q.Z, buffer.readf32(b, i + 25))
	plate.Transparency = 0
	for k = 1, 2 do
		local index = 2 + (j - 1) * 2 + k
		local bolt: Part
		local oldBolt: Part? = scene.effects[index]
		if oldBolt then
			bolt = oldBolt
		else
			bolt = plate:Clone()
			bolt.Name = "Bolt"
			bolt.Shape = Enum.PartType.Cylinder
			bolt.Size = Vector3.new(0.04, 0.1, 0.1)
			bolt.Color = Color3.fromHex("f4b93a")
			bolt.Parent = scene.model
			scene.effects[index] = bolt
		end
		bolt.CFrame = plate.CFrame
			* CFrame.new(if k == 1 then -0.74 else 0.74, (if upper then 1 else -1) * (plate.Size.Y / 2 - 0.13), 0.06)
			* CFrame.Angles(0, math.pi / 2, 0)
		bolt.Transparency = 0
	end
end

local function effects(scene: Scene, origin: CFrame, i: number, frame: number, mine: boolean)
	local mesh = assert(scene.mesh, "Missing inspect mesh")
	local b = scene.data
	local update = scene.lastScreen ~= frame
	scene.lastScreen = frame
	local pixels, screen, image = scene.pixels, scene.screen, scene.image
	if update and pixels and screen and image then
		buffer.copy(pixels, 0, screen, (frame - 1) * buffer.len(pixels), buffer.len(pixels))
		image:WritePixelsBuffer(Vector2.new(0, 128), Vector2.new(96, 64), pixels)
	end
	for _, id in scene.lamps do
		if update then
			mesh:SetColor(id, rgb(b, i))
		end
		i += 3
	end
	scene.dim = buffer.readf32(b, i)
	local pos, power, color = point(b, i + 4), buffer.readf32(b, i + 16), rgb(b, i + 20)
	scene.tint = color:Lerp(Color3.new(1, 1, 1), 1 - math.min(0.4, power * 0.12))
	if not mine and (power > 0 or scene.light) then
		local light: PointLight
		local oldLight = scene.light
		if oldLight then
			light = oldLight
		else
			light = Instance.new("PointLight")
			light.Range = 3
			local attachment = Instance.new("Attachment")
			attachment.Parent = scene.part
			light.Parent = attachment
			scene.light = light
		end
		(light.Parent :: Attachment).Position = pos - (scene.center or Vector3.zero)
		light.Color = color
		light.Brightness = math.min(power * 0.4, 1.4)
	end
	i += 23
	for _, plate in scene.effects do
		plate.Transparency = 1
	end
	local plates = buffer.readu8(b, i)
	i += 1
	for _ = 1, plates do
		target(scene, origin, i)
		i += 29
	end
	local count = buffer.readu8(b, i)
	i += 1
	local layer = scene.translucent
	if not layer then
		return
	end
	local facing = origin:ToObjectSpace(if mine then CFrame.identity else workspace.CurrentCamera.CFrame)
	for index, q in scene.quads do
		if index > count then
			if update then
				for j = 2, 5 do
					layer:SetPosition(q[j], Vector3.zero)
				end
			end
			continue
		end
		local kind = buffer.readu8(b, i)
		local a, z = point(b, i + 1), point(b, i + 13)
		local size = buffer.readf32(b, i + 25)
		local alpha = buffer.readf32(b, i + 29)
		local rotation = buffer.readf32(b, i + 33)
		local center = (a + z) * 0.5
		local dx, dy
		if kind == 4 then
			dy = (z - a) * 0.5
			local cross = dy:Cross(facing.Position - center)
			dx = if cross.Magnitude > 0.00001 then cross.Unit * size else Vector3.zero
		else
			local plane = facing * CFrame.Angles(0, 0, rotation)
			dx = plane.RightVector * size * 0.5
			dy = plane.UpVector * size * 0.5
		end
		if not image and kind ~= 4 then
			dx = Vector3.zero
		end
		if update then
			layer:SetColor(q[1], rgb(b, i + 37))
			local col = math.clamp(math.round(alpha * 8), 1, 8) - 1
			for j = 1, 4 do
				local u = col * 32 + (if j == 1 or j == 4 then 1 else 31)
				local v = kind * 32 + (if j <= 2 then 31 else 1)
				layer:SetUV(
					q[j + 5],
					if kind == 4 then Vector2.new((107 + 7 * col) / 256, 136 / 192) else Vector2.new(u / 256, v / 192)
				)
			end
		end
		layer:SetPosition(q[2], center - dx - dy)
		layer:SetPosition(q[3], center + dx - dy)
		layer:SetPosition(q[4], center + dx + dy)
		layer:SetPosition(q[5], center - dx + dy)
		i += 40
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
	local origin = if firstPerson then base * camera:Inverse() else base
	local mesh = scene.mesh
	local part = scene.part
	if not mesh or not part then
		return camera
	end
	if scene.hands then
		local right = scene.count - 1
		local left = scene.count
		local r = a.poses[right]:Lerp(b.poses[right], alpha)
		local l = a.poses[left]:Lerp(b.poses[left], alpha)
		if not firstPerson then
			origin = Hands.base(scene.hands, r, l)
		end
		Hands.pose(scene.hands, origin, r, l, scene.code, time, Rig.FOV)
	end
	local frame = math.floor(t * 2)
	if frame ~= scene.sampled then
		scene.sampled = frame
		for _, piece in scene.pieces do
			local j = piece.index
			local k = a.sizes[j]:Lerp(b.sizes[j], alpha)
			local cf = a.poses[j]:Lerp(b.poses[j], alpha)
			local layer = scene.translucent
			if layer then
				for id, position in piece.glass do
					layer:SetPosition(id, cf * (position * k))
				end
			end
			for id, position in piece.points do
				mesh:SetPosition(id, cf * (position * k))
			end
		end
	end
	part.CFrame = origin * CFrame.new(scene.center or Vector3.zero)
	if scene.layer then
		scene.layer.CFrame = origin * CFrame.new(scene.offset or Vector3.zero)
	end
	effects(scene, origin, a.fx, first, firstPerson)
	return camera
end
return Rig
