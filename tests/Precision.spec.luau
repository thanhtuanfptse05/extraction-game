--!strict
local page = require("../src/Client/UI/Touch/PrecisionPixels")
return function(t)
	t.test("Precision has every gameplay state, stick layer and editor icon", function()
		local tiles: { [string]: { number } } = page.frames
		t.eq(tiles.cooldown[3], tiles.roll[3])
		for _, key in
			{
				"aim",
				"bag",
				"crouch",
				"fire",
				"inspect",
				"interact",
				"ping",
				"quick",
				"reload",
				"roll",
				"settings",
				"sprintLock",
			}
		do
			t.ok(tiles[key], key)
			t.eq(tiles[key .. "On"][3], tiles[key][3], key)
		end
		for _, key in { "stick", "knob", "fallback", "undo", "redo", "close", "bounds", "reset", "tune", "move" } do
			t.ok(tiles[key], key)
		end
	end)
	t.test("Precision frames have padding, stay within one image and never overlap", function()
		t.ok(page.width * page.height * 4 <= 1024 * 1024)
		local seen: { [string]: { number } } = {}
		for name, box in page.frames do
			local x, y, d = box[1], box[2], box[3]
			t.ok(x >= 2 and y >= 2 and d >= 30 and x + d <= page.width - 2 and y + d <= page.height - 2, name)
			for other, b in seen do
				t.ok(
					x + d + 4 <= b[1] or y + d + 4 <= b[2] or b[1] + b[3] + 4 <= x or b[2] + b[3] + 4 <= y,
					name .. " / " .. other
				)
			end
			seen[name] = box
		end
	end)
end
