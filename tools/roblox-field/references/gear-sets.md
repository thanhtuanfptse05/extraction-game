# Trang bị Field theo bộ

Bản được duyệt có 65 mẫu và 15 biến thể đeo R15. Bảy bộ C1–C7 dùng chung dấu hai vạch. Mỗi bộ có mũ chính, hai mũ H, một giáp thân, một bộ sửa giáp và một bộ sửa mũ. C7 dùng hai bộ Combo. Balo phối theo màu vạch, giữ mã, dung tích và trạng thái đeo. Nhóm phối màu không quyết định độ hiếm, chỉ số, giá hay cấp mở khóa trong game.

## Mẫu mới và biến thể

- Xem [bảng mã Master](../modules/armor/MASTER.md) cho giáp. Mỗi cấp chỉ có một giáp. Giữ atlas riêng của từng nhóm. Dựng khối có bề dày, cạnh vát ít phân đoạn, nắp túi phồng theo cả hai trục. Dùng mặt phẳng bắt sáng riêng từng mặt. Không dùng rằn ri kể cả ở vùng atlas trống, hạt nhiễu, bump vải hoặc cụm đốm ngụy trang.
- Với mũ, balo và bộ sửa, đọc màu sRGB trong [gear.json](gear.json) theo đúng thứ tự `palette_slots`. Thân và mặt sáng chiếm phần lớn, đai và viền tối hơn, màu nhấn dành cho khóa và dấu. Giữ biểu tượng giáp xanh lam, mũ cam trên túi sửa. Không chuyển chéo hai biểu tượng.
- Hai vạch xiên về bên phải trên nền tối vát góc, vạch trái rộng hơn. [field_style.py](../scripts/field_style.py) cung cấp `palette("C2")`, `atlas("C2")` cho chi tiết mới và `double_slash(rgb, x, y, "C2")` để chiếu dấu lên UV riêng. Blender có NumPy. Mảng RGB dùng sRGB 0–255, hàng đầu ở đáy theo UV Blender. Lật trục dọc khi ghi PNG bằng thư viện có gốc trên trái. Atlas khởi đầu có 8 ô màu ở nửa dưới, dấu ở nửa trên. Với model đã có UV riêng, giữ atlas của model.
- Trên mũ, đặt dấu ở hai bên thái dương và sau gáy, tránh ray, đai, ốc, khe gió và kính. Đọc đúng chiều ở cả hai bên. Giữ alpha kính H12, H13, H14 và H16. Trên giáp đặt dấu ở lưng. Không thêm túi ngực. Trên túi sửa dùng phần trống phía trên biểu tượng. Trên balo ưu tiên miếng dán hoặc nắp túi, tránh dây và khóa. Kiểm góc sau ở kích thước chơi thật.
- Với bản chỉnh từ mẫu, giữ tỷ lệ, khối, tên, gốc và các mốc R15. Mũ theo HatAttachment, balo theo BodyBackAttachment, bộ sửa theo RightGripAttachment. Bản đeo 10–24 dùng chung màu với mẫu tương ứng nhưng hình quai khác. Không thay bằng bản trưng bày.
- Kiểm file BLEND lẫn FBX đã nhập lại, mặt phẳng, UV không suy biến, PNG 1024 nhúng, alpha, điểm gắn và số tam giác. Ngân sách của bộ hiện tại là 4.000 tam giác mỗi balo và 10.000 mỗi mũ, giáp hoặc bộ sửa. So ảnh chính diện, hông, góc ¾ và sau gáy. Kiểm lại với nhân vật trong Studio khi cần xác nhận tư thế.

## Lấy mẫu đã duyệt

Chạy tại thư mục skill với Python 3.10+ hoặc dùng Blender với `-P scripts/generate.py --` rồi thêm nhóm và tùy chọn. Lệnh chung đọc chính tệp mẫu đã duyệt và đối chiếu SHA-256, không cần bản dựng cũ. Dùng Git LFS để tải các tệp thật trước khi chạy ở repo. Cờ `--library` hoặc biến `FIELD_LIBRARY` chọn thư mục Model Game. Bản repo ưu tiên cây assets của chính checkout, bản cài trên máy dùng thư viện ổ D.

~~~powershell
python scripts/generate.py sets --list
python scripts/generate.py sets --verify-only
python scripts/generate.py sets --tier C2 --out ./work/set-C2
python scripts/generate.py sets --tier all --out ./work/all-sets
python scripts/generate.py sets --tier all --out ./work/all-sets --verify-only
python scripts/generate.py helmet --model H12 --out ./work/hats
python scripts/generate.py armor --tier C2 --out ./work/armor
python scripts/generate.py armor --model A18 --out ./work/phantom
python scripts/generate.py weapon --model repair-14 --out ./work/kits
python scripts/generate.py backpack --model 17 --worn --mesh-only --out ./work/worn
~~~

- `sets --out` tạo bản sao theo cây C1–C7 kèm trang chọn bộ và các bảng Markdown. Mở index.html sau khi giải nén. Bản đeo nằm trong balo/R15_Worn_Vol02 của cùng bộ.
- `sets --index` tạo mục lục liên kết Theo-bo trong thư viện, giữ nguyên cả cây nguồn. Lệnh từ chối đè tệp đã sửa. Khi cập nhật mục lục, xuất thử sang bản sao thư viện trống phần Theo-bo rồi so sánh trước khi thay.
- `--verify-only` kiểm nội dung tệp với bản đã duyệt, không thay thế kiểm hình học sau khi sửa model. Đối chiếu cả 80 mẫu trước khi đóng gói cả thư viện. Tệp LFS chỉ có con trỏ hoặc bị đổi sẽ dừng thao tác.
- Với yêu cầu chỉnh hình, lấy BLEND đã duyệt vào thư mục làm việc trước, sửa bản sao trong Blender rồi xuất lại. Với mẫu lịch sử, dùng `--legacy` cho bộ dựng cũ của nhóm đã cài. Không xuất đè bản hai vạch bằng preset cũ. Dùng master.py để dựng giáp hiện tại.
- Khi có bản mới được duyệt, đồng bộ danh sách tệp và mã SHA-256 trong gear.json cho đúng mẫu, chuẩn hóa CRLF của JSON thành LF khi băm. Cập nhật cả recipe mũ và các ảnh liên quan. Kiểm cả bản cài và bản repo. Chỉ đồng bộ GitHub khi người dùng yêu cầu.
