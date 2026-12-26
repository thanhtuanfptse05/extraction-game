from lib import Poi

p = Poi("P15", "Mỏ đá", "Vách mỏ ba bậc cao 25 và băng tải nghiêng",
        "Hố mỏ mở về phía tây, vách bậc thang bao bắc và đông. Sân nghiền ở giữa, nhà điều hành sát cuối đường, bãi đá khối phía nam.")
p.Z("A", "Hố mỏ", [(3286, 672), (3366, 672), (3366, 744), (3286, 744)], "soi")
for i in range(3):
    p.P("cliff_quarry", 3300 + 24 * i, 668, 0)
for i in range(3):
    p.P("cliff_quarry", 3366, 684 + 24 * i, 270)
p.many(("excavator", 3322, 694, 200), ("stone_block", 3300, 690, 0), ("stone_block", 3310, 706, 0), ("stone_block", 3340, 712, 90), ("gravel_pile", 3350, 734, 0), ("rock_c", 3344, 690, 40), ("loot_crate_mil", 3334, 682, 0), ("stone_block", 3326, 724, 0), ("wheelbarrow", 3318, 716, 20), ("loot_toolbox", 3332, 706, 0), ("stone_block", 3296, 722, 90), ("stone_block", 3308, 736, 0))
p.Z("B", "Sân nghiền", [(3276, 748), (3366, 748), (3366, 800), (3276, 800)], "soi")
p.many(("crusher", 3300, 766, 0), ("conveyor_tall", 3322, 766, 180), ("hopper", 3344, 766, 0), ("gravel_pile", 3344, 784, 0), ("gravel_pile", 3328, 786, 0), ("control_panel", 3292, 758, 0), ("loot_chest", 3310, 780, 0), ("barrels", 3286, 780, 0), ("generator", 3288, 768, 90), ("sandbags", 3308, 754, 0), ("loot_ammo", 3324, 758, 0), ("stone_block", 3358, 754, 0), ("lamp", 3282, 750, 0))
p.Z("C", "Nhà điều hành", [(3180, 772), (3258, 772), (3258, 828), (3180, 828)], "betong")
p.house("Nhà điều hành", 3224, 804, 0, "son", 4, 3, "N1 E1 S2", None, "roof_32_lam", parts=[("x", 0, 1)],
        rooms=[("Phòng họp", -16, -12, 0, 12), ("Phòng mỏ trưởng", 0, -12, 16, 12)],
        furn=[(0, "S", -11.5, "table"), (0, "S", -3.5, "stool"), (0, "N", -12.4, "loot_locker"), (1, "N", 4, "desk"), (1, "N", 12, "loot_safe"), (1, "S", 12, "loot_cabinet")])
p.many(("van", 3198, 786, 90), ("barrels", 3246, 786, 0), ("crates", 3212, 784, 0), ("trash", 3240, 820, 0), ("loot_toolbox", 3232, 783, 0), ("lamp", 3186, 778, 0), ("sandbags", 3190, 806, 90))
p.Z("D", "Kho mìn và kho máy", [(3268, 804), (3330, 804), (3330, 838), (3268, 838)], "betong")
p.house("Kho máy", 3296, 822, 0, "lam", 4, 3, "N1 W1 E1", None, "roof_32_lam", furn=[(0, "S", -10.2, "workbench"), (0, "S", 0, "shelf_tall"), (0, "S", 9, "loot_crate_mil"), (0, "N", 6, "shelf_tall"), (0, "N", 12, "loot_locker")])
p.many(("barrels", 3322, 812, 0), ("cable_reel", 3322, 828, 0), ("crates", 3318, 834, 0))
p.Z("E", "Bãi đá khối", [(3184, 712), (3240, 712), (3262, 766), (3184, 766)], "soi")
p.many(("stone_block", 3196, 720, 0), ("stone_block", 3208, 722, 90), ("stone_block", 3222, 720, 0), ("stone_block", 3200, 736, 0), ("truck", 3218, 740, 0), ("stone_block", 3194, 752, 90), ("gravel_pile", 3212, 758, 0), ("loot_chest", 3208, 732, 0), ("stone_block", 3230, 756, 0), ("rock_c", 3236, 730, 30), ("loot_bag", 3202, 748, 0), ("forklift", 3226, 768, 0), ("tires", 3248, 764, 0))
p.squad("Trong nhà điều hành", "trong", [(3216, 803), (3232, 806)])
p.squad("Trong kho máy", "trong", [(3290, 820), (3302, 821)])
p.squad("Gác hố mỏ", "san", [(3316, 706), (3334, 720), (3304, 698)])
p.squad("Tuần sân nghiền", "tuan", [(3294, 776), (3316, 778), (3334, 756)], [(3282, 752), (3334, 754), (3356, 770), (3318, 796), (3282, 790)])
p.squad("Gác bãi đá", "san", [(3208, 728), (3224, 748), (3204, 744)])
