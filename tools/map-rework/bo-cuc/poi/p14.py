from lib import Poi

p = Poi("P14", "Xưởng máy", "Ống khói cao 57",
        "Bố cục đã duyệt ngày 25/12, chỉnh theo mức thoáng mới: bỏ hai đảo máy giữa sảnh, máy dồn sát tường, kho và văn phòng rộng 24 x 24, bồn dời khỏi hẻm sau.")
p.Z("A", "Nhà xưởng", [(3160, 122), (3240, 122), (3240, 181), (3160, 181)], "betong")
f = p.house("Nhà xưởng", 3200, 152, 0, "f", 6, 4, "N3 S1 S4 W2 E2", "N0 N2 N5 S2 S3 W1 E1", "saw",
            parts=[("z", 0, "1,4,7"), ("x", -12, 1, -24, 0), ("x", 12, 1, -24, 0)],
            rooms=[("Kho", -36, -24, -12, 0), ("Sảnh sau", -12, -24, 12, 0), ("Văn phòng", 12, -24, 36, 0), ("Gian máy", -36, 0, 36, 24)],
            furn=[(0, "N", -30, "shelf_goods"), (0, "N", -22, "shelf_goods"), (0, "W", -8, "crates"), (0, "W", -17, "loot_cabinet"), (0, "S", -16.5, "loot_chest"),
                  (1, "N", -8, "loot_locker"), (1, "S", -8, "bench"), (1, "N", -1.5, "loot_locker"),
                  (2, "N", 18, "shelf_books"), (2, "N", 26, "shelf_books"), (2, "E", -8, "desk"), (2, "E", -16, "loot_safe"), (2, "S", 32, "loot_drawer"),
                  (3, "N", -17.4, "lathe"), (3, "N", -11.5, "drill_press"), (3, "N", -7, "drill_press"), (3, "N", 8, "press"), (3, "S", -4, "workbench"), (3, "S", 7, "workbench"),
                  (3, "S", -30, "shelf_goods"), (3, "S", 30, "loot_cabinet"), (3, "N", 16.8, "generator")])
p.many(("awning", 3182, 178.6, 180, 12.2), ("awning", 3218, 178.6, 180, 12.2), ("gearbig", 3200, 177.2, 0, 14.5), ("loot_toolbox", 3203.6, 173, 180, 3.3))
p.Z("B", "Bãi bốc hàng", [(3240, 124), (3288, 124), (3288, 178), (3240, 180)], "betong")
p.many(("canopy", 3249, 158, 90), ("crates", 3245, 146, 0), ("forklift", 3254, 172, 0), ("pallet", 3252, 158.5, 0), ("truck", 3270, 158, 90), ("cont_red", 3271, 137, 0), ("sandbags", 3270, 175, 0), ("lamp", 3259, 177, 0), ("barrels", 3246, 132, 0),
       ("loot_crate_mil", 3258, 148, 0), ("loot_chest", 3262, 160, 90))
p.Z("C", "Bãi bồn", [(3112, 150), (3158, 150), (3158, 184), (3112, 184)], "betong")
p.many(("stack", 3150, 172, 0), ("tank_h", 3134, 178, 0), ("sandbags", 3130, 158, 90), ("barrels", 3140, 160, 0), ("valve", 3140, 170, 0), ("log", 3116, 162, 70), ("lamp", 3156, 158, 180), ("loot_toolbox", 3150, 164, 0), ("crates", 3118, 178, 0))
p.Z("D", "Bãi container", [(3204, 196), (3292, 192), (3292, 262), (3204, 276)], "betong")
p.house("Nhà điều hành", 3252, 238, 0, "kem", 4, 3, "N1 W1 E2", None, "roof_32_lam", parts=[("x", 0, 1)],
        rooms=[("Phòng khách", -16, -12, 0, 12), ("Phòng nghỉ", 0, -12, 16, 12)],
        furn=[(0, "S", -11, "table"), (0, "S", -3.8, "loot_drawer"), (0, "N", -11.2, "shelf_books"), (1, "N", 4, "bed"), (1, "N", 11.5, "loot_cabinet")])
p.many(("cont_blue", 3220, 204.5, 0), ("cont_open", 3248, 205, 0), ("cont_red", 3284, 214, 90), ("cont_green", 3216, 233, 90), ("tank", 3222, 266, 0), ("rubble", 3262.5, 262, 0), ("crates", 3276, 238, 0), ("barrels", 3240, 260, 0), ("tires", 3272, 256, 0), ("barrier", 3206, 218, 80),
       ("pallet", 3266, 205, 0), ("lamp", 3232, 222, 0), ("sandbags", 3206, 199, 10), ("loot_crate_mil", 3242, 205, 90), ("loot_chest", 3216, 220, 0), ("loot_ammo", 3234, 266, 90), ("loot_toolbox", 3276, 244, 0), ("crates", 3264, 216, 0))
p.Z("E", "Bãi xe và cổng", [(3104, 200), (3174, 198), (3174, 290), (3104, 290)], "betong")
p.house("Nhà bảo vệ", 3152, 262, 0, "son", 3, 3, "N1 E1", None, "roof_24_san", furn=[(0, "S", -6, "table"), (0, "W", -4, "loot_locker"), (0, "S", 6, "counter"), (0, "W", 4, "stool")])
p.many(("gate_post", 3172, 226, 0), ("gate_post", 3172, 246, 0), ("gate_sign", 3172, 236, 90, 11.5), ("barrier", 3172, 214, 90), ("barrier", 3172, 203, 90), ("barrier", 3172, 280, 90), ("bus", 3126, 210, 0), ("truck", 3154, 210, 0), ("car_blue", 3114, 230, 0), ("car_red", 3114, 244, 0),
       ("car_yellow", 3114, 258, 0), ("cont_green", 3140, 233, 0), ("tires", 3128, 247, 0), ("tires", 3128, 222, 0), ("barrels", 3134, 280, 0), ("crates", 3158, 284, 0), ("lamp", 3168, 250.5, 0), ("loot_chest", 3140, 239, 0), ("loot_toolbox", 3114, 237, 0), ("loot_ammo", 3140, 216, 0))
p.squad("Trong gian máy", "trong", [(3180, 164), (3200, 163), (3222, 165)])
p.squad("Trong văn phòng", "trong", [(3224, 142), (3200, 142)])
p.squad("Gác bãi bốc hàng", "san", [(3258, 154), (3276, 146), (3260, 168)])
p.squad("Tuần bãi container", "tuan", [(3234, 212), (3262, 210), (3272, 226)], [(3230, 212), (3274, 208), (3274, 254), (3232, 256)])
p.squad("Gác cổng", "san", [(3162, 232), (3166, 242), (3130, 238)])
p.squad("Trong nhà điều hành", "trong", [(3246, 238)])
