--!strict
-- Kiểm một sảnh căn cứ theo hợp đồng Contracts/BaseMarkers (docs/base-map.md): thiếu khối nào, khối nào sai loại hay
-- thiếu thuộc tính. Logic thuần, test bằng Lune. Bên gọi gom các khối có tag thành danh sách Marker:
--   * Studio và server: BaseMapService lúc bắt đầu (Shared/Systems/BaseSites.markers), ghi kết quả vào Output.
--   * File place: lune run scripts/check-base-map <file.rbxl>.

local BaseMarkers = require("../Contracts/BaseMarkers")

-- Một khối mang ít nhất một tag của hợp đồng.
export type Marker = {
	path: string, -- tên đầy đủ, để báo
	className: string,
	isPart: boolean, -- BasePart (Part, MeshPart, Model không tính)
	tags: { string },
	attributes: { [string]: any },
}

-- "error": thiếu thì một chức năng chính không chạy. "warn": chạy được, thiếu một phần phụ.
export type Problem = { level: "error" | "warn", text: string }

local BaseMapCheck = {}

local Tags = BaseMarkers.Tags
local Attr = BaseMarkers.Attributes

local function has(list: { string }, value: string): boolean
	return table.find(list, value) ~= nil
end

local function isPoint(marker: Marker): boolean
	return marker.isPart or marker.className == "Attachment"
end

-- `hasKey(key)`: khóa chuỗi có trong bảng Strings không (nil thì không kiểm khóa).
function BaseMapCheck.run(markers: { Marker }, hasKey: ((string) -> boolean)?): { Problem }
	local problems: { Problem } = {}
	local function add(level: "error" | "warn", text: string)
		table.insert(problems, { level = level, text = text })
	end
	local function nameKey(marker: Marker, required: boolean)
		local key = marker.attributes[Attr.NameKey]
		if type(key) ~= "string" or key == "" then
			if required then
				add("error", `{marker.path}: thiếu thuộc tính {Attr.NameKey} (khóa chuỗi tên)`)
			end
		elseif hasKey and not hasKey(key) then
			add("error", `{marker.path}: khóa chuỗi "{key}" không có trong bảng Strings`)
		end
	end

	local count: { [string]: number } = {}
	local spawnKinds: { [string]: number } = {}
	for _, marker in markers do
		for _, tag in marker.tags do
			count[tag] = (count[tag] or 0) + 1
		end
		local tags = marker.tags
		if has(tags, Tags.Spawn) then
			local kind = marker.attributes[Attr.SpawnKind]
			if not isPoint(marker) then
				add(
					"error",
					`{marker.path}: điểm hiện phải là BasePart hoặc Attachment (đang là {marker.className})`
				)
			elseif type(kind) ~= "string" or not has(BaseMarkers.SpawnKinds, kind) then
				add(
					"error",
					`{marker.path}: {Attr.SpawnKind} phải là một trong {table.concat(BaseMarkers.SpawnKinds, ", ")}`
				)
			else
				spawnKinds[kind] = (spawnKinds[kind] or 0) + 1
			end
		end
		if has(tags, Tags.Zone) then
			if not marker.isPart then
				add("error", `{marker.path}: khối khu phải là BasePart (đang là {marker.className})`)
			end
			local id = marker.attributes[Attr.ZoneId]
			if type(id) ~= "string" or id == "" then
				add("error", `{marker.path}: thiếu thuộc tính {Attr.ZoneId}`)
			end
			nameKey(marker, true)
		end
		if has(tags, Tags.Label) then
			if not marker.isPart then
				add("error", `{marker.path}: biển tên phải là BasePart (đang là {marker.className})`)
			end
			nameKey(marker, true)
			local kind = marker.attributes[Attr.LabelKind]
			if type(kind) ~= "string" or not has(BaseMarkers.LabelKinds, kind) then
				add(
					"error",
					`{marker.path}: {Attr.LabelKind} phải là một trong {table.concat(BaseMarkers.LabelKinds, ", ")}`
				)
			end
		end
		if has(tags, Tags.RaidGate) and marker.className ~= "ProximityPrompt" then
			add(
				"error",
				`{marker.path}: tag {Tags.RaidGate} phải đặt trên ProximityPrompt (đang là {marker.className})`
			)
		end
		for _, tag in { Tags.Elevator, Tags.StarterNpc, Tags.ShootingRange, Tags.RangeTarget } do
			if has(tags, tag) and not marker.isPart then
				add("error", `{marker.path}: tag {tag} phải đặt trên BasePart (đang là {marker.className})`)
			end
		end
		for _, tag in { Tags.LobbyExit, Tags.RoomRow } do
			if has(tags, tag) and not isPoint(marker) then
				add(
					"error",
					`{marker.path}: tag {tag} phải đặt trên BasePart hoặc Attachment (đang là {marker.className})`
				)
			end
		end
	end

	if (spawnKinds.carpark or 0) == 0 then
		add(
			"error",
			`thiếu điểm hiện ở bãi xe ({Tags.Spawn}, {Attr.SpawnKind} = "carpark"): mọi người hiện ở gốc tọa độ`
		)
	end
	if (spawnKinds.starter or 0) == 0 then
		add(
			"warn",
			`thiếu điểm hiện cho người mới ({Tags.Spawn}, {Attr.SpawnKind} = "starter"): người mới hiện ở bãi xe`
		)
	end
	if (count[Tags.RaidGate] or 0) == 0 then
		add("error", `thiếu nhắc vào trận ({Tags.RaidGate} trên ProximityPrompt): không vào trận được`)
	end
	if (count[Tags.Elevator] or 0) == 0 then
		add("error", `thiếu thang máy ({Tags.Elevator}): không lên phòng riêng được`)
	end
	if (count[Tags.StarterNpc] or 0) == 0 then
		add(
			"error",
			`thiếu NPC nhiệm vụ khởi đầu ({Tags.StarterNpc}): người mới không nhận được gói khởi đầu`
		)
	end
	if (count[Tags.ShootingRange] or 0) == 0 then
		add(
			"warn",
			`không có khu tập bắn ({Tags.ShootingRange}): ở căn cứ không rút súng được ở đâu`
		)
	elseif (count[Tags.RangeTarget] or 0) == 0 then
		add("warn", `khu tập bắn không có bia ({Tags.RangeTarget})`)
	end
	if (count[Tags.Zone] or 0) == 0 then
		add("warn", `không có khối khu ({Tags.Zone}): nhãn góc trên trái chỉ ghi "Căn cứ"`)
	end
	return problems
end

-- Số lỗi mức "error" trong kết quả.
function BaseMapCheck.errors(problems: { Problem }): number
	local n = 0
	for _, problem in problems do
		if problem.level == "error" then
			n += 1
		end
	end
	return n
end

return BaseMapCheck
