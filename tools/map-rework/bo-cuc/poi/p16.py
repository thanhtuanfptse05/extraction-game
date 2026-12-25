from lib import Poi

p = Poi("P16", "Đập cũ", "Giàn nâng cửa xả của đập cao 11 trên mặt đường và bánh xe nước",
        "Thân đập chắn ngang sông phía tây, nhà vận hành ở đầu đập, trạm biến thế phía bắc, xưởng nước cũ có bánh xe nước phía nam. Mặt đập có rào, không qua sông được.")
p.Z("A", "Đầu đập", [(2374, 424), (2404, 424), (2404, 462), (2374, 462)], "betong")
p.many(("dam_wall", 2360, 442, 0), ("dam_gate", 2336, 442, 0), ("dam_gate", 2312, 442, 0), ("dam_wall", 2288, 442, 0))
p.many(("fence_metal", 2371, 442, 90), ("valve", 2380, 432, 0), ("valve", 2380, 452, 0), ("control_panel", 2386, 430, 0), ("sandbags", 2390, 444, 90), ("loot_toolbox", 2384, 456, 0), ("lamp", 2400, 430, 180), ("crates", 2396, 456, 0))
p.Z("B", "Nhà vận hành", [(2408, 440), (2462, 440), (2462, 494), (2408, 494)], "betong")
p.house("Nhà vận hành", 2436, 470, 0, "lam", 4, 3, "N1 W1 S2", None, "roof_32_lam", parts=[("x", 0, 1)],
        rooms=[("Phòng máy", -16, -12, 0, 12), ("Phòng trực đập", 0, -12, 16, 12)],
        furn=[(0, "S", -13, "control_panel"), (0, "S", -8, "control_panel"), (0, "S", -3, "stool"), (0, "N", -12.4, "loot_locker"), (1, "N", 4, "desk"), (1, "N", 12, "loot_safe"), (1, "S", 12, "loot_cabinet")])
p.many(("barrels", 2414, 448, 0), ("van", 2446, 448, 0), ("generator", 2458, 484, 90), ("crates", 2420, 488, 0), ("trash", 2424, 454, 0))
p.Z("C", "Sân biến thế", [(2404, 374), (2458, 384), (2458, 424), (2404, 420)], "soi")
p.many(("generator", 2414, 396, 0), ("generator", 2430, 396, 0), ("control_panel", 2422, 388, 0), ("cable_reel", 2440, 402, 0), ("pole", 2408, 384, 0), ("fence_metal", 2412, 380, 10), ("fence_metal", 2436, 384, -10), ("loot_crate_mil", 2422, 398, 0), ("crates", 2448, 392, 0), ("loot_ammo", 2438, 390, 0), ("concrete_pipe", 2410, 412, 0), ("barrier", 2444, 414, 0), ("loot_chest", 2430, 408, 0))
p.Z("D", "Xưởng nước cũ", [(2360, 470), (2404, 470), (2408, 510), (2376, 510)], "dat")
p.house("Xưởng nước cũ", 2388, 488, 90, "go", 3, 3, "S1 W1", None, "roof_24_san", furn=[(0, "N", -7, "sack_pile"), (0, "N", 0, "workbench"), (0, "E", 0, "loot_chest"), (0, "E", 7, "loot_drawer")])
p.P("water_wheel", 2366, 488, 90, -1.4)
p.many(("barrels", 2408, 508, 0), ("woodpile", 2392, 506, 0), ("log", 2416, 500, 80))
p.Z("E", "Đầu đường đất", [(2462, 424), (2520, 436), (2520, 490), (2466, 490)], "dat")
p.many(("truck", 2480, 462, 0), ("barrier", 2484, 432, 20), ("concrete_pipe", 2500, 468, 0), ("concrete_pipe", 2508, 468, 0), ("loot_chest", 2480, 476, 180), ("rock_c", 2498, 484, 10), ("cement_bags", 2470, 450, 0), ("sandbags", 2500, 452, 30), ("loot_toolbox", 2494, 462, 0), ("crates", 2512, 480, 0))
p.squad("Trong nhà vận hành", "trong", [(2428, 469), (2444, 472)])
p.squad("Trong xưởng nước", "trong", [(2387, 489)])
p.squad("Gác đầu đập", "san", [(2392, 436), (2384, 446)])
p.squad("Tuần biến thế", "tuan", [(2416, 404), (2436, 408)], [(2402, 420), (2404, 400), (2446, 404), (2452, 422)])
p.squad("Gác đầu đường", "san", [(2476, 446), (2490, 474), (2504, 460)])
