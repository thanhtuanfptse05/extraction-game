--!strict
-- Logic thuần cho model của các món (phiếu docs/demos/GD1.7-dua-model-vao-game.md). Test bằng Lune
-- (tests/Models.spec.luau). Phần cần engine (dựng Part, nạp asset, gắn lên người) ở Models/Spawner.luau và
-- Server/Presentation/ModelService.luau; cả hai lấy số từ đây.
--   * Món có `ItemDef.model` và có mục trong danh mục: dùng mục đó (model thật khi đã nạp, khối xám khi chưa).
--   * Món không có model (đèn pin, mũ đèn trong GĐ1): mục dự phòng theo nhóm món, khối xám cỡ TẠM.
--   * Model nạp từ Roblox lệch cỡ: cùng tỉ lệ ở cả ba trục thì co về đúng cỡ danh mục; lệch trục (xoay sai,
--     đổi trục) thì không dùng, giữ khối xám và ghi log để sửa.

local Assets = require("../Contracts/Assets")
local Types = require("../Contracts/Types")

type Vec3 = Assets.Vec3
type ModelEntry = Assets.ModelEntry

export type PieceLayout = {
	name: string,
	size: Vec3, -- stud
	center: Vec3, -- tâm hộp bao của mảnh trong không gian model, stud
	bodyPoint: string?,
}

local Shape = {}

-- Độ lệch cho phép giữa tỉ lệ các trục khi so cỡ model nạp về với danh mục (2%: sai số làm tròn của bộ nhập).
Shape.SCALE_TOLERANCE = 0.02

-- Cỡ khối xám cho món chưa có model nguồn. TẠM (GĐ1): đèn pin cầm tay và mũ đèn chưa có model trong
-- assets/models/Model Game (phiếu giai đoạn GĐ1: "đèn pin và mũ đèn để khối xám").
local FALLBACK_SIZE: { [string]: Vec3 } = {
	gun = { 0.3, 0.9, 3.0 }, -- TẠM: dài bằng súng trường mẫu
	melee = { 0.12, 0.3, 1.2 }, -- TẠM
	light = { 0.3, 0.3, 0.9 }, -- TẠM: đèn pin
	med = { 0.6, 0.4, 0.6 }, -- TẠM
	food = { 0.5, 0.7, 0.5 }, -- TẠM
	repair = { 1.0, 0.8, 0.5 }, -- TẠM
	armor = { 2.2, 1.8, 1.3 }, -- TẠM: bọc ngoài UpperTorso
	helmet = { 1.4, 0.7, 1.4 }, -- TẠM
	headgear = { 1.4, 0.7, 1.4 }, -- TẠM: mũ đèn
	backpack = { 1.6, 1.8, 0.8 }, -- TẠM
}
table.freeze(FALLBACK_SIZE)
Shape.FALLBACK_SIZE = FALLBACK_SIZE

-- Điểm thân của khối xám đồ mặc theo nhóm món.
local WORN_POINT: { [string]: string } = {
	armor = "BodyFrontAttachment",
	helmet = "HatAttachment",
	headgear = "HatAttachment",
	backpack = "BodyBackAttachment",
}
table.freeze(WORN_POINT)

-- Vị trí điểm thân trong khối xám đồ mặc, tính từ tâm khối (stud), để khối ngồi đúng chỗ trên R15:
-- giáp bọc quanh UpperTorso (BodyFrontAttachment ở mặt trước thân, thân dày 1 stud nên lùi 0,5 vào giữa);
-- đồ đội đầu trùm lên đỉnh đầu (HatAttachment thấp hơn tâm khối); balo áp mặt trước vào lưng.
local function wornPointPos(kind: string, size: Vec3): Vec3
	if kind == "armor" then
		return { 0, 0, -0.5 }
	elseif kind == "backpack" then
		return { 0, 0, -size[3] / 2 }
	end
	return { 0, -size[2] / 4, 0 }
end

local ZERO: Vec3 = table.freeze({ 0, 0, 0 })

-- Mục dự phòng (khối xám một mảnh "Main") cho một nhóm món; nil khi nhóm đó không có model (đạn, đồ vặt).
-- Đồ cầm tay: Grip ở giữa nửa sau khối, Muzzle ở đầu -Z (súng). Đồ mặc: điểm thân theo wornPointPos.
function Shape.fallback(kind: string, id: string): ModelEntry?
	local modelKind = Assets.KIND_BY_ITEM[kind]
	local size = FALLBACK_SIZE[kind]
	if modelKind == nil or size == nil then
		return nil
	end
	local points: { [string]: Assets.ModelPoint } = {}
	local piece: Assets.ModelPiece = { name = "Main", size = size }
	if modelKind == "held" then
		points[Assets.HELD_POINTS.grip] = { piece = "Main", pos = { 0, 0, size[3] / 4 }, rot = ZERO }
		if kind == "gun" then
			points[Assets.HELD_POINTS.muzzle] = { piece = "Main", pos = { 0, 0, -size[3] / 2 }, rot = ZERO }
		end
	else
		local bodyPoint = WORN_POINT[kind]
		piece.bodyPoint = bodyPoint
		points[bodyPoint] = { piece = "Main", pos = wornPointPos(kind, size), rot = ZERO }
	end
	local entry: ModelEntry = {
		id = id,
		kind = if modelKind == "held" then "held" else "worn",
		size = size,
		tris = 12,
		pieces = { piece },
		points = points,
	}
	return entry
end

-- Mục model của một món: mục danh mục nếu món có model và danh mục có mã đó, không thì mục dự phòng theo nhóm.
-- `fallback` = true khi trả mục dự phòng (code biết món này chưa có model nguồn).
function Shape.entryFor(def: Types.ItemDef, byId: { [string]: ModelEntry }): (ModelEntry?, boolean)
	local model = def.model
	if model then
		local entry = byId[model]
		if entry then
			return entry, false
		end
	end
	return Shape.fallback(def.kind, model or def.id), true
end

-- Bố cục các mảnh: cỡ và tâm từng mảnh trong không gian model. `centers` là bảng tâm của danh mục
-- (Catalog.centers[id]); mảnh thiếu tâm thì đặt ở gốc.
function Shape.layout(entry: ModelEntry, centers: { [string]: Vec3 }?): { PieceLayout }
	local out: { PieceLayout } = {}
	for _, piece in entry.pieces do
		local center = if centers then centers[piece.name] else nil
		table.insert(out, {
			name = piece.name,
			size = piece.size,
			center = center or ZERO,
			bodyPoint = piece.bodyPoint,
		})
	end
	return out
end

-- Tên MeshPart của một mảnh trong gói model nạp từ Roblox (tools/models/chuan_hoa.py đặt tên khi xuất FBX):
-- model một mảnh dùng đúng mã model, model nhiều mảnh dùng `<mã>_<tên mảnh>`.
function Shape.meshName(entry: ModelEntry, piece: string): string
	-- GLB giữ nguyên tên từng nút. FBX cũ có tiền tố mã model.
	if entry.source and string.sub(entry.source, -4) == ".glb" then
		return piece
	end
	if #entry.pieces == 1 then
		return entry.id
	end
	return `{entry.id}_{piece}`
end

-- Tỉ lệ để co `actual` (cỡ đo được) về `expected` (cỡ danh mục). Cùng tỉ lệ ở cả ba trục (lệch nhau không quá
-- `tolerance`) thì trả tỉ lệ trung bình; lệch trục thì trả nil. Trục gần bằng 0 (mảnh phẳng) không tính.
function Shape.scaleFactor(expected: Vec3, actual: Vec3, tolerance: number?): number?
	local tol = tolerance or Shape.SCALE_TOLERANCE
	local ratios: { number } = {}
	for axis = 1, 3 do
		local e, a = expected[axis], actual[axis]
		if e > 0.01 and a > 0.0001 then
			table.insert(ratios, e / a)
		elseif (e > 0.01) ~= (a > 0.0001) then
			return nil
		end
	end
	if #ratios == 0 then
		return nil
	end
	local low, high, sum = math.huge, -math.huge, 0
	for _, r in ratios do
		low = math.min(low, r)
		high = math.max(high, r)
		sum += r
	end
	local mean = sum / #ratios
	if (high - low) / mean > tol then
		return nil
	end
	return mean
end

-- Mảnh phụ gắn chung một điểm thân với mảnh chính, chỉ khác tâm hộp bao: kính của mũ (tách riêng để trong suốt),
-- quai của balo (tách riêng để nới ra khi đeo ngoài giáp).
local SHARED_POINT = { Kinh = "HatAttachment", Quai = "BodyBackAttachment" }

function Shape.wornPoint(entry: ModelEntry, piece: Assets.ModelPiece, centers: { [string]: Vec3 }?): Assets.ModelPoint?
	local key = piece.bodyPoint
	local point = if key then entry.points[key] else nil
	if not point or point.piece == piece.name then
		return point
	end
	if key == nil or SHARED_POINT[piece.name] ~= key or not centers then
		return nil
	end
	local a, b = centers[point.piece], centers[piece.name]
	if not a or not b then
		return nil
	end
	local pos = point.pos
	local result: Assets.ModelPoint = {
		piece = piece.name,
		rot = point.rot,
		pos = { pos[1] + a[1] - b[1], pos[2] + a[2] - b[2], pos[3] + a[3] - b[3] },
	}
	return result
end

-- Kiểm một mục danh mục đủ để dựng: mỗi mảnh có tâm, mỗi điểm nằm trong mảnh có thật, đồ cầm tay có Grip,
-- mảnh đồ mặc có điểm thân cùng tên trong mảnh đó. Trả danh sách lỗi (rỗng là đạt).
function Shape.problems(entry: ModelEntry, centers: { [string]: Vec3 }?): { string }
	local out: { string } = {}
	local pieces: { [string]: Assets.ModelPiece } = {}
	for _, piece in entry.pieces do
		pieces[piece.name] = piece
		if centers and centers[piece.name] == nil then
			table.insert(out, `{entry.id}.{piece.name}: thiếu tâm mảnh`)
		end
	end
	for name, point in entry.points do
		if pieces[point.piece] == nil then
			table.insert(out, `{entry.id}: điểm {name} nằm trong mảnh {point.piece} không có`)
		end
	end
	if entry.kind == "held" then
		if entry.points[Assets.HELD_POINTS.grip] == nil then
			table.insert(out, `{entry.id}: đồ cầm tay thiếu Grip`)
		end
	else
		for _, piece in entry.pieces do
			local bodyPoint = piece.bodyPoint
			if bodyPoint == nil then
				table.insert(out, `{entry.id}.{piece.name}: đồ mặc thiếu điểm thân`)
			else
				local point = Shape.wornPoint(entry, piece, centers)
				if point == nil or point.piece ~= piece.name then
					table.insert(out, `{entry.id}.{piece.name}: thiếu điểm {bodyPoint} trong mảnh`)
				end
			end
		end
	end
	return out
end

return Shape
