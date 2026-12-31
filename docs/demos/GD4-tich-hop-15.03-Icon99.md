# CX-079 · 15.03 · Chỉ giữ tối ưu dung lượng của CX-078

Codex · codex/tiep-quan-gd4-tich-hop · nền bfbccdbb · [Sổ](../tasks/GD4-tich-hop.md) · [Ảnh nền](GD4-tich-hop-15.03-Icon97.md). Đã duyệt theo yêu cầu CX-079. Bỏ tăng nét bổ sung, giữ nén bảng màu cho 966 ảnh khay. Không đổi bố cục, nguồn, kích thước CX-077 hoặc 984 ảnh khác. Kiểm byte, alpha, Lune, lint và hai build. Phạm vi tools/icons/pack79.py, src/Client/UI/IconPixels và tài liệu 15.03. Hoàn tác bằng đảo commit CX-079.

## Kết quả

Đối chiếu dữ liệu CX-077 giải nén và chỉ lượng tử hóa RGB với 966 ảnh Trade mới. Bảng màu, chỉ số và alpha khớp từng byte. 984 ảnh khác giữ nguyên. RGB có thể chênh nhẹ do nén. Mỗi build từ 38.582.180 xuống 34.976.851 byte.

916/916 bài đạt. StyLua và Selene đạt. Hai bản CX079-source và CX079-Raid đúng vai, 64 dịch vụ mỗi bên qua check-places thay đường dẫn. Xuất 1.777 khóa. Không có tools/validate. Không chạy lại Play, chưa đo máy thật. Dừng thử tăng nét.
