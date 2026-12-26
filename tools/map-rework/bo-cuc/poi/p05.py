from lib import Poi

p = Poi("P05", "Trạm bơm", "Hai bồn đứng cao 18 cạnh hồ",
        "Nhà bơm lớn phía đông, sân bồn có rào ở giữa, dãy bơm hút sát mép hồ phía bắc, nhà điều khiển canh ngã rẽ.")
p.Z("A", "Nhà bơm", [(3282, -800), (3352, -800), (3352, -738), (3282, -738)], "betong")
p.house("Nhà bơm", 3318, -770, 0, "f", 4, 2, "N2 S0 E0", "N0 N3 S1 S3", "shed", bays="W1",
        furn=[(0, "N", -12, "pump_big"), (0, "N", 0, "pump_big"), (0, "S", -6, "control_panel"), (0, "S", 0, "control_panel"), (0, "S", 9, "workbench"), (0, "S", 18, "loot_cabinet"), (0, "N", 19, "loot_locker")])
p.many(("crates", 3300, -748, 0), ("cable_reel", 3318, -750, 0), ("barrels", 3334, -748, 0), ("loot_toolbox", 3310, -752, 180), ("generator", 3346, -748, 0), ("lamp", 3288, -744, 0))
p.Z("B", "Sân bồn", [(3196, -806), (3280, -806), (3280, -752), (3196, -752)], "betong")
p.many(("tank", 3214, -790, 0), ("tank", 3236, -790, 0), ("tank_h", 3216, -766, 0), ("tank_h", 3240, -766, 0), ("pipe_leg", 3225, -779, 0), ("valve", 3248, -780, 0), ("valve", 3204, -776, 0), ("loot_crate_mil", 3228, -766, 90), ("control_panel", 3256, -794, 0), ("loot_chest", 3252, -770, 90),
       ("crates", 3266, -786, 0), ("barrels", 3266, -764, 0))
p.line("fence_metal", 3198, -754, 3270, -754, skip=(2, 5))
p.Z("C", "Bến hút", [(3196, -846), (3326, -846), (3326, -808), (3196, -808)], "soi")
p.many(("pump_big", 3224, -836, 0), ("pump_big", 3244, -836, 0), ("pump_big", 3264, -836, 0), ("pipe_leg", 3224, -826, 0), ("pipe_leg", 3244, -826, 0), ("pipe_leg", 3264, -826, 0), ("concrete_pipe", 3290, -830, 0), ("concrete_pipe", 3300, -830, 0), ("crates", 3282, -818, 0), ("loot_chest", 3254, -834, 0),
       ("barrels", 3208, -822, 0), ("loot_ammo", 3296, -822, 180), ("rock_c", 3314, -832, 30), ("sandbags", 3212, -834, 20), ("sandbags", 3234, -814, 0), ("lamp", 3276, -812, 0))
p.Z("D", "Nhà điều khiển", [(3286, -737), (3340, -737), (3340, -706), (3318, -696), (3286, -696)], "dat")
p.house("Nhà điều khiển", 3312, -723, 0, "lam", 4, 3, "W1 S2 N1", None, "roof_32_lam", parts=[("x", 0, 1)],
        rooms=[("Phòng điều khiển", -16, -12, 0, 12), ("Phòng nghỉ", 0, -12, 16, 12)],
        furn=[(0, "S", -12, "control_panel"), (0, "S", -7, "radio_rack"), (0, "S", -3, "stool"), (0, "N", -12, "loot_safe"), (1, "N", 4, "bunk_bed"), (1, "N", 11.5, "loot_locker")])
p.many(("van", 3298, -698, 90), ("barrels", 3334, -728, 0), ("trash", 3292, -712, 0))
p.Z("E", "Bãi ống nam", [(3196, -720), (3262, -720), (3268, -676), (3196, -676)], "dat")
p.many(("concrete_pipe", 3214, -710, 0), ("concrete_pipe", 3222, -710, 0), ("concrete_pipe", 3230, -710, 0), ("truck", 3240, -692, 90), ("cable_reel", 3212, -694, 0), ("crates", 3224, -690, 0), ("loot_toolbox", 3218, -696, 0), ("barrier", 3256, -712, 80), ("concrete_pipe", 3206, -682, 90), ("loot_chest", 3228, -700, 180), ("tires", 3256, -684, 0))
p.squad("Trong nhà bơm", "trong", [(3304, -768), (3318, -772), (3332, -768)])
p.squad("Trong nhà điều khiển", "trong", [(3304, -724), (3320, -721)])
p.squad("Gác sân bồn", "san", [(3226, -760), (3258, -780), (3204, -784)])
p.squad("Tuần bến hút", "tuan", [(3216, -826), (3254, -822), (3286, -824)], [(3206, -812), (3254, -814), (3306, -820), (3274, -806)])
p.squad("Gác ngã rẽ", "san", [(3246, -712), (3230, -684)])
