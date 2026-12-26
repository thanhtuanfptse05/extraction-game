from lib import Poi

p = Poi("P10", "Chợ đồi", "Cổng chợ hai trụ và hai dãy mái sọc đỏ",
        "Hai dãy sạp tạo một phố chợ chạy từ đường vào trong, kho chợ và nhà ban quản lý phía bắc, sân gà và quán ăn phía nam.")
p.Z("A", "Phố chợ", [(1874, 236), (2004, 236), (2004, 284), (1874, 284)], "dat")
for i in range(7):
    if i != 3:
        p.P("stall_frame", 1884 + 15 * i, 246, 0)
    if i not in (2, 5):
        p.P("stall_frame", 1884 + 15 * i, 274, 180)
p.many(("cart", 1930, 246, 20), ("basket", 1914, 272, 0), ("basket", 1918, 275, 0), ("sack_pile", 1912, 277, 0), ("stall_table", 1960, 273, 0), ("loot_chest", 1929, 252, 0), ("loot_toolbox", 1958, 278, 0), ("cart", 1900, 260, 90), ("crates", 1944, 260, 0), ("barrels", 1974, 260, 0), ("sack_pile", 1920, 261, 0),
       ("loot_crate_mil", 1884, 260, 90))
p.many(("gate_post", 2000, 249, 0), ("gate_post", 2000, 271, 0), ("gate_sign", 2000, 260, 90, 11.5), ("lamp", 1994, 240, 0))
p.Z("B", "Kho chợ và ban quản lý", [(1868, 186), (1998, 186), (1998, 234), (1868, 234)], "dat")
p.house("Kho chợ", 1896, 212, 0, "go", 4, 3, "S2 E1 W1", None, "roof_32_thong", furn=[(0, "N", -11, "sack_pile"), (0, "N", -4, "shelf_goods"), (0, "N", 5, "shelf_goods"), (0, "N", 12.4, "loot_cabinet"), (0, "S", -10, "crates"), (0, "S", 12, "loot_locker")])
p.house("Ban quản lý chợ", 1950, 212, 0, "kem", 4, 3, "S1 W1 N2", None, "roof_32_san", parts=[("x", 0, 1)],
        rooms=[("Phòng thu", -16, -12, 0, 12), ("Phòng sổ sách", 0, -12, 16, 12)],
        furn=[(0, "N", -11, "counter"), (0, "S", -12.4, "loot_drawer"), (0, "N", -3, "stool"), (1, "S", 4, "desk"), (1, "S", 12, "loot_safe"), (1, "N", 11.2, "shelf_books")])
p.many(("crates", 1922, 224, 0), ("cart", 1924, 206, 90), ("trash", 1972, 226, 0), ("van", 1984, 212, 90), ("woodpile", 1920, 192, 0), ("barrels", 1974, 198, 0), ("loot_ammo", 1984, 226, 0))
p.Z("C", "Quán ăn", [(1868, 288), (1926, 288), (1926, 338), (1868, 338)], "dat")
p.house("Quán ăn", 1896, 316, 0, "son", 4, 3, "N1 E1 N3", None, "roof_32_san", furn=[(0, "S", -12, "stove"), (0, "S", -7, "sink"), (0, "S", 2, "counter"), (0, "S", 12, "loot_cabinet"), (0, "W", -4, "fridge"), (0, "N", 4, "loot_drawer")])
p.many(("table", 1916, 294, 0), ("stool", 1911, 294, 0), ("bench", 1886, 294, 0), ("barrels", 1922, 330, 0), ("woodpile", 1874, 326, 90))
p.Z("D", "Sân hàng nam", [(1930, 290), (1980, 290), (1980, 316), (1934, 336)], "dat")
p.many(("truck", 1948, 298, 0), ("cart", 1966, 306, 30), ("crates", 1940, 314, 0), ("sack_pile", 1954, 312, 0), ("loot_chest", 1964, 297, 0), ("basket", 1950, 306, 0), ("hay_bale", 1974, 298, 0), ("sign_board", 1980, 288, 90))
p.squad("Trong kho chợ", "trong", [(1892, 213), (1904, 210)])
p.squad("Trong ban quản lý", "trong", [(1942, 213), (1958, 211)])
p.squad("Gác cổng chợ", "san", [(1992, 252), (1990, 268)])
p.squad("Tuần phố chợ", "tuan", [(1890, 254), (1936, 266), (1966, 256)], [(1880, 256), (1990, 258), (1990, 265), (1880, 266)])
p.squad("Trong quán ăn", "trong", [(1894, 314)])
