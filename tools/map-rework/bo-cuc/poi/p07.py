from lib import Poi

p = Poi("P07", "Bến cá", "Nhà bến mái đỏ và hai cầu tàu vươn ra hồ",
        "Hai cầu tàu ở mép nước, sân phơi lưới phía bắc, kho cá phía nam, xóm nhà gỗ của dân chài phía tây.")
p.Z("A", "Bến và cầu tàu", [(2140, -146), (2166, -146), (2166, -84), (2140, -84)], "go")
for i in range(3):
    p.P("dock_deck", 2176 + 24 * i, -126, 0)
    p.P("dock_deck", 2176 + 24 * i, -98, 0)
for z in (-126, -98):
    for i in range(3):
        for s in (-1, 1):
            p.P("dock_post", 2182 + 24 * i, z + s * 5.4, 0)
    p.P("dock_rail", 2235.5, z, 90)
for i in (0, 2, 4):
    p.P("dock_rail", 2182 + 12 * i, -131.6, 0)
    p.P("dock_rail", 2182 + 12 * i, -92.4, 0)
p.many(("boat_small", 2196, -112, 20, -1.1), ("boat_small", 2222, -110, 90, -1.1), ("fish_crate", 2204, -129, 0), ("fish_crate", 2212, -95.5, 0), ("loot_crate_mil", 2228, -98, 90), ("loot_chest", 2228, -126, 90), ("buoy", 2181, -114, 0, -1.1), ("buoy", 2209, -108, 0, -1.1),
       ("fish_crate", 2154, -138, 0), ("crates", 2150, -112, 0), ("barrels", 2154, -92, 0), ("lamp", 2160, -112, 180), ("sandbags", 2150, -126, 90))
p.Z("B", "Sân phơi lưới", [(2100, -196), (2160, -196), (2160, -150), (2100, -150)], "cat")
p.many(("net_rack", 2112, -186, 0), ("net_rack", 2126, -186, 0), ("net_rack", 2112, -174, 0), ("net_rack", 2128, -172, 0), ("net_rack", 2112, -162, 0), ("boat_beached", 2146, -184, 20), ("boat_beached", 2146, -168, -10), ("loot_toolbox", 2136, -178, 0), ("fish_crate", 2130, -160, 0),
       ("loot_ammo", 2119, -168, 0), ("buoy", 2140, -156, 0), ("barrels", 2154, -156, 0))
p.Z("C", "Kho cá", [(2104, -84), (2168, -84), (2168, -30), (2104, -30)], "betong")
p.house("Kho cá", 2138, -56, 0, "go", 4, 3, "N1 S2 E1 W1", None, "roof_32_san",
        furn=[(0, "N", 5, "fridge"), (0, "N", 9, "fridge"), (0, "S", -11, "fish_crate"), (0, "S", -2.5, "table"), (0, "S", 12, "loot_cabinet"), (0, "N", -11.5, "loot_locker"), (0, "E", -7, "fish_crate")])
p.many(("fish_crate", 2116, -76, 0), ("cart", 2130, -76, 10), ("crates", 2148, -78, 0), ("van", 2114, -40, 90), ("loot_chest", 2134, -38, 0), ("barrels", 2154, -38, 0), ("boat_beached", 2160, -70, 60))
p.Z("D", "Xóm chài", [(2046, -194), (2098, -194), (2098, -64), (2046, -64)], "dat")
p.house("Nhà chài bắc", 2072, -174, 10, "go", 3, 3, "S1 E0", None, "roof_24_la", furn=[(0, "N", -7, "bed"), (0, "N", 0, "stove"), (0, "W", 6, "loot_drawer"), (0, "N", 4, "loot_safe"), (0, "W", -0.5, "stool")])
p.house("Nhà chài nam", 2070, -100, -8, "go", 3, 3, "N1 E2", None, "roof_24_la", furn=[(0, "S", -7, "bed"), (0, "S", 0, "sink"), (0, "W", -2.4, "table"), (0, "N", 7.6, "loot_locker")])
p.many(("net_rack", 2090, -126, 20), ("woodpile", 2052, -150, 90), ("basket", 2060, -152, 0), ("boat_beached", 2090, -152, 10), ("fence_wood", 2056, -78, 0), ("fence_wood", 2064, -78, 0), ("barrels", 2092, -92, 0), ("crates", 2060, -122, 0), ("loot_bag", 2070, -118, 0), ("stump", 2078, -150, 0))
p.squad("Trong kho cá", "trong", [(2130, -57), (2146, -55)])
p.squad("Trong nhà chài", "trong", [(2073, -172)])
p.squad("Gác cầu tàu", "san", [(2146, -118), (2172, -125), (2172, -99)])
p.squad("Tuần sân phơi lưới", "tuan", [(2120, -180), (2134, -166), (2106, -168)], [(2104, -192), (2138, -192), (2140, -162), (2104, -156)])
p.squad("Gác đầu xóm", "san", [(2086, -118), (2100, -108), (2096, -98)])
