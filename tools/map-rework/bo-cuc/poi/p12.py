from lib import Poi

p = Poi("P12", "Trại kiểm lâm", "Chòi canh cao 31",
        "Nhà trạm gỗ mái xanh ở giữa, nhà ngủ và kho phía đông, chòi canh góc tây bắc, bãi gỗ tịch thu sát đường.")
p.Z("A", "Nhà trạm", [(2092, 596), (2142, 596), (2142, 648), (2092, 648)], "dat")
p.house("Nhà trạm", 2116, 620, 0, "go", 4, 3, "S1 N2 E1", None, "roof_32_thong", parts=[("x", 0, 1)],
        rooms=[("Phòng trực", -16, -12, 0, 12), ("Phòng đài", 0, -12, 16, 12)],
        furn=[(0, "N", -12, "desk"), (0, "N", -4.5, "loot_locker"), (0, "S", -12.4, "stool"), (1, "S", 4, "radio_rack"), (1, "S", 11, "loot_cabinet"), (1, "N", 12.5, "loot_safe")])
p.many(("sign_board", 2128, 640, 0), ("bench", 2098, 638, 0), ("woodpile", 2096, 602, 0), ("barrels", 2138, 602, 0))
p.Z("B", "Nhà ngủ và kho", [(2146, 588), (2212, 588), (2212, 664), (2146, 664)], "dat")
p.house("Nhà ngủ", 2176, 606, 0, "go", 4, 3, "S1 W1", None, "roof_32_san", furn=[(0, "N", -12, "bunk_bed"), (0, "N", -6, "bunk_bed"), (0, "N", 0, "bunk_bed"), (0, "N", 9, "loot_locker"), (0, "E", 5, "stove"), (0, "S", 10, "loot_chest")])
p.house("Kho dụng cụ", 2190, 646, 0, "go", 2, 2, "W1 N0", None, "roof_16_lam", furn=[(0, "E", 0, "shelf_tall"), (0, "S", 4, "loot_toolbox")])
p.many(("generator", 2172, 632, 0), ("log", 2160, 654, 0), ("loot_ammo", 2166, 646, 0), ("crates", 2204, 630, 0), ("woodpile", 2156, 630, 90), ("barrels", 2176, 656, 0))
p.Z("C", "Chân chòi canh", [(2040, 588), (2088, 588), (2088, 640), (2040, 640)], "dat")
p.many(("watchtower", 2062, 608, 0), ("crates", 2076, 622, 0), ("sandbags", 2052, 624, 0), ("loot_crate_mil", 2064, 626, 0), ("log", 2076, 594, 20), ("stump", 2048, 598, 0), ("rock_c", 2046, 634, 20))
p.Z("D", "Bãi gỗ tịch thu", [(2060, 648), (2150, 656), (2196, 680), (2196, 700), (2100, 668), (2060, 660)], "dat")
p.many(("log_pile", 2126, 660, -12), ("log_pile", 2146, 668, -20), ("trailer", 2166, 676, -22), ("loot_chest", 2137, 660, -15), ("van", 2106, 654, 0), ("barrier", 2180, 690, -25), ("lumber_stack", 2084, 656, -8), ("loot_toolbox", 2096, 660, 0), ("car_wreck", 2188, 676, 0))
p.Z("E", "Trại dưới rừng", [(2146, 540), (2206, 540), (2206, 584), (2146, 584)], "co")
p.many(("tent", 2162, 560, 0), ("tent", 2184, 556, -20), ("campfire", 2174, 572, 0), ("stump", 2168, 574, 0), ("stump", 2180, 574, 0), ("log", 2196, 572, 40), ("loot_bag", 2172, 566, 0), ("loot_chest", 2172, 554, 0), ("rock_c", 2198, 552, 60), ("woodpile", 2154, 574, 90))
p.squad("Trong nhà trạm", "trong", [(2107, 620), (2124, 619)])
p.squad("Trong nhà ngủ", "trong", [(2174, 608), (2182, 605)])
p.squad("Gác chòi", "san", [(2058, 620), (2074, 612)])
p.squad("Tuần bãi gỗ", "tuan", [(2112, 662), (2154, 666), (2136, 652)], [(2076, 646), (2134, 650), (2172, 666), (2150, 652)])
p.squad("Gác trại dưới rừng", "san", [(2176, 566), (2166, 572)])
