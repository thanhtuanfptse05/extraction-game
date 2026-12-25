from lib import Poi

p = Poi("P04", "Nông trại", "Silo thóc cao 29",
        "Nhà chính, chuồng và silo quây quanh một sân có giếng. Ruộng luống bao phía đông và phía tây, chòi bơm bên ao nam đường.")
p.Z("A", "Sân giữa", [(2768, -742), (2836, -742), (2836, -696), (2768, -696)], "dat")
p.many(("well", 2802, -718, 0), ("hay_stack", 2786, -704, 0), ("wheelbarrow", 2816, -708, 20), ("hay_bale", 2822, -730, 0), ("hay_bale", 2826, -728, 90), ("cart", 2790, -734, 10), ("loot_toolbox", 2812, -704, 0), ("fence_wood", 2776, -700, 0), ("fence_wood", 2828, -700, 0),
       ("loot_chest", 2794, -704, 0), ("stump", 2776, -726, 0), ("hay_bale", 2776, -712, 0), ("gate_farm", 2802, -696, 0))
p.Z("B", "Nhà chính", [(2724, -752), (2766, -752), (2766, -698), (2724, -698)], "co")
p.house("Nhà chính", 2746, -728, 90, "kem", 4, 3, "S1 N2 W1", None, "roof_32_san", parts=[("x", 0, 1)],
        rooms=[("Phòng khách", -16, -12, 0, 12), ("Phòng ngủ", 0, -12, 16, 12)],
        furn=[(0, "N", -12, "stove"), (0, "N", -6.5, "loot_drawer"), (0, "S", -13, "loot_safe"), (1, "S", 4, "bed"), (1, "S", 11.5, "loot_cabinet")])
p.many(("fence_wood", 2730, -704, 0), ("fence_wood", 2740, -704, 0), ("bench", 2762, -746, 0), ("woodpile", 2728, -748, 0))
p.Z("C", "Chuồng và kho rơm", [(2768, -764), (2826, -764), (2836, -784), (2876, -784), (2876, -752), (2862, -744), (2768, -744)], "dat")
p.house("Chuồng", 2856, -766, 0, "go", 4, 3, "S0 S3 W1 E1", "N1 N2", "roof_32_thong",
        furn=[(0, "N", -11, "hay_stack"), (0, "N", 0, "sack_pile"), (0, "N", 11, "hay_stack"), (0, "S", 0, "loot_locker")])
p.many(("hay_stack", 2780, -752, 0), ("hay_bale", 2782, -766, 0), ("tractor", 2834, -752, 90), ("trailer", 2788, -748, 0), ("loot_chest", 2826, -748, 0))
p.zone = "C"
p.P("silo", 2816, -751, 0)
p.many(("sack_pile", 2796, -758, 0), ("loot_crate_mil", 2796, -752, 90), ("barrels", 2812, -748, 0), ("loot_ammo", 2814, -646, 0))
p.Z("D", "Ruộng đông", [(2864, -752), (2944, -752), (2944, -696), (2864, -696)], "dat")
for i in range(3):
    for j in range(2):
        p.P("field_rows", 2880 + 25 * i, -737 + 25 * j, 0)
p.line("fence_wood", 2880, -752, 2912, -752, skip=(1,))
p.many(("hay_bale", 2868, -725, 0), ("hay_bale", 2894, -725, 90), ("hay_stack", 2918, -726, 0), ("wheelbarrow", 2906, -714, 0), ("hay_bale", 2940, -724, 0), ("loot_bag", 2890, -722, 0), ("hay_bale", 2882, -702, 0), ("hay_bale", 2930, -704, 0), ("hay_bale", 2904, -744, 0), ("hay_bale", 2880, -744, 0), ("hay_bale", 2930, -744, 0), ("hay_stack", 2906, -702, 0))
p.Z("E", "Chòi bơm bên ao", [(2806, -652), (2842, -652), (2842, -620), (2806, -620)], "dat")
p.house("Chòi bơm", 2828, -638, 0, "go", 2, 2, "W0 N1", None, "roof_16_lam", furn=[(0, "S", -3.5, "loot_toolbox"), (0, "S", 3, "loot_toolbox")])
p.many(("pump_big", 2812, -626, 0), ("barrels", 2810, -646, 0), ("hay_bale", 2838, -624, 0))
p.squad("Trong nhà chính", "trong", [(2745, -736), (2748, -720)])
p.squad("Trong chuồng", "trong", [(2848, -763), (2864, -763)])
p.squad("Gác sân giữa", "san", [(2794, -722), (2812, -722), (2802, -706)])
p.squad("Tuần ruộng", "tuan", [(2866, -740), (2900, -725), (2930, -725)], [(2862, -742), (2894, -750), (2944, -725), (2906, -696)])
p.squad("Gác silo", "san", [(2814, -748), (2796, -750)])
