"""Tên tiếng Việt và nhóm trong thư viện của từng mẫu trên map Hồ Marlow. Chỉ dùng cho bàn 2D, không phải chữ trong game."""

MAU = {"go": "gỗ", "kem": "kem", "lam": "lam", "son": "sơn đỏ", "tre": "tre"}
KIEU = {"door": "có cửa", "solid": "kín", "window": "có cửa sổ", "bay": "cửa cuốn"}
MAI = {"lam": "xanh lam", "la": "lá", "san": "đỏ san hô", "thong": "xanh thông"}

NHOM = {
    "Sàn, cột, mái": dict(ffloor="Sàn xưởng", fpost="Cột xưởng", saw_roof="Mái răng cưa", truss="Giàn mái", column="Cột tròn", chimney_s="Ống khói nhỏ", roof_shed_24="Mái lán 24", awning="Mái hiên", canopy="Mái che", step="Bậc thềm", ruin_wall="Tường đổ", door_leaf="Cánh cửa"),
    "Rào & cổng": dict(barrier="Rào chắn bê tông", fence_metal="Rào sắt", fence_tre="Rào tre", fence_wood="Rào gỗ", gate_farm="Cổng nông trại", gate_post="Trụ cổng", gate_sign="Biển cổng", wall_stone_low="Tường đá thấp", curb="Bó vỉa", sandbags="Bao cát", boards="Ván đóng chắn"),
    "Đồ trong nhà": dict(bed="Giường", bunk_bed="Giường tầng", cot="Giường gấp", bench="Ghế dài", chair="Ghế", stool="Ghế đẩu", sofa="Sofa", table="Bàn", desk="Bàn làm việc", counter="Quầy", shelf_books="Kệ sách", shelf_goods="Kệ hàng", shelf_tall="Kệ cao", stove="Bếp lò", fridge="Tủ lạnh", sink="Bồn rửa", rug="Thảm", picture="Tranh treo", lantern="Đèn lồng", workbench="Bàn thợ", radio_rack="Tủ máy radio", control_panel="Bảng điều khiển", basket="Giỏ"),
    "Máy & xưởng": dict(conveyor="Băng tải", conveyor_tall="Băng tải cao", crane_gantry="Giàn cẩu", crusher="Máy nghiền", dam_gate="Cửa đập", dam_wall="Thân đập", drill_press="Máy khoan", gearbig="Bánh răng lớn", generator="Máy phát điện", hopper="Phễu rót", lathe="Máy tiện", pipe_elbow="Ống cong", pipe_leg="Chân ống", pipe_str="Ống thẳng", press="Máy ép", pump="Máy bơm", pump_big="Máy bơm lớn", saw_table="Bàn cưa", silo="Silo", stack="Ống khói", tank="Bồn đứng", tank_h="Bồn nằm", valve="Van", water_wheel="Guồng nước", watertower="Tháp nước", windmill="Cối xay gió", well="Giếng", gas_cylinder="Bình ga", cement_bags="Bao xi măng", concrete_pipe="Ống bê tông"),
    "Xe & tàu": dict(bus="Xe buýt", car_blue="Ô tô xanh", car_red="Ô tô đỏ", car_yellow="Ô tô vàng", car_wreck="Xác ô tô", cart="Xe kéo", excavator="Máy xúc", forklift="Xe nâng", tractor="Máy kéo", trailer="Rơ moóc", truck="Xe tải", van="Xe van", wheelbarrow="Xe cút kít", wagon_rail="Toa tàu", rail_bed="Nền đường ray", rail_buffer="Chắn cuối ray", rail_track="Đường ray", boat_beached="Thuyền mắc cạn", boat_small="Thuyền nhỏ"),
    "Hàng & vật nấp": dict(barrel="Thùng phuy", barrels="Cụm thùng phuy", cable_reel="Cuộn cáp", cont_blue="Container xanh lam", cont_green="Container xanh lá", cont_open="Container mở", cont_red="Container đỏ", crates="Chồng thùng gỗ", fish_crate="Thùng cá", hay_bale="Kiện rơm", hay_stack="Đống rơm", log="Khúc gỗ", log_pile="Đống gỗ tròn", lumber_stack="Chồng gỗ xẻ", woodpile="Đống củi", pallet="Pallet", sack_pile="Đống bao tải", stone_block="Khối đá xẻ", tires="Chồng lốp", trash="Thùng rác", rubble="Đống gạch vụn", gravel_pile="Đống sỏi"),
    "Ngoài trời & biển hiệu": dict(billboard="Bảng quảng cáo", campfire="Bếp lửa trại", tent="Lều", tent_big="Lều lớn", flag_camp="Cờ trại", den_mouth="Miệng hang", nest="Ổ quái", bones="Xương", dish="Chảo thu sóng", radio_mast="Cột radio", lamp="Cột đèn", pole="Cột điện", wire="Dây điện", cable="Dây cáp", mailbox="Hòm thư", sign_board="Biển báo", sign_gas="Biển trạm xăng", sign_post="Cột chỉ đường", sign_shop="Biển cửa hàng", stall_frame="Khung sạp", stall_table="Bàn sạp", watchtower="Chòi canh", crop="Luống cây trồng", field_rows="Luống ruộng", dash="Vạch kẻ đường"),
    "Bến nước & cầu": dict(bridge="Nhịp cầu", bridge_rail="Lan can cầu", dock_deck="Sàn bến", dock_post="Cọc bến", dock_rail="Lan can bến", net_rack="Giá phơi lưới", buoy="Phao", lily="Lá súng", reed="Lau sậy", waterfall="Thác nước"),
    "Cây cỏ": dict(bamboo_a="Bụi tre lớn", bamboo_b="Bụi tre nhỏ", bush_a="Bụi rậm A", bush_b="Bụi rậm B", fern="Dương xỉ", flower_a="Hoa", grass_a="Cỏ A", grass_b="Cỏ B", pine_a="Thông cao", pine_b="Thông vừa", pine_c="Thông bé", pine_dead="Thông khô", stump="Gốc cây", tree_gold="Cây lá vàng", tree_green="Cây lá xanh", tree_red="Cây lá đỏ"),
    "Đá & núi": dict(rock_a="Đá A", rock_b="Đá B", rock_c="Đá C", rock_flat="Đá phẳng", cliff_a="Vách đá A", cliff_b="Vách đá B", cliff_low="Vách đá thấp", cliff_quarry="Vách mỏ đá", mount_a="Núi xa A", mount_b="Núi xa B"),
}
HOM = "Hòm loot"
LOP = {"linh": ("Chỗ đứng của lính", "Lính & quái"), "quai": ("Chỗ đứng của quái", "Lính & quái"), "vao": ("Điểm vào", "Điểm vào & rút"), "rut": ("Điểm rút", "Điểm vào & rút")}


def ten(k):
    """(tên, nhóm) của một mẫu."""
    if k in LOP:
        return LOP[k]
    for nhom, ds in NHOM.items():
        if k in ds:
            return ds[k], nhom
    p = k.split("_")
    if p[0] == "wall" and p[1] in MAU:
        return "Tường %s %s" % (MAU[p[1]], KIEU[p[2]]), "Tường nhà"
    if p[0] == "fwall":
        return "Tường xưởng %s" % KIEU[p[1]], "Tường nhà"
    if p[0] == "post":
        return "Cột góc %s" % MAU[p[1]], "Tường nhà"
    if p[0] == "roof":
        return "Mái %s %s" % (MAI[p[2]], p[1]), "Sàn, cột, mái"
    if p[0] == "floor":
        return "Sàn nhà %s" % p[1], "Sàn, cột, mái"
    return None
