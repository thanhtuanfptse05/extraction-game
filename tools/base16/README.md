# Cửa Hầm 16B · Bản Studio cục bộ

Mở `ExtractionGame-Base.rbxl` để xem căn cứ. `ExtractionGame.rbxl` là Raid. Tệp Base dùng 1.260 mesh cục bộ qua `rbxasset://CuaHam16B/`. Các mesh đã có trên máy thử. Nếu Studio vừa cập nhật hoặc đổi máy, giải nén cả thư mục rồi chạy `./Install-LocalMeshes.ps1` bằng PowerShell từ thư mục có script. Có thể chỉ định `-StudioExe` với đường dẫn tới RobloxStudioBeta.exe. Mở lại Base. Script chỉ chép các tệp mesh của bản 16B còn thiếu hoặc khác SHA-256 vào thư mục content/CuaHam16B của Studio.

Không đưa bản dùng đường dẫn cục bộ lên Roblox. Muốn đưa lên thì đổi trước bằng `lune run tools/base16/cloud <vào.rbxl> <ra.rbxl>`: công cụ thay mỗi mesh bằng mã trên Roblox theo `cloud-ids.json` và dừng nếu thiếu mã. Mesh mới đóng gói bằng `cloud_export.py`, tải lên rồi thêm mã vào bảng. Bản Base này có mã game đầy đủ. Khi kiểm tự động, dùng riêng QA16B-Local.rbxl có khóa lưu. Không đưa QA lên máy chủ. Hai bàn quy hoạch HTML là bản đang dùng và bản trước khi áp dụng B. Mở bằng trình duyệt cục bộ.

## Dựng lại từ gốc extraction-game-tich-hop

Gói ZIP cho phép chép `scene.json` và thư mục `CuaHam16B` vào `build/Base16B`. Bản 16.04 dùng chung scene.json và mesh trong build/Base16B, xuất cả hai place mới vào build/Base16B-16.04. Đóng các file đích trước khi chạy. Cần PowerShell 7, Rojo và Lune. Cấu hình Rojo gốc chỉ tạo Base nền. Bước Lune đặt BaseMap vào Base, giữ nguyên Raid và tách bản QA.

```powershell
./tools/base16/Build.ps1
./tools/base16/Install-LocalMeshes.ps1
```

Muốn tạo lại từ đầu, chuẩn bị build/QH16 theo docs/demos/GD4-tich-hop-16.01.md, hai thư mục nguồn extraction-game-sanh-can-cu và extraction-game-quy-hoach cùng các tệp build 04M–04W. Dùng Python 3.12, NumPy, SciPy và các phụ thuộc của công cụ gốc. Chạy `./tools/base16/Build.ps1 -RebuildMeshes`, sau đó cài mesh. `python -B -X utf8 tools/base16/compare.py` so ba khối chính với GLB. Số đo là khoảng cách tới tâm tam giác gần nhất theo hai chiều, tính bằng stud. Bán kính so sánh 0,002 stud. Gói 04M có các sửa hình sau bản quy hoạch.

`python -B -X utf8 tools/base16/planner_update.py` chỉ cập nhật bản quy hoạch khi tệp đích giống bản cũ đã sao lưu hoặc giống B. Cần Chromium của Playwright. Sau bước tạo B, chạy `python -B -X utf8 tools/base16/rim/align_planner.py` để cập nhật giá đèn và nẹp cổng trong HTML cùng bản xuất ZIP và GLB, giữ bản trước ở -truoc-16.03.html. Nếu đã cập nhật 16.03, chỉ cần chạy lại align_planner.py. Bộ kiểm dùng SHA-256 bản B đầu tiên để tránh ghi đè chỉnh sửa của người dùng. `python -B -X utf8 tools/base16/package_local.py` tạo ZIP ở build/Base16B-16.04 và kiểm lại SHA-256 mỗi tệp.

## Đo lại trong Studio

Play QA16B-Local ở PlaceId 0. Trong Command Bar chạy từng đoạn ở qa đúng phía ghi đầu tệp. Ở Server, Rays đo theo tim đường và Interactions tìm vị trí đứng gần mốc. Ở Client, Meshes nạp bằng MeshPart và Walk điều khiển nhân vật. Đọc thuộc tính Finished và WalkResult trên ReplicatedStorage.Measure16B. Khi Finished đã bật, đặt thuộc tính Buildings bằng true ở Client, chạy lại Walk để nhận VisitResult cho tám lối vào. Dừng Play sau khi đo. Không nhập các đoạn này vào mã chạy của game.
