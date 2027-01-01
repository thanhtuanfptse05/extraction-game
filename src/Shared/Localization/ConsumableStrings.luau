--!strict
-- Chuỗi dịch cho cơ chế đồ cứu thương độ bền & ống tăng sức (D-112, CX-027).

local ConsumableStrings: { [string]: { en: string, vi: string, context: string? } } = {
	["consumable.no_stim_in_base"] = {
		en = "Boosters can only be used inside a raid.",
		vi = "Ống tăng sức chỉ dùng được trong trận.",
		context = "Báo ngắn khi người chơi bấm dùng ống tăng sức TS1–TS9 ở căn cứ (D-112 T14)",
	},
}

return ConsumableStrings
