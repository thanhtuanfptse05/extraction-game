"""Stage the project's 04U terrain builder locally with the approved B plan."""
import json
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BASE = ROOT.parent / "extraction-game-sanh-can-cu"
OUT = ROOT / "build/Base16B"
STAGE = OUT / "terrain"
QH = ROOT / "build/QH16"


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def stage():
    for rel in ("assets/source/prop_04n.py", "assets/source/prop_ground_04inner.py",
                "tools/walk04i/cloud_export.py", "tools/review04t/aprons.json",
                "build/walk04m/native.json", "build/review04n/delta.json", "build/inner04/kit.json"):
        dest = STAGE / rel
        dest.parent.mkdir(exist_ok=True, parents=True)
        shutil.copyfile(BASE / rel, dest)
    for rel in ("build/upload04m", "build/review04u"):
        (STAGE / rel).mkdir(exist_ok=True, parents=True)
    qdir = "extraction-game-quy-hoach/build/qh"
    (OUT / qdir).mkdir(exist_ok=True, parents=True)
    shutil.copyfile(ROOT.parent / qdir / "network-04t.json", OUT / qdir / "network-04t.json")
    old = read(ROOT.parent / qdir / "current-04t.json")
    old["p"] = read(QH / "bo-cuc-B.json")["plans"][3]
    kind, rings = old["rings"][275]
    assert kind == "unit_cistern" and abs(rings[0][0][1] - 307.383) < .01
    for ring in rings:
        for pt in ring:
            pt[1] -= 6
    (OUT / qdir / "current-04t.json").write_text(json.dumps(old), encoding="utf8")
    ground = STAGE / "assets/source/prop_ground_04inner.py"
    ground.write_text(ground.read_text(encoding="utf-8-sig").replace("len(roads)==26", "len(roads)==30"), encoding="utf8")
    # This stage uses the native encoder only, not the legacy measurement module.
    base = STAGE / "assets/source/prop_04n.py"
    base.write_text(base.read_text(encoding="utf-8-sig").replace("from measure import pose,mesh,work,doc", ""), encoding="utf8")
    src = (BASE / "assets/source/prop_04u.py").read_text(encoding="utf-8-sig")
    # Crops come from the colour-corrected WCrop meshes in the 04W package.
    src = src[:src.index("from prop_04u_crops")] + src[src.index("finish()\nprint('verges'"):]
    start = src.index(" if j==0:points=")
    stop = src.index("lane=(field", start)
    src = src[:start] + """ if j==5:points=[*points,[113,339]]
 if j==26:points=[[89,292],[67,292],*points]
 if j==27:points=[[89,292],[97,276],*points]
 if j==29:points=[[89,292],*points]
 line(points,r['width'],.30 if r['type'] in ('main','vehicle') else .21)
""" + src[stop:]
    # Keep the gate threshold. Restrict the old apron to the threshold itself.
    src = src.replace("road=np.minimum(road,apron)", "road=np.minimum(road,np.maximum(apron,354-Z))")
    src = src.replace("tire=smooth((z-320)/23)*smooth((355-z)/4)*(abs(abs(x)-4.35)<.73)",
                      "tire=smooth((z-348)/3)*smooth((355-z)/2)*(abs(abs(x-8)-4.35)<.73)")
    src = src.replace("((24,316),(40,321),4,4)", "((24,316),(31,310),4,4)")
    # Preserve the approved surface palette with a darker lane for vehicles.
    src = src.replace("col=np.where((bank>=0)", """car=np.full_like(X,1000.)
field['road']=car
line([*field['roads'][5]['points'],[113,339]],16,.30)
soil[(at(car,centers)<0)&(z>=336)]-=[24,18,8]
col=np.where((bank>=0)""")
    (STAGE / "terrain16.py").write_text(src,encoding="utf8")
    subprocess.run([sys.executable, "-B", "-X", "utf8", "terrain16.py"], cwd=STAGE, check=True)


if __name__ == "__main__":
    stage()
