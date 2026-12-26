from lib import Poi

p = Poi("P13", "Cối xay", "Cối xay gió cao 43",
        "Cối xay đứng một mình trên sân tròn, nhà xay và kho bao kề bên, ruộng luống phía bắc, bãi silo phía tây nam.")
p.Z("A", "Sân cối xay", [(2676, 500), (2724, 500), (2724, 552), (2676, 552)], "dat")
p.many(("windmill", 2700, 524, 0), ("sack_pile", 2684, 544, 0), ("cart", 2714, 544, 20), ("wall_stone_low", 2684, 504, 0), ("wall_stone_low", 2692, 504, 0), ("wall_stone_low", 2716, 504, 0), ("loot_chest", 2700, 514, 180), ("hay_bale", 2720, 530, 90), ("wall_stone_low", 2678, 516, 90), ("wall_stone_low", 2678, 524, 90))
p.Z("B", "Nhà xay và kho bao", [(2728, 500), (2806, 500), (2806, 570), (2728, 570)], "dat")
p.house("Nhà xay", 2752, 526, 0, "go", 4, 3, "W1 S2 E1", None, "roof_32_san", parts=[("x", 0, 1)],
        rooms=[("Phòng xay", -16, -12, 0, 12), ("Phòng chủ", 0, -12, 16, 12)],
        furn=[(0, "N", -12, "sack_pile"), (0, "N", -4.5, "loot_locker"), (0, "S", -11, "shelf_goods"), (1, "N", 4, "bed"), (1, "N", 10, "loot_safe")])
p.house("Kho bao", 2790, 552, 90, "kem", 3, 3, "S1 W1", None, "roof_24_thong", furn=[(0, "N", -7, "sack_pile"), (0, "N", 0, "sack_pile"), (0, "E", 0, "loot_chest"), (0, "S", -8, "loot_cabinet"), (0, "N", 7.4, "loot_crate_mil"), (0, "E", 6.5, "shelf_tall")])
p.many(("cart", 2766, 548, 0), ("sack_pile", 2746, 546, 0), ("barrels", 2776, 512, 0), ("woodpile", 2784, 532, 0), ("loot_toolbox", 2758, 548, 0), ("wheelbarrow", 2740, 550, 30), ("crates", 2796, 520, 0), ("hay_bale", 2756, 562, 0))
p.Z("C", "Ruộng bắc", [(2694, 440), (2798, 440), (2798, 494), (2694, 494)], "dat")
for i in range(4):
    for j in range(2):
        p.P("field_rows", 2708 + 25 * i, 454 + 25 * j, 0)
p.many(("hay_bale", 2720, 467, 0), ("hay_stack", 2746, 466, 0), ("hay_bale", 2771, 468, 90), ("hay_bale", 2794, 480, 0), ("loot_bag", 2754, 470, 0), ("hay_bale", 2696, 466, 0), ("hay_bale", 2733, 490, 0), ("hay_bale", 2760, 490, 90), ("hay_bale", 2734, 444, 0), ("hay_bale", 2708, 490, 0), ("hay_bale", 2784, 446, 0), ("hay_bale", 2762, 446, 0), ("hay_bale", 2784, 492, 0), ("hay_bale", 2706, 446, 0))
p.Z("D", "Bãi silo", [(2660, 562), (2752, 562), (2752, 608), (2660, 612)], "dat")
p.many(("silo", 2676, 586, 0), ("silo", 2694, 586, 0), ("hopper", 2712, 586, 0), ("tractor", 2734, 588, 0), ("trailer", 2736, 574, 0), ("loot_chest", 2685, 588, 0), ("sack_pile", 2704, 598, 0), ("loot_ammo", 2722, 600, 0), ("barrels", 2666, 600, 0), ("hay_stack", 2670, 572, 0), ("crates", 2700, 572, 0), ("fence_wood", 2744, 604, 10))
p.squad("Trong nhà xay", "trong", [(2744, 526), (2760, 524)])
p.squad("Trong kho bao", "trong", [(2790, 554)])
p.squad("Gác cối xay", "san", [(2710, 536), (2690, 536), (2714, 510)])
p.squad("Gác bãi silo", "san", [(2712, 576), (2726, 582)])
p.squad("Tuần ruộng", "tuan", [(2726, 496), (2770, 496), (2690, 480)], [(2690, 440), (2690, 497), (2800, 497), (2802, 444)])
