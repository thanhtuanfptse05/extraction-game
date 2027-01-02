--!strict
-- Logic thuần của đèn pin cầm tay và mũ có đèn (Bản thiết kế hợp nhất mục 9 "Nguồn sáng", mục 11 phần 2;
-- D-014, D-020, D-057, D-083; phiếu docs/demos/GD1.5-phan-con-lai.md). Test bằng Lune.
--   * Đèn là vật phẩm có độ bền; chỉ hao khi đang bật. Hết độ bền thì tắt và không bật lại được.
--   * Bật đèn thì vùng nhìn rõ phía trước xa hơn khi trời tối.
--   * Bật đèn làm lộ vị trí: trời càng tối, kẻ địch thấy người bật đèn từ càng xa.

-- Chùm sáng và tốc độ hao của từng món đèn nằm trong dữ liệu vật phẩm (ItemDef.light của hợp đồng GĐ1.0:
-- range, brightness, angle, drain). Ở đây chỉ có luật dùng chung.

local Types = require("../Contracts/Types")

-- Chỗ đặt chùm sáng: x ngang (dương là bên phải), y cao, z (âm là phía trước), stud; chúc xuống `tilt` độ.
export type Mount = { x: number, y: number, z: number, tilt: number }

export type Config = {
	drainTestMul: number,
	revealRangeMul: number, -- trời tối hẳn: kẻ địch thấy người bật đèn xa gấp chừng này
	tick: number, -- giây giữa hai lần trừ độ bền (server)
	syncSteps: number, -- gửi túi đồ cho máy người chơi mỗi khi độ bền qua một nấc (20 nấc = mỗi 5%)
	lowFraction: number, -- dưới mức này thanh độ bền đổi cam (bản vẽ GĐ1.6 bản 3b mục 4)
	hand: Mount, -- đèn pin trên tay, tính từ HumanoidRootPart
	head: Mount, -- mũ có đèn, tính từ Head
	-- Icon của chỉ báo đèn: ký tự emoji tạm (không phải chữ cần dịch) tới khi ảnh icon theo bản vẽ được tải lên.
	icons: { hand: Icon, head: Icon },
}

export type Icon = { glyph: string, asset: string? }

-- Món đèn đang dùng được của một người: đèn pin đang cầm (`where` = "hand"), không thì mũ có đèn ở ô đội đầu
-- ("head").
export type Source = {
	stack: Types.Stack,
	def: Types.ItemDef,
	light: Types.LightSpec,
	where: "hand" | "head",
}

export type Level = "ok" | "low" | "empty"

local Light = {}

local function findByUid(inv: Types.Inventory, uid: string): Types.Stack?
	for _, stack in inv.equipment do
		if stack.uid == uid then
			return stack
		end
	end
	for _, stack in inv.cells do
		if stack.uid == uid then
			return stack
		end
	end
	for _, stack in inv.quick do
		if stack.uid == uid then
			return stack
		end
	end
	for _, stack in inv.safe do
		if stack.uid == uid then
			return stack
		end
	end
	return nil
end

-- Đèn mà phím đèn bật tắt lúc này (phiếu GĐ1.5 mục 3): đang cầm đèn pin (`held` = "light", `heldItem` là uid, theo
-- thuộc tính Held, HeldItem của hợp đồng) thì là đèn pin đó; không thì mũ có đèn ở ô đội đầu; nil khi không có.
function Light.activeSource(inv: Types.Inventory?, held: any, heldItem: any, defs: { [string]: Types.ItemDef }): Source?
	if inv == nil then
		return nil
	end
	if held == "light" and type(heldItem) == "string" and heldItem ~= "" then
		local stack = findByUid(inv, heldItem)
		local def = if stack then defs[stack.id] else nil
		if stack and def and def.kind == "light" and def.light then
			return { stack = stack, def = def, light = def.light, where = "hand" }
		end
	end
	local head = inv.equipment.head
	local def = if head then defs[head.id] else nil
	if head and def and def.light then
		return { stack = head, def = def, light = def.light, where = "head" }
	end
	return nil
end

-- Chọn món đèn để lấy ra khi dùng món `id` mà không chỉ rõ món nào (nút Dùng của màn túi đồ): món còn độ bền
-- trước, không có thì món nào cũng được; cùng loại thì ô balo số nhỏ trước, rồi tới ngăn dùng nhanh (thứ tự của
-- Inventory.carried). Ô an toàn không chứa được đèn (D-020). nil khi túi không có món đó.
function Light.pickToHold(inv: Types.Inventory, id: string): Types.Stack?
	local ordered: { Types.Stack } = {}
	for _, list in { inv.cells, inv.quick } do
		local keys: { number } = {}
		for index, stack in list do
			if stack.id == id then
				table.insert(keys, index)
			end
		end
		table.sort(keys)
		for _, index in keys do
			table.insert(ordered, list[index])
		end
	end
	for _, stack in ordered do
		if Light.canTurnOn(stack.durability) then
			return stack
		end
	end
	return ordered[1]
end

-- Còn độ bền thì bật được.
function Light.canTurnOn(durability: number?): boolean
	return durability ~= nil and durability > 0
end

-- Một nhịp khi đèn đang bật; `rate` là độ bền mất mỗi giây của món (ItemDef.light.drain).
-- Trả về độ bền mới và việc đèn vừa hết độ bền trong nhịp này.
function Light.drain(durability: number, dt: number, rate: number, config: Config): (number, boolean)
	if durability <= 0 then
		return 0, false
	end
	local after = math.max(0, durability - rate * config.drainTestMul * dt)
	return after, after <= 0
end

-- Phần độ bền còn lại, 0..1, cho chỉ báo đèn trên HUD.
function Light.fraction(durability: number?, max: number?): number
	if durability == nil or max == nil or max <= 0 then
		return 0
	end
	return math.clamp(durability / max, 0, 1)
end

-- Nấc độ bền để biết khi nào gửi lại túi đồ cho máy người chơi: đổi nấc thì gửi.
function Light.step(durability: number?, max: number?, steps: number): number
	return math.ceil(Light.fraction(durability, max) * steps - 1e-9)
end

-- Màu thanh độ bền trên HUD: vàng, cam khi dưới `low`, đỏ khi hết.
function Light.level(fraction: number, low: number): Level
	if fraction <= 0 then
		return "empty"
	elseif fraction < low then
		return "low"
	end
	return "ok"
end

-- Tầm vùng nhìn rõ phía trước của người chơi: đèn bật thì không ngắn hơn tầm của chùm đèn (stud).
function Light.coneRange(current: number, lightOn: boolean, beamRange: number): number
	if lightOn then
		return math.max(current, beamRange)
	end
	return current
end

-- Tầm kẻ địch thấy một người: người đó bật đèn thì xa hơn, ban ngày không đổi, tối hẳn thì gấp revealRangeMul.
function Light.detectRange(range: number, targetLightOn: boolean, darkness: number, config: Config): number
	if not targetLightOn then
		return range
	end
	local t = math.clamp(darkness, 0, 1)
	return range * (1 + (config.revealRangeMul - 1) * t)
end

return Light
