from lib import Poi

p = Poi("P09", "Trạm xăng", "Biển trạm xăng trên cột cao và mái che trụ bơm",
        "Mái che trụ bơm sát đường, cửa hàng ngay sau, xưởng rửa xe phía nam, sân bồn và xe hỏng phía tây.")
p.Z("A", "Sân bơm", [(3052, -330), (3088, -330), (3088, -262), (3052, -262)], "betong")
p.P("canopy", 3070, -300, 90)
p.many(("pump", 3070, -304, 90), ("pump", 3070, -296, 90), ("sign_gas", 3073, -338, 90), ("car_red", 3062, -298, 90), ("trash", 3074, -300, 0), ("tires", 3060, -274, 0), ("barrier", 3082, -272, 80), ("loot_toolbox", 3070, -281, 0), ("crates", 3064, -324, 0), ("lamp", 3084, -262, 180), ("van", 3078, -318, 0))
p.Z("B", "Cửa hàng", [(3010, -326), (3048, -326), (3048, -282), (3010, -282)], "betong")
p.house("Cửa hàng", 3030, -304, 90, "kem", 4, 3, "S1 S2 N0", None, "roof_32_san", parts=[],
        furn=[(0, "N", -4, "shelf_goods"), (0, "N", 4, "fridge"), (0, "N", 8, "fridge"), (0, "W", 1, "counter"), (0, "E", 7, "loot_cabinet"), (0, "E", -1, "shelf_goods"), (0, "N", 13, "loot_safe"), (0, "S", -12, "loot_drawer")])
p.P("sign_shop", 3043.4, -304, 90, 12.4)
p.many(("trash", 3046, -284, 0), ("gas_cylinder", 3046, -322, 90))
p.Z("C", "Xưởng rửa xe", [(3012, -276), (3084, -276), (3084, -222), (3012, -222)], "betong")
p.house("Xưởng rửa xe", 3040, -248, 0, "lam", 4, 3, "E1 W1 N1 S2", None, "roof_32_lam", furn=[(0, "N", 6, "shelf_tall"), (0, "S", -6, "workbench"), (0, "S", 12, "loot_locker"), (0, "N", 12.5, "loot_chest"), (0, "N", -12, "tires")])
p.many(("car_yellow", 3074, -240, 90), ("tires", 3064, -230, 0), ("tires", 3067, -234, 0), ("barrels", 3018, -230, 0), ("crates", 3064, -256, 0), ("loot_ammo", 3074, -228, 0))
p.Z("D", "Sân bồn sau", [(2952, -332), (3006, -332), (3006, -262), (2952, -262)], "dat")
p.many(("tank_h", 2976, -316, 0), ("tank_h", 2976, -304, 0), ("pipe_leg", 2988, -310, 0), ("fence_metal", 2958, -322, 90), ("fence_metal", 2958, -310, 90), ("fence_metal", 2958, -298, 90), ("gas_cylinder", 2994, -326, 0), ("car_wreck", 2974, -284, 30), ("car_wreck", 2994, -272, 0), ("tires", 2986, -288, 0), ("loot_crate_mil", 2976, -310, 0), ("barrels", 2998, -304, 0),
       ("crates", 2964, -270, 0), ("loot_chest", 2982, -270, 0), ("cont_red", 2992, -292, 0), ("loot_toolbox", 2966, -296, 0))
p.squad("Trong cửa hàng", "trong", [(3029, -298), (3031, -310)])
p.squad("Trong xưởng rửa xe", "trong", [(3034, -248), (3048, -247)])
p.squad("Gác sân bơm", "san", [(3058, -284), (3080, -292), (3054, -314)])
p.squad("Tuần quanh sân bồn", "tuan", [(2966, -290), (2988, -298), (3006, -286)], [(2950, -330), (3002, -330), (3006, -266), (2956, -276)])
