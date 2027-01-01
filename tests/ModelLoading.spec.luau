--!strict
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Loading = require("../src/Shared/Util/ModelLoading")

return function(t)
	t.test("Model: chỉ lên lịch lại lỗi tạm thời, không đoán sai số trong asset ID", function()
		for _, msg in { "HTTP 429", "HTTP 503", "Request timed out", "Too many requests" } do
			t.ok(Loading.transient(msg), msg)
		end
		for _, msg in { "permission HTTP 403", "404 Not Found", "Asset 1294293000 is not allowed", "model not found" } do
			t.ok(not Loading.transient(msg), msg)
		end
	end)

	t.test("Model: dùng chung giới hạn, đúng thứ tự, có quãng nghỉ sau 429", function()
		local seconds = 0
		local jobs = {}
		local function defer(fn)
			table.insert(jobs, fn)
		end
		local submit = Loading.queue(2, 0.1, defer, function(n)
			seconds += n
		end, function()
			return seconds
		end)
		local order = {}
		local function job(i)
			return function()
				table.insert(order, i)
			end
		end
		for i = 1, 8 do
			submit(job(i))
		end
		table.remove(jobs, 1)()
		t.eq(#jobs, 2)
		t.eq(seconds, 0.1)
		submit(job(9), 3)
		while #jobs > 0 do
			table.remove(jobs, 1)()
		end
		t.eq(table.concat(order, ","), "1,2,3,4,5,6,7,8,9")
		t.ok(seconds >= 3.69)
	end)

	t.test("PBR: gói lưu từ Studio đủ mã, giữ riêng kính mũ trong suốt", function()
		local rows = roblox.deserializeModel(fs.readFile("src/Server/FieldSurfaces.rbxmx"))
		local folder = rows[1]
		local keys = {}
		for _, s in folder:GetChildren() do
			t.eq(s.ClassName, "SurfaceAppearance")
			t.eq(s.Name, Loading.key(s.ColorMapContent.Uri, s.AlphaMode == roblox.Enum.AlphaMode.Transparency))
			t.ok(not keys[s.Name])
			local pack = s:GetAttribute("PackId")
			t.ok(pack and pack:match("^[1-9]%d+$"))
			t.eq(s.TexturePackContent.Uri, "rbxassetid://" .. pack)
			t.ok(s.RoughnessMapContent.Uri and s.MetalnessMapContent.Uri)
			keys[s.Name] = pack
		end
		t.eq(#folder:GetChildren(), 461)
		t.ok(keys.M129572337909571 and keys.M89684640050502 and keys.M89684640050502T)
		t.ok(keys.M89684640050502 ~= keys.M89684640050502T)
	end)
end
