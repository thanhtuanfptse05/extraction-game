// Thay đổi chung của bản 2D. Ai mở Ban-quy-hoach-2D.html cũng thấy những gì ghi ở đây.
// Trước khi ghi: đọc lại tệp này, giữ nguyên dòng của người khác, thêm dòng mới ở cuối "sua". Các dòng chạy từ trên xuống.
//   { "mon": 2663, "x": 1746, "z": 655, "goc": 164 }          đặt một món vào chỗ mới (số món: xem HUONG-DAN-AI.md)
//   { "mon": [2577, 2578], "dx": 4, "dz": -2, "xoay": 15 }     dời, xoay nhiều món cùng lúc
//   { "nha": "P11 Nhà bắc", "dx": -3 }  { "cum": "P11", "dx": 10 }   dời cả nhà, cả khu (chỉ hai bản Hồ Marlow)
//   { "xoa": [4119] }                                          bỏ món
//   { "them": ["hay_stack", 1715, 650, 30] }                   thêm món: mẫu, x, z, góc, cao độ (bỏ trống là sát đất)
// Chỉ hai bản Hồ Marlow (hòm, chỗ lính, quái, điểm vào, điểm rút cũng là món, sửa như mọi món):
//   { "mon": 7900, "mau": "hom_B5" }  { "mon": 300, "y": 2.5 }   đổi model hay cấp hòm, đổi cao độ
//   { "keo": "duong", "tai": [1950, -640], "toi": [1960, -620], "r": 40 }   nắn mép: duong, nuoc, doi hoặc tuan (đường lính tuần)
//   { "duong": "Trục bắc", "rong": 12 }  { "them_duong": { "ten": "Lối mới", "rong": 9, "diem": [[x, z], [x, z]] } }  { "xoa_duong": "Lối mới" }
//   { "them_nuoc": [[x, z], [x, z], [x, z]] }  { "xoa_nuoc": [x, z] }  { "them_doi": [[x, z], [x, z], [x, z]], "cao": 20 }  { "xoa_doi": [x, z] }
// Dòng nào cũng thêm được "ghi": "ai sửa, vì sao". Muốn bỏ một thay đổi thì xóa dòng đó.
window.THAY_DOI = {
  "can-cu": { "ban": "bbf9a98b", "sua": [
  ] },
  "ho-marlow": { "ban": "7bc0adf9", "sua": [
  ] },
  "ho-marlow-3": { "ban": "b4d08810", "sua": [
  ] },
}
