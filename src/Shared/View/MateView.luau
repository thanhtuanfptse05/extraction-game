--!strict
-- Hiện đồng đội trong trận (bản vẽ GĐ3.1-3, D-025): thẻ đồng đội, chấm xanh lam trên bản đồ nhỏ. Logic thuần.
--   * card(state, seconds): thẻ còn sống hiện thanh máu; gục thì thẻ đỏ "Gục · 42 s"; chết hay đã rút thì thẻ xám.
--   * clamp(dx, dy, limit): chấm ra ngoài vòng bản đồ nhỏ thì bám vào mép vòng.
--   * initial(name): chữ cái trong hình đại diện tròn.

local MateView = {}

export type Tone = "alive" | "down" | "gone"

export type Card = {
	tone: Tone,
	key: string?, -- chữ thay thanh máu (nil: hiện thanh máu)
	args: { [string]: any }?,
}

-- state theo Player.MateState của hợp đồng GĐ3.0: "alive" | "down" | "dead" | "out".
function MateView.card(state: string, seconds: number?): Card
	if state == "down" then
		return { tone = "down", key = "down.mate", args = { seconds = math.max(0, math.ceil(seconds or 0)) } }
	elseif state == "dead" then
		return { tone = "gone", key = "mate.dead" }
	elseif state == "out" then
		return { tone = "gone", key = "mate.out" }
	end
	return { tone = "alive" }
end

function MateView.health(health: number, maxHealth: number): number
	if maxHealth <= 0 then
		return 0
	end
	return math.clamp(health / maxHealth, 0, 1)
end

function MateView.clamp(dx: number, dy: number, limit: number): (number, number, boolean)
	local distance = math.sqrt(dx * dx + dy * dy)
	if distance <= limit or distance == 0 then
		return dx, dy, false
	end
	return dx / distance * limit, dy / distance * limit, true
end

function MateView.initial(name: string): string
	local ok, code = pcall(utf8.codepoint, name, 1)
	if not ok or type(code) ~= "number" then
		return "?"
	end
	return string.upper(utf8.char(code))
end

return MateView
