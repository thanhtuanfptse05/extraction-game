"""Mã, khóa chuỗi và hình của từng phụ kiện, cộng tỉ lệ trạng thái xấu TẠM theo nhóm súng. Dùng bởi xuat.py."""
# khóa trong phu_kien.py -> mã
MA={'nho':'small_dot','hop':'box_dot','phan_xa':'open_reflex','holo':'holographic','ong_do':'tube_dot','lang_tru':'prism','ong_ngan':'short_scope','pso':'pso','lk4':'prism_4x','hai_nac':'two_stage','ong_dai':'long_scope',
 'giam_thanh':'suppressor','chup_lua':'flash_hider','ham_giat':'brake','bu_giat':'compensator','siet':'choke','mo_vit':'duckbill','rang_cua':'breacher','noi':'extension','duc_lo':'perforated','xe_khe':'slotted'}
TEN={'Nòng ngắn':'short','Nòng vừa':'medium','Nòng dài':'long',
 'Báng gập súng lục':'pistol_folding','Gỗ':'wood','Rút':'sliding','Không báng':'none','Cố định':'fixed','Gập':'folding','Nắp đuôi':'end_cap','Đế dày':'thick_pad','Nhựa':'polymer','Tay cầm ngắn':'grip_only','Khung':'skeleton','Ngắn':'compact',
 'Đệm lưới':'mesh_pad','Yên áp má':'cheek_rest','Ủng':'boot','Hai thanh':'twin_rod','Nhôm gập':'aluminium','Ống nhẹ':'light_tube',
 'Băng dài':'long','Băng trống, hộp lớn':'drum','Băng ngắn':'short','Hai băng kẹp đôi':'coupled','Ống đạn nối dài':'tube','Băng rời nhỏ':'small'}
def ma_mon(x):
    """(mã món, khóa chuỗi). Băng đạn thêm số viên vào mã, chuỗi nhận tham số {count}."""
    if 'key' in x: ten=MA[x['key']]
    elif x['slot']=='magazine': ten=TEN[x['name'].rsplit(', ',1)[0]]
    else: ten=TEN[x['name']]
    return f"{x['slot']}_{ten}"+(f"_{x['magazine']}" if x['slot']=='magazine' else ''),f"attach.{x['slot']}.{ten}"
# mã món -> khe và lựa chọn trong src/Shared/Models/GunParts/<khẩu>.luau
KINH=dict(small_dot='cham_do_nho',box_dot='cham_do_hop',open_reflex='phan_xa',holographic='holo',tube_dot='cham_do_ong',prism='lang_tru',short_scope='ong_ngan',prism_4x='lang_kinh',two_stage='hai_nac',long_scope='ong_dai')
CHUNG={**{'sight_'+k:{'kinh':v} for k,v in KINH.items()},'sight_pso':{'hong':'pso'},'muzzle_suppressor':{'dau':'giam_thanh'},'muzzle_flash_hider':{'dau':'chup_lua'},'muzzle_brake':{'dau':'ham_giat'},
 'barrel_short':{'nong':'ngan'},'barrel_medium':{'nong':'vua'},'barrel_long':{'nong':'dai'}}
RIENG={
 'glock_17':{'muzzle_compensator':{'dau':'bu'},'stock_pistol_folding':{'bang':'gap'},'magazine_long_33':{'dan':'33'},'magazine_drum_50':{'dan':'trong'}},
 'colt_python':{'muzzle_brake':{'ham':'ham_giat'},'sight_short_scope':{'kinh':'ong_luc'}},
 'desert_eagle':{'magazine_long_10':{'dan':'dai'}},
 'uzi':{'stock_wood':{'bang':'go'},'stock_sliding':{'bang':'rut'},'stock_none':{'bang':'khop'},'magazine_long_25':{'dan':'vua'},'magazine_long_32':{'dan':'dai'}},
 'mp5':{'muzzle_flash_hider':{'dau':'ba_chau'},'stock_fixed':{'bang':'co_dinh'},'stock_folding':{'bang':'gap'},'stock_end_cap':{'bang':'nap'},'magazine_short_20':{'dan':'thang'},'magazine_coupled_30':{'dan':'doi'},'magazine_drum_60':{'dan':'trong'}},
 'p90':{'stock_thick_pad':{'bang':'day'}},
 'vector':{'stock_sliding':{'bang':'rut'},'stock_fixed':{'bang':'co_dinh'},'magazine_short_17':{'dan':'17'},'magazine_drum_50':{'dan':'trong'}},
 'hai_nong':{'muzzle_choke':{'dau':'ong_siet'},'stock_polymer':{'bang':'nhua'},'stock_grip_only':{'bang':'ngan'}},
 'remington_870':{'muzzle_breacher':{'dau':'rang_cua'},'stock_polymer':{'bang':'nhua'},'stock_folding':{'bang':'gap'},'stock_grip_only':{'bang':'tay_cam'},'magazine_tube_7':{'ong':'noi_dai'}},
 'spas_12':{'muzzle_extension':{'dau':'noi_dai'},'muzzle_duckbill':{'dau':'mo_vit'},'muzzle_breacher':{'dau':'rang_cua'},'stock_fixed':{'bang':'co_dinh'}},
 'ak_47':{'sight_small_dot':None,'sight_box_dot':None,'muzzle_compensator':{'dau':'ruoi_bu'},'stock_folding':{'bang':'gap'},'stock_sliding':{'bang':'ong'},'magazine_drum_60':{'dan':'trong'}},
 'm4a1':{'stock_skeleton':{'bang':'khung'},'stock_compact':{'bang':'ngan'},'magazine_drum_60':{'dan':'trong'}},
 'aug':{'sight_long_scope':None,'stock_mesh_pad':{'bang':'luoi'},'stock_cheek_rest':{'bang':'ma'},'magazine_long_42':{'dan':'trong_dai'}},
 'scar_l':{'stock_boot':{'bang':'ung'},'stock_sliding':{'bang':'rut'},'stock_twin_rod':{'bang':'pdw'},'magazine_drum_60':{'dan':'trong'}},
 'kar98k':{'stock_polymer':{'bang':'nhua'},'magazine_long_10':{'dan':'hop10'}},
 'svd':{'stock_polymer':{'bang':'nhua'},'stock_folding':{'bang':'gap'},'magazine_long_20':{'dan':'dai'}},
 'awm':{'stock_aluminium':{'bang':'khung'},'magazine_long_10':{'dan':'10'}},
 'rpk':{'stock_polymer':{'bang':'nhua'},'stock_folding':{'bang':'gap'},'magazine_drum_75':{'dan':'trong'}},
 'm249':{'stock_sliding':{'bang':'rut'},'stock_light_tube':{'bang':'ong'},'magazine_short_75':{'dan':'tui'},'magazine_small_30':{'dan':'bang'}},
 'm134':{'muzzle_perforated':{'dau':'lo'},'muzzle_slotted':{'dau':'khe'},'magazine_drum_400':{'dan':'trong','pin':'balo'}},
}
def hinh(ma,mon): return RIENG[ma].get(mon,CHUNG.get(mon))
# TẠM: tỉ lệ của khẩu mẫu cùng nhóm (phiếu GĐ1.4) ở sát thương gốc của khẩu mẫu; xuat.py nhân theo sát thương mới.
TRANG_THAI={'pistol':(20,{'bleeding':.1,'trauma':.2}),'smg':(16,{'bleeding':.1,'trauma':.2}),'shotgun':(12,{'bleeding':.25,'fracture':.1,'trauma':.3}),
 'rifle':(25,{'bleeding':.15,'trauma':.25}),'sniper':(75,{'fracture':.2,'trauma':.3}),'mg':(24,{'bleeding':.15,'trauma':.25})}
