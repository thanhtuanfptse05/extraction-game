# Bộ số cân bằng súng

Nguồn của số 20 khẩu và phụ kiện. Sửa số ở `sung.py` hoặc `phu_kien.py`, rồi chạy lại `xuat.py`. Không sửa tay các tệp sinh trong `docs/design/GD4/sung/`.

Cần Python 3; hai tệp mô phỏng cần thêm `numpy`. Chạy từ gốc repo.

| Tệp | Việc |
|---|---|
| `sung.py` | Số thật của 20 khẩu và công thức tính sáu thanh điểm 0 đến 100 |
| `phu_kien.py` | Số của từng món, khẩu nào lắp được món nào, hàm `lap()` ra súng sau khi lắp |
| `ma_mon.py` | Mã, khóa chuỗi, hình của từng phụ kiện; tỉ lệ trạng thái xấu TẠM theo nhóm súng |
| `xuat.py` | Ghi `so-sung.json`, `mau-kiem-lap.json`, `bang-so.md` và hai tệp cho game: `src/Shared/Data/GunDefs.luau`, `Data/Attachments.luau`. Thêm `--kiem` thì chỉ so, lệch thì báo |
| `mo_phong.py` | Mô phỏng đấu súng 20 khẩu theo khoảng cách, khoảng 10 giây |
| `thu_phu_kien.py` | Thử từng món và mọi cách lắp, khoảng 30 giây trên máy bốn nhân |

```
python3 tools/gun-balance/xuat.py
python3 tools/gun-balance/xuat.py --kiem
python3 tools/gun-balance/mo_phong.py
python3 tools/gun-balance/thu_phu_kien.py
```

## Mô phỏng giả định gì

- Hai người đang chạy thì gặp nhau, mục tiêu đứng tại chỗ, 100 máu, giáp cấp 4 và đạn cấp 4, nhắm thân.
- Tay người bắn lệch trung bình 1,1 độ và ghìm được 60% cú giật; kính phóng to ghìm kém hơn.
- Khi ngắm, độ nở tâm chỉ tính 40%. Khi vừa đi vừa ngắm, mô phỏng không cộng phần lệch do đi.
- Súng nạp từng viên mất 0,9 giây mở đầu, rồi mới tính giây mỗi viên.
- Bắn không ngắm thì mục tiêu là vừa đi vừa bắn; mỗi khẩu tự chọn cách hạ nhanh hơn.

Chưa giả định nào được kiểm trong Roblox. Số bắn thử trong game khác mô phỏng thì tin game.
