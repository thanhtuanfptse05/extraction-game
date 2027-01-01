# Tiếp quản Extraction Game · 01/01/2027 · Cửa Hầm 16B và bản C86

**88/97 · [16.01 · B trong Studio](demos/GD4-tich-hop-16.01.md) · [16.02 · Năm cụm công trình](demos/GD4-tich-hop-16.02.md)** · Tuán duyệt B. Base d9c93620 có đủ năm cụm, 6/6 hành trình và 8/8 lối vào đạt. Đã cập nhật Quy-hoach-Cua-Ham.html và giữ bản cũ. Còn xác nhận phím F ở quầy và 15.03 trên điện thoại thật. Tiếp theo 16.03 · Vành căn cứ. Chưa publish.

**Mốc mã game hiện tại là `dace5745`** trên nhánh `codex/tiep-quan-gd4-tich-hop` trong thư mục `extraction-game-tich-hop`. Bản quy hoạch ngoại tuyến nằm ở [bàn 16B](../build/QH16/Cua-Ham-16B.html) và [gói 3D](../build/QH16/Cua-Ham-16B.zip). Tái tạo theo phiếu 16.01 từ hai thư mục nguồn cục bộ. Không thay bản gốc 04W. Thư mục `extraction-game` đang làm Menu Dev.

## Bản mở trong Studio

| Place | Tệp cục bộ tính từ gốc dự án | Dung lượng |
| --- | --- | ---: |
| Base | `build/Base16B/ExtractionGame-Base.rbxl` | 31.951.510 byte |
| Raid | `build/Base16B/ExtractionGame.rbxl` | 31.369.666 byte |

Cả hai bản đã có [HUD Precision](demos/GD4-tich-hop-15.03-HUD-Icons.md), [20 súng C](demos/GD4-tich-hop-15.03-Icon-Sung-C20.md) và [86 phụ kiện C](demos/GD4-tich-hop-15.03-Phu-Kien-C86.md). Tuán đã duyệt và giao thay cả hai bộ icon. Khi dựng lại dùng [Build.ps1](../tools/base16/Build.ps1) để ghép bản đồ sau Rojo. Chỉ chạy Rojo sẽ thiếu BaseMap. Dữ liệu ảnh đã đóng gói trong `src/Client/UI/IconPixels`.

**Phụ thuộc cục bộ** · Đã cài và đối chiếu 1.260 tệp trong content/CuaHam16B của Studio version-0f7d2691d8c34f57. Nếu Studio đổi phiên bản, dùng [trình cài](../tools/base16/Install-LocalMeshes.ps1) theo [hướng dẫn](../tools/base16/README.md). Play tự động dùng QA16B-Local.rbxl có khóa lưu. Bản Base chính dùng rbxasset cục bộ. Chưa thay Team Create 04W v142 hoặc đưa tài nguyên lên Roblox.

[Gói hai place, mesh và bàn quy hoạch](../build/Base16B/Extraction16B-Local.zip) · SHA-256 `cafa5b2c34792e301da121c83f7ba3b33c64d56fc09eba321d70c93f87f689a6`. Bàn hiện dùng ở [thư mục quy hoạch](../../extraction-game-quy-hoach/build/Quy-hoach-Cua-Ham.html). Bản cũ cùng thư mục có hậu tố -truoc-16B. Giữ tệp đó để dựng lại. Không ghi đè C86 cũ.

Gói sao lưu cục bộ `../BACKUP-EXTRACTION/16.01-d9c93620-Base16B.zip` có cùng SHA-256. Bundle 16.01-d9c93620 cần mốc 9ad6415a. Bundle 16.02 kế tiếp chỉ thêm báo cáo và bằng chứng. Không có thay đổi LFS.

## Giữ nét icon và đối chiếu dữ liệu

- Nguồn chính thức là PNG 512 × 512 trong `assets/export/icons/cx074`. Tra mã phụ kiện bằng `src/Shared/Data/ShopAttachmentCodes.luau`. Các thư mục bản vẽ cục bộ `phu-kien-c`, `phu-kien-c86`, `so-phu-kien` và phiếu HUD-Editor ngoài Git cần giữ nguyên.
- Khi thay ảnh, dùng `tools/icons/pack79.py` với `build/items79.json`. Giữ cách chọn cỡ theo vùng vẽ CX-082. Thu từng cỡ trực tiếp từ ảnh gốc bằng Lanczos, giữ alpha và bỏ tăng nét lần hai. Phụ kiện dùng 208, 96, 64, 25 px. Súng dùng 256, 144, 96, 60 px.
- Đã đối chiếu 86 PNG với bản duyệt và 344 bản ảnh thay đổi trong gói. 1.606 bản còn lại giữ nguyên. Đã dựng hai place. Theo yêu cầu của Tuán, lượt này không chạy test hoặc Play. Chưa xác nhận độ nét trên máy thật.

## Việc còn mở

**88/97 mục.** 15.03 còn kiểm điện thoại thật. Nếu chỉ nhận [lời giao tiếp quản](PROMPT-TIEP-TUC.md), đọc hồ sơ theo mục “Thứ tự tự đọc và đối chiếu”, báo ngắn rồi dừng. 16.01 và 16.02 đã kiểm Studio cục bộ. 16.03 chưa bắt đầu. Chưa publish, không tự merge.

Kiểm tiếp icon, chỉnh và lưu HUD trên điện thoại thật khi được giao. Chưa xác nhận lưu bền hoặc CI cho bản này. Xem [tiến độ](TIEN-DO.md), [sổ tích hợp](tasks/GD4-tich-hop.md) và [quyết định mới](design/quyet-dinh-moi.md).

## Mốc trước khi thay phụ kiện

CX-083 đã ghép HUD Precision ở `7ce474f1`, bàn giao tại `bc5a9d86`. Kết quả Lune 924/924, StyLua và Selene thuộc mốc đó. [Ảnh Play Precision](design/GD4/ui15/hud-precision/Studio/index.html) chụp trên nhánh HUD trước khi ghép súng C. Thư mục `build/Xong-Precision` và gói `../BACKUP-EXTRACTION/Xong/15.03-CX083-7ce474f1.zip` chưa có 86 phụ kiện C. Giữ gói và SHA-256 để đối chiếu. Bundle tăng dần từ d67b55a0 cần kho gốc và LFS để khôi phục. Không chép các bản cũ đè lên bản C86.

## Lịch sử trước khi tích hợp Precision

**Cập nhật 01/01/2027 · [20 icon súng mẫu C](demos/GD4-tich-hop-15.03-Icon-Sung-C20.md)** · Tuán duyệt thay cả bộ. Dùng PNG mẫu C trong assets/export/icons/cx074 và pack79.py hiện hành. Giữ cách chọn cỡ Mobile CX-082. Hai bản cục bộ mới ở build/Icon-Sung-C20/ (31.255.985 byte mỗi bản). Không chạy test hoặc Play theo lời Tuán. Gói Xong-CX082 bên dưới là mốc trước khi thay. 15.03 vẫn mở. Phiên HUD giữ các sổ chung.

**Xong · Tạm đóng gói 15.03 sau CX-082** · Game `98f47587` trên `codex/tiep-quan-gd4-tich-hop`. [Phiếu đóng gói](demos/GD4-tich-hop-15.03-Xong82.md) · [Ảnh và kết quả](demos/GD4-tich-hop-15.03-Icon102.md). 86/97 (88,7%), đạt đến 15.02. Tuán đã duyệt mẫu Mobile và giao áp dụng. 15.03 vẫn chờ kiểm điện thoại thật. Dừng báo trước 16.01, chưa publish.

Khi nhận [đoạn tiếp quản](PROMPT-TIEP-TUC.md), tự đọc phần dưới, đối chiếu Git và báo ngắn trạng thái. Không cần lịch sử chat. Nếu chỉ nhận đoạn này thì dừng sau báo cáo, không tự sang 16.01 hoặc làm lại icon. Các yêu cầu chờ duyệt ảnh cũ đã được thay thế theo bảng dưới.

## Mốc CX-082 cũ

- Gói cũ là `../BACKUP-EXTRACTION/Xong/15.03-CX082-98f47587.zip`. Đối chiếu tệp .sha256 bên cạnh. Trong ZIP có hai place cục bộ, tài liệu, ảnh, kết quả kiểm, danh sách SHA-256 và gói Git tăng dần gồm cả commit bàn giao. Cần lịch sử Git trước đó và nội dung LFS để phục hồi mã. Giữ gói CX-076 cũ. Không phục hồi đè worktree.
- Bản vừa build lại ở `build/Xong-CX082/ExtractionGame-Base.rbxl` và `build/Xong-CX082/ExtractionGame.rbxl` (Raid). Mỗi bản 31.303.241 byte, trùng SHA-256 với `build/CX082-source.rbxl` và `build/CX082-Raid.rbxl` tương ứng. Hai tệp trực tiếp dưới build/ tên ExtractionGame-Base.rbxl và ExtractionGame.rbxl còn là bản cũ lúc bàn giao. Khi thử tiếp hãy build từ đúng nhánh vào thư mục riêng và kiểm vai trước Play.
- 918/918 bài trong 115 tệp, StyLua và Selene đạt, 64 module dịch vụ mỗi place, 1.777 khóa dịch. Không có tools/validate. Không chạy lại Play trong lượt đóng gói. Bằng chứng CX-082 ở [PC](design/GD4/ui15/quality102/PC102.jpg), [iPhone 7](design/GD4/ui15/quality102/Phone7M102.jpg), [iPhone 17 Pro](design/GD4/ui15/quality102/Phone17M102.jpg) và [HUD Raid](design/GD4/ui15/quality102/Raid102.jpg). Cả hai điện thoại đều là giả lập. Đã dọn QA.
- Đọc cả phiếu CX-073 đến CX-082 và cuối sổ quyết định. Dữ liệu dưới đây mới hơn các mốc UI cũ.

| Phiếu | Mốc | Kết quả cần giữ |
|---|---|---|
| [CX-077](demos/GD4-tich-hop-15.03-Icon97.md) | 66d76d0b | Tuán duyệt ảnh CX-076. Khay Trade dùng 96 px trên PC, 25 px hoặc súng 60 px trên cảm ứng. |
| [CX-078](demos/GD4-tich-hop-15.03-Icon98.md) | bfbccdbb | Thử tăng nét và nén. Không đưa lại bước tăng nét đã hủy. |
| [CX-079](demos/GD4-tich-hop-15.03-Icon99.md) | 611ae664 | Tuán duyệt chỉ giữ nén bảng màu cho Trade, giữ alpha. |
| [CX-080](demos/GD4-tich-hop-15.03-Icon100.md) | f0009743 | 1.950 ảnh khớp RGBA với CX-079. Giữ cơ chế nén, bộ giải mã và ảnh gốc. |
| [CX-081](demos/GD4-tich-hop-15.03-Icon101.md) | 31045be0 | Tuán duyệt thử 24 icon. Dùng lại ảnh có sẵn, không tăng nét nhân tạo hay tăng dung lượng game. |
| [CX-082](demos/GD4-tich-hop-15.03-Icon102.md) | 98f47587 | Đã áp dụng 538 mã trên cảm ứng, vùng ảnh trên 64 đến 96 px chọn 96 px. Cả 153 trang ảnh không đổi, 2.917 khóa khớp. Ô 75 px đạt 538/538 ở cả Base và Raid. Ảnh so khớp mẫu đã duyệt. |

Khi sửa icon, xem `tools/icons/pack79.py`, `src/Client/UI/DevCollectibleIcons.luau`, `MobileIconKey.luau`, `DecodeIcon.luau`, `ExpandThumbnail.luau` và `tests/ItemIcons.spec.luau`. Không sửa tay các trang sinh trong IconPixels. Giữ đường dự phòng và ảnh Trade riêng.

### Lịch sử khôi phục CX-076 · 8e800bfe


- Giữ ảnh gốc của 403 mã, gồm 200 món sưu tầm và 52 món tiêu hao. Bộ đóng gói `tools/icons/pack79.py` chỉ thu nhỏ ảnh cũ, giữ nguyên viền và màu. M1–M4, M7 và M8 dùng PNG đã duyệt ở quầy vật liệu. N2 xuất lại từ model V15_CashBundle bằng công cụ cũ vì thiếu PNG ban đầu.
- Đã so từng điểm ảnh ở hai kích thước với `73903e22` cho 20 súng, 86 phụ kiện và 29 mã bổ sung. Không áp mẫu thử icon95 đã hủy cho toàn bộ kho. Không thêm lại đèn pin hoặc đèn đội đầu.
- Tải đủ 538 mã cả hai cỡ trong Studio. Xem [PC](design/GD4/ui15/restore96/PC96.jpg), [iPhone 7](design/GD4/ui15/restore96/Phone796.jpg), [iPhone 17 Pro](design/GD4/ui15/restore96/Phone1796.jpg), [hồi máu](design/GD4/ui15/restore96/Heal796.jpg), [giao dịch](design/GD4/ui15/restore96/Trade796.jpg). Ảnh CX-076 dùng dữ liệu thử. Hai điện thoại là giả lập. Lượt hai client nằm ở CX-075.
- Bản game đạt 914/914 bài trong 115 tệp, StyLua và Selene đạt, hai place đúng vai với 64 module dịch vụ mỗi bên, 1.777 khóa dịch. Đã dọn bản thử.
- Gói xem lại tại `../BACKUP-EXTRACTION/Xong/15.03-CX076-8e800bfe.zip` gồm hai build Base và Raid, tài liệu, ảnh và gói Git tăng dần. Bản nguồn icon trước CX-074 nằm tại `../BACKUP-EXTRACTION/Original-Icons-f09adeea-CX076.zip`. Tiếp tục trên worktree tích hợp. Gói xem lại cần lịch sử Git và LFS để phục hồi mã.

### Các lượt UI trước khi khôi phục

[CX-075 · Rà UI](demos/GD4-tich-hop-15.03-Final.md) · Đã thử hai client cùng Base, nhận và từ chối lời mời, hủy và hoàn tất giao dịch. Sửa tên dài, thẻ mời, khay giao dịch, bản đồ và chữ khi theo dõi. 15.03 mở chờ Tuán duyệt và kiểm máy thật. 86/97, dừng trước 16.01.

[CX-074 · Bộ icon](demos/GD4-tich-hop-15.03-Icon.md) · 31/12 · 15.03 mở, 86/97. Tuán duyệt icon viền mảnh b5c2266d. Đã rà 538 ID, sửa HUD và túi trong Raid, tách giỏ bên phải trên màn hình nhỏ. Tuán chốt bộ 92. Đã tích hợp 20 súng chỉ góc ngang sau 4cc9867c. Chờ duyệt Raid, shop ba khung và kiểm máy thật.

[CX-073 · Thẻ tương tác và Inspect](demos/GD4-tich-hop-15.03-Inspect.md) · Tuán đã duyệt bản vẽ. Đã triển khai thẻ PC và mobile, nút mắt cho súng đang cầm và Xem kỹ cho 14 món sưu tầm cấp 7. Camera Inspect dùng tay khối đồng nhất theo màu từng tay. 9.835 mẫu của 14 món trùng tư thế trên 5 cấu hình. Tuán duyệt kiểu tay và Inspect súng cả có lẫn không phụ kiện. Đã kiểm phụ kiện 20 khẩu trên PC và giả lập iPhone 7, 327 cấu hình mỗi bên. Sửa ẩn băng AUG và vị trí tay khi cầm băng. Mốc trước, hai client Raid đã kiểm hiện và dọn đủ 14 món với người cầm R6 và R15. 912/912 bài đạt. Giữ 15.03 mở chờ Tuán duyệt góc người đứng cạnh (40/40 PC, 40/40 HUD cảm ứng trong Studio) và kiểm thiết bị thật. Chưa publish.

**Đọc từ đây khi chỉ nhận được lời nhắn tiếp quản.** Làm việc bằng tiếng Việt với Tuán. Game mặc định tiếng Anh, giữ khóa dịch EN/VI và khả năng đổi ngôn ngữ. Không cần lịch sử chat hoặc ảnh đính kèm từ phiên cũ.

## Trạng thái và việc phải làm ngay

- Sau mỗi Play trên bản QA do mình tạo, dừng Play, trả mô phỏng về mặc định, đóng phiên QA và xóa đúng bản tạm cùng khóa còn sót. Chỉ giữ nhiều bản khi cần thử song song. Bảo toàn phiên của Tuán và hai build ExtractionGame.rbxl, ExtractionGame-Base.rbxl.

- Mở đúng `C:\Users\lethe\Downloads\FreeTime\Roblox Design\extraction-game-tich-hop`, nhánh `codex/tiep-quan-gd4-tich-hop`. Terminal có thể khởi đầu ở `extraction-game` bên cạnh. Đó là nguồn Menu DEV V2. Không sửa nhầm ở đó.
- **86/97 mục đạt (88,7%).** Tuán trực tiếp duyệt 9, Codex kiểm 77 theo CX-043. Đạt đến 15.02. Mục 15.03 còn chờ điện thoại thật. 10 mục nhóm 16 và 17 chưa bắt đầu. Các lượt sửa CX-067–082 thuộc 15.03, không cộng thêm mục.
- Mốc rà UI CX-075 là `73903e22`, bản sau khôi phục là `8e800bfe`, bản game hiện hành là `98f47587`. Commit bàn giao kế tiếp chỉ sửa tài liệu. Nếu Git đã tiến xa hơn, đối chiếu nhật ký và sổ trước khi chọn mốc. Không quay lại 11.05, 12.01, 12.02 hay áp lại nhánh UI.
- **Lịch sử dừng sau UI trước khi giao 16.01 và 16.02.** Khi chỉ nhận đoạn tiếp quản, tự đọc và kiểm tra theo phần dưới, báo ngắn đã nhận đúng bản, còn thiếu gì và việc tiếp theo. Không tự ghi Tuán đã nghiệm thu, tự sang 16.01 hoặc yêu cầu Tuán gửi lại hồ sơ có trên máy. Khi Tuán giao làm tiếp, dùng đúng chỉ dẫn mới nhất. Nếu chưa có kết quả máy thật, giữ 15.03 mở và chỉ chuyển nhóm khi Tuán cho phép.
- Khi được tiếp tục, làm liên tục từng mục theo CX-043. Nếu Tuán nhắn “chờ”, hoàn tất và lưu mốc đang làm rồi dừng. Báo ngay khi cần quyết định luật chơi, duyệt bắt buộc, xung đột hay lỗi không tự xử lý được. Không lập lại kế hoạch từ đầu.

## Thứ tự tự đọc và đối chiếu

1. [Tiến độ dự án](TIEN-DO.md), [AGENTS.md](../AGENTS.md), [CLAUDE.md](../CLAUDE.md), [cấu hình kho kỹ năng](../.roblox-kb/project.toml) và [phân quyền](OWNERSHIP.md). Codex đang làm chính. Vào việc qua `roblox-task-execution` và kỹ năng liên quan. Với UI dùng `roblox-interface-design`, khi kiểm thử dùng `roblox-game-testing`. Xem luật riêng của repo và hai cổng duyệt.
2. [Bảng tiến độ trực tiếp](TIEN-DO-TICH-HOP.md), [sổ 97 mục](tasks/GD4-tich-hop.md), [quyết định mới](design/quyet-dinh-moi.md) nhất là CX-043, CX-056–057, CX-059–082. Đọc cả phần cuối tệp quyết định. Dùng số liệu mới nhất, các con số trong phiếu cũ là lịch sử.
3. [Thiết kế hợp nhất](design/thiet-ke-hop-nhat.md) theo mục Cách đọc, [kế hoạch triển khai](ke-hoach-trien-khai.md), [nhật ký quyết định](design/nhat-ky-quyet-dinh.md), [task dự án](TASKS.md). Đọc phần liên quan trong [hai place](places.md), [bản đồ căn cứ](base-map.md), [dữ liệu](data.md), [giao dịch](transactions.md), [bản dịch](localization.md) và phiếu gốc trước khi đụng từng hệ thống.
4. Đọc [15.01](demos/GD4-tich-hop-15.01.md), [15.02](demos/GD4-tich-hop-15.02.md), [15.03](demos/GD4-tich-hop-15.03.md), [các lần hiệu chỉnh và ảnh CX-067–072](demos/GD4-tich-hop-15.03-UI.md). Trước khi nhận mục mới, xem [mẫu phiếu](demos/_TEMPLATE.md), ghi người làm, nền, phạm vi, bằng chứng và kết quả vào phiếu đúng mã.
5. Kiểm tra tại worktree tích hợp bằng PowerShell. Nếu lệnh kiểm tổ tiên trả mã khác 0, xác minh nhánh và lịch sử trước khi sửa.

```powershell
Set-Location -LiteralPath 'C:\Users\lethe\Downloads\FreeTime\Roblox Design\extraction-game-tich-hop'
git status -sb
git worktree list
git log -10 --oneline
git merge-base --is-ancestor 98f47587 HEAD
$LASTEXITCODE
git lfs status
```

Trước khi sửa, chạy `git fetch origin`, kiểm nhánh, PR đang mở và việc phiên khác giữ. Không reset, rebase hoặc ghi đè thay đổi của người khác. Chỉ dùng CodeGraph nếu đúng repo có `.codegraph/`. Không tự sửa tệp bị cấm trong AGENTS.md. Chỉ Tuán merge. Không tự push, publish, xóa place hay dữ liệu. Tài liệu không chứa mã nguồn, tài khoản hoặc nội dung LFS đầy đủ.

## Những gì đã chốt ở UI

Tuán duyệt [mẫu C](demos/bang-chung/GD4-15.01/ShopB.jpg) theo CX-066. Chỉ [hai kiểu viền](demos/bang-chung/GD4-15.01/BothRims.jpg), rãnh giữa hai vai và rãnh chạy hết sang cạnh phải. Giữ góc vát liền nét, không hở bậc, xu vàng chữ B, Builder Sans cho UI game. Giữ chat mặc định của Roblox. Không tự thêm mẫu thứ ba.

| Mốc | Kết quả cần giữ khi sửa tiếp |
|---|---|
| 15.01–15.03 · CX-066 | Đã tích hợp UI, khung, HUD và tiếng Anh. Chỉ 15.01 và 15.02 tính đạt. |
| CX-067 | HUD góc trái không có nền chung. Quầy mua bán, Trade tại bàn trong quán rượu, menu Dev và danh mục hàng dùng chung phong cách. |
| CX-068 | Lọc ngay, luôn thấy lưới hàng, giữ giỏ khi đổi loại, bậc và giá. PC ba cột. Mobile hai cột, chuyển Details và Cart ở bên phải. |
| CX-069 | Mặt nút con nhỏ hơn nút cha, giữ vùng chạm lớn hơn mặt nút. Ảnh không nhảy khi có thông báo. |
| CX-070 | Chọn súng thấy Damage, RPM, Magazine từ LiveGuns trước khi mua. Giỏ và khay bán có ảnh, tên, số lượng và giá. |
| CX-071 | Căn giữa chữ và nút. Túi và kho cùng khung, tiêu đề kho và vùng xóa đứng yên khi cuộn. Sửa Trade, Dev, Settings, nhiệm vụ, nhật ký, phòng khám và nút dùng chung. |

**[CX-072 · 1a698795](demos/GD4-tich-hop-15.03-UI.md)** · Ẩn menu và HUD Dev khi TouchEnabled, kể cả khi gõ phím. PC không cảm ứng vẫn mở F2. Sửa viền tab, chữ, cuộn nhiệm vụ, lề phụ kiện và tỷ lệ ảnh HUD. Đã kiểm Base và Raid giả lập, 909/909 Lune. Chưa kiểm máy thật.

**Bằng chứng tại 8c7f69b2.** 909/909 bài Lune trong 113 tệp, StyLua và Selene đạt. Hai build đúng vai, mỗi place 63 dịch vụ. Xuất 1.776 khóa. Studio Base và Raid ngoại tuyến, PC và iPhone 7/17 Pro giả lập ngang. Đã đo chín nhãn nút quầy, kéo đồ y tế từ balo vào kho rồi về, thử đặt món và tiền trên bàn Trade rồi hủy. Xem [quầy](demos/bang-chung/GD4-15.03-UI/Shop71.jpg), [túi Raid](demos/bang-chung/GD4-15.03-UI/RaidBag71.jpg), [kho](demos/bang-chung/GD4-15.03-UI/Moved71.jpg), [Trade](demos/bang-chung/GD4-15.03-UI/Trade17.jpg), [Dev](demos/bang-chung/GD4-15.03-UI/Dev71.jpg). Đã dọn bản thử và trả giả lập về mặc định. Chưa publish.

### Việc còn mở của 15.03

- Trên điện thoại thật, ghi máy, độ phân giải, chiều màn hình, ngôn ngữ và bằng chứng. Kiểm vùng an toàn, nút cha/con, kéo thả và tách chồng, cuộn kho, chọn và mua súng, giỏ, Trade, xác nhận không có Dev trên cảm ứng, HUD Raid, đổi EN/VI và chữ dài. Không suy rộng từ Studio.
- Thử lại Gun 2 với súng đã xác nhận tồn tại ở ô đó. Lượt kéo khi balo trống không thay đổi và chưa đủ kết luận. Kiểm quyền tải atlas, ảnh dự phòng, hai người trao đổi và mời tổ đội trên Dev. Ghi kết quả vào phiếu và sổ. Không coi các ca này là đạt khi chưa đo.
- [DEV-05 · GLB hòm xác Bản 4](tasks/GD5-hom-xac-GLB-Dev.md) là việc riêng, chưa đo. Giữ hòm Part. Làm theo phiếu về quyền asset và thử hòm trên Dev khi có quyền phù hợp.

## Kế hoạch A–F

**A và B đã hoàn thành.** Đã kiểm kê 35 worktree và sao lưu theo SHA-256 trên ổ C. Bản nền `../BACKUP-EXTRACTION/PRE-INTEGRATION-20261230-1813/` có BAO-CAO.md, RESTORE.md và manifests. Đọc hướng dẫn trước khi phục hồi vào thư mục khác. Bản tăng dần `../BACKUP-EXTRACTION/11-b9fcc2c.bundle` cần `dfc64ac` và manifest LFS `11-WIP-1fa94b9-lfs.json`. Các mốc phụ thuộc ở bảng tiến độ. Cùng ổ vật lý vẫn có rủi ro. Giữ nhánh khu-chi-huy đã bỏ chỉ để đối chứng.

**C đã đạt đến 15.02.** Sau khi xử lý điểm dừng ở trên, việc mới kế tiếp là **16.01 · Quy hoạch**. Đọc [sổ mục 16 và 17](tasks/GD4-tich-hop.md) cùng tài liệu tại từng worktree nguồn. Chỉ dùng nguồn để đối chiếu. Không lấy nhánh khu-chi-huy cũ.

| Mã | Việc tiếp theo |
|---|---|
| 16.01 | Đọc `../extraction-game-quy-hoach/docs/demos/GD4-quy-hoach.md`, tiến độ và quyết định ở cùng worktree. Mở công cụ ngoại tuyến tại `tools/quy-hoach/` của nguồn, nhập bản sao bố cục cũ, đối chiếu đường, 32 quầy, 9 luống và bãi xe là điểm trở về duy nhất. |
| 16.02 | So sảnh, chỉ huy, quán rượu, bảo dưỡng, quầy sự kiện. Ghi phần còn ở Blender. |
| 16.03 | Đối chiếu 9 mô-đun GLB và 2 cảnh ghép với V3. Kiểm cổng, chòi và đường đi. |
| 16.04 | So màu, mesh và va chạm với 04W, Team Create v142. |
| 17.01–17.06 | Kiểm tai nghe/HUD, PvP/XP, tiêu hao, bản đồ, hồ sơ cũ và vòng chơi đầy đủ sau ghép. |

Bốn nguồn là `../extraction-game-quy-hoach`, `../extraction-game-sanh-can-cu`, `../extraction-game-command11`, `../extraction-game-vien-can-cu`. Tại thời điểm bàn giao các nhánh cùng trỏ tới `3d4cbff4` nhưng có nội dung cục bộ. Riêng phiếu quy hoạch và công cụ có tệp chưa được Git theo dõi. Kiểm `git status --short` từng nguồn và manifest A–B, giữ nguyên bản gốc. Không chỉ dựa vào git diff giữa các commit.

**D và E thực hiện cùng mỗi mục.** Đọc thiết kế, phiếu và quyết định. So thay đổi với gốc chung, ghép từng phần, không đưa lại vật phẩm demo. Giữ giao dịch máy chủ, tương thích hồ sơ cũ và khóa bản dịch EN/VI. Tách các ca hồi quy, kiểm tra cả nhóm đã đạt. Ghi bằng chứng, lỗi, cách sửa, commit quay lại, cập nhật ba sổ, lưu mốc từng mục và sao lưu tăng dần từng mốc. Dùng git bundle verify, kiểm LFS riêng. Không tự ghi Tuán duyệt.

```powershell
stylua --check src tests tools
selene src tests tools
lune run tests/run
rojo build default.project.json --output build/ExtractionGame.rbxl
rojo build base.project.json --output build/ExtractionGame-Base.rbxl
lune run scripts/check-places
lune run scripts/export-localization
```

Chạy thêm validator nếu có. Dùng đường dẫn tường minh đúng thư mục, tránh splat chuỗi đường dẫn trong PowerShell. Studio dùng bản sao riêng của đúng place, xác nhận đúng phiên cục bộ, PlaceId 0, kho giả và khóa đọc/ghi dữ liệu thật trước Play. Dừng Play và chỉ xóa tệp thử do mình tạo sau kiểm tra. Giữ hai build chính, không tác động cửa sổ Studio của Tuán.

**F chưa bắt đầu.** Sau nhóm 17 thử xuyên suốt người mới, rút thành công, chết và mất đồ, tổ đội và PvP, giao dịch và ngắt kết nối. Kiểm không nhân đồ hoặc sai số dư. Chỉ trình Tuán khi đủ 97 mục hoặc có ngoại lệ được xác nhận, hết P0/P1, lỗi khác được chấp nhận, hai build và phục hồi đạt. GĐ8, phát hành GĐ9, boss, clan, bản đồ hai và tính năng mới ngoài phạm vi vẫn để sau.

## Sao lưu và phục hồi

Thư mục `../BACKUP-EXTRACTION/` trên cùng ổ. Đã đối chiếu SHA-256 và `git bundle verify` cho các gói UI trước đó. Đây là gói tăng dần, cần có lịch sử trước đó cùng nội dung Git LFS. Đọc RESTORE.md trong bản nền A–B. Trước khi phục hồi, đối chiếu tệp .sha256 và danh sách LFS, kiểm phụ thuộc bằng git bundle verify, thử ở thư mục khác. Không phục hồi đè dự án đang chạy.

| Bản sao theo thứ tự | Cần mốc |
|---|---|
| `15.01-mau-e7d4095.bundle` | `75af284e` |
| `15.01-ABC-388b982.bundle` | `e7d40950` |
| `15.01-C-65f992c.bundle` | `388b982a` |
| `15.01-rim-7e7b329.bundle` | `65f992c3` |
| `15.01-94aef0eb.bundle` | `7e7b3292` |
| `15.02-08aae0d6.bundle` | `94aef0eb` |
| `15.03-f13fde79.bundle` | `08aae0d6` |
| `15.03-UI-ec932f26.bundle` | `f13fde79` |
| `15.03-filter-cdaf4388.bundle` | `ec932f26` |
| `15.03-mobile-da07fd24.bundle` | `cdaf4388` |
| `15.03-font-ee598126.bundle` | `da07fd24` |
| `15.03-mobile-ui-8c7f69b2.bundle` | `ee598126` |
| `BAN-GIAO-AI-15.03-8b5d15f7.bundle` | `8c7f69b2` |
| `15.03-CX072-1a698795.bundle` | `8b5d15f7` |
| `BAN-GIAO-CX072-fbc9afe8.bundle` | `1a698795` |
| `15.03-CX073-design-585959f9.bundle` | `fbc9afe8` |
| `15.03-CX073-5ec1ca47.bundle` | `585959f9` |
| `15.03-CX073-R15-ca431437.bundle` | `5ec1ca47` |
| `15.03-CX073-Fit-592ea50e.bundle` | `ca431437` |
| `15.03-CX073-Arms-a7a5bbb2.bundle` | `592ea50e` |
| `15.03-CX073-Guns-44b21f15.bundle` | `a7a5bbb2` |
| `15.03-CX073-Mods-8264079b.bundle` | `44b21f15` |
| `15.03-CX073-Watch-f09adeea.bundle` | `8264079b` |
| `15.03-CX074-Icons-64b533f6.bundle` | `f09adeea` |
| `15.03-CX074-Full-886e22cb.bundle` | `64b533f6` |
| `15.03-CX074-Sharp-b5c2266d.bundle` | `886e22cb` |
| `15.03-CX074-RaidShop-e5df52ad.bundle` | `b5c2266d` |
| `15.03-CX074-GunTone-4cc9867c.bundle` | `e5df52ad` |
| `15.03-CX074-Profile-31fb1dc7.bundle` | `4cc9867c` |
| `15.03-CX075-UI-73903e22.bundle` | `31fb1dc7` |
| `15.03-CX076-Restore-8e800bfe.bundle` | `73903e22` |
| `BAN-GIAO-CX076-ff63611d.bundle` | `8e800bfe` |
| `15.03-CX077-66d76d0b.bundle` | `ff63611d` |
| `15.03-CX078-bfbccdbb.bundle` | `66d76d0b` |
| `15.03-CX079-611ae664.bundle` | `bfbccdbb` |
| `15.03-CX080-f0009743.bundle` | `611ae664` |
| `15.03-CX081-31045be0.bundle` | `f0009743` |
| `15.03-CX082-98f47587.bundle` | `31045be0` |

Sau mỗi lượt tiếp theo, cập nhật mốc code, việc còn mở, phiếu và sổ trong cùng commit. Lưu gói tăng dần theo commit, danh sách LFS và SHA-256, kiểm lại trước khi báo. Không coi bản cùng ổ là dự phòng mất ổ.

## Quyết định và phép thử còn mở

- CX-056 thay phần NPC gục của CX-027-HX. NPC chết thành hòm ngay. Chỉ người chơi còn đồng đội đứng mới có thể gục. CX-027 về tiêu hao vẫn riêng. Hòm Part đã thử, GLB Bản 4 chưa xác minh trong place.
- CX-053 dùng danh mục GĐ4, hàng cơ bản không khóa theo quan hệ. Giữ luật quà và viện trợ CX-049. Kỹ năng có 3 nhánh, phí hoàn TẠM 200 mỗi điểm tại căn cứ. Riêng Bàn Chế Tạo cấp 3 còn khóa theo 05.03.
- DEV-02 còn [PBR và quyền tải súng](demos/GD4-tich-hop-02.08.md) và [359 icon](demos/GD4-tich-hop-03.06.md). Kiểm thêm âm thanh bước chân khi có asset, hoàn đồ liên server, XP và phụ kiện rơi trên Dev. Theo dõi qua phiếu 12–14 trong sổ.
- [DEV-01](tasks/GD4-luu-ben-Dev.md) lưu bền. [DEV-03](tasks/GD4-giao-dich-Dev.md) giao dịch hai người. [DEV-04](tasks/GD4-to-doi-Dev.md) ba người, chuyển place, cứu, xem, rút và rớt mạng thật. Nhóm 07 còn P07, dấu riêng hai máy, cảm ứng và hủy bằng chạy, lăn, bắn. Xem từng phiếu để biết phần mô phỏng và giới hạn khác.
- Giữ hai cổng theo luật dự án và ủy quyền CX-043. Hỏi Tuán từng câu nếu thay luật, thiếu duyệt bắt buộc hoặc có xung đột chưa giải được. Hai lần sửa cùng lỗi chưa đạt thì dừng phân tích và báo. Khi nhận “chờ”, hoàn tất mốc đang làm và dừng trước mục tiếp theo. Không tự merge, publish, force push, xóa dữ liệu, sửa assets/maps/ hoặc vùng cấm.
