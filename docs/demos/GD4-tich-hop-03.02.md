# 03.02 · Bảng hòm

Cổng 1 theo CX-043 và nguồn kinh tế GĐ4. [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `06f2455`.

Theo CX-003, so 7 cấp hòm và các nhánh rút đồ. Chạy mô phỏng, phân biệt bảng thiết kế với mã đang chạy.

Đã duyệt theo CX-043. Đồng bộ công cụ may.js, xuat.js, trang/trang.js, README và so-kinh-te.json từ e3e3c7c. Bản tích hợp chưa sửa các file này so với gốc chung. Thêm mô phỏng độc lập, không thay LootRoll của trận ở mục đối chiếu.

## Kết quả đối chiếu · CX-043

Đã nhập [bảng 7 cấp](../design/GD4/kinh-te/ty-le-hom.md), CX-003 và công cụ từ e3e3c7c. Số lượt trung bình từng cấp trên trang kinh tế đổi từ 1,5 / 2,5 / 3 / 4 / 4 / 5 / 6 thành 2 / 2 / 2,25 / 2,5 / 2,5 / 2,75 / 3. Số cân bằng TẠM.

Chạy node tools/economy/kiem-ty-le-hom.js với hạt giống 302. 14 triệu hòm, một triệu mỗi cặp cấp và trạng thái thẻ. Tất cả hàng khớp số trong bảng. Tần suất nhóm, bậc, số lượt, ưu tiên thẻ và gặp bậc 7 nằm trong sáu sai số chuẩn. Hòm cấp 7 thường gặp bậc 7 ở 5,0263% so với 4,9993% lý thuyết. Có thẻ đạt 6,6419% so với 6,6373%. Không mô phỏng phân bố thẻ trên map.

Đây là kiểm tra thiết kế. Trận hiện còn LootTables GĐ3 với 4 cấp, 1–2 / 2–3 / 2–4 / 3–5 lượt, chưa có bậc 5–7, sách và bảo đảm theo thẻ. Hồ Marlow dự kiến chỉ đặt hòm cấp 1–4. Theo dõi khi tích hợp loot và map. Không tự đổi tỷ lệ đang chạy.

node tools/economy/xuat.js --kiem đạt. 807/807 Lune, StyLua, Selene, hai build, check-places và xuất 1.007 khóa đạt. Không sửa code Studio.

### Số đo
```jsonl
{"tier":1,"card":0,"samples":1000000,"pulls":2000000,"rare":419,"expected":0.000399959999999977,"groups":[1000207,799558,150112,50123],"ranks":[562598,280274,109940,40142,5857,977,419],"priority":0}
{"tier":1,"card":1,"samples":1000000,"pulls":2000000,"rare":633,"expected":0.000599919999999976,"groups":[499313,400144,75304,25239],"ranks":[843592,419218,165502,59951,8877,1540,633],"priority":99944}
{"tier":2,"card":0,"samples":1000000,"pulls":2000000,"rare":817,"expected":0.0007998399999998851,"groups":[1000116,799882,149892,50110],"ranks":[348502,325077,190007,89605,40143,5964,818],"priority":0}
{"tier":2,"card":1,"samples":1000000,"pulls":2000000,"rare":1197,"expected":0.0011996799999999253,"groups":[499425,400285,75085,25205],"ranks":[522929,485514,285957,134710,60203,8914,1198],"priority":99660}
{"tier":3,"card":0,"samples":1000000,"pulls":2249589,"rare":2355,"expected":0.0022485002499998963,"groups":[1125149,899902,168424,56114],"ranks":[132630,270164,337594,224324,112598,45483,2356],"priority":0}
{"tier":3,"card":1,"samples":1000000,"pulls":2250486,"rare":3318,"expected":0.003247250500000076,"groups":[625477,499635,94190,31184],"ranks":[191711,390509,485984,325268,163284,65399,3322],"priority":124870}
{"tier":4,"card":0,"samples":1000000,"pulls":2500265,"rare":6108,"expected":0.005988486911999935,"groups":[1250526,1000696,186510,62533],"ranks":[50299,125182,299615,349555,276094,143662,6119],"priority":0}
{"tier":4,"card":1,"samples":1000000,"pulls":2500283,"rare":8365,"expected":0.008379853823999972,"groups":[749928,600353,112446,37556],"ranks":[69741,175264,420264,490596,384541,201146,8376],"priority":150112}
{"tier":5,"card":0,"samples":1000000,"pulls":2500027,"rare":14079,"expected":0.014061245181062554,"groups":[1249629,1000191,187379,62828],"ranks":[24885,74628,200270,349656,350898,235145,14147],"priority":0}
{"tier":5,"card":1,"samples":1000000,"pulls":2499973,"rare":19856,"expected":0.019663451612125016,"groups":[750158,599808,112501,37506],"ranks":[35038,104698,280114,489051,490369,330913,19975],"priority":149716}
{"tier":6,"card":0,"samples":1000000,"pulls":2749924,"rare":30662,"expected":0.03062216162109377,"groups":[1375518,1099272,206460,68674],"ranks":[13849,41390,124111,330466,452413,382317,30972],"priority":0}
{"tier":6,"card":1,"samples":1000000,"pulls":2750384,"rare":41831,"expected":0.0416517451171875,"groups":[875654,700095,130740,43895],"ranks":[19115,56295,169368,449522,618730,520255,42369],"priority":175410}
{"tier":7,"card":0,"samples":1000000,"pulls":3000000,"rare":50263,"expected":0.04999296227737504,"groups":[1500234,1199387,225009,75370],"ranks":[7360,22656,75100,253832,495873,594292,51121],"priority":0}
{"tier":7,"card":1,"samples":1000000,"pulls":3000000,"rare":66419,"expected":0.06637322705475013,"groups":[1000069,799679,150224,50028],"ranks":[10012,29806,100657,339878,659626,792209,67881],"priority":199490}

```
