--!strict
-- Các nhãn chỉ dùng trong menu Dev.
local strings: { [string]: { en: string, vi: string, context: string? } } = {
	["dev.title"] = { en = "Dev menu", vi = "Menu dev" },
	["dev.items"] = { en = "Items", vi = "Đồ vật" },
	["dev.economy"] = { en = "Economy", vi = "Kinh tế" },
	["dev.guns"] = { en = "Guns", vi = "Súng" },
	["dev.attachment_stats_only"] = {
		en = "{name} · Stats only",
		vi = "{name} · Chỉ đổi chỉ số",
	},
	["dev.search"] = { en = "Search by name or ID", vi = "Tìm tên hoặc mã" },
	["dev.group.all"] = { en = "All", vi = "Tất cả" },
	["dev.group.loot"] = { en = "Collectibles", vi = "Sưu tầm" },
	["dev.group.material"] = { en = "Materials", vi = "Vật liệu" },
	["dev.group.cash"] = { en = "Cash", vi = "Tiền" },
	["dev.no_items"] = { en = "No matching items", vi = "Không tìm thấy món phù hợp" },
	["dev.item_info"] = { en = "{code} · Rank {rank} · {weight} kg", vi = "{code} · Bậc {rank} · {weight} kg" },
	["dev.take"] = { en = "Add to backpack", vi = "Lấy vào balo" },
	["dev.drop"] = { en = "Drop on ground", vi = "Thả ra đất" },
	["dev.value"] = { en = "Item value", vi = "Giá trị món" },
	["dev.price_tab"] = { en = "Price", vi = "Giá" },
	["dev.stats_tab"] = { en = "Stats", vi = "Chỉ số" },
	["dev.recipe_tab"] = { en = "Craft and salvage", vi = "Chế và tháo" },
	["dev.weight"] = { en = "Weight (kg)", vi = "Cân nặng (kg)" },
	["dev.no_recipe"] = { en = "No recipe", vi = "Chưa có công thức chế" },
	["dev.no_salvage"] = { en = "No salvage materials", vi = "Không có vật liệu tháo ra" },
	["dev.recipe"] = { en = "Craft from {parts}", vi = "Chế từ {parts}" },
	["dev.salvage"] = { en = "Salvage into {parts}", vi = "Tháo ra {parts}" },
	["dev.npc_multiplier"] = { en = "NPC markup", vi = "Hệ số giá NPC bán" },
	["dev.leaks"] = {
		en = "Price loops in the demo recipes: {count}",
		vi = "Số món hở giá theo công thức thử: {count}",
	},
	["dev.collectible_chance"] = { en = "Collectible chance (%)", vi = "Tỷ lệ đồ sưu tầm (%)" },
	["dev.cash_chance"] = {
		en = "Cash among other rolls (%)",
		vi = "Tỷ lệ tiền trong các lượt còn lại (%)",
	},
	["dev.tag_bonus"] = {
		en = "Extra matches for tagged crates (%)",
		vi = "Tỷ lệ ưu tiên loại trên thẻ (%)",
	},
	["dev.json"] = {
		en = "Paste or copy supported item and loot settings",
		vi = "Dán hoặc chép các số item và hòm được hỗ trợ",
	},
	["dev.import"] = { en = "Apply pasted settings", vi = "Áp số đã dán" },
	["dev.save"] = { en = "Save Dev settings", vi = "Lưu số Dev" },
	["dev.current"] = { en = "{count} items adjusted", vi = "Đã chỉnh {count} món" },
	["dev.ready"] = { en = "Loading Dev settings", vi = "Đang tải số Dev" },
	["dev.result.ok"] = { en = "Done", vi = "Đã áp dụng" },
	["dev.result.saved"] = { en = "Dev settings saved", vi = "Đã lưu số Dev" },
	["dev.result.invalid"] = {
		en = "Check the values and supported fields",
		vi = "Kiểm tra giá trị và các trường được hỗ trợ",
	},
	["dev.result.unavailable"] = {
		en = "Action unavailable. Check the place or backpack space.",
		vi = "Chưa thực hiện được. Kiểm tra khu đang chơi hoặc chỗ trống trong balo.",
	},
	["dev.studio"] = { en = "Session settings", vi = "Bộ số dùng trong phiên" },
}

return strings
