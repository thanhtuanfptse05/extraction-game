--!strict
-- Camera-only rig for Inspect. Weapon contacts are expressed in camera space.
-- The world rig (including armour and the player's hitboxes) stays on GunRig.
local Arms = {}
export type Segments = {
	palm: BasePart,
	lower: BasePart,
	upper: BasePart,
	handReach: number,
	wrist: number,
	elbow: number,
	upperEnd: number,
	lowerWrist: Attachment,
	lowerElbow: Attachment,
	upperElbow: Attachment,
}

-- Copy the avatar's own arm meshes so sleeves and skin match what others see.
-- Every R15 arm maps the same classic shirt template, whatever its mesh id, and
-- PlayerAppearance keeps block proportions, so resizing barely distorts them.
-- A mesh without rig attachments or far from an arm's shape falls back to a plain block.
local function usable(part: BasePart, name: string): boolean
	local size = part.Size
	local side = math.max(size.X, size.Z)
	if side > 2.2 * math.min(size.X, size.Z) then
		return false
	end
	local joint = if string.find(name, "Hand", 1, true) then "WristRigAttachment" else "ElbowRigAttachment"
	return part:FindFirstChild((if string.sub(name, 1, 4) == "Left" then "Left" else "Right") .. joint) ~= nil
end
-- In a block R15 the elbow pivots sit well inside both meshes. Preserve
-- their normalised locations when sizing camera arms. End-to-end boxes
-- leave a visible step and stretch the shirt across the elbow.
local function normalizedJoint(part: BasePart, name: string, fallback: number): number
	local marker = part:FindFirstChild(name)
	if marker and marker:IsA("Attachment") then
		return marker.Position.Y / part.Size.Y
	end
	return fallback
end

local function mark(part: BasePart, name: string, y: number): Attachment
	local point = Instance.new("Attachment")
	point.Name = name
	point.Position = Vector3.new(0, y * part.Size.Y, 0)
	point.Parent = part
	return point
end

local function segment(model: Model, view: Model, name: string, skin: Color3): BasePart
	local src = model:FindFirstChild(name)
	local obj: BasePart
	if src and src:IsA("MeshPart") and src.Archivable and usable(src, name) then
		obj = src:Clone()
		-- Retain the attachment coordinates until the scaled pivots are known.
		for _, child in obj:GetChildren() do
			if not child:IsA("Attachment") then
				child:Destroy()
			end
		end
	else
		obj = Instance.new("Part")
	end
	obj.Name = name
	obj.Color = skin
	obj.Anchored = true
	obj.CanCollide = false
	obj.CanQuery = false
	obj.CanTouch = false
	obj.CastShadow = false
	obj.Material = Enum.Material.SmoothPlastic
	obj.Transparency = 0
	obj.LocalTransparencyModifier = 0
	obj.Parent = view
	return obj
end

function Arms.make(model: Model, view: Model, side: string, skin: Color3): Segments
	local palm = segment(model, view, side .. "Hand", skin)
	local lower = segment(model, view, side .. "LowerArm", skin)
	local upper = segment(model, view, side .. "UpperArm", skin)
	local wristName, elbowName = side .. "WristRigAttachment", side .. "ElbowRigAttachment"
	local wrist = normalizedJoint(palm, wristName, 0.42)
	local distal = normalizedJoint(lower, wristName, -0.46)
	local proximal = normalizedJoint(lower, elbowName, 0.39)
	local upperEnd = normalizedJoint(upper, elbowName, -0.4)
	palm:ClearAllChildren()
	lower:ClearAllChildren()
	upper:ClearAllChildren()
	palm.Size = Vector3.new(0.488, 0.273, 0.493)
	local socket = mark(palm, side .. "GripAttachment", -0.056 / palm.Size.Y)
	local handJoint = mark(palm, wristName, wrist)
	return {
		palm = palm,
		lower = lower,
		upper = upper,
		handReach = handJoint.Position.Y - socket.Position.Y,
		wrist = distal,
		elbow = proximal,
		upperEnd = upperEnd,
		lowerWrist = mark(lower, wristName, 0),
		lowerElbow = mark(lower, elbowName, 0),
		upperElbow = mark(upper, elbowName, 0),
	}
end

function Arms.dress(model: Model, view: Model)
	local shirt = model:FindFirstChildOfClass("Shirt")
	local source = model:FindFirstChildOfClass("Humanoid")
	if
		not shirt
		or shirt.ShirtTemplate == ""
		or not source
		or not source.Archivable
		or source.RigType ~= Enum.HumanoidRigType.R15
	then
		return
	end
	for _, part in view:GetChildren() do
		if part:IsA("BasePart") and not part:IsA("MeshPart") then
			return
		end
	end
	-- Use the avatar's actual 2D shirt so sleeves map to the matching arm UVs.
	local cloth = Instance.new("Shirt")
	cloth.ShirtTemplate = shirt.ShirtTemplate
	cloth.Color3 = shirt.Color3
	cloth.Parent = view
	local humanoid = source:Clone()
	humanoid:ClearAllChildren()
	humanoid.AutomaticScalingEnabled = false
	humanoid.RequiresNeck = false
	humanoid.EvaluateStateMachine = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.Parent = view
end

local function axes(y: Vector3): CFrame
	local x = y:Cross(-Vector3.zAxis).Unit
	return CFrame.fromMatrix(Vector3.zero, x, y)
end

function Arms.pose(parts: Segments, camera: CFrame, contact: CFrame, side: number)
	local grip = contact.Position
	-- Bring the arms in from opposite sides of the camera. A turn of the
	-- weapon bends the wrist without dragging the elbow across the barrel.
	local outside = side * math.clamp(0.48 - side * grip.X * 0.114, 0.24, 0.72)
	-- Pull the firing elbow outwards so the grip can pass below the palm.
	local forearm = Vector3.new(outside + (if side > 0 then 0.22 else 0), -0.947, 0.57).Unit
	local yaw = contact.LookVector.X * 0.23
	local roll = contact.RightVector.Y * 0.225
	local palm = axes(forearm) * CFrame.Angles(0.026 + contact.LookVector.Y * 0.142, yaw, roll)
	local center = grip + palm.UpVector * 0.056
	parts.palm.CFrame = camera * CFrame.new(center) * palm
	local wrist = grip + palm.UpVector * parts.handReach
	-- Keep the elbow within reach when the camera moves back for a long rifle.
	local length = math.clamp(0.61 - grip.Z * 0.068, 0.75, 1.11)
	local elbow = wrist + forearm * length
	local lowerHeight = length / (parts.elbow - parts.wrist)
	parts.lower.Size = Vector3.new(0.495, lowerHeight, 0.495)
	parts.lowerWrist.Position = Vector3.new(0, lowerHeight * parts.wrist, 0)
	parts.lowerElbow.Position = Vector3.new(0, lowerHeight * parts.elbow, 0)
	parts.lower.CFrame = camera * CFrame.new(wrist - forearm * (lowerHeight * parts.wrist)) * axes(forearm)
	local rise = Vector3.new(side * 0.137, -0.891, 0.692).Unit
	local fov = if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView else 65
	local slope = math.tan(math.rad(fov * 0.5))
	local reach = math.max(1.03, (elbow.Y - elbow.Z * slope + 0.48) / (slope * rise.Z - rise.Y))
	-- Derive the size from the elbow socket so the original mesh pivot stays
	-- on the forearm joint as the offscreen shoulder moves.
	local height = reach / (0.5 - parts.upperEnd)
	local pivot = parts.upperEnd * height
	parts.upper.Size = Vector3.new(0.514, height, 0.514)
	parts.upperElbow.Position = Vector3.new(0, pivot, 0)
	parts.upper.CFrame = camera * CFrame.new(elbow - rise * pivot) * axes(rise)
end
return Arms
