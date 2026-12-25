from lib import Poi

p = Poi("P17", "Đài radio", "Cột phát sóng cao 70, cao nhất map",
        "Cột phát sóng có rào ở giữa, nhà phát sóng phía tây, nhà máy phát phía bắc, sân chảo thu phía đông sát đầu đường đất.")
p.Z("A", "Chân cột sóng", [(2796, -386), (2844, -386), (2844, -340), (2796, -340)], "betong")
p.many(("radio_mast", 2820, -364, 0), ("fence_metal", 2834, -384, 0), ("fence_metal", 2798, -372, 90), ("fence_metal", 2804, -344, 0), ("fence_metal", 2842, -372, 90), ("control_panel", 2830, -356, 270), ("loot_toolbox", 2830, -372, 270), ("crates", 2806, -354, 0), ("sandbags", 2836, -346, 0), ("cable_reel", 2806, -374, 0))
p.Z("B", "Nhà phát sóng", [(2752, -364), (2794, -364), (2794, -314), (2752, -314)], "dat")
p.house("Nhà phát sóng", 2774, -338, 90, "kem", 4, 3, "S1 N2 E1", None, "roof_32_lam", parts=[("x", 0, 1)],
        rooms=[("Phòng thu", -16, -12, 0, 12), ("Phòng máy phát sóng", 0, -12, 16, 12)],
        furn=[(0, "N", -12, "desk"), (0, "N", -4.5, "loot_locker"), (0, "S", -11.2, "shelf_books"), (1, "S", 4, "radio_rack"), (1, "S", 8, "radio_rack"), (1, "S", 12.6, "radio_rack"), (1, "N", 12, "loot_safe")])
p.many(("bench", 2790, -318, 90), ("trash", 2790, -326, 0), ("barrels", 2756, -318, 0))
p.Z("C", "Nhà máy phát", [(2846, -412), (2900, -408), (2900, -376), (2846, -376)], "dat")
p.house("Nhà máy phát", 2866, -392, 0, "son", 3, 3, "S1 E1", None, "roof_24_san", furn=[(0, "N", -6.5, "generator"), (0, "N", 4, "control_panel"), (0, "N", 8.4, "loot_ammo"), (0, "W", 5, "loot_cabinet")])
p.many(("barrels", 2884, -400, 0), ("generator", 2892, -388, 90), ("crates", 2884, -380, 0))
p.Z("D", "Sân chảo thu", [(2848, -362), (2910, -356), (2910, -308), (2848, -312)], "betong")
p.many(("dish", 2872, -338, 0), ("dish", 2900, -332, 20), ("van", 2860, -356, 0), ("control_panel", 2886, -340, 0), ("loot_crate_mil", 2886, -328, 0), ("crates", 2858, -324, 0), ("sandbags", 2880, -318, 0), ("loot_chest", 2862, -346, 0), ("concrete_pipe", 2902, -350, 0), ("barrier", 2896, -316, 20), ("lamp", 2852, -350, 0))
p.Z("E", "Sân nam", [(2796, -336), (2844, -336), (2844, -306), (2796, -306)], "dat")
p.many(("truck", 2816, -326, 0), ("crates", 2838, -322, 0), ("loot_chest", 2806, -318, 0), ("tires", 2832, -312, 0), ("rock_c", 2816, -310, 0), ("loot_bag", 2826, -318, 0))
p.squad("Trong nhà phát sóng", "trong", [(2774, -330), (2772, -346)])
p.squad("Trong nhà máy phát", "trong", [(2866, -389)])
p.squad("Gác chân cột", "san", [(2812, -350), (2836, -352)])
p.squad("Tuần sân chảo", "tuan", [(2884, -348), (2880, -326), (2856, -330)], [(2850, -348), (2888, -352), (2890, -314), (2852, -318)])
p.squad("Gác đầu đường", "san", [(2888, -370), (2870, -368)])
