# Phiếu demo GĐ6.3 · Ghép âm thanh vào hoạt ảnh 20 khẩu súng

- **Mã task** GD6.3-tich-hop-am-thanh-sung
- **Trạng thái** Đã duyệt · Tuán ngày 02/01/2027 ghi “Đã duyệt tích hợp theo phiếu” và “Cho phép tải và cấp quyền cho Extraction Dev”. Tối đa 7 tệp âm thanh riêng tư, không mua thêm hạn mức, không publish game.
- **Người làm** Codex trên nhánh `codex/gd4-sung-am-thanh`, tiếp nhận ngày 02/01/2027.
- **Yêu cầu của Tuán** “giờ tích hợp toàn bộ âm thanh đã chốt vào game đi, nhớ khớp với hoạt ảnh của từng khẩu nhé”
- **Đầu vào** [Phiếu chọn và danh sách 338 bản](GD6.3-am-thanh-sung.md), [brief 20 khẩu](../tasks/GD4-chinh-sung.md), [thiết kế âm thanh mục 13](../design/thiet-ke-hop-nhat.md#13-giao-diện-đồ-họa-âm-thanh), [kế hoạch GĐ6.3](../ke-hoach-trien-khai.md). Phiếu nghe trước chỉ duyệt âm thanh và trình nghe cục bộ.

## Mục tiêu

Khi bấm cò, nhìn khóa nòng chuyển động, thấy vỏ bật ra hoặc nghe chốt băng gài vào, người chơi nghe đúng bản Tuán chọn cho khẩu đang cầm. Đồng đội, người ở xa và lính dùng đúng vị trí và trạng thái súng. Âm thanh theo hành động thực tế cả khi người chơi nhả cò, hủy nạp hoặc đổi súng.

## Sẽ làm

1. Đưa đủ 338 lựa chọn vào danh mục. Tên có tiền tố `m4` trong phiếu ánh xạ tới `m4a1` trong game. Đối chiếu mã và SHA-256 với `ABC-v2/Da-chot-20270101/manifest.json`. Đọc WAV mono 44.100 Hz. Không tự chọn lại bản A/B/C.
2. Tạo 7 tệp âm thanh, một tệp mỗi nhóm súng và một tệp dùng chung, lưu vị trí bắt đầu và kết thúc của từng mục theo số mẫu. Chừa khoảng lặng 0,24 giây giữa hai mục để kiểm hiện tượng lọt tiếng. Kiểm tệp và đo lại sau khi Roblox xử lý. Tệp dài nhất dự kiến khoảng 68,12 giây. Chỉ tải lên khi Tuán đồng ý riêng ở mục quyền dưới đây. [Giới hạn tệp Roblox](https://create.roblox.com/docs/cloud/guides/usage-assets) và [phát một đoạn bằng Sound](https://create.roblox.com/docs/reference/engine/classes/Sound#PlaybackRegion).
3. Giữ một bộ phát dưới [AudioController](../../src/Client/Controllers/AudioController.luau) và thanh SFX hiện có. Tải trước nhóm cần dùng, giới hạn tiếng đồng thời và ưu tiên tiếng của người chơi. Thiếu tệp thì bỏ qua an toàn. Phát tiếng gần hoặc xa từ nòng thật, chọn giảm thanh cho 17 khẩu có hỗ trợ. Giữ hiệu ứng tầm nghe của trang bị, không thay logic AI hay la bàn.
4. Dùng cùng khung và tốc độ mà [GunAnimController](../../src/Client/Controllers/GunAnimController.luau) truyền cho bộ phận súng. Đọc [GunClip](../../src/Shared/Models/GunClip.luau) ở 30 khung/giây và mốc riêng của từng khẩu. Quét mốc đi qua giữa hai khung, bù thời gian đầu tệp tới cú chạm, xử lý đúng khi tốc độ khung hình thấp hoặc đoạn nạp lặp lại. Hủy tiếng chờ và vòng lặp khi đổi súng, bị ngắt, chết, hồi sinh hoặc rời trận.
5. Phát một tiếng nổ cho mỗi lần bắn thực tế, kể cả khi nhiều viên chì hoặc cùng lúc có hình súng ở hai góc nhìn. [WeaponService](../../src/Server/Services/WeaponService.luau) đang gửi `ShotFired` theo đường đạn. Phân biệt phát bắn với từng đường đạn, giữ mọi vệt đạn. Không dùng thông báo la bàn thay cho tiếng của đồng đội. Máy chủ xác nhận phát bắn của người khác, lính và các va chạm. Tránh gửi vị trí nguồn cho người ngoài tầm nghe.
6. Bao phủ rút và cất, ngắm, đổi nấc kính, cò khô, đổi chế độ, nạp còn đạn và nạp từ rỗng, kiểm tra súng, lắp và tháo phụ kiện, đổi đạn, vỏ chạm nền, đạn lướt, va chạm theo vật liệu, người, giáp và bia. Phân biệt tiếng thao tác thành công với thao tác bị từ chối.

### Dùng bản ghép và tiếng rời

| Bộ đã duyệt | Số mục | Cách ghép |
|---|---:|---|
| Tác vụ | 88 | Dùng bản đã chọn cho từng phát đơn, giảm thanh, tiếng xa, cò khô và đổi chế độ |
| Bộ phận | 129 | Theo mốc của từng khẩu, cả vật rời và cơ cấu có vòng lặp |
| Dùng chung | 23 | Theo sự kiện thật của trang bị, vỏ đạn, đường đạn và va chạm |
| Đoạn ghép | 98 | Dùng đoạn nguyên hoặc trích đoạn nếu khớp chuyển động. Nếu nhịp thay đổi, xử lý theo từng phát và mốc. Giữ toàn bộ đoạn ghép làm chuẩn so sánh trong phép thử Studio. Không chồng đoạn ghép với tiếng rời của chính hành động đó |

Với lựa chọn khác nhau giữa đoạn ghép và tiếng rời, ưu tiên tiếng rời đúng mốc trong thao tác có thể ngắt. Ví dụ M4A1 nạp rỗng là A, riêng rút băng là C và gài băng là B. Đoạn kiểm tra súng trên trang nghe đã rút gọn, cần đưa từng tiếng về đúng khung trong hoạt ảnh dài. Không phát cố định cả loạt 8 viên khi nhả cò ở viên thứ hai.

- **Súng ngắn và tiểu liên** · Khóa trượt, búa, ổ xoay, vỗ cần MP5, băng ngang P90. Kiểm loạt 2 viên Vector và loạt 3 viên MP5, M4A1.
- **Súng săn và súng tỉa** · Hai nòng phân biệt một viên với cả hai. Remington 870 và SPAS-12 nạp từng viên, có thể ngắt. Kar98k và AWM tách phát nổ khỏi kéo khóa và hất vỏ. Không ép thời gian nạp giống nhau.
- **Súng máy** · Tách nắp hộp, dây và khóa M249. M134 dùng A cho lấy đà, quay đều, giảm tốc, hủy và B cho cơ cấu nạp. Nhả cò trước khi sẵn sàng không có tiếng nổ.

### Quyền tải tài nguyên

Xin duyệt riêng tối đa 7 tài nguyên âm thanh riêng tư và quyền dùng cho **Extraction Dev** theo [cấu hình hai place](../../src/Shared/Config/Places.luau). Kiểm tra chủ sở hữu, đúng universe trước khi gửi. Kiểm một tệp trước khi gửi phần còn lại, không tự mua hạn mức, không gửi lại bản đã có ID. Nếu chưa được duyệt tải lên thì chỉ triển khai cục bộ và để phần xác minh phát qua ID ở trạng thái chưa đo. Không công khai âm thanh lên cửa hàng, không publish place.

## Không làm trong task này

Không thay đổi sát thương, tốc độ bắn, thời gian nạp, hoạt ảnh gốc, giao diện, bản đồ hay dữ liệu thật. Không thêm tiếng mới ngoài phiếu, kể cả mô-tơ riêng cho M134. Không đóng gói lại trang nghe, không tự merge hoặc publish.

## File sẽ sửa

- `src/Shared/Config/Audio.luau`, các bảng âm thanh súng trong `src/Shared/Config/`, mô-đun tra cứu, mốc và kiểm tra trong `src/Shared/Util/`. Chỉ đọc `src/Shared/Models/GunClips/`.
- `src/Client/Controllers/` cho Audio, GunAnim, Combat, CombatFeedback, Inventory và bộ điều khiển liên quan trực tiếp đến thao tác súng, `src/Client/Gun/`, `src/Client/UI/Tracers.luau`, `src/Client/UI/BagAttachments.luau` khi cần bắt sự kiện. Không đổi bố cục.
- `src/Server/Services/WeaponService.luau`, `CombatFeedbackService.luau`, `CombatService.luau`, `EnemyService.luau`, `InventoryService.luau` và mô-đun âm thanh liên quan. Khi cần thêm dữ kiện xác nhận từ máy chủ, cập nhật đồng thời `src/Shared/Contracts/Remotes.luau`, kiểu liên quan, hai đầu gửi nhận và test theo luật hợp đồng.
- `tools/audio/`, `tests/`, phiếu này, `docs/TIEN-DO.md` và bằng chứng. Nguồn âm, phiếu JSON, tệp đang chờ duyệt và nhật ký riêng giữ ngoài repo công khai.

## Cách xem

1. Dùng worktree `extraction-game-sung-am-thanh` trên nhánh `codex/gd4-sung-am-thanh`. Dùng Rojo đồng bộ đúng nhánh vào phiên Studio của Extraction Dev để nghe. Bản dựng cục bộ có GameId bằng 0 chỉ kiểm được logic và đường lui khi thiếu quyền. Thử với kho giả, kiểm mức SFX trong cài đặt.
2. Thử đủ 20 khẩu ở góc sau lưng và khi ngắm nếu có. So tiếng bắn với tia lửa, tiếng cơ khí với chuyển động. Bắn loạt ngắn, thả cò, kiểm tra khi trống đạn.
3. Thử nạp còn đạn, nạp từ rỗng, kiểm tra súng, đổi vũ khí giữa chừng. So trong góc người cầm và người đứng cạnh. Kiểm tiếng gần, xa, giảm thanh, vỏ đạn, đạn lướt và va chạm.
4. Kiểm tra hủy quay nòng M134, nạp lẻ shotgun, đổi phụ kiện, hồi sinh, rời trận và tắt SFX. Tất cả tiếng của hành động đã hủy phải ngừng phát thêm.

## Bằng chứng và tiêu chí đạt

- [x] Mỗi mã trong 338 lựa chọn có vị trí phát hợp lệ, bản đã chọn, đường kích hoạt hoặc trường hợp dùng đối chiếu ghi rõ. Kiểm khoảng lặng ở nguồn, vùng phát và tải thật trong Studio.
- [x] Lập bảng 20/20 khẩu đối chiếu lịch phát và khung hình, cả khi giảm FPS và đổi tốc độ. Mục tiêu tạm cho cú chạm cục bộ đã tải là lệch tối đa một khung hoạt ảnh, khoảng 33 ms.
- [ ] Đo lệch từ bản ghi hình có tiếng khi chơi, gồm góc thứ nhất và góc sau lưng.
- [ ] Không đếm nhiều lần vì viên chì, phản hồi mạng hoặc hai góc nhìn. Không phát tiếp sau ngắt. Không sót vòng lặp và đối tượng phát. Không có lỗi mới trên Output. Tắt SFX không ảnh hưởng các kênh khác.
- [x] Kiểm Lune, StyLua, Selene, hai bản dựng Rojo, kiểm place và kiểu.

## Trạng thái kiểm tra và bàn giao

- **P1 đạt cho đầu vào cục bộ** · Nhánh riêng sạch trước khi ghi phiếu. Đã đối chiếu 338 mục với phiếu, 676 mã băm WAV và MP3. Nguồn âm ở `extraction-game-chay-thu/GD6.3-am-thanh-sung/ABC-v2/Da-chot-20270101/`. Đã kiểm sự hiện diện của Lune, StyLua, Selene, Rojo, FFmpeg và Python. `origin/main` tại `e5ff23d8` có thay đổi bộ điều khiển Inspect, cần đồng bộ trước khi viết mã. Không đổi thư viện hoạt ảnh so với lúc chốt.
- **G0 đạt** ngày 02/01/2027. **G1 ngoài phạm vi**. **P2 đến P6** đã kiểm đúng cửa sổ, hai vai, cấu hình kho giả, tách phiên và dừng Play. Đã trả ba thuộc tính `StudioTestNoSave`, `StudioRaidTravel` và `StudioUseRealData` ở Marlow Lake về đúng giá trị ban đầu (nil, true, nil). Không lưu mã vào place, không publish.
- **G2 đạt** các lệnh dự án đang có. **AUDIO-A1 đến A3 đạt** theo phiếu nghe. **AUDIO-A4** đã đo tải thật, tín hiệu, vùng phát và lịch mốc. Chưa có bản ghi hình kèm tiếng trong cùng phiên chạy mã mới. **G3** chờ Tuán nghiệm thu. **G4** đã ghi bàn giao, chưa đóng nghiệm thu.
- **Bài học đã đọc** · Core và audio chưa có mục mở. Systems ngày 23/12/2026 gồm 0bb5, d9ea, 0f60, 5b25, af7a, 7738, 83bd. Test ngày 23/12 gồm 749b, e358, 3b5a và 31/12 gồm 744e, d3ff, a69f. Build ngày 23/12 gồm 612d, 23a6.
- **Hoàn tác** · Gỡ phần nối và danh mục của lần tích hợp trên nhánh riêng, giữ phiếu và nguồn đã duyệt. Quyền đã cấp cho tài nguyên bên ngoài tách riêng với việc hoàn tác mã.

### Kết quả ngày 02/01/2027

Đã chạy lại [trình tạo](../../tools/audio/gun_banks.py) với phiếu, WAV và bộ tệp đã gửi. 338 vùng khớp từng mẫu PCM, chừa 0,12 giây mỗi bên. Danh mục sinh lại sau StyLua giống [GunAudioData](../../src/Shared/Config/GunAudioData.luau). [GunAudio](../../src/Shared/Config/GunAudio.luau) giữ ID, tầm nghe, mức âm và giới hạn giọng. Bảy ID đều được Roblox duyệt, đã cấp quyền Use cho Extraction Dev `10788644661`.

| Nhóm | ID | Số đoạn | Giây trong Studio |
|---|---|---:|---:|
| kit | `115618637474688` | 23 | 10.988571 |
| mg | `97938925584458` | 50 | 63.977188 |
| pistol | `104665595215441` | 37 | 35.960658 |
| rifle | `117656674527821` | 66 | 68.120113 |
| shotgun | `74757684966871` | 45 | 54.066531 |
| smg | `106868077609635` | 68 | 62.462154 |
| sniper | `80714812011860` | 49 | 52.336100 |

- **Marlow Lake, Client Play trong Extraction Dev** · Dùng SoundGroup tạm với âm lượng 0. Lượt dò đầu và cuối đã mở đúng 338 vùng. Lượt chạy hết đoạn với nhóm 18 đo được 332 tín hiệu. Đo lại từ đầu tới cuối, xếp theo độ dài và chạy tối đa 9 giọng cùng lúc, cả 338 đều có PlaybackLoudness dương và báo Ended. Không quan sát thấy con trỏ vượt vùng quá 10 ms. Sai số lớn nhất của TimePosition vừa đặt là 0,004 ms. Thử riêng 20 phát đơn và M134 quay đều trong 2,6 giây, 20 tiếng kết thúc, một vòng quay lặp đúng hai lần và dừng theo lệnh. Đây là phép đo tín hiệu trước thanh âm lượng.
- **Base và Raid cục bộ** · Hai bản được dựng bằng Rojo và chạy kho giả. Client nhận 7 tệp mẫu, Group_sfx và GunSound. Roblox chặn quyền tệp riêng trong bản rời. Đã thử an toàn khi không tải được và dùng tiếng có sẵn trong Studio ở mức 0 để thử bộ phát. Đo vị trí 3D, bù 50 ms, dừng vòng, ưu tiên giọng, thu hồi hết điểm phát và tắt SFX độc lập. Phép thử dùng tiếng thay thế chỉ diễn ra trong bộ nhớ, không đổi ID trong mã.
- **Máy chủ sang máy khách** · Ở Base, bắn thử qua WeaponService cho đủ 20 khẩu trong tầm, thêm một phát ngoài tầm. Client nhận 58 đường đạn và 20 gói tiếng, trong đó có đúng một gói giảm thanh, một hai nòng và một bơm tay. Đọc trực tiếp 106 clip của 20 khẩu trong Client Studio, 374 lượt mốc ở tốc độ gốc. Chưa kiểm hai máy cùng chơi.
- **Cách dùng bản chốt** · 88 tiếng tác vụ, 129 tiếng bộ phận và 23 tiếng chung đi theo sự kiện. Trong 98 đoạn ghép, `both` dùng cho hai nòng cùng bắn và `cancel` dùng phần dừng sau lúc lấy đà. 96 đoạn còn lại giữ để nghe đối chiếu. Với các đoạn này, hành động trong trận dùng tiếng rời và nhịp thực tế. Bản kiểm tra Studio đã phát cả 98 đoạn ghép.

### Đối chiếu mốc theo khẩu

[GunAudioTimeline](../../src/Shared/Util/GunAudioTimeline.luau) dùng khung của GunClip. Bảng ghi số tiếng trong từng động tác, không tính vỏ chạm đất. Dấu gạch là dùng clip nạp còn lại của cùng khẩu. Shotgun nạp lẻ trong bảng thử với 5 viên, [bộ thử](../../tests/GunAudio.spec.luau) còn kiểm từ 1 tới đầy băng. Cột cuối là sai lệch lớn nhất của mốc chạm mô phỏng sau khi bù đầu tiếng, thử 0,5×, 1× và 2× trên thao tác rút, cò khô, đổi chế độ, hai kiểu nạp và kiểm tra. Chưa tính độ trễ thiết bị và mạng.

| Khẩu | Mục | Nạp | Nạp rỗng | Kiểm tra | Kéo khóa hoặc bơm | Sai lệch ms ở 60 / 30 / 15 FPS |
|---|---:|---:|---:|---:|---:|---:|
| glock_17 | 12 | 4 | 6 | 6 | 0 | 6.7 / 23.3 / 30.3 |
| colt_python | 12 | – | 5 | 6 | 0 | 6.7 / 23.3 / 32.5 |
| desert_eagle | 13 | 4 | 6 | 8 | 0 | 6.7 / 23.3 / 33.1 |
| uzi | 15 | 4 | 5 | 6 | 0 | 6.7 / 23.3 / 32.5 |
| mp5 | 19 | 4 | 10 | 7 | 0 | 7.0 / 23.7 / 33.1 |
| p90 | 17 | 5 | 7 | 6 | 0 | 6.7 / 20.8 / 32.3 |
| vector | 17 | 3 | 4 | 7 | 0 | 4.7 / 21.4 / 30.7 |
| hai_nong | 13 | 6 | 6 | 6 | 0 | 6.7 / 23.3 / 30.5 |
| remington_870 | 15 | 6 | – | 4 | 2 | 5.0 / 21.7 / 32.5 |
| spas_12 | 17 | 6 | 7 | 7 | 2 | 6.7 / 20.0 / 30.0 |
| ak_47 | 16 | 5 | 6 | 6 | 0 | 4.2 / 20.9 / 33.1 |
| m4a1 | 19 | 5 | 5 | 8 | 0 | 0.0 / 8.3 / 33.3 |
| aug | 16 | 3 | 7 | 7 | 0 | 6.7 / 22.9 / 32.7 |
| scar_l | 15 | 3 | 5 | 5 | 0 | 6.7 / 20.0 / 31.9 |
| kar98k | 19 | 7 | 8 | 8 | 5 | 6.7 / 20.0 / 33.0 |
| svd | 13 | 4 | 6 | 6 | 0 | 6.7 / 20.0 / 33.0 |
| awm | 17 | 3 | 8 | 7 | 5 | 4.9 / 21.6 / 28.1 |
| rpk | 16 | 4 | 6 | 6 | 0 | 6.7 / 23.3 / 33.3 |
| m249 | 17 | – | 7 | 6 | 0 | 5.0 / 21.7 / 30.9 |
| m134 | 17 | 6 | 5 | 5 | 0 | 0.0 / 16.7 / 30.8 |

Ở 15 FPS, chờ tới lần cập nhật kế tiếp từng gây trễ 56,7 ms. Chọn khung gần nhất và giới hạn bù sớm ở 1/30 giây đưa sai lệch xuống tối đa 33,3 ms. Đổi động tác hủy cả tiếng đang lấy đà chưa đến mốc chạm. Cơ chế nạp lẻ chỉ thay cách đọc khung, giữ nguyên thời gian máy chủ và dữ liệu clip.

### Điểm dừng và việc kế tiếp

- Lune đạt 1.012/1.012 bài trong 129 tệp. StyLua, Selene và luau-lsp đều trả mã 0. Rojo dựng Base và Raid thành công. `lune run scripts/check-places` báo đúng hai vai và 67 module Services mỗi bản. Repo chưa có `tools/validate`.
- Nhật ký cục bộ, bảng băm, phép đo mốc và lệnh dò lại vùng phát ở `ABC-v2/work/game/` cạnh bộ chốt. Chỉ chạy `verify-regions.client.luau` trong Client Play Studio của Extraction Dev dùng dữ liệu giả.
- **02/01/2027, 11 giờ 46** · Tuán yêu cầu “giờ đồng bộ nhánh vào Studio rồi mở lên cho t vào test thử cả 20 khẩu đi”. Rojo đã đồng bộ phần âm thanh vào căn cứ ExtractionDemo của Extraction Dev, place `132677191436065`. Đã đối chiếu 10 tệp gốc trước khi đồng bộ và 13/13 tệp sau đó với `e6af1c57`. Không thay bản đồ, không đồng bộ sang place trận hay publish.
- **Phiên chơi của Tuán** · Đã để Play mở tại trường bắn, một người, kho giả và tắt chuyển place. P6 cho phiên này chờ người chơi dừng Play. Đã ngắt Rojo, gỡ phần chuẩn bị thử và trả các thuộc tính Edit như cũ. Chỉ phiên Play này có phím `[` và `]` lùi và tiến qua 20 khẩu, `P` đổi giảm thanh trên 17 khẩu tương thích, `Y` lấy băng rỗng, `U` lấy băng đầy. Các phím thử dùng WeaponService.setTrial và không đưa món vào kho. Mã chuẩn bị thử ở thư mục build cục bộ, ngoài mã game.
- **Kiểm trên bản vừa đồng bộ** · 7/7 tệp tải được, 20/20 khẩu ra tay có đúng mã và điểm Muzzle. Đo được tín hiệu M4A1 bắn thường, giảm thanh, cò khô, nạp còn đạn và nạp rỗng. SFX trả về 85%. Output báo lỗi TexturePack PBR, không có lỗi âm thanh. Còn kiểm nghe nhìn thủ công, đổi súng khi nạp, thả cò M134, đổi kính, xem từ đồng đội, hồi sinh và điện thoại. Mức âm và tầm nghe trong Config là TẠM. Không tự merge hoặc publish.
