--!strict
-- Luật thuần của đường ống máu (docs/kien-truc.md mục 3.3, phiếu GĐ0.7 đợt 3). Test: tests/Health.spec.luau.
-- Mọi lần ghi máu của một nhân vật, địch hay bia tập là một lệnh thuộc bốn loại dưới đây. Tệp này chỉ tính
-- số sẽ ghi; nơi ghi thật duy nhất là Server/Core/HealthService.
--   set     đặt máu về một số (trúng đòn, được cứu dậy, chết hẳn, đặt lại máu mang theo người, chữa ở trạm y tế)
--   heal    cộng máu, không vượt máu tối đa; nhân vật đã hết máu thì không hồi
--   setMax  đổi máu tối đa (vết thương nặng); máu đang có để engine tự hạ theo
--   reset   đặt máu tối đa và máu đầy (lúc nhân vật, địch, bia tập xuất hiện)

export type Kind = "set" | "heal" | "setMax" | "reset"

export type Command = {
	kind: Kind,
	value: number,
	reason: string, -- vì sao ghi, để log và để người nghe lọc: "damage", "bed", "revive"...
}

export type State = { health: number, max: number }

-- Số sẽ ghi; trường nil là không đụng tới.
export type Write = { health: number?, max: number? }

local Health = {}

Health.KINDS = { "set", "heal", "setMax", "reset" }

-- Lý do từ chối, nil là cho qua.
function Health.check(state: State, command: Command): string?
	local value = command.value
	if type(value) ~= "number" or value ~= value then
		return "bad_value"
	end
	if command.kind == "set" then
		return nil
	elseif command.kind == "heal" then
		if value < 0 then
			return "bad_value"
		end
		if state.health <= 0 then
			return "dead"
		end
		return nil
	elseif command.kind == "setMax" or command.kind == "reset" then
		if value <= 0 then
			return "bad_value"
		end
		return nil
	end
	return "bad_kind"
end

-- Số sẽ ghi cho một lệnh đã qua `check`.
function Health.resolve(state: State, command: Command): Write
	local value = command.value
	if command.kind == "set" then
		return { health = math.clamp(value, 0, state.max) }
	elseif command.kind == "heal" then
		return { health = math.min(state.max, state.health + value) }
	elseif command.kind == "setMax" then
		return { max = value }
	end
	return { max = value, health = value }
end

return Health
