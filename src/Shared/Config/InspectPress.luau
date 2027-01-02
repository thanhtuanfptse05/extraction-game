--!strict
-- Lúc nào tay bấm vào món khi Inspect 14 món cấp 7. Mỗi mốc là { giây, 1 đang bấm | 0 đang đỡ }, lấy từ kịch bản
-- tools/models/bac7/xem/dien.js. Món không có ở đây thì hai tay chỉ đỡ. Shared/Systems/Inspect.press trộn dần giữa các mốc.
export type Keys = { { number } }
local Press: { [string]: { right: Keys?, left: Keys? } } = {
	dc30 = { right = { { 2.5, 0 }, { 2.95, 1 }, { 3.28, 1 }, { 3.7, 0 } } },
	dc31 = { left = { { 2.7, 0 }, { 3, 1 }, { 3.3, 1 }, { 3.7, 0 } } },
	dt30 = { right = { { 2.6, 0 }, { 2.95, 1 }, { 3.24, 1 }, { 3.6, 0 } } },
	dt31 = { right = { { 2.55, 0 }, { 2.9, 1 }, { 3.16, 1 }, { 3.5, 0 } } },
	gd29 = { right = { { 2.65, 0 }, { 3, 1 }, { 3.3, 1 }, { 3.7, 0 } } },
	nl25 = {
		right = {
			{ 2.5, 0 },
			{ 2.95, 1 },
			{ 3.4, 1 },
			{ 3.75, 0 },
			{ 7.4, 0 },
			{ 7.65, 1 },
			{ 7.85, 1 },
			{ 8.4, 0 },
		},
	},
	tb24 = {
		right = {
			{ 2.6, 0 },
			{ 2.95, 1 },
			{ 3.7, 1 },
			{ 3.95, 0 },
			{ 4.38, 0 },
			{ 4.7, 1 },
			{ 5.58, 1 },
			{ 5.85, 0 },
		},
	},
	tb25 = { right = { { 2.5, 0 }, { 2.95, 1 }, { 3.26, 1 }, { 3.6, 0 } } },
	yt27 = { right = { { 2.5, 0 }, { 2.75, 1 }, { 3.26, 1 }, { 3.6, 0 } } },
	yt28 = { right = { { 2.5, 0 }, { 2.95, 1 }, { 3.36, 1 }, { 3.5, 0 } } },
}
return Press
