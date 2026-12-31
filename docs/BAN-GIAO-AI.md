# Tiếp quản Extraction Game · mốc 14.04

**31/12/2026 · 84/97 (86,6%), Tuán duyệt 9, Codex kiểm 75.**

**15.01 đã chọn [mẫu C](design/GD4/ui15/C.png) theo CX-063, chờ xem [quầy trong Studio](demos/GD4-tich-hop-15.01.md).** Nút cờ lê chồng vùng túi và nhiệm vụ ở 1088 × 548 khi giả lập cảm ứng. Kiểm lại trong 15.02. CX-064/065 đã kiểm [hai kiểu viền](demos/bang-chung/GD4-15.01/BothRims.jpg) và [xu B](demos/bang-chung/GD4-15.01/ShopB.jpg). 904/904 Lune. Chờ xem mẫu C đã sửa trước khi nhân rộng cho toàn bộ UI.

Đã kiểm 13.03–14.04 trên bản sao Studio với kho giả. 901/901 bài Lune đạt, cả hai place có 63 module dịch vụ, 1.718 khóa dịch, tiếng Anh chính. DEV-05 vẫn tách riêng. Cần thử nhiều người thật, nghe bước chân sau khi có asset, kiểm hoàn đồ liên server, XP và phụ kiện rơi trên Dev, cùng thao tác chạm máy thật. Đã xóa các bản thử, giữ hai build chính.

- PvP ghép 998db71, tách lối riêng 888a41a, đồng hồ 2b73205. Menu DEV V2 đã ghép 6d0db2d từ bản cục bộ trên d0cb29b. Không áp lại. [Sổ phục hồi](TIEN-DO-TICH-HOP.md) đến 4847133. Kiểm tra 10 bundle tăng dần và SHA-256 từ 13.03 tới 14.04, cùng ổ vật lý.
- Không publish. Chỉ mở bản thử ngoài hai build chính, vô hiệu cả 4 đường DataStoreService, kiểm đúng place cục bộ. Không đụng Studio cloud. [Sổ chi tiết](tasks/GD4-tich-hop.md).

## Bàn giao nền 11.05 · lưu đối chiếu

Bản bàn giao ngày 31/12/2026. [Prompt tiếp tục](PROMPT-TIEP-TUC.md) · [Tiến độ trực tiếp](TIEN-DO-TICH-HOP.md) · [Sổ 97 mục](tasks/GD4-tich-hop.md) · [Quyết định](design/quyet-dinh-moi.md).

**Lịch sử 11.05.** Mốc bàn giao đạt 64/97 (66,0%), gồm 9 mục Tuán duyệt trực tiếp và 55 mục Codex kiểm theo CX-043. Còn 33 mục. Đã tiếp tục đến 12.02. Nếu đã có tiến độ mới, dùng điểm dừng mới nhất trong sổ và Git.

## Nhận đúng bản

- Mở `C:\Users\lethe\Downloads\FreeTime\Roblox Design\extraction-game-tich-hop`, nhánh `codex/tiep-quan-gd4-tich-hop`. Thư mục bên cạnh `extraction-game` giữ Menu DEV V2, không làm tích hợp ở đó.
- Đọc `docs/TIEN-DO.md` trước, rồi AGENTS.md, CLAUDE.md, .roblox-kb/project.toml, bảng tiến độ và sổ. Dùng skill roblox-task-execution và skill chuyên môn nếu có. Xem các quyết định mới theo nội dung và ngày, không lấy bảng bàn giao cũ làm trạng thái hiện tại.
- Kiểm tra `git status -sb`, `git worktree list`, `git log -5 --oneline`, `git merge-base --is-ancestor 482336a HEAD` (mã 0). Kiểm tra công cụ, Git LFS, nhánh/PR và việc đang được giữ trước khi sửa. Không reset, rebase hoặc ghi đè thay đổi của người khác. Đọc lại phiếu gần nhất và ghi tên AI, mốc xuất phát, phạm vi, kết quả vào phiếu mục đang nhận.
- Mốc code lịch sử `7a6f0b9`. Nền 11.05 `b9fcc2c`, sổ `40f7f2f`, sau đó là tài liệu bàn giao. [11.05](demos/GD4-tich-hop-11.05.md) đạt 879/879 Lune, định dạng, lint, hai build, kiểm place và xuất bản dịch. [Bằng chứng Studio](demos/bang-chung/GD4-11.05/CX-056.json). Đây là kết quả tại mốc, không thay test sau sửa.
- Dự án cần cả worktree nguồn, lịch sử Git và LFS cục bộ. Bản tài liệu gửi kèm không chứa mã game hay tài khoản. Nếu thiếu máy hoặc repo, báo đúng phần thiếu. Không gửi dữ liệu riêng lên dịch vụ ngoài.

## Kế hoạch A–F

**A và B đã hoàn thành.** Đã kiểm kê 35 worktree và sao lưu theo SHA-256 trên ổ C. Bản nền `../BACKUP-EXTRACTION/PRE-INTEGRATION-20261230-1813/` có BAO-CAO.md, RESTORE.md và manifests. Đọc hướng dẫn trước khi phục hồi vào thư mục khác. Bản tăng dần `../BACKUP-EXTRACTION/11-b9fcc2c.bundle` cần `dfc64ac` và manifest LFS `11-WIP-1fa94b9-lfs.json`. Các mốc phụ thuộc ở bảng tiến độ. Cùng ổ vật lý vẫn có rủi ro. Giữ nhánh khu-chi-huy đã bỏ chỉ để đối chứng.

**C dừng sau 12.02.** Đã kiểm 01–06, 08–10, 07 và 11. Theo đúng mã, tách nghiệm thu từng mục kể cả khi ghép chung module.

| Nhóm | Mục còn lại | Nguồn cần so |
|---|---:|---|
| 12 · HUD, điều khiển, âm thanh | 6 | gd6-co-che `34fe1ce`, CX-025, PR 186–189. Tai nghe CX-029 `899ebd0` |
| 13 · PvP | 8 | gd7-pvp `3bd5927`, cần nhiều đội |
| 14 · Menu DEV V2 | 4 | Worktree extraction-game |
| 15 · Giao diện | 3 | extraction-game-ui-quay |
| 16 · Căn cứ | 4 | extraction-game-sanh-can-cu, command11, quy-hoach, vien-can-cu |
| 17 · Liên kết | 6 | Tai nghe, PvP và XP, tiêu hao, bản đồ, hồ sơ cũ và vòng chơi |

### 12.01 · Hướng trúng đạn (đã kiểm)

Đọc nguồn mà không đổi nhánh bằng các lệnh sau.

```powershell
git show 34fe1ce:docs/design/GD6/co-che-hud-cai-dat.md
git show 34fe1ce:docs/demos/GD6-co-che-hud-cai-dat.md
git diff --stat d0cb29b...34fe1ce
```

Đo hành vi hiện tại trước. Đối chiếu CombatFeedbackService, CombatFeedbackController, CombatHudMath, CameraController, Remotes, Settings và tests/Gd6Mechanics.spec.luau. Ghi phiếu `docs/demos/GD4-tich-hop-12.01.md` theo mẫu. Thử nguồn bắn trước, sau, trái, phải khi xoay camera. Cung đỏ có mũi tên chỉ về nguồn, mờ sau 1,8 giây TẠM, tắt được bằng showDamageIndicator. Phân biệt PC, giả lập và điện thoại thật. Xem phiếu 12.01.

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

## Quyết định và phép thử còn mở

- CX-056 thay phần NPC gục của CX-027-HX. NPC chết thành hòm ngay. Chỉ người chơi còn đồng đội đứng mới có thể gục. CX-027 về tiêu hao vẫn riêng. Hòm Part đã thử, GLB Bản 4 chưa xác minh trong place.
- CX-053 dùng danh mục GĐ4, hàng cơ bản không khóa theo quan hệ. Giữ luật quà và viện trợ CX-049. Kỹ năng có 3 nhánh, phí hoàn TẠM 200 mỗi điểm tại căn cứ. Riêng Bàn Chế Tạo cấp 3 còn khóa theo 05.03.
- [DEV-01](tasks/GD4-luu-ben-Dev.md) lưu bền. [DEV-03](tasks/GD4-giao-dich-Dev.md) giao dịch hai người. [DEV-04](tasks/GD4-to-doi-Dev.md) ba người, chuyển place, cứu, xem, rút và rớt mạng thật. Nhóm 07 còn P07, dấu riêng hai máy, cảm ứng và hủy bằng chạy, lăn, bắn. Xem từng phiếu để biết phần mô phỏng và giới hạn khác.
- Giữ hai cổng theo luật dự án và ủy quyền CX-043. Hỏi Tuán từng câu nếu thay luật, thiếu duyệt bắt buộc hoặc có xung đột chưa giải được. Hai lần sửa cùng lỗi chưa đạt thì dừng phân tích và báo. Khi nhận “chờ”, hoàn tất mốc đang làm và dừng trước mục tiếp theo. Không tự merge, publish, force push, xóa dữ liệu, sửa assets/maps/ hoặc vùng cấm.
