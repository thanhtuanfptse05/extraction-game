--!strict
-- Hồ sơ người chơi: cấu trúc, số phiên bản, nâng cấp, cờ "đang trong trận" (phiếu G2.1),
-- bản 2 có đồ trên người, rương kho, phòng, tiền, nhiệm vụ, kinh nghiệm (phiếu GĐ0.4), bản 3 ngăn dùng
-- nhanh chứa đồ thật (hợp đồng v5, D-084).
-- Logic thuần, không đụng engine, test bằng tests/Profile.spec.luau. Cách dùng: docs/data.md.
--
-- Đổi cấu trúc hồ sơ:
--   1. Tăng Profile.VERSION.
--   2. Thêm một bước vào STEPS: STEPS[n] nâng hồ sơ từ bản n lên bản n + 1.
--   3. Sửa template() cho đúng bản mới, thêm test cho bước nâng cấp.
-- Không bao giờ xóa bước cũ: hồ sơ của người lâu không chơi vẫn phải lên được bản mới.

local InventoryConfig = require("../Config/Inventory")
local Types = require("../Contracts/Types")
local Grid = require("./Grid")
local Inventory = require("./Inventory")
local Raid = require("./Raid")

type Stack = Types.Stack

local Profile = {}

Profile.VERSION = 4

export type Stats = {
	extracted: number, -- TẠM (phiếu G2.1): số trận đã rút, để kiểm phần lưu
	died: number, -- TẠM: số lần chết, tính cả thoát giữa trận
}

-- Túi đồ dạng lưu được. DataStore lưu JSON: bảng thưa khóa số (ô 1, ô 5) không giữ đúng được,
-- nên mọi ô đổi khóa sang chuỗi ("1", "5"). Mỗi món giữ nguyên bản ghi (uid, id, số lượng, độ bền...).
export type PackedInventory = {
	equipment: { [string]: Stack },
	cells: { [string]: Stack },
	safe: { [string]: Stack },
	quick: { [string]: Stack }, -- ngăn dùng nhanh (bản 3; bản 2 ghi id món của phím tắt)
}

-- Một rương kho trong phòng riêng (D-012, D-018). `kind`: id loại rương (dữ liệu ở GĐ2).
export type Chest = {
	kind: string,
	cells: { [string]: Stack },
}

-- Một thứ đặt trên lưới phòng: rương, bàn, giường... (D-018). Vị trí theo ô lưới, xoay theo 90 độ.
export type RoomObject = {
	uid: string,
	kind: string,
	x: number,
	y: number,
	turn: number,
}

export type Room = {
	level: number, -- bậc nâng cấp phòng (D-018); số ô của từng bậc là việc của GĐ2.2
	objects: { RoomObject },
	stations: { [string]: { level: number, mission: { [string]: boolean }? } }?,
	bedLevel: number?, -- GĐ4.5 (CX-021): cấp giường hồi máu (1..3, mặc định 1)
}

-- Kinh nghiệm và cấp độ (D-017). Nội dung cây kỹ năng để sau; `skills` là điểm đã cộng theo nút.
export type Progress = {
	xp: number,
	level: number,
	skillPoints: number,
	skills: { [string]: number },
}

-- Nhiệm vụ (D-016, GĐ4.2): đang làm (đếm theo từng mục tiêu), đã xong, quan hệ NPC, chu kỳ lặp và ghim HUD.
export type QuestState = {
	counts: { [string]: number },
	acceptedAt: number?,
	period: string?,
}
export type RepeatableRecord = {
	lastPeriod: string,
}
export type Quests = {
	active: { [string]: QuestState },
	done: { [string]: boolean },
	standing: { [string]: number }?,
	repeatables: { [string]: RepeatableRecord }?,
	pinned: string?,
	unlocks: { [string]: boolean }?,
}

-- CX-049 · Quyền nhận quà một lần.
export type Starter = { claim: boolean }

export type ReliefHistory = {
	raids: number,
	wins: number,
	recent: { { id: string, score: number, profit: number } },
	pending: string?,
	sentAt: number?,
	sentRaid: number?,
}
export type Data = {
	relief: ReliefHistory?,
	version: number,
	-- D-010: thoát giữa trận tính là chết. Bật khi vào trận, tắt khi rút hoặc chết.
	-- Còn bật lúc vào game nghĩa là lần trước đã thoát giữa trận.
	inRaid: boolean,
	stats: Stats,
	-- Bản 2 (GĐ0.4)
	body: PackedInventory?, -- đồ trên người, gồm ô an toàn (D-012). nil: chưa từng có đồ
	money: number, -- một loại tiền, là một con số trong tài khoản (D-015)
	chests: { [string]: Chest }, -- rương kho theo uid của rương
	room: Room,
	pendingTrade: { Stack }?, -- CX-022: khay chưa chốt, hoàn khi mở lại hồ sơ
	pendingSale: { Stack }?, -- GĐ4.1: trả lại khi nạp hồ sơ sau gián đoạn
	blueprints: { [string]: boolean }?, -- D-018, CX-028: công thức đã học vĩnh viễn từ Bản vẽ
	pvpRefunds: { [string]: number }?,
	mailbox: { Stack }, -- hòm nhận đồ: nơi game gửi đồ cho người chơi (D-018, D-064)
	progress: Progress,
	quests: Quests,
	starter: Starter,
	-- Món đọc lại không được (id không còn trong Data, ô sai). Giữ nguyên để sửa bằng bước nâng cấp,
	-- không bao giờ tự xóa.
	orphans: { Stack },
	-- GĐ1.0 (trường tùy chọn, không tăng bản): trạng thái xấu mang theo người khi rút về (D-033).
	-- StatusService ghi khi rút, xóa khi chết, đọc khi vào trận. nil: không có trạng thái nào.
	statuses: { Types.StatusEntry }?,
	-- Hợp đồng GĐ2.0 (trường tùy chọn, không tăng bản).
	-- Máu, đói, khát mang theo người giữa căn cứ và trận (D-011, D-037). nil: đầy cả ba.
	vitals: Types.Vitals?,
	-- Lần hiện tới ở căn cứ là ở đâu. "carpark": bãi xe (place trận đặt lúc bắt đầu trận, nên rút, chết
	-- hay thoát giữa trận đều về bãi xe, D-043). nil: người đã chơi hiện trong phòng riêng (D-089).
	arrival: string?,
	-- Bộ đồ trên giá treo, theo uid của giá trong `room.objects` (D-089: giá giữ đồ thật).
	racks: { [string]: PackedInventory }?,
	-- Kết quả trận gần nhất, để báo khi hiện ra ở bãi xe (bản vẽ GĐ2.6-4b ô 3). Thoát giữa trận tính "dead".
	-- Profile.raidEnded ghi; nil: chưa đánh trận nào.
	settings: { [string]: any }?,
	lastRaid: ("extracted" | "dead")?,
}

-- Chỗ nhân vật hiện ra ở căn cứ (D-089): "starter" cạnh NPC khởi đầu (người mới), "carpark" bãi xe
-- (sau một trận), "room" trong phòng riêng (vào game lại).
export type SpawnPoint = "starter" | "carpark" | "room"

export type StoreConfig = {
	storePrefix: string,
	storeVersion: number,
	mainGameId: number,
	keyPrefix: string,
}

-- Phần thêm ở bản 2. Dùng cho hồ sơ mới và cho bước nâng cấp từ bản 1.
local function addV2(data: { [string]: any })
	data.body = nil
	data.money = 0
	data.chests = {}
	data.room = { level = 1, objects = {} }
	data.mailbox = {}
	data.progress = { xp = 0, level = 1, skillPoints = 0, skills = {} }
	data.quests = { active = {}, done = {} }
	data.starter = { claim = true }
	data.orphans = {}
end

-- Bản 3 (hợp đồng v5, D-084): ngăn dùng nhanh chứa đồ thật thay cho phím tắt ghi id món. Phím tắt cũ không
-- giữ đồ nào (đồ vẫn nằm trong balo) nên bỏ đi, không mất món nào.
local function addV3(data: { [string]: any })
	local body = data.body
	if type(body) == "table" then
		body.quick = {}
	end
end

-- Hồ sơ mới của người chơi lần đầu vào game.
function Profile.template(): Data
	local data: { [string]: any } = {
		version = Profile.VERSION,
		inRaid = false,
		stats = { extracted = 0, died = 0 },
	}
	addV2(data)
	return data :: any
end

-- Kho chính chỉ dùng khi đang chạy đúng game chính. Mọi chỗ khác (Studio, game Dev,
-- place lạ) dùng kho Dev, để thử nghiệm không bao giờ đụng dữ liệu người chơi thật.
function Profile.storeName(config: StoreConfig, gameId: number): string
	local isMain = config.mainGameId ~= 0 and gameId == config.mainGameId
	local kind = if isMain then "Main" else "Dev"
	return `{config.storePrefix}_{kind}_v{config.storeVersion}`
end

-- Có dùng kho giả trong bộ nhớ không.
--   * Server thật (ngoài Studio): không bao giờ. Place có thể lưu sẵn thuộc tính của Workspace (Team Create),
--     và dùng kho giả ở server thật là mất dữ liệu (issue 74, P0).
--   * Studio: mặc định có, vì quên đặt thuộc tính trước Play từng ghi đè hồ sơ thật của game Dev (issue 77).
--     Chỉ dùng kho thật khi Workspace có StudioUseRealData = true và không có StudioTestNoSave = true.
function Profile.useMockStore(isStudio: boolean, useRealData: any, noSave: any): boolean
	if not isStudio then
		return false
	end
	return noSave == true or useRealData ~= true
end

function Profile.key(config: StoreConfig, userId: number): string
	return `{config.keyPrefix}{userId}`
end

-- STEPS[n] nâng hồ sơ bản n lên bản n + 1.
local STEPS: { [number]: (data: { [string]: any }) -> () } = {
	-- Bản 1 (G2.1) chỉ có cờ đang trong trận và số đếm. Bản 2 thêm đồ, tiền, phòng, tiến trình.
	-- Hồ sơ bản 1 chưa từng lưu đồ: người chơi vào lại như người mới, còn một lần nhận gói khởi đầu.
	[1] = addV2,
	-- Bản 2 lên 3: bỏ phím tắt dùng nhanh cũ (id món), ngăn dùng nhanh giờ chứa đồ thật.
	[2] = addV3,
	[3] = require("./LegacyItems"),
}

-- Đưa hồ sơ vừa tải về đúng bản hiện tại.
-- Trả về (true, đã đổi gì không) hoặc (false, lý do). Hồ sơ lỗi thì KHÔNG được chơi tiếp:
-- chơi với hồ sơ sai rồi lưu đè là mất đồ.
function Profile.migrate(
	data: { [string]: any },
	steps: { [number]: (data: { [string]: any }) -> () }?
): (boolean, string | boolean)
	local list = steps or STEPS
	local target = Profile.VERSION
	local version = data.version
	if version == nil then
		-- Hồ sơ mới tạo từ template luôn có version; thiếu thì coi là bản 1.
		data.version = 1
		version = 1
	end
	if type(version) ~= "number" or version ~= math.floor(version) or version < 1 then
		return false, `version không hợp lệ: {tostring(version)}`
	end
	if version > target then
		-- Hồ sơ đã được server bản mới hơn lưu. Server cũ không được đọc và lưu đè.
		return false, `hồ sơ bản {version} mới hơn server (bản {target})`
	end
	local changed = false
	while (data.version :: number) < target do
		local from = data.version :: number
		local step = list[from]
		if step == nil then
			return false, `thiếu bước nâng cấp từ bản {from}`
		end
		step(data)
		data.version = from + 1
		changed = true
	end
	return true, changed
end

local function packSlots<T>(list: { [number]: T }): { [string]: T }
	local out: { [string]: T } = {}
	for index, value in list do
		out[tostring(index)] = value
	end
	return out
end

-- Túi đồ trong bộ nhớ -> dạng lưu vào hồ sơ. Bản sao: sửa túi đồ sau đó không đụng tới hồ sơ.
function Profile.packInventory(inv: Types.Inventory): PackedInventory
	local copy = Inventory.clone(inv)
	return {
		equipment = table.clone(copy.equipment) :: any,
		cells = packSlots(copy.cells),
		safe = packSlots(copy.safe),
		quick = packSlots(copy.quick),
	}
end

local function slotIndex(key: any): number?
	local index = tonumber(key)
	if index and index >= 1 and index == math.floor(index) then
		return index
	end
	return nil
end

-- Các ô của một rương kho trong hồ sơ (khóa chuỗi) -> bảng thưa khóa số cho lúc mở rương
-- (ContainerService.registerSource, InventoryMove với `containerCells`). Bảng trả về là bản sao từng món: giao dịch
-- bị hủy chỉ trả lại các bảng tham gia giao dịch, nên nếu dùng chung bản ghi thì hồ sơ giữ số đã đổi (nhân đôi đồ).
-- Ô có khóa sai hoặc ngoài `limit` không vào bảng mà trả về trong danh sách thứ hai,
-- để bên gọi cất vào `orphans` thay vì làm mất.
function Profile.unpackCells(cells: { [string]: Stack }, limit: number?): ({ [number]: Stack }, { Stack })
	local list: { [number]: Stack } = {}
	local orphans: { Stack } = {}
	for key, stack in cells do
		local index = slotIndex(key)
		if index and (limit == nil or index <= limit) and list[index] == nil then
			list[index] = Inventory.copyStack(stack)
		else
			table.insert(orphans, stack)
		end
	end
	return list, orphans
end

-- Ngược lại: bảng thưa khóa số -> các ô khóa chuỗi để ghi vào hồ sơ (gọi sau mỗi giao dịch đụng rương). Cũng là
-- bản sao, cùng lý do.
function Profile.packCells(list: { [number]: Stack }): { [string]: Stack }
	local out: { [string]: Stack } = {}
	for index, stack in list do
		out[tostring(index)] = Inventory.copyStack(stack)
	end
	return out
end

-- Đưa một món về đúng giới hạn hiện tại của Data (số liệu đổi sau khi món đã nằm trong hồ sơ): độ bền, điểm sửa
-- không quá mức mới; chồng quá đầy thì tách. Sửa thẳng `stack`, trả về các chồng tách ra (uid mới, giữ mác khóa).
local function fitStack(stack: Stack, def: Types.ItemDef): { Stack }
	if def.durability then
		local max = math.clamp(stack.maxDurability or def.durability, 0, def.durability)
		stack.maxDurability = max
		stack.durability = math.clamp(stack.durability or max, 0, max)
	else
		stack.durability = nil
		stack.maxDurability = nil
	end
	if stack.points ~= nil then
		stack.points = if def.repair then math.min(stack.points, def.repair.points) else nil
	end
	local extra: { Stack } = {}
	local over = stack.count - def.stack
	if over > 0 then
		stack.count = def.stack
		while over > 0 do
			local part = Inventory.newStack(def, math.min(over, def.stack))
			part.lock = stack.lock
			part.quest = stack.quest
			table.insert(extra, part)
			over -= part.count
		end
	end
	return extra
end

local function sortedKeys(list: { [number]: Stack }): { number }
	local keys: { number } = {}
	for index in list do
		table.insert(keys, index)
	end
	table.sort(keys)
	return keys
end

-- Đặt các món chưa có chỗ vào ô trống đầu tiên trong `limit` ô; hết ô thì vào `orphans`.
local function settle(
	cells: { [number]: Stack },
	limit: number,
	homeless: { Stack },
	orphans: { Stack },
	defs: { [string]: Types.ItemDef },
	cols: number,
	first: number?
)
	for _, stack in homeless do
		if not Grid.place(cells, defs, cols, limit, stack, first) then
			table.insert(orphans, stack)
		end
	end
end

-- Các ô của rương kho theo giới hạn hiện tại của Data (như Profile.fit). Món id lạ nằm yên.
-- Súng lớn chiếm 2 ô (D-178): rương lưu từ trước được xếp lại một lần; khẩu không còn chỗ vào `overflow` để bên gọi gửi
-- vào hòm nhận đồ (thiếu `overflow` thì vào `orphans`).
function Profile.fitCells(
	list: { [number]: Stack },
	limit: number,
	defs: { [string]: Types.ItemDef },
	orphans: { Stack },
	overflow: { Stack }?
)
	local homeless: { Stack } = {}
	for _, index in sortedKeys(list) do
		local stack = list[index]
		local def = defs[stack.id]
		if def then
			for _, part in fitStack(stack, def) do
				table.insert(homeless, part)
			end
		end
	end
	for _, stack in Grid.relayout(list, defs, Grid.BOX, limit) do
		table.insert(overflow or orphans, stack)
	end
	settle(list, limit, homeless, orphans, defs, Grid.BOX)
end

-- Đưa túi đồ vừa đọc từ hồ sơ về đúng giới hạn hiện tại (Data, Config/Inventory). Số ô balo, số chồng, độ bền...
-- đổi giữa hai bản game thì túi cũ thành "không hợp lệ" và mọi giao dịch của người đó bị hủy, kể cả lúc chết. Món
-- thừa chỗ sang ô balo trống, hết ô thì vào `orphans`; không món nào mất.
-- Súng lớn không còn chỗ 2 ô (D-178) vào `overflow`. `first`: ô nhỏ nhất được dùng (giá treo chỉ có ô của balo).
local function fit(
	inv: Types.Inventory,
	defs: { [string]: Types.ItemDef },
	orphans: { Stack },
	overflow: { Stack },
	homeless: { Stack }, -- món chưa có chỗ từ bước đọc (ngăn dùng nhanh thừa)
	first: number?
)
	local function fitAll(list: { [any]: Stack }, keys: { any })
		for _, key in keys do
			local stack = list[key]
			if stack then
				for _, part in fitStack(stack, defs[stack.id]) do
					table.insert(homeless, part)
				end
			end
		end
	end
	for _, slot in Inventory.EQUIP_SLOTS do
		local stack = (inv.equipment :: any)[slot]
		if stack and table.find(Inventory.slotsFor(defs[stack.id].kind), slot) == nil then
			(inv.equipment :: any)[slot] = nil
			table.insert(homeless, stack)
		end
	end
	local limit = Inventory.cellCount(inv, defs, InventoryConfig.baseCells)
	for _, index in sortedKeys(inv.safe) do
		local stack = inv.safe[index]
		if index > InventoryConfig.safeCells or not Inventory.safeAllows(defs[stack.id], stack) then
			inv.safe[index] = nil :: any
			table.insert(homeless, stack)
		end
	end
	for _, index in sortedKeys(inv.cells) do
		if index > limit then
			table.insert(homeless, inv.cells[index])
			inv.cells[index] = nil :: any
		end
	end
	-- Món rời chỗ cũng có thể quá chồng: xét cả chúng (danh sách dài thêm khi tách).
	for _, stack in table.clone(homeless) do
		for _, part in fitStack(stack, defs[stack.id]) do
			table.insert(homeless, part)
		end
	end
	fitAll(inv.equipment :: any, Inventory.EQUIP_SLOTS)
	fitAll(inv.safe, sortedKeys(inv.safe))
	fitAll(inv.cells, sortedKeys(inv.cells))
	fitAll(inv.quick, sortedKeys(inv.quick))
	for _, stack in inv.equipment do
		stack.rot = nil
	end
	for _, index in sortedKeys(inv.quick) do
		-- Ngăn dùng nhanh không còn chứa súng lớn (D-178).
		local stack = inv.quick[index]
		if Grid.big(defs[stack.id]) then
			inv.quick[index] = nil :: any
			table.insert(homeless, stack)
		end
	end
	for _, stack in Grid.relayout(inv.cells, defs, Grid.BAG, limit, first) do
		table.insert(overflow, stack)
	end
	local small: { Stack } = {}
	for _, stack in homeless do
		if not Grid.big(defs[stack.id]) then
			table.insert(small, stack)
		elseif not Grid.place(inv.cells, defs, Grid.BAG, limit, stack, first) then
			table.insert(overflow, stack)
		end
	end
	settle(inv.cells, limit, small, orphans, defs, Grid.BAG, first)
end

-- Dạng lưu -> túi đồ, đã đưa về giới hạn hiện tại (`fit`). Món đọc lại không được (id lạ, ô sai, ô bị trùng, hết
-- chỗ) không vào túi đồ mà trả về trong danh sách thứ hai, để server cất vào `orphans` thay vì làm mất.
-- Danh sách thứ ba: súng lớn không còn chỗ 2 ô (D-178), server gửi vào hòm nhận đồ. `first`: như `fit`.
function Profile.unpackInventory(
	packed: PackedInventory?,
	defs: { [string]: Types.ItemDef },
	first: number?
): (Types.Inventory, { Stack }, { Stack })
	local inv = Inventory.new()
	local orphans: { Stack } = {}
	local overflow: { Stack } = {}
	if packed == nil then
		return inv, orphans, overflow
	end
	-- Dữ liệu đọc từ kho: không tin kiểu, kiểm từng món.
	local raw: any = packed
	local equipment: { [any]: any } = raw.equipment or {}
	local cells: { [any]: any } = raw.cells or {}
	local safe: { [any]: any } = raw.safe or {}
	local quick: { [any]: any } = raw.quick or {}
	local function usable(stack: any): boolean
		return type(stack) == "table" and type(stack.id) == "string" and defs[stack.id] ~= nil
	end
	for slot, stack in equipment do
		if usable(stack) and table.find(Inventory.EQUIP_SLOTS, slot) then
			inv.equipment[slot :: any] = Inventory.copyStack(stack)
		elseif type(stack) == "table" then
			table.insert(orphans, stack)
		end
	end
	for key, stack in cells do
		local index = slotIndex(key)
		if usable(stack) and index and inv.cells[index] == nil then
			inv.cells[index] = Inventory.copyStack(stack)
		elseif type(stack) == "table" then
			table.insert(orphans, stack)
		end
	end
	for key, stack in safe do
		local index = slotIndex(key)
		if usable(stack) and index and inv.safe[index] == nil then
			inv.safe[index] = Inventory.copyStack(stack)
		elseif type(stack) == "table" then
			table.insert(orphans, stack)
		end
	end
	-- Ngăn dùng nhanh chứa đồ thật từ hợp đồng v5. Hồ sơ cũ ghi id món (phím tắt, không phải đồ): bỏ qua.
	local quickLimit = Inventory.quickCount(inv, defs)
	local excess: { Stack } = {}
	for key, stack in quick do
		local index = slotIndex(key)
		if usable(stack) and index and index <= quickLimit and inv.quick[index] == nil then
			inv.quick[index] = Inventory.copyStack(stack)
		elseif usable(stack) and index and index > quickLimit and index <= InventoryConfig.quickMax then
			table.insert(excess, Inventory.copyStack(stack))
		elseif type(stack) == "table" then
			table.insert(orphans, stack)
		end
	end
	fit(inv, defs, orphans, overflow, excess, first)
	return inv, orphans, overflow
end

-- Gọi một lần sau khi tải hồ sơ. Trả về true nếu lần trước người chơi thoát giữa trận (hay server
-- sập giữa trận): tính là chết (D-010, D-035, D-063). Đồ trên người mất theo luật chết (giữ cận chiến
-- và ô an toàn), không cấp lại quà. Trả thêm số món đã mất.
function Profile.resolveQuitInRaid(data: Data, defs: { [string]: Types.ItemDef }): (boolean, number)
	if not data.inRaid then
		return false, 0
	end
	local lost = 0
	if data.body then
		local inv, orphans, overflow = Profile.unpackInventory(data.body, defs)
		lost = Raid.loseOnDeath(inv) + #overflow -- súng trong balo không còn chỗ cũng là đồ mất khi chết
		data.body = Profile.packInventory(inv)
		for _, stack in orphans do
			table.insert(data.orphans, stack)
		end
	end
	Profile.raidEnded(data, "dead")
	return true, lost
end

function Profile.raidStarted(data: Data)
	data.inRaid = true
end

function Profile.raidEnded(data: Data, outcome: "extracted" | "dead")
	if not data.inRaid then
		return
	end
	data.inRaid = false
	data.lastRaid = outcome
	if outcome == "extracted" then
		data.stats.extracted += 1
	else
		data.stats.died += 1
	end
end

-- Người mới: chưa đánh trận nào và chưa nhận gói khởi đầu lần nào.
function Profile.isNew(data: Data): boolean
	return data.starter.claim and data.stats.extracted + data.stats.died == 0
end

-- Chỗ hiện ra ở căn cứ cho lần vào này (D-089), và xóa dấu "về bãi xe" để lần vào game sau hiện trong phòng.
function Profile.takeSpawnPoint(data: Data): SpawnPoint
	local arrival = data.arrival
	data.arrival = nil
	if Profile.isNew(data) then
		return "starter"
	elseif arrival == "carpark" then
		return "carpark"
	end
	return "room"
end

-- Bản sao máu, đói, khát đã lưu; nil nếu chưa lưu (đầy) hoặc bản ghi hỏng.
function Profile.getVitals(data: Data): Types.Vitals?
	local saved: any = data.vitals
	if
		type(saved) ~= "table"
		or type(saved.health) ~= "number"
		or type(saved.hunger) ~= "number"
		or type(saved.thirst) ~= "number"
	then
		return nil
	end
	return { health = saved.health, hunger = saved.hunger, thirst = saved.thirst }
end

-- Ghi máu, đói, khát (nil là xóa: lần đọc sau coi như đầy). Số âm hay NaN bị kẹp về 0.
function Profile.setVitals(data: Data, vitals: Types.Vitals?)
	if vitals == nil then
		data.vitals = nil
		return
	end
	local function clean(value: number): number
		return if value == value and value > 0 then value else 0
	end
	data.vitals = {
		health = clean(vitals.health),
		hunger = clean(vitals.hunger),
		thirst = clean(vitals.thirst),
	}
end

-- Dùng quyền nhận gói khởi đầu: true nếu đang bật (và tắt nó đi).
function Profile.takeStarterClaim(data: Data): boolean
	if not data.starter.claim then
		return false
	end
	data.starter.claim = false
	return true
end

return Profile
