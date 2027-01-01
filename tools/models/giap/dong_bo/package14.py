"""Bundle the actual QS14 GLBs and Studio captures for offline review."""
import base64
import json
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED

from kit import OUT, MODELS, ICONS, KEYS

PROOF = Path("docs/demos/bang-chung/GD4-giap-mu")
REFERENCE = Path("docs/design/model/quan-su-2d-qs13/giap-hai-lop.png")


def uri(path):
    ext = {"glb":"model/gltf-binary", "png":"image/png", "jpg":"image/jpeg"}[path.suffix[1:]]
    return f"data:{ext};base64," + base64.b64encode(path.read_bytes()).decode("ascii")


def main():
    data=json.loads((MODELS/'index.json').read_text(encoding='utf8'))
    shots={p.stem[5:]:uri(p) for p in PROOF.glob('qs14-*.jpg')}
    assert len(shots)==12
    shots["art"]=uri(REFERENCE)
    for key,entry in data.items():
        entry['bin']=uri(MODELS/entry['model'])
        entry['image']=uri(ICONS/entry['icon'])
    doc=Path(__file__).with_name('review.html').read_text(encoding='utf8')
    (OUT/'Giap-va-mu-QS14.html').write_text(doc.replace('/*PACK*/null',json.dumps(
        dict(items=data,keys=KEYS,shots=shots),separators=(',',':'))),encoding='utf8')
    path=OUT/'Giap-mu-QS14-GLB-PNG.zip'
    with ZipFile(path,'w',ZIP_DEFLATED) as z:
        for info in data.values():
            z.write(MODELS/info['model'],'GLB/'+info['model'])
            z.write(ICONS/info['icon'],'PNG/'+info['icon'])
        z.write(MODELS/'index.json','GLB/index.json')
        for tex in sorted((OUT/'DesertR15').glob('field-*.png')):
            z.write(tex,'Textures/'+tex.name)
        for proof in sorted(PROOF.glob('qs14-*.*')):
            z.write(proof,'Preview/'+proof.name)
        z.write(REFERENCE,'Preview/QS13.png')
        z.write(OUT/'outlines.json','Preview/outlines.json')
        z.writestr('README.txt', 'Extraction Game / QS14\n12 bộ quân sự R15. Cấp 1 và 2 có một bộ. Các cấp sau dùng a cho nhẹ, b cho nặng. '
                   'Trong GLB, g là giáp, m là mũ. Mã GT/MU và điểm gắn trong GLB/index.json.\n'
                   'Tâm giáp ở cao độ 3 stud, tâm mũ ở 4,5 stud. Model hướng +Z trong tọa độ ảnh. '
                   'Khi xem cả bộ đặt mũ cao thêm 1,5 stud so với thân. Khi mặc gắn từng cụm vào xương R15 tương ứng. '
                   'Màu và nhám nhúng trong GLB. Preview chứa ảnh trực tiếp trong Roblox Studio, ảnh kiểm lưới và mẫu duyệt.')
    with ZipFile(path) as z:
        assert z.testzip() is None
        for entry in data.values():
            assert z.read('GLB/'+entry['model'])==(MODELS/entry['model']).read_bytes()
            assert z.read('PNG/'+entry['icon'])==(ICONS/entry['icon']).read_bytes()
        print('Verified',len(z.namelist()),'members,',path.stat().st_size,'bytes')


if __name__=='__main__':
    main()
