# Bảng số 20 khẩu và phụ kiện

Tệp sinh bằng `python3 tools/gun-balance/xuat.py`, không sửa tay. Số thật để code đọc nằm ở `so-sung.json`; tên cột dưới đây là tên trường trong tệp đó. Góc tính bằng độ (bán kính nón), khoảng cách bằng stud, thời gian bằng giây.

## Sát thương và nhịp bắn

| Khẩu | damage | pellets | rpm | magazine | reloadTime | bulletSpeed | start | stop | minMul | range | noise | fireModes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Glock 17 | 14 | 1 | 380 | 17 | 1,3 | 450 | 22 | 65 | 0,4 | 250 | 60 | semi |
| Colt Python | 42 | 1 | 130 | 6 | 2,6 | 520 | 38 | 105 | 0,45 | 300 | 85 | semi |
| Desert Eagle | 42 | 1 | 150 | 7 | 1,6 | 560 | 34 | 95 | 0,45 | 300 | 95 | semi |
| Uzi | 12 | 1 | 920 | 20 | 1,6 | 480 | 20 | 55 | 0,35 | 250 | 75 | auto, semi |
| MP5 | 14 | 1 | 760 | 30 | 1,8 | 520 | 30 | 85 | 0,42 | 300 | 70 | auto, burst, semi |
| P90 | 12 | 1 | 900 | 50 | 2,3 | 560 | 32 | 88 | 0,42 | 300 | 72 | auto, semi |
| Vector | 12 | 1 | 1000 | 33 | 1,6 | 500 | 22 | 58 | 0,35 | 250 | 72 | auto, burst, semi |
| Súng săn hai nòng | 6,6 | 10 | 200 | 2 | 2,4 | 420 | 14 | 40 | 0,2 | 120 | 120 | semi, both |
| Remington 870 (mỗi viên) | 6,6 | 10 | 105 | 5 | 0,5 | 440 | 18 | 50 | 0,25 | 150 | 110 | semi |
| SPAS-12 (mỗi viên) | 6,6 | 10 | 140 | 8 | 0,5 | 440 | 16 | 46 | 0,22 | 150 | 112 | semi, pump |
| AK-47 | 25 | 1 | 420 | 30 | 2,2 | 640 | 80 | 180 | 0,55 | 450 | 130 | auto, semi |
| M4A1 | 20 | 1 | 600 | 30 | 1,9 | 680 | 80 | 175 | 0,55 | 450 | 120 | auto, burst, semi |
| AUG | 20 | 1 | 570 | 30 | 2,3 | 740 | 105 | 215 | 0,6 | 500 | 118 | auto, semi |
| SCAR-L | 21 | 1 | 550 | 30 | 2 | 690 | 90 | 190 | 0,58 | 450 | 122 | auto, semi |
| Kar98k | 78 | 1 | 40 | 5 | 2,6 | 900 | 220 | 500 | 0,88 | 900 | 170 | semi |
| SVD | 68 | 1 | 60 | 10 | 2,4 | 880 | 160 | 420 | 0,8 | 900 | 165 | semi |
| AWM | 82 | 1 | 42 | 5 | 2,6 | 1100 | 300 | 700 | 0,92 | 1000 | 190 | semi |
| RPK | 23 | 1 | 520 | 40 | 2,9 | 650 | 70 | 160 | 0,55 | 400 | 135 | auto, semi |
| M249 | 19 | 1 | 640 | 100 | 4,8 | 660 | 65 | 150 | 0,5 | 400 | 145 | auto |
| M134 | 12 | 1 | 1300 | 200 | 5 | 640 | 55 | 150 | 0,5 | 350 | 190 | auto |

## Giật và nở tâm

| Khẩu | recoilPitch | recoilYaw | recoilPitchSemi | recoilYawSemi | recoilRecover | bloomPerShot | bloomMax | bloomRecover |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Glock 17 | 0,62 | 0,25 | 0,62 | 0,25 | 10 | 0,3 | 2,2 | 8 |
| Colt Python | 2,7 | 0,5 | 2,7 | 0,5 | 8 | 0,7 | 3 | 6 |
| Desert Eagle | 2,9 | 0,6 | 2,9 | 0,6 | 8 | 0,75 | 3,2 | 6 |
| Uzi | 0,62 | 0,45 | 0,53 | 0,38 | 10 | 0,12 | 1,8 | 9 |
| MP5 | 0,38 | 0,2 | 0,32 | 0,17 | 10 | 0,11 | 1,6 | 9 |
| P90 | 0,38 | 0,24 | 0,32 | 0,2 | 10 | 0,1 | 1,6 | 9 |
| Vector | 0,3 | 0,18 | 0,26 | 0,15 | 10 | 0,09 | 1,5 | 9 |
| Súng săn hai nòng | 4,2 | 0,8 | 4,2 | 0,8 | 6 | 0,6 | 2 | 5 |
| Remington 870 | 3,4 | 0,6 | 3,4 | 0,6 | 6 | 0,5 | 2 | 5 |
| SPAS-12 | 3 | 0,6 | 3 | 0,6 | 6 | 0,45 | 2 | 5 |
| AK-47 | 1 | 0,42 | 0,85 | 0,36 | 7 | 0,22 | 2,6 | 7 |
| M4A1 | 0,55 | 0,26 | 0,47 | 0,22 | 8 | 0,17 | 2,4 | 7 |
| AUG | 0,52 | 0,24 | 0,44 | 0,2 | 8 | 0,16 | 2,3 | 7 |
| SCAR-L | 0,4 | 0,18 | 0,34 | 0,15 | 8 | 0,14 | 2,2 | 7 |
| Kar98k | 3,6 | 0,5 | 3,6 | 0,5 | 5 | 0,6 | 3,5 | 4 |
| SVD | 2,9 | 0,6 | 2,9 | 0,6 | 5 | 0,55 | 3,5 | 4 |
| AWM | 3,4 | 0,4 | 3,4 | 0,4 | 5 | 0,6 | 3,5 | 4 |
| RPK | 0,78 | 0,36 | 0,66 | 0,31 | 6 | 0,09 | 1,6 | 6 |
| M249 | 0,62 | 0,34 |  |  | 6 | 0,06 | 1,2 | 6 |
| M134 | 0,16 | 0,2 |  |  | 6 | 0,01 | 0,4 | 6 |

## Độ lệch

| Khẩu | stand | walk | sprint | aim | pelletSpread |
| --- | --- | --- | --- | --- | --- |
| Glock 17 | 1,9 | 2,4 | 3,3 | 0,35 |  |
| Colt Python | 2,4 | 3,2 | 4,3 | 0,16 |  |
| Desert Eagle | 2,6 | 3,4 | 4,5 | 0,2 |  |
| Uzi | 1,6 | 2 | 2,6 | 0,5 |  |
| MP5 | 1,2 | 1,6 | 2,2 | 0,28 |  |
| P90 | 1,3 | 1,65 | 2,2 | 0,32 |  |
| Vector | 1,1 | 1,45 | 2 | 0,32 |  |
| Súng săn hai nòng | 0,5 | 1 | 1,7 | 0,3 | 4,8 |
| Remington 870 | 0,5 | 1 | 1,7 | 0,3 | 4,2 |
| SPAS-12 | 0,5 | 1 | 1,7 | 0,3 | 4,5 |
| AK-47 | 3,5 | 4,6 | 5,9 | 0,26 |  |
| M4A1 | 3 | 4 | 5,2 | 0,22 |  |
| AUG | 2,9 | 3,8 | 4,9 | 0,15 |  |
| SCAR-L | 3 | 3,9 | 5 | 0,17 |  |
| Kar98k | 10 | 12,4 | 14,5 | 0,06 |  |
| SVD | 9 | 11,2 | 13,2 | 0,1 |  |
| AWM | 12 | 14,6 | 17 | 0,03 |  |
| RPK | 4 | 5,4 | 7 | 0,27 |  |
| M249 | 4,4 | 5,8 | 7,4 | 0,3 |  |
| M134 | 1,3 | 1,8 | 4,8 |  |  |

## Thao tác

| Khẩu | aimTime | sprintFireDelay | moveMul | drawTime | holsterTime | spinUpTime | weight |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Glock 17 | 0,15 | 0,09 | 1 | 0,28 | 0,22 |  | 0,9 |
| Colt Python | 0,21 | 0,13 | 1 | 0,36 | 0,28 |  | 1,3 |
| Desert Eagle | 0,2 | 0,13 | 0,99 | 0,36 | 0,28 |  | 2 |
| Uzi | 0,19 | 0,09 | 1 | 0,42 | 0,32 |  | 2,8 |
| MP5 | 0,2 | 0,1 | 0,99 | 0,45 | 0,34 |  | 2,9 |
| P90 | 0,21 | 0,11 | 0,98 | 0,48 | 0,36 |  | 3 |
| Vector | 0,19 | 0,09 | 1 | 0,42 | 0,32 |  | 3,1 |
| Súng săn hai nòng | 0,24 | 0,11 | 0,97 | 0,52 | 0,4 |  | 3,2 |
| Remington 870 | 0,26 | 0,11 | 0,95 | 0,58 | 0,44 |  | 3,4 |
| SPAS-12 | 0,29 | 0,13 | 0,93 | 0,64 | 0,48 |  | 4,2 |
| AK-47 | 0,31 | 0,22 | 0,92 | 0,64 | 0,5 |  | 3,9 |
| M4A1 | 0,28 | 0,2 | 0,94 | 0,58 | 0,46 |  | 3,3 |
| AUG | 0,3 | 0,21 | 0,93 | 0,6 | 0,47 |  | 3,6 |
| SCAR-L | 0,29 | 0,205 | 0,93 | 0,6 | 0,47 |  | 3,6 |
| Kar98k | 0,44 | 0,31 | 0,88 | 0,84 | 0,64 |  | 4 |
| SVD | 0,42 | 0,3 | 0,88 | 0,82 | 0,62 |  | 4,5 |
| AWM | 0,52 | 0,37 | 0,85 | 1 | 0,76 |  | 6,2 |
| RPK | 0,43 | 0,3 | 0,85 | 0,88 | 0,68 |  | 5 |
| M249 | 0,5 | 0,35 | 0,8 | 1,05 | 0,82 |  | 7,5 |
| M134 |  | 0,45 | 0,7 | 1,4 | 1,1 | 1 | 14 |

## Điểm 0 đến 100 trên thẻ súng

| Khẩu | damage | range | control | handling | stability | accuracy |
| --- | --- | --- | --- | --- | --- | --- |
| Glock 17 | 14 | 7 | 54 | 100 | 64 | 48 |
| Colt Python | 42 | 13 | 12 | 88 | 36 | 76 |
| Desert Eagle | 42 | 11 | 10 | 92 | 34 | 70 |
| Uzi | 12 | 7 | 50 | 94 | 90 | 25 |
| MP5 | 14 | 10 | 67 | 91 | 92 | 60 |
| P90 | 12 | 11 | 66 | 87 | 96 | 53 |
| Vector | 12 | 7 | 74 | 94 | 99 | 54 |
| Súng săn hai nòng | 66 | 5 | 0 | 83 | 45 | 8 |
| Remington 870 | 66 | 6 | 5 | 79 | 50 | 9 |
| SPAS-12 | 66 | 5 | 9 | 67 | 53 | 8 |
| AK-47 | 25 | 27 | 39 | 69 | 61 | 60 |
| M4A1 | 20 | 27 | 57 | 75 | 70 | 66 |
| AUG | 20 | 35 | 59 | 71 | 73 | 77 |
| SCAR-L | 21 | 30 | 67 | 73 | 77 | 74 |
| Kar98k | 78 | 73 | 4 | 49 | 11 | 82 |
| SVD | 68 | 53 | 10 | 52 | 17 | 77 |
| AWM | 82 | 100 | 6 | 36 | 8 | 83 |
| RPK | 23 | 23 | 46 | 46 | 80 | 57 |
| M249 | 19 | 22 | 52 | 25 | 81 | 52 |
| M134 | 12 | 18 | 86 | 0 | 97 | 15 |

## Phụ kiện của từng khẩu

Phần đổi so với đồ gốc đang có trên súng. Dấu phần trăm nhân vào số của khẩu, còn lại cộng thẳng.

### Glock 17

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Đầu nòng | Bù giật | giật dọc -8%; giật ngang -25%; tiếng súng +8%; nâng ngắm (giây) +0,008; nặng (kg) +0,1 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Báng | Báng gập súng lục | giật dọc -28%; nở tâm -20%; nâng ngắm (giây) +0,045; rút súng (giây) +0,12; nặng (kg) +0,4 |
| Băng đạn | Băng dài, 33 viên | 33 viên; thay đạn +10%; nâng ngắm (giây) +0,01; nặng (kg) +0,2 |
| Băng đạn | Băng trống, hộp lớn, 50 viên | 50 viên; thay đạn +35%; nâng ngắm (giây) +0,035; tốc độ đi -0,02; nặng (kg) +0,8 |

### Colt Python

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Nòng | Nòng vừa | giật dọc -3,6%; tầm bắn +9%; tốc độ đạn +6%; nâng ngắm (giây) +0,0132; rút súng (giây) +0,03; nặng (kg) +0,21 |
| Nòng | Nòng dài | giật dọc -7,2%; tầm bắn +18%; tốc độ đạn +12%; nâng ngắm (giây) +0,0264; rút súng (giây) +0,06; nặng (kg) +0,42 |

### Desert Eagle

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Nòng | Nòng dài | giật dọc -6%; tầm bắn +15%; tốc độ đạn +10%; nâng ngắm (giây) +0,022; rút súng (giây) +0,05; nặng (kg) +0,35 |
| Băng đạn | Băng dài, 10 viên | 10 viên; thay đạn +10%; nâng ngắm (giây) +0,01; nặng (kg) +0,2 |

### Uzi

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Lăng trụ ngắn | phóng 2; lệch khi ngắm -18%; nâng ngắm (giây) +0,038; nặng (kg) +0,3 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Kính | Hai nấc phóng | phóng 1,25 và 4; lệch khi ngắm -20%; nâng ngắm (giây) +0,082; nặng (kg) +0,7 |
| Kính | Ống dài | phóng 6; lệch khi ngắm -30%; nâng ngắm (giây) +0,105; nặng (kg) +0,7 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Nòng | Nòng dài | giật dọc -6%; tầm bắn +15%; tốc độ đạn +10%; nâng ngắm (giây) +0,022; rút súng (giây) +0,05; nặng (kg) +0,35 |
| Báng | Gỗ | giật dọc -20%; nở tâm -12%; nâng ngắm (giây) +0,026; rút súng (giây) +0,06; tốc độ đi -0,01; nặng (kg) +0,7 |
| Báng | Rút | giật dọc -12%; nở tâm -14%; lệch khi di chuyển -8%; nâng ngắm (giây) +0,024; rút súng (giây) +0,06; nặng (kg) +0,5 |
| Báng | Không báng | giật dọc +23%; nở tâm +14%; lệch khi di chuyển +20%; nâng ngắm (giây) -0,019; rút súng (giây) -0,06; tốc độ đi +0,03; nặng (kg) -0,4 |
| Băng đạn | Băng dài, 25 viên | 25 viên; thay đạn +10%; nâng ngắm (giây) +0,01; nặng (kg) +0,2 |
| Băng đạn | Băng dài, 32 viên | 32 viên; thay đạn +10%; nâng ngắm (giây) +0,01; nặng (kg) +0,2 |

### MP5

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Ống dài | phóng 6; lệch khi ngắm -30%; nâng ngắm (giây) +0,105; nặng (kg) +0,7 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Báng | Cố định | giật dọc -8%; nở tâm +2%; lệch khi di chuyển +8%; nâng ngắm (giây) +0,002; tốc độ đi -0,01; nặng (kg) +0,2 |
| Báng | Gập | giật dọc +12%; nở tâm +14%; lệch khi di chuyển +8%; nâng ngắm (giây) -0,024; rút súng (giây) -0,06; nặng (kg) -0,5 |
| Báng | Nắp đuôi | giật dọc +35%; nở tâm +28%; lệch khi di chuyển +28%; nâng ngắm (giây) -0,043; rút súng (giây) -0,12; tốc độ đi +0,03; nặng (kg) -0,9 |
| Băng đạn | Băng ngắn, 20 viên | 20 viên; thay đạn -15%; nâng ngắm (giây) -0,012; nặng (kg) -0,1 |
| Băng đạn | Hai băng kẹp đôi, 30 viên | 30 viên; thay đạn -25%; nâng ngắm (giây) +0,02; nặng (kg) +0,4 |
| Băng đạn | Băng trống, hộp lớn, 60 viên | 60 viên; thay đạn +35%; nâng ngắm (giây) +0,035; tốc độ đi -0,02; nặng (kg) +0,8 |

### P90

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Lăng trụ ngắn | phóng 2; lệch khi ngắm -18%; nâng ngắm (giây) +0,038; nặng (kg) +0,3 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Kính | Hai nấc phóng | phóng 1,25 và 4; lệch khi ngắm -20%; nâng ngắm (giây) +0,082; nặng (kg) +0,7 |
| Kính | Ống dài | phóng 6; lệch khi ngắm -30%; nâng ngắm (giây) +0,105; nặng (kg) +0,7 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Nòng | Nòng dài | giật dọc -6%; tầm bắn +15%; tốc độ đạn +10%; nâng ngắm (giây) +0,022; rút súng (giây) +0,05; nặng (kg) +0,35 |
| Báng | Đế dày | giật dọc -12%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |

### Vector

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Lăng trụ ngắn | phóng 2; lệch khi ngắm -18%; nâng ngắm (giây) +0,038; nặng (kg) +0,3 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Kính | Hai nấc phóng | phóng 1,25 và 4; lệch khi ngắm -20%; nâng ngắm (giây) +0,082; nặng (kg) +0,7 |
| Kính | Ống dài | phóng 6; lệch khi ngắm -30%; nâng ngắm (giây) +0,105; nặng (kg) +0,7 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Báng | Rút | giật dọc -12%; nở tâm -14%; lệch khi di chuyển -8%; nâng ngắm (giây) +0,024; rút súng (giây) +0,06; nặng (kg) +0,5 |
| Báng | Cố định | giật dọc -20%; nở tâm -12%; nâng ngắm (giây) +0,026; rút súng (giây) +0,06; tốc độ đi -0,01; nặng (kg) +0,7 |
| Băng đạn | Băng ngắn, 17 viên | 17 viên; thay đạn -15%; nâng ngắm (giây) -0,012; nặng (kg) -0,1 |
| Băng đạn | Băng trống, hộp lớn, 50 viên | 50 viên; thay đạn +35%; nâng ngắm (giây) +0,035; tốc độ đi -0,02; nặng (kg) +0,8 |

### Súng săn hai nòng

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Đầu nòng | Ống siết chùm | chùm bi -20%; nâng ngắm (giây) +0,015; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Nòng | Nòng ngắn | giật dọc +6%; tầm bắn -15%; tốc độ đạn -10%; nâng ngắm (giây) -0,022; rút súng (giây) -0,05; nặng (kg) -0,35 |
| Báng | Nhựa | giật dọc +13%; nở tâm +6%; nâng ngắm (giây) -0,016; tốc độ đi +0,02; nặng (kg) -0,6 |
| Báng | Tay cầm ngắn | giật dọc +43%; nở tâm +26%; lệch khi di chuyển +20%; nâng ngắm (giây) -0,045; rút súng (giây) -0,12; tốc độ đi +0,04; nặng (kg) -1,1 |

### Remington 870

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Đầu nòng | Răng cưa | giật dọc -15%; tầm bắn -8%; nặng (kg) +0,1 |
| Báng | Nhựa | giật dọc +13%; nở tâm +6%; nâng ngắm (giây) -0,016; tốc độ đi +0,02; nặng (kg) -0,6 |
| Báng | Gập | giật dọc +20%; nở tâm +12%; nâng ngắm (giây) -0,026; rút súng (giây) -0,06; tốc độ đi +0,01; nặng (kg) -0,7 |
| Báng | Tay cầm ngắn | giật dọc +43%; nở tâm +26%; lệch khi di chuyển +20%; nâng ngắm (giây) -0,045; rút súng (giây) -0,12; tốc độ đi +0,04; nặng (kg) -1,1 |
| Băng đạn | Ống đạn nối dài, 7 viên | 7 viên; nâng ngắm (giây) +0,015; tốc độ đi -0,01; nặng (kg) +0,3 |

### SPAS-12

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Lăng trụ ngắn | phóng 2; lệch khi ngắm -18%; nâng ngắm (giây) +0,038; nặng (kg) +0,3 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Kính | Hai nấc phóng | phóng 1,25 và 4; lệch khi ngắm -20%; nâng ngắm (giây) +0,082; nặng (kg) +0,7 |
| Kính | Ống dài | phóng 6; lệch khi ngắm -30%; nâng ngắm (giây) +0,105; nặng (kg) +0,7 |
| Đầu nòng | Nòng nối dài (SPAS-12) | tầm bắn +15%; chùm bi -10%; nâng ngắm (giây) +0,022; rút súng (giây) +0,05; nặng (kg) +0,3 |
| Đầu nòng | Mỏ vịt | chùm bi ngang +35%; chùm bi dọc -35%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Răng cưa | giật dọc -15%; tầm bắn -8%; nặng (kg) +0,1 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Báng | Cố định | giật dọc -20%; nở tâm -12%; nâng ngắm (giây) +0,026; rút súng (giây) +0,06; tốc độ đi -0,01; nặng (kg) +0,7 |

### AK-47

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Lăng trụ ngắn | phóng 2; lệch khi ngắm -18%; nâng ngắm (giây) +0,038; nặng (kg) +0,3 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Kính | PSO | phóng 4; lệch khi ngắm -24%; nâng ngắm (giây) +0,064; nặng (kg) +0,6 |
| Đầu nòng | Bù giật | giật dọc -8%; giật ngang -25%; tiếng súng +8%; nâng ngắm (giây) +0,008; nặng (kg) +0,1 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Báng | Gập | giật dọc +20%; nở tâm +12%; nâng ngắm (giây) -0,026; rút súng (giây) -0,06; tốc độ đi +0,01; nặng (kg) -0,7 |
| Báng | Rút | giật dọc +8%; nở tâm -2%; lệch khi di chuyển -8%; nâng ngắm (giây) -0,002; tốc độ đi +0,01; nặng (kg) -0,2 |
| Băng đạn | Băng trống, hộp lớn, 60 viên | 60 viên; thay đạn +35%; nâng ngắm (giây) +0,035; tốc độ đi -0,02; nặng (kg) +0,8 |

### M4A1

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Lăng trụ ngắn | phóng 2; lệch khi ngắm -18%; nâng ngắm (giây) +0,038; nặng (kg) +0,3 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Kính | Hai nấc phóng | phóng 1,25 và 4; lệch khi ngắm -20%; nâng ngắm (giây) +0,082; nặng (kg) +0,7 |
| Kính | Ống dài | phóng 6; lệch khi ngắm -30%; nâng ngắm (giây) +0,105; nặng (kg) +0,7 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Báng | Khung | giật dọc +10%; nở tâm +8%; lệch khi di chuyển +8%; nâng ngắm (giây) -0,022; tốc độ đi +0,015; nặng (kg) -0,4 |
| Báng | Ngắn | giật dọc +12%; nở tâm +14%; lệch khi di chuyển +8%; nâng ngắm (giây) -0,024; rút súng (giây) -0,06; nặng (kg) -0,5 |
| Băng đạn | Băng trống, hộp lớn, 60 viên | 60 viên; thay đạn +35%; nâng ngắm (giây) +0,035; tốc độ đi -0,02; nặng (kg) +0,8 |

### AUG

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Lăng trụ ngắn | phóng 2; lệch khi ngắm -18%; nâng ngắm (giây) +0,038; nặng (kg) +0,3 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Kính | Hai nấc phóng | phóng 1,25 và 4; lệch khi ngắm -20%; nâng ngắm (giây) +0,082; nặng (kg) +0,7 |
| Kính | Ống dài | phóng 6; lệch khi ngắm -30%; nâng ngắm (giây) +0,105; nặng (kg) +0,7 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Nòng | Nòng dài | giật dọc -6%; tầm bắn +15%; tốc độ đạn +10%; nâng ngắm (giây) +0,022; rút súng (giây) +0,05; nặng (kg) +0,35 |
| Nòng | Nòng vừa | giật dọc +3%; tầm bắn -7,5%; tốc độ đạn -5%; nâng ngắm (giây) -0,011; rút súng (giây) -0,025; nặng (kg) -0,175 |
| Nòng | Nòng ngắn | giật dọc +6%; tầm bắn -15%; tốc độ đạn -10%; nâng ngắm (giây) -0,022; rút súng (giây) -0,05; nặng (kg) -0,35 |
| Báng | Đệm lưới | giật dọc -12%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Báng | Yên áp má | nở tâm -14%; lệch khi ngắm -6%; nâng ngắm (giây) +0,014; nặng (kg) +0,2 |
| Băng đạn | Băng dài, 42 viên | 42 viên; thay đạn +10%; nâng ngắm (giây) +0,01; nặng (kg) +0,2 |

### SCAR-L

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Lăng trụ ngắn | phóng 2; lệch khi ngắm -18%; nâng ngắm (giây) +0,038; nặng (kg) +0,3 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Kính | Hai nấc phóng | phóng 1,25 và 4; lệch khi ngắm -20%; nâng ngắm (giây) +0,082; nặng (kg) +0,7 |
| Kính | Ống dài | phóng 6; lệch khi ngắm -30%; nâng ngắm (giây) +0,105; nặng (kg) +0,7 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Báng | Ủng | giật dọc -20%; nở tâm -12%; nâng ngắm (giây) +0,026; rút súng (giây) +0,06; tốc độ đi -0,01; nặng (kg) +0,7 |
| Báng | Rút | giật dọc -12%; nở tâm -14%; lệch khi di chuyển -8%; nâng ngắm (giây) +0,024; rút súng (giây) +0,06; nặng (kg) +0,5 |
| Báng | Hai thanh | giật dọc -2%; nở tâm -6%; nâng ngắm (giây) +0,002; rút súng (giây) +0,06; tốc độ đi +0,015; nặng (kg) +0,1 |
| Băng đạn | Băng trống, hộp lớn, 60 viên | 60 viên; thay đạn +35%; nâng ngắm (giây) +0,035; tốc độ đi -0,02; nặng (kg) +0,8 |

### Kar98k

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Lăng trụ ngắn | phóng 2; lệch khi ngắm -18%; nâng ngắm (giây) +0,038; nặng (kg) +0,3 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Kính | Hai nấc phóng | phóng 1,25 và 4; lệch khi ngắm -20%; nâng ngắm (giây) +0,082; nặng (kg) +0,7 |
| Kính | Ống dài | phóng 6; lệch khi ngắm -30%; nâng ngắm (giây) +0,105; nặng (kg) +0,7 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Báng | Nhựa | giật dọc +13%; nở tâm +6%; nâng ngắm (giây) -0,016; tốc độ đi +0,02; nặng (kg) -0,6 |
| Băng đạn | Băng dài, 10 viên | 10 viên; thay đạn +10%; nâng ngắm (giây) +0,01; nặng (kg) +0,2 |

### SVD

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Lăng trụ ngắn | phóng 2; lệch khi ngắm -18%; nâng ngắm (giây) +0,038; nặng (kg) +0,3 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Kính | Hai nấc phóng | phóng 1,25 và 4; lệch khi ngắm -20%; nâng ngắm (giây) +0,082; nặng (kg) +0,7 |
| Kính | Ống dài | phóng 6; lệch khi ngắm -30%; nâng ngắm (giây) +0,105; nặng (kg) +0,7 |
| Kính | PSO | phóng 4; lệch khi ngắm -24%; nâng ngắm (giây) +0,064; nặng (kg) +0,6 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Báng | Nhựa | giật dọc +13%; nở tâm +6%; nâng ngắm (giây) -0,016; tốc độ đi +0,02; nặng (kg) -0,6 |
| Báng | Gập | giật dọc +20%; nở tâm +12%; nâng ngắm (giây) -0,026; rút súng (giây) -0,06; tốc độ đi +0,01; nặng (kg) -0,7 |
| Băng đạn | Băng dài, 20 viên | 20 viên; thay đạn +10%; nâng ngắm (giây) +0,01; nặng (kg) +0,2 |

### AWM

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Lăng trụ ngắn | phóng 2; lệch khi ngắm -18%; nâng ngắm (giây) +0,038; nặng (kg) +0,3 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Kính | Hai nấc phóng | phóng 1,25 và 4; lệch khi ngắm -20%; nâng ngắm (giây) +0,082; nặng (kg) +0,7 |
| Kính | Ống dài | phóng 6; lệch khi ngắm -30%; nâng ngắm (giây) +0,105; nặng (kg) +0,7 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Báng | Nhôm gập | giật dọc +20%; nở tâm +12%; nâng ngắm (giây) -0,026; rút súng (giây) -0,06; tốc độ đi +0,01; nặng (kg) -0,7 |
| Băng đạn | Băng dài, 10 viên | 10 viên; thay đạn +10%; nâng ngắm (giây) +0,01; nặng (kg) +0,2 |

### RPK

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Lăng trụ ngắn | phóng 2; lệch khi ngắm -18%; nâng ngắm (giây) +0,038; nặng (kg) +0,3 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Kính | Hai nấc phóng | phóng 1,25 và 4; lệch khi ngắm -20%; nâng ngắm (giây) +0,082; nặng (kg) +0,7 |
| Kính | Ống dài | phóng 6; lệch khi ngắm -30%; nâng ngắm (giây) +0,105; nặng (kg) +0,7 |
| Kính | PSO | phóng 4; lệch khi ngắm -24%; nâng ngắm (giây) +0,064; nặng (kg) +0,6 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Báng | Nhựa | giật dọc +13%; nở tâm +6%; nâng ngắm (giây) -0,016; tốc độ đi +0,02; nặng (kg) -0,6 |
| Báng | Gập | giật dọc +20%; nở tâm +12%; nâng ngắm (giây) -0,026; rút súng (giây) -0,06; tốc độ đi +0,01; nặng (kg) -0,7 |
| Băng đạn | Băng trống, hộp lớn, 75 viên | 75 viên; thay đạn +35%; nâng ngắm (giây) +0,035; tốc độ đi -0,02; nặng (kg) +0,8 |

### M249

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Chấm đỏ nhỏ | phóng 1,25; lệch khi ngắm -6%; nâng ngắm (giây) +0,008; nặng (kg) +0,05 |
| Kính | Chấm đỏ hộp | phóng 1,25; lệch khi ngắm -8%; nâng ngắm (giây) +0,012; nặng (kg) +0,1 |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Toàn ảnh | phóng 1,25; lệch khi ngắm -12%; nâng ngắm (giây) +0,02; nặng (kg) +0,3 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Kính | Lăng trụ ngắn | phóng 2; lệch khi ngắm -18%; nâng ngắm (giây) +0,038; nặng (kg) +0,3 |
| Kính | Ống ngắn | phóng 3; lệch khi ngắm -22%; nâng ngắm (giây) +0,052; nặng (kg) +0,4 |
| Kính | Lăng kính 4x | phóng 4; lệch khi ngắm -26%; nâng ngắm (giây) +0,07; nặng (kg) +0,5 |
| Kính | Hai nấc phóng | phóng 1,25 và 4; lệch khi ngắm -20%; nâng ngắm (giây) +0,082; nặng (kg) +0,7 |
| Kính | Ống dài | phóng 6; lệch khi ngắm -30%; nâng ngắm (giây) +0,105; nặng (kg) +0,7 |
| Đầu nòng | Giảm thanh | tầm bắn +8%; tốc độ đạn +5%; tiếng súng -65%; nâng ngắm (giây) +0,035; rút súng (giây) +0,08; nặng (kg) +0,4 |
| Đầu nòng | Chụp lửa | nở tâm -25%; nâng ngắm (giây) +0,01; nặng (kg) +0,1 |
| Đầu nòng | Hãm giật | giật dọc -22%; giật ngang -10%; tiếng súng +15%; nâng ngắm (giây) +0,014; nặng (kg) +0,15 |
| Báng | Rút | giật dọc +8%; nở tâm -2%; lệch khi di chuyển -8%; nâng ngắm (giây) -0,002; tốc độ đi +0,01; nặng (kg) -0,2 |
| Báng | Ống nhẹ | giật dọc +18%; nở tâm +6%; nâng ngắm (giây) -0,024; tốc độ đi +0,025; nặng (kg) -0,6 |
| Băng đạn | Băng ngắn, 75 viên | 75 viên; thay đạn -15%; nâng ngắm (giây) -0,012; nặng (kg) -0,1 |
| Băng đạn | Băng rời nhỏ, 30 viên | 30 viên; thay đạn -40%; nâng ngắm (giây) -0,03; tốc độ đi +0,02; nặng (kg) -1,5 |

### M134

| Chỗ | Món | Đổi |
| --- | --- | --- |
| Kính | Phản xạ hở | phóng 1,25; lệch khi ngắm -10%; nâng ngắm (giây) +0,016; nặng (kg) +0,15 |
| Kính | Chấm đỏ ống ngắn | phóng 1,5; lệch khi ngắm -15%; nâng ngắm (giây) +0,026; nặng (kg) +0,2 |
| Đầu nòng | Ống đục lỗ (M134) | giật dọc -15%; giật ngang -15%; tiếng súng +8%; nặng (kg) +0,4 |
| Đầu nòng | Ống xẻ khe (M134) | tầm bắn -5%; tiếng súng -10%; nặng (kg) +0,3 |
| Nòng | Nòng dài | giật dọc -6%; tầm bắn +15%; tốc độ đạn +10%; nâng ngắm (giây) +0,022; rút súng (giây) +0,05; nặng (kg) +0,35 |
| Nòng | Nòng ngắn | giật dọc +6%; tầm bắn -15%; tốc độ đạn -10%; nâng ngắm (giây) -0,022; rút súng (giây) -0,05; nặng (kg) -0,35 |
| Băng đạn | Băng trống, hộp lớn, 400 viên | 400 viên; thay đạn +35%; nâng ngắm (giây) +0,035; tốc độ đi -0,02; nặng (kg) +0,8 |
