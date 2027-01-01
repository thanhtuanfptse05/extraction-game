"""Build 16B's offline mesh library, placement records and contact data from the source kits."""
import csv
import json
import struct
import sys

import numpy as np

from terrain import ROOT, BASE, STAGE, OUT, QH, read

sys.path.insert(0, str(ROOT / "tools/quy-hoach-16"))
from meshes import unpack, arrays

ENV = BASE / "assets/export/environment"
LIB = OUT / "CuaHam16B"
LIB.mkdir(exist_ok=True)
KIT = BASE / "build"
ground = STAGE / "build/review04u"
native = read(KIT / "walk04m/cloud_manifest.json")["entries"]
svc = read(KIT / "review04n/install.json")
moved = read(KIT / "review04n/delta.json")["entries"]
trees = read(KIT / "review04s/delta.json")["entries"]
trees.update(read(KIT / "review04s/trees.json")["entries"])
plaza = read(ENV / "prop_04v/mesh.json")
crops = read(ENV / "prop_04w/mesh.json")
land = read(ground / "delta.json")["entries"]
s = read(ENV / "prop_04s/roblox-04s.json")
t = read(ENV / "prop_04t/roblox-04t.json")
u = read(ENV / "prop_04u/roblox-04u.json")
rows = list(csv.DictReader((QH / "vi-tri-B.csv").open(encoding="utf-8-sig")))
assert [r["model"] for r in rows] == t["layout"]
assert t["assets"][15]["at"][:2] == [23,307]
t["assets"][15]["at"][1] = float(rows[275]["Z"])
assert t["assets"][15]["at"][1] == 301
keys = {row["exported"] for row in csv.DictReader((QH / "aliases.csv").open(encoding="utf-8-sig"))}
keys = {k for k in keys if not k.startswith(("ULand","UScrub"))} | land.keys()
bounds = {k:r for group in (moved,trees,plaza,crops,land) for k,r in group.items()}


def write_mesh(key, attrs, faces, scale):
    xyz = attrs["POSITION"]/scale
    size = np.ptp(xyz, axis=0)
    assert len(faces) <= 20000 and np.all(np.isfinite(xyz))
    v = np.zeros(len(xyz),dtype=[("xyz","<f4",3),("norm","<f4",3),("uv","<f4",2),
                                ("tan","u1",4),("color","u1",4)])
    v["xyz"] = xyz
    v["norm"] = attrs["NORMAL"]
    v["tan"] = [127]*4
    v["color"] = attrs["COLOR_0"]
    assert v.dtype.itemsize == 40 and v["color"][:,3].min() == 255
    with (LIB / (key+".mesh")).open("wb") as f:
        f.write(b"version 2.00\n"+struct.pack("<HBBII",12,40,12,len(v),len(faces)))
        f.write(v.tobytes())
        f.write(faces.astype("<u4").tobytes())
    return size


def index(k):
    i = int(k.lstrip("N").split("_")[1])
    if i <= 256:
        return i
    if i >= 426:
        return 257 if i < 432 else 258 if i < 438 else 259
    return -1


def meshes():
    files = list((QH/"04W").glob("*.glb"))
    files = [f for f in files if not f.name.startswith("Shelter04U_")]
    files += [STAGE/"build/upload04m"/(b["name"]+".glb") for b in read(ground/"delta.json")["batches"]]
    made = set()
    for path in sorted(files):
        d, block = unpack(path.read_bytes())
        for i, obj in enumerate(d["meshes"]):
            k = obj["name"].removeprefix("CC")
            if k not in keys:
                continue
            assert k not in made
            made.add(k)
            if k in native:
                nominal = native[k]["geometrySize"]
                scale = min(.28,48/max(nominal))
            else:
                nominal = bounds[k][3:6]
                scale = bounds[k][7]
            attrs, faces = arrays(d,block,i)
            size = write_mesh(k,attrs,faces,scale)
            assert np.allclose(np.maximum(.01,size),np.maximum(.01,nominal),atol=.002), (k,size,nominal)
    assert made == keys, (len(keys-made),sorted(keys-made)[:6])
    print("Mesh files",len(made))
    result = []
    for k, v in native.items():
        ref = v["name"].removeprefix("CC")
        if k in svc["remove"] or ref not in made:
            continue
        center = np.array(v["center"]) + v["geometryOffset"]
        result.append([ref,index(k),*center.tolist(),*np.maximum(.01,v["geometrySize"]).tolist()])
    for k in sorted(keys - native.keys()):
        info = bounds[k]
        idx = index(k) if k.startswith("N") else 254 if k=="VPlaza000" else -1
        result.append([k,idx,*info[:6]])
    assert set(r[0] for r in result)==made
    assert set(range(260)) <= set(r[1] for r in result)
    return result


def scene():
    visual = meshes()
    raw = read(KIT/"walk04m/native.json")
    info = dict(visual=visual,boxes=raw["boxes"],extras=raw["extras"],
                lamps=svc["lamps"],solids=[r for r in svc["solids"] if r[0]!="Road"],
                disabled=svc["disable"],roads=read(ground/"roads.json"),
                additions=t["assets"],beds=u["beds"],layout=rows,
                trips=list(read(QH/"measure.json")["B"]["trips"].values()),
                routes=read(QH/"bo-cuc-B.json")["plans"][3]["roads"],
                **{key:s[key] for key in ("slots","moves","plaza","poles","lines","drops")})
    assert len(info["roads"])>3000 and len(info["poles"])==82
    (OUT/"scene.json").write_text(json.dumps(info,ensure_ascii=False,separators=(",",":")),encoding="utf8")
    print({k:len(v) for k,v in info.items()})


if __name__=="__main__":
    scene()
