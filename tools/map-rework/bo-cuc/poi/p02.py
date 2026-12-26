from lib import Poi

p = Poi("P02", "Xưởng cưa", "Silo mùn cưa cao 29 và giàn cẩu gỗ",
        "Xưởng xẻ mở hai đầu ở giữa, bãi gỗ tròn phía tây, sân phơi ván phía đông, bãi xe gỗ nam đường.")
p.Z("A", "Xưởng xẻ", [(1956, -690), (2018, -690), (2018, -634), (1956, -634)], "betong")
p.house("Xưởng xẻ", 1986, -664, 0, "f", 4, 2, "N0 S3", "N1 N2 S1", "shed", bays="W1 E1",
        furn=[(0, "N", 0, "saw_table"), (0, "N", 10, "saw_table"), (0, "S", -7, "workbench"), (0, "S", 3, "loot_cabinet"), (0, "N", 19, "loot_locker"), (0, "N", -8, "shelf_tall")])
p.many(("silo", 2012, -684, 0), ("pallet", 1964, -640, 0), ("woodpile", 1986, -646, 0), ("lumber_stack", 1968, -646, 0), ("loot_toolbox", 1992, -646, 180), ("generator", 1996, -682, 0), ("barrels", 1976, -682, 0), ("lamp", 2012, -642, 0))
p.Z("B", "Bãi gỗ tròn", [(1896, -712), (1954, -712), (1954, -640), (1896, -640)], "dat")
p.many(("log_pile", 1912, -700, 0), ("log_pile", 1930, -700, 0), ("log_pile", 1912, -684, 0), ("log_pile", 1932, -682, 0), ("log_pile", 1910, -668, 0), ("log", 1934, -668, 0), ("tractor", 1940, -654, 0), ("trailer", 1922, -654, 0), ("stump", 1948, -696, 0),
       ("loot_chest", 1922, -676, 0), ("woodpile", 1948, -684, 90), ("loot_crate_mil", 1921, -669, 90), ("crates", 1904, -654, 0), ("log", 1944, -706, 20))
p.Z("C", "Sân phơi ván", [(2022, -704), (2084, -704), (2084, -604), (2022, -604)], "dat")
p.many(("lumber_stack", 2034, -694, 0), ("lumber_stack", 2050, -694, 0), ("lumber_stack", 2034, -682, 0), ("lumber_stack", 2050, -680, 0), ("lumber_stack", 2068, -688, 90), ("lumber_stack", 2036, -668, 0), ("lumber_stack", 2054, -666, 0), ("forklift", 2042, -654, 0),
       ("cart", 2064, -650, 30), ("crates", 2030, -644, 0), ("loot_chest", 2042, -688, 0), ("loot_ammo", 2064, -676, 0), ("woodpile", 2074, -664, 90), ("lamp", 2030, -658, 0), ("lumber_stack", 2046, -626, 0), ("lumber_stack", 2062, -630, 0), ("truck", 2050, -612, 0),
       ("loot_toolbox", 2054, -632, 0), ("barrels", 2074, -644, 0))
p.Z("D", "Nhà văn phòng", [(1956, -632), (2018, -632), (2018, -590), (1956, -600)], "dat")
p.house("Văn phòng xưởng", 1994, -616, 0, "go", 4, 3, "N1 S2 E1", None, "roof_32_san", parts=[("x", 0, 1)],
        rooms=[("Văn phòng", -16, -12, 0, 12), ("Phòng thợ", 0, -12, 16, 12)],
        furn=[(0, "S", -12, "desk"), (0, "S", -4.5, "loot_safe"), (0, "N", -12.5, "loot_drawer"), (1, "N", 4.5, "table"), (1, "N", 12, "loot_locker"), (1, "S", 12.5, "sink")])
p.many(("woodpile", 1970, -626, 90), ("bench", 1966, -612, 90), ("stump", 1964, -606, 0), ("barrels", 1964, -618, 0))
p.Z("E", "Bãi xe gỗ nam đường", [(1862, -596), (1936, -580), (2000, -540), (1990, -528), (1862, -534)], "dat")
p.many(("truck", 1890, -582, -10), ("trailer", 1886, -566, 0), ("log_pile", 1910, -566, 0), ("log_pile", 1928, -562, 0), ("log", 1950, -552, 0), ("log_pile", 1908, -548, 0), ("van", 1932, -546, 0), ("car_wreck", 1880, -546, 0), ("tires", 1956, -544, 0),
       ("loot_chest", 1920, -556, 0), ("loot_toolbox", 1896, -556, 0), ("crates", 1972, -540, 0), ("woodpile", 1868, -556, 90), ("loot_crate_mil", 1896, -540, 0), ("barrels", 1870, -580, 0))
p.squad("Trong xưởng", "trong", [(1974, -665), (1990, -662), (2002, -666)])
p.squad("Trong văn phòng", "trong", [(1986, -617), (2002, -614)])
p.squad("Tuần sân phơi", "tuan", [(2042, -674), (2060, -658), (2040, -636)], [(2042, -704), (2060, -674), (2056, -640), (2026, -650)])
p.squad("Gác bãi gỗ", "san", [(1921, -676), (1940, -676), (1926, -662)])
p.squad("Gác bãi xe", "san", [(1902, -558), (1940, -556)])
