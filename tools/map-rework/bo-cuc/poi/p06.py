from lib import Poi

p = Poi("P06", "Bãi xe", "Biển quảng cáo lớn cao 28",
        "Xe đỗ thành dãy tạo hành lang nấp ở giữa, xưởng sửa xe phía bắc, nhà bảo vệ canh cổng, bãi phế liệu tây đường.")
p.Z("A", "Dãy xe", [(1562, -236), (1690, -236), (1690, -158), (1562, -158)], "betong")
R = ["car_blue", "car_red", "car_wreck", "car_yellow", "van", "car_blue"]
for j, z in enumerate((-222, -202, -176)):
    for i in range(6):
        if (i, j) in ((2, 1), (4, 0), (1, 2), (0, 2)):
            continue
        p.P(R[(i * 2 + j) % 6], 1576 + 20 * i, z, 90 if j == 2 else (0 if (i + j) % 2 else 180))
p.many(("bus", 1650, -190, 0), ("bus", 1610, -188.5, 180), ("loot_chest", 1616, -202, 0), ("tires", 1656, -222, 0), ("loot_toolbox", 1597, -176, 0), ("barrier", 1580, -188, 90), ("loot_ammo", 1634, -210, 0), ("crates", 1682, -188, 0), ("loot_crate_mil", 1666, -178, 0),
       ("trash", 1594, -212, 0), ("lamp", 1626, -230, 0), ("lamp", 1590, -165, 0), ("barrels", 1682, -210, 0), ("tires", 1668, -164, 0), ("barrier", 1644, -160, 0))
p.Z("B", "Xưởng sửa xe", [(1596, -292), (1672, -292), (1672, -240), (1596, -240)], "betong")
p.house("Xưởng sửa xe", 1634, -266, 0, "f", 4, 2, "N1 E0", "N0 N2 N3", "shed", bays="S0 S2",
        furn=[(0, "N", -18, "workbench"), (0, "N", 0, "shelf_tall"), (0, "N", 10, "loot_cabinet"), (0, "S", 18, "loot_locker"), (0, "W", 6, "tires"), (0, "N", 18, "drill_press")])
p.many(("forklift", 1662, -248, 0), ("tires", 1606, -248, 0), ("barrels", 1666, -284, 0), ("tires", 1650, -284, 0), ("crates", 1604, -284, 0), ("loot_toolbox", 1658, -285, 180), ("car_wreck", 1634, -285, 0))
p.Z("C", "Nhà bảo vệ và cổng", [(1550, -286), (1594, -286), (1594, -240), (1556, -240)], "dat")
p.house("Nhà bảo vệ", 1574, -264, 0, "son", 3, 3, "W1 S1", None, "roof_24_san", furn=[(0, "N", -7, "desk"), (0, "N", 1.5, "loot_drawer"), (0, "N", 7.5, "loot_safe"), (0, "E", 0, "loot_locker"), (0, "E", 7.4, "bench")])
p.many(("barrier", 1552, -246, 100), ("sandbags", 1568, -244, 0), ("fence_metal", 1588, -244, 0))
p.Z("D", "Chân biển quảng cáo", [(1566, -150), (1640, -150), (1640, -134), (1590, -134)], "dat")
p.P("billboard", 1616, -146, 200)
p.many(("crates", 1594, -146, 0), ("barrier", 1634, -140, 0))
p.Z("E", "Bãi phế liệu", [(1446, -238), (1516, -238), (1522, -132), (1446, -132)], "dat")
p.many(("car_wreck", 1460, -226, 0), ("car_wreck", 1480, -224, 90), ("car_wreck", 1502, -226, 0), ("cont_red", 1462, -204, 0), ("tires", 1484, -206, 0), ("tires", 1488, -204, 0), ("truck", 1502, -200, 90), ("rubble", 1470, -190, 0), ("car_wreck", 1484, -182, 0), ("cont_open", 1466, -166, 0), ("tires", 1492, -168, 0),
       ("barrels", 1506, -172, 0), ("loot_chest", 1476, -204, 90), ("loot_crate_mil", 1460, -166, 90), ("loot_toolbox", 1492, -216, 0), ("car_wreck", 1502, -152, 20), ("crates", 1484, -148, 0), ("rubble", 1464, -146, 0), ("loot_ammo", 1476, -178, 0))
p.squad("Trong xưởng sửa xe", "trong", [(1622, -267), (1638, -264), (1650, -268)])
p.squad("Trong nhà bảo vệ", "trong", [(1572, -262)])
p.squad("Gác cổng", "san", [(1560, -248), (1578, -240)])
p.squad("Tuần dãy xe", "tuan", [(1600, -210), (1640, -212), (1660, -200)], [(1568, -212), (1688, -212), (1686, -168), (1570, -166)])
p.squad("Gác phế liệu", "san", [(1486, -194), (1474, -178), (1498, -186)])
