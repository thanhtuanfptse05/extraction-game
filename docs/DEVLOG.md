# Nhật ký làm việc

Mỗi buổi một dòng: ngày, đã xong gì, còn vướng gì. Chỉ thêm, không sửa dòng cũ.

- 2026-12-16: S0 dựng khung dự án từ khung coldfeather (Rojo, công cụ ghim, hợp đồng v0, đa ngôn ngữ, sổ lỗi, CI 6 bước, hướng dẫn cho Claude và Codex, mẫu play test). Luật mới: thiết kế trước rồi mới làm UI và model.
- 2026-12-18: Quy trình model theo nhóm (Tuán chốt): khung phong cách riêng cho từng nhóm, model đầu duyệt hai lần, Codex dựng hình khối, Claude kiểm và tô texture. Khung nhóm súng và bản phân tích khẩu đầu đã duyệt lần một; brief X1 cho Codex.
- 2026-12-18: X1 vòng sửa 1. Model Codex dựng đúng bảng số nhưng không giống ảnh mẫu vì bảng số vòng đầu là ước lượng bằng mắt (thân, tay cầm, băng đạn lệch khoảng 0,2 stud; cao dư 0,19). Đo lại bằng lưới stud chồng lên ảnh mẫu, dựng thử để kiểm, sửa brief X1 và khung súng. Luật mới trong khung: bảng số phải đo bằng lưới và dựng thử trước khi giao.
- 2026-12-18: Phân vai model (Tuán chốt): Codex chỉ tạo model; kích thước theo stud, điểm cầm và điểm gắn, gốc, hướng và vị trí trong Roblox do Claude quyết và tự làm. Codex không hỏi Tuán chốt số, ghi câu hỏi cho Claude vào PR.
- 2026-12-18 — X1 dựng hình khối `wpn_rifle_sample` theo số Tuán chốt (hộp thân 0,24 stud, tay kéo nhô 0,03). Hai mesh kín, 1.422 tam giác, sáu điểm gắn, bao 3,00 × 1,44 × 0,30 stud. Chờ Tuán duyệt dáng trước khi Claude tô texture.
- 2026-12-18 — X1 vòng sửa 1 trên PR #18. Dựng lại theo bảng đo mới, thay sáu điểm gắn, xuất FBX, meta và năm ảnh. Bao 3,00 × 1,26 × 0,36 stud, hai mesh kín với 1.622 tam giác. Đã kiểm tra nhập lại FBX, chờ duyệt hình khối.
