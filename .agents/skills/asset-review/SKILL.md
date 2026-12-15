---
name: asset-review
description: Dùng khi review hoặc tự kiểm tra một model/asset của game (PR codex/*, ảnh render, file meta) trước khi Tuán duyệt.
---

# Review asset

Đối chiếu với phiếu demo đã duyệt, brief, `src/Shared/Contracts/Assets.luau` và art bible.

## Checklist

1. **Phạm vi:** PR chỉ sửa file có trong brief; CI "Vùng sở hữu file" xanh.
2. **Tái tạo được:** có script nguồn trong `assets/source/`; chạy lại ra đúng model.
3. **Validator xanh:** `lune run tools/validate` đạt; số tam giác dưới giới hạn trong hợp đồng asset (có khi art bible được duyệt).
4. **Tỉ lệ:** ảnh `scale.png` hoặc ảnh AssetGallery cạnh nhân vật chuẩn đúng tỉ lệ; kích thước khớp hợp đồng và bản thiết kế Tuán đã duyệt.
5. **Pivot và hướng:** gốc ở giữa đáy; mặt trước về LookVector (-Z Roblox). Súng: Muzzle ở đầu nòng, Grip ở báng. Phần bên phải của nhân vật ở +X Roblox.
6. **Tên:** model = ID; tên phần và Attachment đúng `Assets.luau`.
7. **Màu:** chỉ palette; một material atlas; màu nhấn chỉ cho thứ tương tác được; màu riêng của từng phe theo art bible đã duyệt.
8. **Đọc được từ trên cao:** ảnh `gamecam.png` (góc camera thứ ba sau lưng nhân vật, như trong game) vẫn nhận ra là gì, thuộc phe nào.
9. **Phong cách:** low-poly vát cạnh thô, khối tròn cho sinh vật, góc cạnh cho đồ nhân tạo, không chi tiết dưới 0,2 stud.
10. **Không giống** nhân vật hay art của game khác.
11. **Bằng chứng:** PR có đủ ảnh và output lệnh tự kiểm tra.

Ghi góp ý gộp một lần, đánh số, có số đo ("nòng dài thêm 0,2 stud"), không chung chung ("làm đẹp hơn").
