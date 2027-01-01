--!strict
-- Khoảng cách (stud) từ một điểm tới mặt ngoài gần nhất của một khối; đứng trong khối là 0. Server và máy người chơi
-- dùng chung để "còn đứng gần" nghĩa là như nhau ở hai bên. Đo tới tâm khối cộng nửa đường chéo thì cửa cao 10 stud
-- được tính gần từ tận đầu kia phòng (chạy thử 01/01/2027).
return function(part: BasePart, point: Vector3): number
	local at = part.CFrame:PointToObjectSpace(point)
	local half = part.Size / 2
	local nearest = Vector3.new(
		math.clamp(at.X, -half.X, half.X),
		math.clamp(at.Y, -half.Y, half.Y),
		math.clamp(at.Z, -half.Z, half.Z)
	)
	return (at - nearest).Magnitude
end
