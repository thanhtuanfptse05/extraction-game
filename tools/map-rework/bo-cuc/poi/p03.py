from lib import Poi

p = Poi("P03", "Tháp nước", "Tháp nước cao 39",
        "Tháp nước đứng giữa sân ống. Nhà trực phía bắc, kho ống phía tây, bãi bồn nằm phía nam nhìn ra mép nước.")
p.Z("A", "Sân tháp", [(2322, -464), (2372, -464), (2372, -420), (2322, -420)], "betong")
p.P("watertower", 2346, -442, 0)
p.many(("pipe_elbow", 2334, -442, 180), ("valve", 2330, -436, 0), ("valve", 2362, -446, 0), ("control_panel", 2356, -430, 180), ("loot_toolbox", 2360, -430, 180), ("crates", 2366, -460, 0), ("sandbags", 2330, -456, 30), ("loot_chest", 2338, -430, 180), ("lamp", 2368, -426, 180))
p.Z("B", "Nhà trực", [(2286, -516), (2358, -516), (2358, -468), (2286, -468)], "dat")
p.house("Nhà trực", 2330, -492, 0, "kem", 4, 3, "S1 E1 N2", None, "roof_32_lam", parts=[("x", 0, 2)],
        rooms=[("Phòng trực", -16, -12, 0, 12), ("Phòng máy", 0, -12, 16, 12)],
        furn=[(0, "N", -12, "bed"), (0, "N", -5, "loot_drawer"), (1, "S", 4, "control_panel"), (1, "S", 9, "control_panel"), (1, "S", 13.2, "loot_safe"), (1, "N", 12.4, "loot_cabinet")])
p.many(("bench", 2322, -474, 0), ("barrels", 2352, -474, 0), ("woodpile", 2306, -484, 90), ("generator", 2300, -474, 0), ("trash", 2310, -472, 0))
p.Z("C", "Kho ống", [(2272, -466), (2320, -466), (2320, -420), (2284, -420)], "dat")
p.house("Kho ống", 2304, -444, 0, "lam", 3, 3, "E1 S1", None, "roof_24_san",
        furn=[(0, "N", -7, "shelf_tall"), (0, "N", 0, "shelf_tall"), (0, "W", 6, "loot_locker"), (0, "S", 8, "loot_chest")])
p.many(("concrete_pipe", 2304, -424, 0), ("barrels", 2286, -428, 0), ("crates", 2290, -462, 0))
p.Z("D", "Bãi bồn", [(2306, -416), (2392, -416), (2380, -370), (2310, -370)], "soi")
p.many(("tank_h", 2326, -404, 90), ("tank_h", 2342, -404, 90), ("tank_h", 2358, -404, 90), ("pipe_leg", 2334, -390, 0), ("pipe_leg", 2350, -390, 0), ("pump_big", 2374, -400, 0), ("fence_metal", 2322, -376, 0), ("fence_metal", 2334, -376, 0), ("fence_metal", 2358, -376, 0),
       ("loot_crate_mil", 2350, -404, 90), ("loot_ammo", 2334, -402, 90), ("barrels", 2368, -388, 0), ("concrete_pipe", 2320, -388, 0), ("crates", 2376, -380, 0), ("loot_toolbox", 2366, -406, 90))
p.Z("E", "Đầu đường đất", [(2376, -516), (2412, -516), (2404, -468), (2376, -468)], "dat")
p.many(("van", 2394, -482, 90), ("barrier", 2384, -500, 30), ("sandbags", 2380, -478, 80), ("crates", 2404, -500, 0), ("loot_chest", 2386, -474, 0), ("tires", 2404, -470, 0))
p.squad("Trong nhà trực", "trong", [(2322, -493), (2338, -490)])
p.squad("Trong kho ống", "trong", [(2303, -443)])
p.squad("Gác chân tháp", "san", [(2332, -448), (2358, -454), (2348, -428)])
p.squad("Gác đầu đường", "san", [(2384, -490), (2398, -492)])
p.squad("Tuần bãi bồn", "tuan", [(2334, -412), (2350, -392), (2366, -396)], [(2318, -414), (2318, -382), (2346, -382), (2366, -394), (2350, -416)])
