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
4. **Giống ảnh mẫu (model làm theo ảnh):** tự render xám ở máy ảnh brief ghi và chạy `tools/likeness.py`, không tin con số trong PR. Dưới mốc của brief thì trả lại kèm `ref_diff.png`, dù mọi mục khác đạt. Qua mốc rồi vẫn so bề dày các khối chính và các chi tiết hình khối với ảnh mẫu.
5. **Tỉ lệ:** ảnh `scale.png` hoặc ảnh AssetGallery cạnh nhân vật chuẩn đúng tỉ lệ; kích thước khớp hợp đồng và bản thiết kế Tuán đã duyệt.
6. **Pivot và hướng:** gốc ở giữa đáy; mặt trước về LookVector (-Z Roblox). Súng: Muzzle ở đầu nòng, Grip ở báng. Phần bên phải của nhân vật ở +X Roblox.
7. **Tên:** model = ID; tên phần và Attachment đúng `Assets.luau`.
8. **Màu:** chỉ palette; một material atlas; màu nhấn chỉ cho thứ tương tác được; màu riêng của từng phe theo art bible đã duyệt.
9. **Đọc được từ trên cao:** ảnh `gamecam.png` (góc camera thứ ba sau lưng nhân vật, như trong game) vẫn nhận ra là gì, thuộc phe nào.
10. **Phong cách:** low-poly vát cạnh thô, khối tròn cho sinh vật, góc cạnh cho đồ nhân tạo, không chi tiết dưới 0,2 stud.
11. **Không giống** nhân vật hay art của game khác.
12. **Bằng chứng:** PR có đủ ảnh và output lệnh tự kiểm tra.

Ghi góp ý gộp một lần, đánh số, có số đo ("nòng dài thêm 0,2 stud"), không chung chung ("làm đẹp hơn").
