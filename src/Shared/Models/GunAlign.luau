--!strict
-- Roblox đọc tệp .glb có thể xoay cả model quanh trục đứng (glTF quy ước mặt trước là +Z). So tâm các mảnh nạp về với
-- tâm trong bảng bộ phận để biết đã xoay mấy phần tư vòng. Logic thuần, test bằng Lune.

export type Vec3 = { number }

local GunAlign = {}

-- Xoay một điểm quanh trục đứng `turns` lần 90 độ, cùng chiều với CFrame.Angles(0, turns * 90 độ, 0).
function GunAlign.turn(v: Vec3, turns: number): Vec3
	local x, z = v[1], v[3]
	for _ = 1, turns % 4 do
		x, z = z, -x
	end
	return { x, v[2], z }
end

local function centered(list: { Vec3 }): { Vec3 }
	local sum = { 0, 0, 0 }
	for _, v in list do
		for i = 1, 3 do
			sum[i] += v[i] / #list
		end
	end
	local out = {}
	for index, v in list do
		out[index] = { v[1] - sum[1], v[2] - sum[2], v[3] - sum[3] }
	end
	return out
end

-- Số phần tư vòng khớp nhất và phần lệch còn lại (0 là trùng khít, 1 là không liên quan). Không kể cỡ và chỗ đặt.
function GunAlign.fit(expected: { Vec3 }, found: { Vec3 }): (number, number)
	local a, b = centered(expected), centered(found)
	local best, bestError = 0, math.huge
	for turns = 0, 3 do
		local dot, aa, bb = 0, 0, 0
		for index = 1, #a do
			local v, w = GunAlign.turn(a[index], turns), b[index]
			for i = 1, 3 do
				dot += v[i] * w[i]
				aa += v[i] * v[i]
				bb += w[i] * w[i]
			end
		end
		local err = if aa > 0 and bb > 0 and dot > 0 then 1 - dot * dot / (aa * bb) else 1
		if err < bestError then
			best, bestError = turns, err
		end
	end
	return best, bestError
end

return GunAlign
