--!strict
-- Đọc mọi khối của một place thành bảng số để so với bản 2D. Chỉ đọc, không sửa gì.
-- Dùng chung cho Studio (execute_luau, Command Bar) và Lune (doc_tep.luau), nên không gọi API chỉ có ở một bên.
--
-- Mỗi dòng: { khóa, phần, tên, x, y, z, góc, rộng, cao, dài, chặn }
--   khóa  mã món trên bản 2D (thuộc tính PlanId của Model chứa nó), không có thì ""
--   phần  tên thư mục con cấp một trong map
--   x y z điểm gốc (pivot) của khối; khối không có pivot riêng thì là tâm
--   góc   độ, thuận chiều kim đồng hồ nhìn từ trên xuống, như bản 2D
--   rộng cao dài   cỡ theo trục của khối; khối nghiêng hay trụ đứng thì là hộp bao, góc 0
--   chặn  1 nếu CanCollide
-- Căn cứ có hai bản nhìn giống hệt nhau: lưới trên máy (rbxasset://CuaHam16B) và lưới đã tải lên, bị trình nhập của
-- Roblox xoay nửa vòng rồi được tools/base16/cloud.luau xoay bù. Góc luôn ghi theo bản đã tải lên.

local function tron(v: number, n: number): number
	return math.round(v * n) / n
end

local function doc(goc: any): { { any } }
	local ra: { { any } } = {}
	local function khoi(p: any, khoa: string, phan: string)
		local cf = p.CFrame * p.PivotOffset
		local _, _, _, a, b, c, d, e, f, g, h, i = cf:GetComponents()
		local s = p.Size
		local w, cao, l, quay = s.X, s.Y, s.Z, 0
		if e > 0.9999 then
			quay = -math.deg(math.atan2(c, i))
			if p:IsA("MeshPart") and string.find(p.MeshId, "^rbxasset://CuaHam") then
				quay += 180
			end
			quay %= 360
		else
			w, cao, l =
				math.abs(a) * s.X + math.abs(b) * s.Y + math.abs(c) * s.Z,
				math.abs(d) * s.X + math.abs(e) * s.Y + math.abs(f) * s.Z,
				math.abs(g) * s.X + math.abs(h) * s.Y + math.abs(i) * s.Z
		end
		table.insert(ra, {
			khoa,
			phan,
			p.Name,
			tron(cf.Position.X, 1e4),
			tron(cf.Position.Y, 1e4),
			tron(cf.Position.Z, 1e4),
			tron(quay, 1e3),
			tron(w, 1e4),
			tron(cao, 1e4),
			tron(l, 1e4),
			if p.CanCollide then 1 else 0,
		})
	end
	local function di(o: any, khoa: string, phan: string)
		for _, c in o:GetChildren() do
			local k = c:GetAttribute("PlanId") or khoa
			if c:IsA("BasePart") then
				khoi(c, k, phan)
			end
			di(c, k, phan)
		end
	end
	for _, c in goc:GetChildren() do
		if c:IsA("BasePart") then
			khoi(c, "", "")
		end
		di(c, "", c.Name)
	end
	return ra
end

return doc
