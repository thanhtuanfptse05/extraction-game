# Nhật ký làm việc

Mỗi buổi một dòng: ngày, đã xong gì, còn vướng gì. Chỉ thêm, không sửa dòng cũ.

- 2026-12-16: S0 dựng khung dự án từ khung coldfeather (Rojo, công cụ ghim, hợp đồng v0, đa ngôn ngữ, sổ lỗi, CI 6 bước, hướng dẫn cho Claude và Codex, mẫu play test). Luật mới: thiết kế trước rồi mới làm UI và model.
- 2026-12-18: Quy trình model theo nhóm (Tuán chốt): khung phong cách riêng cho từng nhóm, model đầu duyệt hai lần, Codex dựng hình khối, Claude kiểm và tô texture. Khung nhóm súng và bản phân tích khẩu đầu đã duyệt lần một; brief X1 cho Codex.
- 2026-12-18: X1 vòng sửa 1. Model Codex dựng đúng bảng số nhưng không giống ảnh mẫu vì bảng số vòng đầu là ước lượng bằng mắt (thân, tay cầm, băng đạn lệch khoảng 0,2 stud; cao dư 0,19). Đo lại bằng lưới stud chồng lên ảnh mẫu, dựng thử để kiểm, sửa brief X1 và khung súng. Luật mới trong khung: bảng số phải đo bằng lưới và dựng thử trước khi giao.
- 2026-12-18: Phân vai model (Tuán chốt): Codex chỉ tạo model; kích thước theo stud, điểm cầm và điểm gắn, gốc, hướng và vị trí trong Roblox do Claude quyết và tự làm. Codex không hỏi Tuán chốt số, ghi câu hỏi cho Claude vào PR.
- 2026-12-19: Bắt đầu GĐ0 (dọn nền) theo Kế hoạch triển khai cả game. Merge PR 14, 15, 16 (A9). Chia ba luồng: lõi dữ liệu (GĐ0.1 đến GĐ0.4), tách hai place (GĐ0.5), bộ khung UI mẫu C (GĐ0.6). Còn chờ Tuán tạo game Dev.
- 2026-12-19: GĐ0.5 đợt 1, tách hai place căn cứ và trận; Loader chạy module theo vai place (trường Places); base.project.json; Config/Places có Place ID game Dev. Xem docs/places.md.
- 2026-12-19: GĐ0.6 bộ khung UI mẫu C (Tuán chốt màu K12 · O20 · V12 · N6 · X1): bảng số chung, chữ, bảng, nút, ô đồ, thanh, co giãn trong `src/Client/UI/Kit/`, màn xem thử chỉ chạy trong Studio. Các màn chặng A giữ Theme cũ tới khi có bản vẽ riêng. Đã so với bản vẽ trong Studio (4 lượt chụp): cỡ chữ Kanit khớp, tên món tạm trong ô sửa để không đè số chồng.
- 2026-12-19: GĐ0.5 đợt 2, chuyển căn cứ → trận → căn cứ: PlaceService (TeleportAsync, thử lại, khóa phiên qua beginTravel/cancelTravel), cổng vào trận xám ở căn cứ, mỗi trận một server riêng (ReservedServerId), nút sau trận "Về căn cứ" (Remote ReturnToBase), vào thẳng place trận thì bị đưa về căn cứ. Studio vẫn chơi chặng A trong một place. Xem docs/places.md.
