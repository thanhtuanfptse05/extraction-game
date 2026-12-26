from lib import Poi

p = Poi("P01", "Ga hàng", "Giàn cẩu bắc qua đường ray, cao 30",
        "Sân ga chạy dọc đường ray phía bắc, kho ga thông hai đầu ở giữa, nhà ga phía đông, bãi container nam đường xếp thành hàng lối.")
# A. Sân ga: đường ray đông tây, toa hàng, giàn cẩu
p.Z("A", "Sân ga", [(1452, -852), (1688, -852), (1688, -816), (1452, -816)], "soi")
p.line("rail_bed", 1456, -838, 1672, -838)
p.line("rail_track", 1456, -838, 1672, -838, y=0.25)
p.many(("rail_buffer", 1454, -838, 0, 0.05), ("rail_buffer", 1674, -838, 180, 0.05))
p.many(("wagon_rail", 1482, -838, 0, 0.2), ("wagon_rail", 1506, -838, 0, 0.2), ("wagon_rail", 1560, -838, 0, 0.2), ("wagon_rail", 1648, -838, 180, 0.2))
p.P("crane_gantry", 1604, -830, 90)
p.many(("crates", 1530, -826, 0), ("pallet", 1538, -826, 10), ("barrels", 1580, -824, 0), ("cable_reel", 1618, -826, 20), ("cont_blue", 1590, -821.5, 0),
       ("sack_pile", 1548, -824, 0), ("loot_crate_mil", 1604, -829, 0), ("loot_chest", 1524, -828.5, 180), ("crates", 1634, -824, 0), ("lamp", 1560, -820, 0), ("lamp", 1640, -820, 0),
       ("sandbags", 1470, -826, 0), ("lumber_stack", 1656, -823, 0), ("loot_toolbox", 1636, -829, 0))
# B. Kho ga 48 x 24
p.Z("B", "Kho ga", [(1462, -814), (1552, -814), (1552, -768), (1462, -768)], "betong")
p.house("Kho ga", 1504, -796, 0, "f", 4, 2, "N1 S2", "N0 N3 S0 S3", "shed", bays="W0 E1",
        furn=[(0, "N", -4 + 10, "loot_cabinet"), (0, "N", 14, "shelf_goods"), (0, "S", -18, "crates"), (0, "S", -8, "shelf_tall"), (0, "N", -19, "loot_locker"),
              (0, "S", -1, "loot_chest")])
p.many(("forklift", 1540, -776, 0), ("pallet", 1530, -774, 0), ("crates", 1490, -774, 0), ("cement_bags", 1510, -773, 0), ("barrels", 1470, -776, 0), ("cont_green", 1541, -806, 90), ("loot_ammo", 1498, -775, 180),
       ("barrier", 1474, -790, 90))
# C. Nhà ga
p.Z("C", "Nhà ga", [(1562, -812), (1690, -812), (1690, -768), (1562, -768)], "betong")
p.house("Nhà ga", 1650, -792, 0, "kem", 4, 3, "S1 N2 E1", None, "roof_32_lam", parts=[("x", 0, 1)],
        rooms=[("Phòng chờ", -16, -12, 0, 12), ("Phòng điều độ", 0, -12, 16, 12)],
        furn=[(0, "N", -12, "bench"), (0, "N", -5, "bench"), (0, "S", -12.5, "loot_locker"), (1, "S", 5, "desk"), (1, "S", 12, "loot_safe"), (1, "N", 11.5, "loot_drawer")])
p.many(("bench", 1636, -777, 180), ("sign_board", 1628, -776, 0), ("crates", 1586, -800, 0), ("cont_red", 1586, -788, 0), ("van", 1612, -778, 0), ("barrels", 1572, -776, 0), ("trash", 1662, -778, 0),
       ("lamp", 1624, -771, 0), ("fence_metal", 1682, -806, 90), ("fence_metal", 1682, -794, 90), ("fence_metal", 1682, -782, 90), ("crates", 1672, -774, 0), ("loot_chest", 1604, -798, 0), ("barrier", 1606, -806, 0), ("cont_blue", 1578, -806, 0))
# D. Bãi container nam đường
p.Z("D", "Bãi container", [(1566, -738), (1626, -734), (1664, -716), (1688, -696), (1688, -668), (1566, -668)], "betong")
p.many(("cont_red", 1580, -728, 0), ("cont_blue", 1580, -718.5, 0), ("cont_green", 1606, -724, 0), ("cont_open", 1582, -700, 0), ("cont_red", 1612, -704, 0), ("cont_green", 1612, -694.5, 0), ("cont_blue", 1638, -712, 0),
       ("cont_red", 1642, -694, 90), ("cont_blue", 1580, -680, 0), ("cont_green", 1608, -678, 0), ("cont_red", 1662, -692, 90), ("crates", 1628, -682, 0), ("barrels", 1590, -690, 0), ("loot_crate_mil", 1576, -700, 90),
       ("loot_chest", 1624, -692, 270), ("loot_locker", 1598, -712, 0), ("tires", 1656, -676, 0), ("crates", 1676, -684, 0), ("loot_toolbox", 1596, -672, 180), ("lamp", 1600, -688, 0), ("barrier", 1630, -724, -20), ("loot_ammo", 1650, -682, 0))
# E. Bãi xe tải phía tây
p.Z("E", "Bãi xe tải", [(1450, -758), (1534, -758), (1534, -690), (1450, -690)], "dat")
p.many(("truck", 1470, -746, 0), ("truck", 1470, -732, 0), ("trailer", 1500, -746, 0), ("van", 1500, -732, 0), ("car_wreck", 1522, -742, 0), ("cont_green", 1474, -712, 90), ("tires", 1488, -720, 0), ("barrels", 1506, -716, 0),
       ("crates", 1522, -722, 0), ("concrete_pipe", 1500, -702, 0), ("concrete_pipe", 1492, -702, 0), ("loot_toolbox", 1484, -733, 90), ("loot_chest", 1488, -708, 0), ("lamp", 1530, -732, 90), ("cable_reel", 1520, -702, 0), ("tires", 1458, -700, 0))
p.squad("Gác nhà ga", "trong", [(1642, -794), (1658, -790)])
p.squad("Trong kho ga", "trong", [(1492, -797), (1504, -794), (1518, -797)])
p.squad("Gác sân ga", "san", [(1548, -830), (1590, -830), (1620, -832)])
p.squad("Tuần bãi container", "tuan", [(1594, -706), (1626, -700), (1598, -686)], [(1570, -710), (1626, -712), (1628, -676), (1594, -690)])
p.squad("Gác bãi xe tải", "san", [(1484, -738), (1512, -734), (1508, -710)])
