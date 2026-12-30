# 02.08 · Tài nguyên

Cổng 1 theo CX-043 và [thiết kế đã duyệt](GD4-chinh-sung.md). [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `b76be2a`.

Đối chiếu 20 khẩu trên căn cứ và trận cục bộ. Ghi riêng tình trạng model, điểm gắn, hiển thị, cảnh báo texture và quyền truy cập. Cấp vũ khí tạm bằng WeaponService.setTrial trên kho giả.

## Kết quả · CX-043

[40 lần cầm súng](bang-chung/GD4-02.08/studio.json) · Trận [Glock](bang-chung/GD4-02.08/Img25wpnglock17.jpg) / [M4A1](bang-chung/GD4-02.08/Img25wpnm4a1.jpg) · Căn cứ [Glock](bang-chung/GD4-02.08/Img28wpnglock17.jpg) / [M4A1](bang-chung/GD4-02.08/Img28wpnm4a1.jpg).

Đạt phần đối chiếu model và ghi lỗi. Hai place đều có 20/20 ModelReal đúng ID với GunGrip và Muzzle. Mỗi nơi có 298 MeshPart, 295 phần có độ trong suốt dưới 1. AUG 13/14, M249 17/19 như mốc 02.01. P90 có 12 SurfaceAppearance trên 13 phần ở cả hai nơi. Đo từ client, ảnh góc sau lưng bị nhân vật che một phần. Số trạng thái tải trong JSON tính cả MeshId và ba bản đồ vật liệu theo từng phần. None không đủ để kết luận ảnh bị mất.

### DEV-02 · Chờ xác minh bề mặt

- Studio cục bộ 30/12 từ 21:36:40, căn cứ ghi Failed to upload TexturePack, HTTP StatusCode 429. Trận ghi TexturePack asset creation has failed after multiple attempts. Cả hai có cảnh báo cần place hợp lệ và sai loại tài nguyên 203785492. Chưa có bằng chứng gắn ID đó với một khẩu cụ thể.
- Trên Dev có quyền, kiểm lại 20 model ở cả hai place, ưu tiên cận cảnh Glock 17, M4A1 và phần không có SurfaceAppearance của P90. Kiểm màu, độ nhám, ánh kim, quyền và Output. Chưa duyệt chất lượng PBR. Không đổi ID, không kích hoạt tải lên lại, không publish.
- Không thay code. Play đã dừng ở hai bản thử.
