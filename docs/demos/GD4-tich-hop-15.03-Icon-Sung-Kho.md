# 15.03 · Icon súng trong kho

**Đã duyệt mẫu C cho bốn khẩu** · [Đã áp dụng bộ 20 ở bước tiếp theo](GD4-tich-hop-15.03-Icon-Sung-C20.md) · Codex phụ trách · codex/tiep-quan-gd4-tich-hop · nền d67b55a0, game 98f47587. [Sổ tích hợp](../tasks/GD4-tich-hop.md) · [Bộ 92](GD4-tich-hop-15.03-Icon.md) · [Khung B](../design/model/khung-icon.md) · [CX-082](GD4-tich-hop-15.03-Icon102.md)

> giờ tôi muốn xem kỹ lại, chỉnh sửa lại icon cho súng, vì kiểu nó nhìn thì ổn nếu tách riêng, còn nếu đi chung với kho đồ, icon hiện có của game thì nó đang cảm giác ko hợp với phong cách game các thứ lắm ?

> oke duyệt, vẽ thử cả 3 phương án rồi đặt chung với mấy icon khác trong kho đồ cho tôi xem nhé.

## 01/01/2027 · Tuán chọn C cho icon súng trong kho

> C

Mẫu được chọn là cột C trong [bảng A/B/C](../design/GD4/ui15/icon-sung-kho/kho.png). Xem riêng [PC](../design/GD4/ui15/icon-sung-kho/pc-C.png) và [điện thoại ngang](../design/GD4/ui15/icon-sung-kho/dt-C.png). Cả hai là bản vẽ ngoại tuyến.

Giữ góc ngang, viền tím than, mảng sáng tối và màu vật liệu theo bốn PNG dưới đây. AK-47, M4A1 và AWM dùng khối dày hơn ở từng phần. Glock 17 giữ tỉ lệ của B. Tại mốc bốn mẫu, chưa duyệt thay bộ 20 ảnh trong game. Bước tiếp theo là đối chiếu 16 khẩu còn lại với bốn mẫu trong kho. Phần triển khai cần phiếu riêng.

| Mẫu C | SHA-256 của PNG đã chọn |
|---|---|
| [C-ak_47.png](../design/GD4/ui15/icon-sung-kho/C-ak_47.png) | 8cb2ec8910cbf3b5efa7ea0ed703c1c6dfdd6abe6cf92837464e1ff9b865c307 |
| [C-m4a1.png](../design/GD4/ui15/icon-sung-kho/C-m4a1.png) | b7822691fe26e6c0e4de243c1990006d145f0e79cecd239f4a45f633a4cbc271 |
| [C-awm.png](../design/GD4/ui15/icon-sung-kho/C-awm.png) | 4ac2ee36044ef821e0269e769a324317017a17b19baac40a4ec3d155fe63a36d |
| [C-glock_17.png](../design/GD4/ui15/icon-sung-kho/C-glock_17.png) | e915d6e4b96eb00ed8f7033e8e0cdef3b0e85a1998d4cc8bdbd9c4cb8827608d |

## Mục tiêu và cách xem hiện trạng

Mở [bộ 20 khẩu](../design/GD4/ui15/icon92/compact.png), rồi đối chiếu cột 2 hàng 1 và 4 trong ảnh dưới. So AK-47 và M4A1 với dao găm, mũ và balo. Xem thêm [bảng PC](../design/GD4/ui15/quality102/PC102.jpg), [túi Raid có số đạn](../design/GD4/ui15/final94/Raid94PCBag.jpg) và [ô cửa hàng](../design/GD4/ui15/icon92/ShopPC.jpg). Đây là ảnh đã lưu từ các lượt trước. Ảnh dưới là bảng thử trong Studio giả lập iPhone 7.

![Bảng đối chiếu CX-082](../design/GD4/ui15/quality102/Phone7M102.jpg)

## Đo trên bản gốc

20/20 PNG wpn_ trong assets/export/icons/cx074 trùng từng byte với bộ 92. Độ phủ bằng tổng alpha chia cho 255 × 512 × 512. Kích thước là khung bao alpha khác 0 quy đổi sang ô 62 px trước khi UI dành chỗ cho số đạn.

| Món | Rộng × cao (px) | Độ phủ |
|---|---:|---:|
| AK-47 | 58,6 × 20,8 | 10,9% |
| M4A1 | 58,6 × 17,3 | 10,3% |
| AWM | 58,6 × 10,7 | 7,6% |
| Glock 17 | 58,6 × 34,6 | 24,5% |
| Dao găm CC1 | 56,4 × 45,5 | 21,2% |
| Balo BL01 | 48,7 × 56,4 | 52,0% |

Súng dài gần kín chiều ngang. Phóng đồng loạt dễ mất nòng và báng. Viền 5,5 px trên khung dựng 640 tương đương khoảng 0,53 px ở ô 62, trong khi khung B dùng 13 px, khoảng 1,26 px. Từng rãnh nhỏ cạnh tranh với đường bao khi thu ảnh. Glock vốn đã phủ nhiều hơn dao. Không đặt cùng chỉ tiêu diện tích cho mọi món.

## Phạm vi đã duyệt

Vẽ thử riêng AK-47, M4A1, AWM và Glock 17. Giữ góc ngang CX-074, hướng nòng, dấu hiệu nhận dạng, màu gỗ và màu từng khẩu. So cùng vị trí trên một lưới kho có đồ gốc và số đạn.

- A giữ bộ 92 để đối chiếu.
- B giữ dáng. Thử viền tím than #26293D khoảng 9 px trên 640, gom chi tiết thép thành ba mảng sáng, trung gian và bóng tím. Giữ khe cò, băng và ranh giới gỗ.
- C dùng màu và viền của B. Chỉ ở súng dài, thử tăng bề dày thân, ốp và báng 15–25% tại từng phần trên hình minh họa. Không kéo giãn toàn ảnh. Glock làm đối chứng cho trường hợp chỉ đổi nét và màu.

Các số thử là TẠM. So ô 62 và 96 px, ô trang bị ngang 220 × 90 px, trên nền sáng và tối. Kèm ảnh toàn màn hình PC và điện thoại ngang mô phỏng, EN và VI. Kiểm khoảng trống quanh nòng, báng, cò và số đạn, ghi kích thước và độ phủ trước/sau. Đưa Tuán chọn mẫu trước khi nhân ra.

## Không làm và phạm vi tệp

Chỉ phiếu này và sau duyệt là bản vẽ ngoại tuyến trong docs/design/GD4/ui15/icon-sung-kho/. Không thay model, ảnh đang dùng, phụ kiện, icon đồ cũ, mã đóng gói, HUD, kho, luật chơi hay dữ liệu. Không xuất bản. Không sửa các sổ đang có thay đổi của phiên HUD. Chưa sang 16.01.

## Tiêu chí và bằng chứng

- [x] 4 khẩu có đối chiếu A/B/C cùng tỉ lệ và cùng hàng vật phẩm. Các món khác giữ nguyên.
- [x] Nhận ra AK qua băng cong và gỗ, M4 qua báng và ốp, AWM qua báng ô liu khoét lỗ và nòng dài, Glock qua khối trượt. Không cắt, không bít khe, không chạm số đạn.
- [x] Tách rõ bản vẽ với ảnh Studio. Duyệt lại trong kho trước khi đổi bộ 20.

P1 ĐẠT cho rà soát ngoại tuyến. Đã kiểm Git, đầu PR, LFS, Python, ảnh nguồn và phạm vi. Không thao tác trên phiên MobileHUD-QA. Bài học L-20261223-workflow-{0d39,474f,7d0c,870b,d114,fb9a,4fc1}, L-20261223-ui-{352c,63da,76fc,a344,effc,f82d}, L-20261231-ui-{4a53,5e22,7a4c}. Core không có bài mở.

G0 ĐẠT, Tuán duyệt vẽ thử. G1 và UI-U1 ĐẠT cho mẫu C của bốn khẩu. P2–P6, UI-U2–U5 và kiểm bản game NGOÀI PHẠM VI phiếu vẽ. G2 ĐẠT cho kiểm bản vẽ trên trình duyệt. G3 ĐẠT cho bản vẽ C. G4 ghi tại mục chốt mẫu và mốc ảnh trong phiếu này, chờ đồng bộ sổ sau phiên HUD. Hoàn tác bằng cách bỏ bản vẽ riêng, game vẫn dùng bộ 92.

## Kết quả vẽ thử · 01/01/2027

[Mở bản tương tác](../design/GD4/ui15/icon-sung-kho/index.html) tại worktree tích hợp. Nhấn A, B hoặc C để đổi bộ trên cùng kho. Nhấn Esc để so ba cột. Bấm vào súng để xem gần. Nút kích thước đổi ô thiết kế 62 và 96 px. Khi cửa sổ hẹp, cả bảng thu đồng tỉ lệ.

- [So kho và ô ngang](../design/GD4/ui15/icon-sung-kho/kho.png) · [Ô 62 px](../design/GD4/ui15/icon-sung-kho/nho.png) · [Phóng lớn](../design/GD4/ui15/icon-sung-kho/gan.png) · [Nền tối](../design/GD4/ui15/icon-sung-kho/nen-toi.png)
- PC [A](../design/GD4/ui15/icon-sung-kho/pc-A.png) · [B](../design/GD4/ui15/icon-sung-kho/pc-B.png) · [C](../design/GD4/ui15/icon-sung-kho/pc-C.png)
- Điện thoại ngang [A](../design/GD4/ui15/icon-sung-kho/dt-A.png) · [B](../design/GD4/ui15/icon-sung-kho/dt-B.png) · [C](../design/GD4/ui15/icon-sung-kho/dt-C.png) · [C tiếng Anh](../design/GD4/ui15/icon-sung-kho/phone-en.png)

Các số trong bảng là rộng × cao tính bằng px của khung bao alpha trên PNG 512, kèm độ phủ tổng alpha.

| Khẩu | A | B | C |
|---|---|---|---|
| AK-47 | 484 × 172 · 10,87% | 486 × 176 · 12,51% | 486 × 176 · 13,76% |
| M4A1 | 484 × 143 · 10,28% | 486 × 146 · 11,89% | 486 × 153 · 13,43% |
| AWM | 484 × 88 · 7,60% | 486 × 90 · 8,89% | 486 × 108 · 9,94% |
| Glock 17 | 484 × 286 · 24,52% | 486 × 288 · 26,27% | 486 × 288 · 26,27% |

B và C dùng đường bao chiếu ngang từ từng phần của model GLB, vẽ lại các mảng sáng tối theo vật liệu. C tăng chiều cao cục bộ thân và báng khoảng 24–25%, giữ cỡ nòng, băng và đầu ruồi. Khe cò được chừa riêng để viền ngoài không lấp kín. AWM mặc định không gắn ống ngắm, đã sửa tiêu chí nhận diện cho khớp bản gốc. Glock B/C trùng từng byte. Các món M3, M4, M8, N2 lấy đúng bản có viền theo pack79. Tuán đã chọn C cho bộ mẫu.

### Tái tạo và kiểm

Từ gốc worktree tích hợp có build/all79.json của sample79 và bộ GLB gốc. Chỉ cần hai lệnh cuối nếu đã có contours.js. Dùng Blender 5.3, Python có NumPy, Shapely, Pillow, Playwright và Chrome. Không cần mở Studio.

~~~powershell
$d = 'docs/design/GD4/ui15/icon-sung-kho'
blender -b --factory-startup --python-exit-code 1 -P "$d/project.py"
python "$d/contours.py"
python "$d/render.py"
python "$d/check.py"
~~~

Chrome đạt 80/80 tổ hợp của 1536 × 900, 896 × 414, 844 × 390, 667 × 375 với VI/EN, sáng/tối và 5 chế độ. Đã kiểm ảnh tải đủ, các món xung quanh trùng nguồn, biên ảnh súng trong ô, số đạn không đè ảnh, khung trong màn hình và chữ tiêu đề. Đã thử phím A, bấm súng, Esc. Ảnh là mô phỏng HTML dùng Segoe UI, dữ liệu minh họa và PNG nguồn. Chưa qua đóng gói, Studio hay máy thật. 15.03 vẫn mở. Chưa sửa game hoặc tích hợp 20 khẩu. Chỉ giữ kết quả trong phiếu riêng khi các sổ chung đang có thay đổi HUD.
