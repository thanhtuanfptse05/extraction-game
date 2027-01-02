--!strict
-- Điều khiển cảm ứng trên điện thoại (GĐ2.9, D-097; bản vẽ GĐ1.6-9b, 9c, 9d đã duyệt 22/12).
-- Vị trí lấy từ nguồn bản vẽ (docs/design/GD1/nguon/ban-9-hud-hai-ben.html, hàm phone2), màn 844 × 390, đổi
-- sang khoảng cách tới mép vùng an toàn (đường kẻ an toàn của bản vẽ: trái 47, phải 47, trên 44, dưới 21; ở
-- Roblox là ScreenInsets CoreUISafeInsets). Số ghi TẠM là thông số chưa có luật, chỉnh khi thử.
-- Logic thuần (không dùng game hay script) để test được bằng Lune.

export type Corner = "topLeft" | "topRight" | "bottomLeft" | "bottomRight"
export type Spot = { size: number, corner: Corner, x: number, y: number } -- x, y: từ mép gần nhất tới mép nút

local Touch = {}

-- Co giãn: chiều cao màn bản vẽ là 390. Máy tính bảng to hơn thì nút to theo, có trần.
Touch.designHeight = 390
Touch.scaleMin = 0.9 -- TẠM: không nhỏ hơn để nút nhỏ nhất (44) vẫn đủ cho ngón tay
Touch.scaleMax = 1.5 -- TẠM

-- Chia đáy màn với cụm giữa đáy (UI/Dock), Shared/View/TouchLayout. `dockBand`: chiều cao dải trạng thái và thanh vũ khí
-- trên điện thoại (điểm ảnh ở tỉ lệ 1, đo bản vẽ 9b khoảng 103, chừa thêm), `dockGap`: khe tới nút gần nhất.
Touch.dockBand = 110 -- TẠM
Touch.dockGap = 6 -- TẠM

Touch.spots = {
	stick = { size = 120, corner = "bottomLeft", x = 23, y = 10 },
	sprintLock = { size = 44, corner = "bottomLeft", x = 61, y = 142 },
	fire = { size = 84, corner = "bottomRight", x = 14, y = 22 },
	-- Bản vẽ: ngắm x = 96, thay đạn x = 101, dùng nhanh x = 165, tương tác y = 135. Vùng chạm là hình vuông bọc nút
	-- tròn (chạy thử demo 22/12: hộp bắn, ngắm, lăn chạm nhau), nên dời để mọi hộp cách nhau ít nhất 4 điểm ảnh cả
	-- khi co tới scaleMin (khe 5 ở tỉ lệ 1).
	aim = { size = 56, corner = "bottomRight", x = 103, y = 75 },
	reload = { size = 56, corner = "bottomRight", x = 103, y = 9 },
	roll = { size = 56, corner = "bottomRight", x = 42, y = 113 },
	quick = { size = 56, corner = "bottomRight", x = 164, y = 71 },
	crouch = { size = 56, corner = "bottomRight", x = 164, y = 9 }, -- bản vẽ NG-1 (docs/design/GD3-ngoi, duyệt 23/12)
	inspect = { size = 50, corner = "bottomRight", x = 107, y = 136 }, -- CX-073
	interact = { size = 60, corner = "bottomRight", x = 164, y = 136 },
	bag = { size = 46, corner = "topLeft", x = 10, y = 9 },
	-- Bản vẽ: x = 96 (vành pin cách bản đồ nhỏ 0,5). Bản đồ nhỏ không co theo cụm nút, nên trên màn thấp vành đèn
	-- chạm bản đồ (chạy thử lần 5, 780 x 360): lùi trái để vành cách bản đồ ít nhất 4 điểm ảnh cả ở scaleMin.
	light = { size = 44, corner = "topRight", x = 110, y = 8 },
} :: { [string]: Spot }

-- Vành ngoài của balo (trọng lượng) và đèn (pin): đường kính vành theo bản vẽ.
Touch.ring = { bag = 60, light = 58, thickness = 5 }

-- Cần di chuyển (bản vẽ 9b số 1, 2).
Touch.stick = {
	knob = 56, -- đường kính núm
	deadZone = 0.12, -- TẠM: phần bán kính coi như đứng yên
	-- Khóa chạy: ngón đẩy núm lên quá mép cần thêm `lockEnter` × bán kính, trong dải ngang `lockWidth` × bán kính.
	lockEnter = 0.2, -- TẠM
	lockWidth = 0.75, -- TẠM
	-- Đang khóa chạy: còn chạy khi phần hướng lên của cần từ `lockKeep` trở lên; kéo về thấp hơn thì thôi chạy.
	lockKeep = 0.5, -- TẠM
}

-- Vuốt nửa phải màn để xoay camera.
Touch.camera = {
	degPerPixel = 0.3, -- TẠM: độ xoay cho mỗi điểm ảnh vuốt (đã chia cho tỉ lệ co giãn)
}

-- Hỗ trợ ngắm nhẹ (bản vẽ 9b số 4: "khi ngắm có hỗ trợ ngắm nhẹ, thông số tạm, chỉ PvE").
Touch.aimAssist = {
	radius = 70, -- TẠM: điểm ảnh quanh tâm ngắm (ở tỉ lệ 1) mà địch lọt vào thì kéo nhẹ
	rate = 2.5, -- TẠM: mỗi giây kéo được bấy nhiêu phần khoảng lệch (2.5 nghĩa là khoảng 0.4 giây thì gần trúng)
	range = 120, -- TẠM: stud, xa hơn thì không kéo
}

-- Giữ và kéo (nút thay đạn mở quạt chọn cấp đạn, nút dùng nhanh mở bảng các ngăn).
Touch.hold = {
	seconds = 0.3, -- TẠM: giữ lâu hơn chừng này thì mở bảng
	dragPixels = 14, -- TẠM: hoặc kéo ngón xa hơn chừng này
	pickRadius = 34, -- TẠM: thả ngón cách tâm ô bấy nhiêu điểm ảnh thì chọn ô đó
}

-- Quạt chọn cấp đạn quanh nút thay đạn: ô cấp đạn xếp theo cung phía trên bên trái nút.
Touch.reloadFan = { cell = 46, radius = 86, fromDeg = 100, toDeg = 190 } -- góc: 0 là sang phải, 90 là lên trên

-- Bảng các ngăn dùng nhanh khi giữ nút (bản vẽ 9b, khung dưới bên phải): 4 cột, ô 46, cách 5, đệm 8.
-- Nằm trên nút: mép trái bảng lệch `dx` so với mép trái nút, đáy bảng cao hơn đỉnh nút `dy`.
Touch.quickPanel = { columns = 4, cell = 46, gap = 5, padding = 8, dx = -126, dy = 30 }

-- Nút dùng nhanh: chọn "món đang cần nhất" trong các ngăn (TẠM, chưa có luật; luồng điều phối GĐ2 giao 22/12).
-- Thứ tự xét: trạng thái xấu có món chữa trong ngăn; máu dưới `lowHealth`; khát dưới `lowThirst`; đói dưới
-- `lowHunger`. Bốn trường hợp này nút có viền đỏ và chữ việc sẽ làm. Không có thì: món hồi máu đầu tiên, rồi
-- món đầu tiên trong ngăn, không viền đỏ, không chữ.
Touch.quickPick = {
	lowHealth = 0.5, -- TẠM: phần máu
	lowThirst = 0.25, -- TẠM: phần thanh khát
	lowHunger = 0.25, -- TẠM: phần thanh đói
}

-- Ảnh icon nút: assets/export/icons/ui_touch_*.png (vẽ lại từ các hình t-* trong docs/design/GD1/nguon/sprites.js,
-- 256 x 256, trắng trên nền trong), tải lên bằng tools/models/tai_len.py.
-- Tải lên 23/12 (Approved, quyền Use cho game Dev; mã ghi trong assets/export/tai_len.json). Để nil thì nút hiện ký tự tạm.
Touch.icons = {
	fire = "rbxassetid://98305026863303" :: string?,
	aim = "rbxassetid://135991724531121" :: string?,
	reload = "rbxassetid://75179962989170" :: string?,
	roll = "rbxassetid://71268224783751" :: string?,
	crouch = "rbxassetid://87194228169707" :: string?,
	run = "rbxassetid://139931679155847" :: string?,
	hand = "rbxassetid://80870644788789" :: string?,
	bag = "rbxassetid://128271643339033" :: string?,
	bulb = "rbxassetid://70532318436441" :: string?,
}

return table.freeze(Touch)
