from lib import Poi

p = Poi("P08", "Trại ven hồ", "Cột cờ đỏ và dãy lều lớn, chòi canh cuối trại",
        "Trại lính lớn nhất map: nhà chỉ huy ở giữa nhìn ra bãi tập, hai nhà ngủ phía nam, dãy lều phía bắc, chốt gác ở hai lối vào.")
p.Z("A", "Nhà chỉ huy", [(2664, -176), (2716, -176), (2716, -132), (2664, -132)], "dat")
p.house("Nhà chỉ huy", 2690, -156, 0, "go", 4, 3, "S1 E1 N3", None, "roof_32_thong", parts=[("x", 0, 1)],
        rooms=[("Phòng họp", -16, -12, 0, 12), ("Phòng chỉ huy", 0, -12, 16, 12)],
        furn=[(0, "N", -6.8, "table"), (0, "N", -13.3, "radio_rack"), (0, "S", -12.4, "loot_locker"), (1, "S", 5, "desk"), (1, "S", 12, "loot_safe"), (1, "N", 4, "loot_ammo")])
p.many(("flag_camp", 2702, -138, 0), ("flag_camp", 2676, -138, 0), ("sandbags", 2690, -136, 0), ("generator", 2670, -172, 90), ("crates", 2712, -166, 0))
p.Z("B", "Bãi tập", [(2662, -128), (2722, -128), (2722, -88), (2662, -88)], "dat")
p.many(("sandbags", 2672, -118, 0), ("sandbags", 2690, -112, 90), ("barrier", 2676, -98, 0), ("loot_crate_mil", 2692, -100, 0), ("barrier", 2704, -96, 20), ("log", 2684, -92, 0), ("crates", 2712, -118, 0), ("campfire", 2700, -120, 0), ("stump", 2705, -118, 0), ("stump", 2696, -124, 0), ("lumber_stack", 2668, -106, 90))
p.Z("C", "Nhà ngủ", [(2624, -92), (2736, -92), (2736, -44), (2624, -44)], "dat")
p.house("Nhà ngủ tây", 2646, -66, 0, "go", 4, 3, "N1 E1 S2", None, "roof_32_san",
        furn=[(0, "W", -6, "bunk_bed"), (0, "W", 2, "bunk_bed"), (0, "S", -8, "loot_locker"), (0, "S", -1, "loot_locker"), (0, "N", 7, "bunk_bed"), (0, "N", 12, "bunk_bed")])
p.house("Nhà ngủ đông", 2696, -66, 0, "go", 4, 3, "N2 W1 E2", None, "roof_32_san",
        furn=[(0, "S", -12, "bunk_bed"), (0, "S", -6, "bunk_bed"), (0, "S", 0, "bunk_bed"), (0, "S", 5, "loot_cabinet"), (0, "N", -8, "loot_locker")])
p.many(("barrels", 2671, -52, 0), ("crates", 2668, -80, 0), ("woodpile", 2724, -56, 90), ("sandbags", 2720, -78, 60), ("loot_toolbox", 2671, -62, 90), ("trash", 2630, -86, 0))
p.Z("D", "Dãy lều", [(2648, -182), (2662, -182), (2662, -112), (2668, -94), (2612, -94), (2612, -108), (2648, -116)], "dat")
p.many(("tent", 2655, -172, 90), ("tent", 2655, -154, 90), ("tent", 2655, -136, 90), ("tent", 2640, -101, 0), ("tent", 2622, -101, 0), ("campfire", 2654, -122, 0), ("stump", 2650, -116, 0), ("loot_chest", 2655, -145, 90), ("loot_bag", 2654, -163, 0),
       ("loot_ammo", 2631, -99, 0), ("barrels", 2656, -108, 0), ("cot", 2648, -100, 0))
p.Z("E", "Cổng đông và kho đạn", [(2730, -178), (2782, -178), (2782, -98), (2730, -98)], "dat")
p.house("Kho đạn", 2756, -164, 0, "son", 3, 3, "S1", None, "roof_24_san", furn=[(0, "N", -7, "loot_crate_mil"), (0, "N", 0, "shelf_tall"), (0, "N", 7, "loot_crate_mil"), (0, "W", -2, "loot_ammo"), (0, "E", 0, "shelf_tall")])
p.many(("sandbags", 2772, -118, 90), ("sandbags", 2768, -146, 60), ("barrier", 2778, -140, 90), ("watchtower", 2742, -130, 0), ("truck", 2744, -106, 0), ("crates", 2772, -106, 0), ("sandbags", 2756, -142, 0), ("lamp", 2782, -122, 180))
p.squad("Chỉ huy và cận vệ", "trong", [(2682, -156), (2698, -157)])
p.squad("Trong nhà ngủ", "trong", [(2648, -66), (2694, -68)])
p.squad("Gác cổng đông", "san", [(2762, -124), (2762, -136), (2752, -146)])
p.squad("Tập ở bãi", "san", [(2684, -120), (2700, -104), (2680, -104)])
p.squad("Tuần dãy lều", "tuan", [(2652, -129), (2656, -156)], [(2653, -181), (2645, -116), (2658, -110), (2660, -170)])
