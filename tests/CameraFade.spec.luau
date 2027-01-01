--!strict
local Fade = require("../src/Shared/Util/CameraFade")
local Cam = require("../src/Shared/Config/Movement").camera

return function(t)
	t.test("góc chơi mặc định hiện đủ, tường ép tới vai thì ẩn cả thân", function()
		t.eq(Fade.amount(Cam.distance, false), 0)
		t.eq(Fade.amount(Cam.fadeBelow, false), 0)
		t.eq(Fade.amount(Cam.hideBelow, false), 1)
		t.eq(Fade.amount(0.85, false), 1)
		t.eq(Fade.amount(0, false), 1)
	end)
	t.test("độ ẩn liên tục trên khoảng chuyển và giảm khi ra khỏi tường", function()
		t.ok(Cam.hideBelow < Cam.fadeBelow and Cam.fadeBelow < Cam.distance)
		local previous = 1
		for i = 1, 100 do
			local distance = Cam.hideBelow + i * (Cam.fadeBelow - Cam.hideBelow) / 100
			local amount = Fade.amount(distance, false)
			t.ok(amount < previous and amount >= 0)
			previous = amount
		end
	end)
	t.test("đang ngắm ở mắt luôn ẩn thân kể cả khi rời vật cản", function()
		for _, distance in { 0, 0.85, 1.5, Cam.distance } do
			t.eq(Fade.amount(distance, true), 1)
		end
	end)
end
