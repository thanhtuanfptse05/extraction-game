--!strict
-- Logic thuần của trạng thái xấu (Bản thiết kế hợp nhất mục 11 phần 3; D-021, D-033, D-043, D-069;
-- phiếu docs/demos/GD1.4-trang-thai-xau.md). Test bằng Lune. Dùng chung cho người chơi, lính và quái.
--   * Ba trạng thái của tầng game: chảy máu, gãy xương, chấn thương ba mức (choáng, đau, vết thương nặng).
--   * Chỉ đòn xuyên giáp, hoặc trúng người không giáp, mới có tỉ lệ gây trạng thái. Mỗi đặc tính bốc thăm riêng.
--   * Đòn quyết định mức chấn thương theo sát thương sau giáp; trúng thêm không leo mức.
--   * Chảy máu không tự hết. Choáng tự hết sau một lúc. Đau và vết thương nặng còn tới khi chữa.
--   * Món rẻ chữa một trạng thái, món đắt chữa hết. Ở căn cứ hậu quả tạm dừng. Chết thì xóa hết.
-- Các kiểu dưới đây cùng hình với Contracts/Types của hợp đồng GĐ1.0 (StatusId, StatusTrait, StatusEntry), khai
-- báo lại tại đây để logic thuần không phụ thuộc thứ tự merge; hai bên dùng lẫn được.

-- Trạng thái đang mang: "bleeding" | "fracture" | "stun" | "pain" | "heavy_wound" (chuỗi vì map có thể thêm
-- trạng thái riêng; tầng game chỉ biết năm trạng thái này, id lạ thì bỏ qua). Thứ tự ORDER là thứ tự trên HUD.
export type StatusId = string

-- Đặc tính gây trạng thái của một vũ khí hay một loại quái: tỉ lệ 0..1 cho mỗi đòn xuyên.
-- status: "bleeding" | "fracture" là trạng thái thẳng; "trauma" là chấn thương, mức do đòn quyết định.
export type Trait = { status: string, chance: number }

-- Một đòn trúng, rút gọn từ HitInfo của CombatService.
export type Hit = {
	penetrated: boolean, -- xuyên giáp, hoặc trúng chỗ không có giáp
	damage: number, -- sát thương sau giáp (đã tính trúng đầu, cự ly)
	traits: { Trait }?,
}

export type State = {
	bleeding: boolean,
	fracture: boolean,
	stunLeft: number, -- giây còn choáng; 0 là không choáng
	pain: boolean,
	heavyWound: boolean,
}

export type Config = {
	bleedPerSecond: number,
	traumaPainAt: number,
	traumaHeavyAt: number,
	stunDuration: number,
	stunSpreadMul: number,
	painStaminaMul: number,
	fractureSpeedMul: number,
	heavyWoundMaxHealthCut: number,
	chanceTestMul: number,
}

-- Hậu quả đang chạy. Ở căn cứ (active = false) mọi thứ về trung tính.
export type Effects = {
	bleedPerSecond: number,
	speedMul: number,
	staminaMul: number,
	spreadMul: number,
	canSprint: boolean,
	canRoll: boolean,
	maxHealthCut: number,
	stunned: boolean,
}

-- Một dòng khi lưu vào hồ sơ hay gửi về máy người chơi: id và số giây còn lại của trạng thái tự hết (choáng).
export type Packed = { id: StatusId, left: number? }

local ORDER: { StatusId } = { "bleeding", "fracture", "stun", "pain", "heavy_wound" }

local Status = {}

Status.ORDER = table.freeze(ORDER)

function Status.new(): State
	return { bleeding = false, fracture = false, stunLeft = 0, pain = false, heavyWound = false }
end

function Status.isStatus(value: any): boolean
	return table.find(ORDER, value) ~= nil
end

function Status.has(state: State, id: StatusId): boolean
	if id == "bleeding" then
		return state.bleeding
	elseif id == "fracture" then
		return state.fracture
	elseif id == "stun" then
		return state.stunLeft > 0
	elseif id == "pain" then
		return state.pain
	elseif id == "heavy_wound" then
		return state.heavyWound
	end
	return false
end

-- Các trạng thái đang có, theo thứ tự HUD.
function Status.list(state: State): { StatusId }
	local result: { StatusId } = {}
	for _, id in ORDER do
		if Status.has(state, id) then
			table.insert(result, id)
		end
	end
	return result
end

function Status.isEmpty(state: State): boolean
	return #Status.list(state) == 0
end

-- Mức chấn thương của một đòn theo sát thương sau giáp: nhẹ choáng, vừa đau, nặng vết thương nặng.
function Status.traumaLevel(damage: number, config: Config): StatusId
	if damage >= config.traumaHeavyAt then
		return "heavy_wound"
	elseif damage >= config.traumaPainAt then
		return "pain"
	end
	return "stun"
end

-- Các trạng thái một đòn gây ra. `roll` trả số ngẫu nhiên 0..1 (truyền vào để test được).
-- Đòn bị giáp chặn, hoặc không gây sát thương, thì không gây gì.
function Status.fromHit(hit: Hit, roll: () -> number, config: Config): { StatusId }
	local result: { StatusId } = {}
	local traits = hit.traits
	if not hit.penetrated or hit.damage <= 0 or traits == nil then
		return result
	end
	for _, trait in traits do
		local chance = math.clamp(trait.chance * config.chanceTestMul, 0, 1)
		if chance <= 0 or roll() >= chance then
			continue
		end
		local id = if trait.status == "trauma" then Status.traumaLevel(hit.damage, config) else trait.status
		if Status.isStatus(id) and not table.find(result, id) then
			table.insert(result, id)
		end
	end
	return result
end

-- Bật hay tắt một trạng thái có hoặc không (mọi trạng thái trừ choáng, choáng tính bằng giây).
local function setFlag(state: State, id: StatusId, value: boolean)
	if id == "bleeding" then
		state.bleeding = value
	elseif id == "fracture" then
		state.fracture = value
	elseif id == "pain" then
		state.pain = value
	elseif id == "heavy_wound" then
		state.heavyWound = value
	end
end

local function remove(state: State, id: StatusId)
	if id == "stun" then
		state.stunLeft = 0
	else
		setFlag(state, id, false)
	end
end

-- Thêm một trạng thái. Trả về true nếu trước đó chưa có (id lạ thì bỏ qua, trả về false). Không cộng dồn; dính lại choáng thì
-- tính lại thời gian choáng từ đầu.
function Status.apply(state: State, id: StatusId, config: Config): boolean
	if not Status.isStatus(id) then
		return false
	end
	local fresh = not Status.has(state, id)
	if id == "stun" then
		state.stunLeft = math.max(state.stunLeft, config.stunDuration)
	else
		setFlag(state, id, true)
	end
	return fresh
end

-- Chữa các trạng thái trong `ids` (món rẻ: một trạng thái). Trả về những trạng thái đã thật sự chữa.
function Status.cure(state: State, ids: { StatusId }): { StatusId }
	local cured: { StatusId } = {}
	for _, id in ids do
		if Status.has(state, id) then
			remove(state, id)
			table.insert(cured, id)
		end
	end
	return cured
end

-- Món đắt: chữa mọi trạng thái trong một lần dùng.
function Status.cureAll(state: State): { StatusId }
	return Status.cure(state, ORDER)
end

-- Phần `use` của món y tế mà logic này đọc (cùng hình với Types.ItemUse).
export type MedUse = { health: number?, cureAll: boolean?, cures: { StatusId }? }

-- Món y tế có dùng được không (cách hiểu 11 của phiếu GĐ1.4): món hồi máu hay chữa hết thì luôn được; món chỉ
-- chữa trạng thái mà người dùng không có trạng thái nào trong đó thì không, để khỏi phí món. Dùng ở cả trận và
-- căn cứ (GĐ2.1: ở căn cứ trạng thái tạm dừng nhưng vẫn chữa được). `state` nil: chưa biết trạng thái.
function Status.medUseful(state: State?, use: MedUse?): boolean
	if use == nil or (use.health or 0) > 0 or use.cureAll then
		return true
	end
	local cures = use.cures
	if cures == nil then
		return true
	end
	if state == nil then
		return false
	end
	for _, id in cures do
		if Status.has(state, id) then
			return true
		end
	end
	return false
end

-- Dùng xong món y tế: chữa theo `use`. Trả về các trạng thái đã chữa.
function Status.applyMed(state: State, use: MedUse?): { StatusId }
	if use == nil then
		return {}
	elseif use.cureAll then
		return Status.cureAll(state)
	elseif use.cures then
		return Status.cure(state, use.cures)
	end
	return {}
end

-- Chết thì xóa hết (D-043, D-069).
function Status.clear(state: State)
	for _, id in ORDER do
		remove(state, id)
	end
end

-- Một nhịp thời gian. Trả về số máu mất trong nhịp này vì chảy máu.
-- `active` = false khi ở căn cứ: không mất máu, choáng dừng đếm (D-021, D-033).
function Status.step(state: State, dt: number, active: boolean, config: Config): number
	if not active then
		return 0
	end
	if state.stunLeft > 0 then
		state.stunLeft = math.max(0, state.stunLeft - dt)
	end
	if state.bleeding then
		return config.bleedPerSecond * dt
	end
	return 0
end

-- Hậu quả của các trạng thái đang có. Ở căn cứ mọi hậu quả tạm dừng.
function Status.effects(state: State, active: boolean, config: Config): Effects
	local effects: Effects = {
		bleedPerSecond = 0,
		speedMul = 1,
		staminaMul = 1,
		spreadMul = 1,
		canSprint = true,
		canRoll = true,
		maxHealthCut = 0,
		stunned = false,
	}
	if not active then
		return effects
	end
	if state.bleeding then
		effects.bleedPerSecond = config.bleedPerSecond
	end
	if state.fracture then
		effects.speedMul *= config.fractureSpeedMul
		effects.canSprint = false
		effects.canRoll = false
	end
	if state.stunLeft > 0 then
		effects.stunned = true
		effects.spreadMul *= config.stunSpreadMul
	end
	if state.pain then
		effects.staminaMul *= config.painStaminaMul
	end
	if state.heavyWound then
		effects.maxHealthCut = config.heavyWoundMaxHealthCut
	end
	return effects
end

-- Máu tối đa khi có vết thương nặng. Không bao giờ dưới 1, để việc giảm máu tối đa không tự giết ai.
function Status.maxHealth(base: number, effects: Effects): number
	return math.max(1, base - effects.maxHealthCut)
end

-- Gói để lưu vào hồ sơ khi rút về căn cứ.
function Status.pack(state: State): { Packed }
	local result: { Packed } = {}
	for _, id in Status.list(state) do
		table.insert(result, { id = id, left = if id == "stun" then state.stunLeft else nil })
	end
	return result
end

-- Đọc lại từ hồ sơ. Dòng hỏng hay id lạ thì bỏ qua, không lỗi.
function Status.unpack(list: any): State
	local state = Status.new()
	if type(list) ~= "table" then
		return state
	end
	for _, entry in list do
		if type(entry) ~= "table" or not Status.isStatus(entry.id) then
			continue
		end
		local id: StatusId = entry.id
		setFlag(state, id, true) -- choáng không phải cờ, bỏ qua ở đây
		local left = entry.left
		if id == "stun" and type(left) == "number" and left > 0 and left < math.huge then
			state.stunLeft = left
		end
	end
	return state
end

return Status
