"""Kiểm không cần chụp: dựng mọi khẩu trong khau/ theo mọi cấu hình, đếm tam giác từng bộ phận, soát mã chất, tên bộ phận và cạnh hở.
  python tools/models/sung/kiem.py [khẩu...]
Thoát 1 khi có mã chất ngoài vat_lieu.py, tên bộ phận sai quy ước, hoặc thiếu khai báo bắt buộc của một khẩu."""
import sys,os,re,glob,importlib
D=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[D,D+'/khau',D+'/do']
import bpy,bmesh
bpy.ops.wm.read_factory_settings(use_empty=True)
import kit,vat_lieu,khop
ds=sys.argv[1:] or sorted(os.path.basename(f)[:-3] for f in glob.glob(D+'/khau/*.py'));loi=[]
for ten in ds:
    G=importlib.import_module(ten)
    for k in('TEN_KHAU','DAI','CAU_HINH','dung','THAO','MO'):
        if not hasattr(G,k) and not (k=='dung' and hasattr(G,'DIEM')): loi.append(f'{ten}: thiếu {k}')
    if hasattr(G,'DIEM'): loi+=[f'{ten}: thiếu {k} (chuẩn khớp)' for k in('LOP','LAP_DUOC','than_sung') if not hasattr(G,k)]
    loi+=[f'{ten}: {x}' for x in vat_lieu.nap_rieng(G)]
    print(f'\n== {ten}: {getattr(G,"TEN_KHAU","?")}')
    for ch,pk in G.CAU_HINH.items():
        kit.lam_lai();khop.dung_khau(G,pk);tg=kit.hoan_thien();ho=0
        for bo,khoi in kit.PARTS.items():
            if not re.fullmatch(r'[a-z0-9]+(_[a-z0-9]+)*',bo): loi.append(f'{ten}/{ch}: tên bộ phận "{bo}" sai quy ước')
            for o in khoi:
                if o['chat'] not in vat_lieu.VAT_LIEU: loi.append(f'{ten}/{ch}/{bo}: mã chất "{o["chat"]}" không có trong vat_lieu.py')
                if o['chat'][0]=='K': continue                          # mặt kính là lá mỏng một mặt, hở là đúng
                bm=bmesh.new();bm.from_mesh(o.data);ho+=sum(1 for e in bm.edges if not e.is_manifold);bm.free()
        goc=sum(v for b,v in tg.items() if not b.startswith('pk_'))
        print(f'  {ch:10s} {sum(tg.values()):6d} tam giác (thân {goc}, phụ kiện {sum(tg.values())-goc}), {len(tg)} bộ phận, {sum(len(k) for k in kit.PARTS.values())} khối, cạnh hở {ho}')
        print('     '+', '.join(f'{b} {v}' for b,v in tg.items()))
print('\nLỖI:\n  '+'\n  '.join(loi) if loi else '\nĐẠT: mọi mã chất và tên bộ phận hợp lệ.');sys.exit(1 if loi else 0)
