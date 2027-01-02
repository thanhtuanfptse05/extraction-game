"""Ghi bảng mảnh và khớp NPC cho game đọc, từ assets/export/npc/*.glb và assets/export/npc/tai_len.json.

  python tools/models/npc/ghi_npc.py

Sinh src/Shared/Models/NpcParts.luau và NpcIds.luau. Chạy lại sau mỗi lần xuất hay tải lên, rồi chạy stylua src. Chỉ cần numpy.
Hệ trục ghi ra: gốc giữa hai bàn chân, trên +Y, mặt trước -Z, tay phải +X (glTF quay nửa vòng quanh trục đứng).
"""

import glob
import json
import os
import struct

import numpy as np

GOC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../..")
TEP = os.path.join(GOC, "assets/export/npc")
RA = os.path.join(GOC, "src/Shared/Models")
DAU = "--!strict\n-- {}\n-- SINH BỞI tools/models/npc/ghi_npc.py, không sửa tay.\n"
XOAY = np.array([-1, 1, -1])


def so(v):
    return "{ " + ", ".join(f"{x:.4f}".rstrip("0").rstrip(".").replace("-0", "0") if abs(x) < 5e-5 else f"{x:.4f}".rstrip("0").rstrip(".") for x in v) + " }"


def doc(tep):
    with open(tep, "rb") as f:
        b = f.read()
    assert b[:4] == b"glTF", f"{tep}: tệp LFS chưa tải"
    n = struct.unpack("<I", b[12:16])[0]
    j = json.loads(b[20 : 20 + n])
    khop, manh = {}, {}
    cha = {c: i for i, x in enumerate(j["nodes"]) for c in x.get("children", [])}

    def cho(i):
        t = np.array(j["nodes"][i].get("translation", [0, 0, 0]), float)
        return t + (cho(cha[i]) if i in cha else 0)

    for i, x in enumerate(j["nodes"]):
        if x["name"].startswith("Khop_"):
            c = j["nodes"][cha[i]]["name"]
            khop[x["name"][5:]] = (c[5:] if c.startswith("Khop_") else None, cho(i) * XOAY)
        elif "mesh" in x:
            lo, hi, vien = [], [], None
            for p in j["meshes"][x["mesh"]]["primitives"]:
                a = j["accessors"][p["attributes"]["POSITION"]]
                lo.append(a["min"])
                hi.append(a["max"])
                vl = j["materials"][p["material"]]["name"]
                vien = vl[5:11] if vl.startswith("vien_") else None
            lo, hi = np.min(lo, 0), np.max(hi, 0)
            manh[x["name"]] = ((cho(i) + (lo + hi) / 2) * XOAY, hi - lo, j["nodes"][cha[i]]["name"][5:], vien)
    return khop, manh


def bang(tep_ra, dau, ds):
    dong = [DAU.format(dau)]
    dong.append("export type Vec3 = { number }\nexport type Joint = { parent: string?, at: Vec3 }\n")
    dong.append("export type Mesh = { joint: string, center: Vec3, size: Vec3, outline: string? }\nexport type Npc = { joints: { [string]: Joint }, meshes: { [string]: Mesh } }\n\nreturn {\n")
    for tep in ds:
        khop, manh = doc(tep)
        dong.append(f"\t{os.path.basename(tep)[:-4]} = {{\n\t\tjoints = {{\n")
        for t, (c, v) in sorted(khop.items()):
            dong.append(f"\t\t\t{t} = {{ " + (f'parent = "{c}", ' if c else "") + f"at = {so(v)} }},\n")
        dong.append("\t\t},\n\t\tmeshes = {\n")
        for t, (tam, co, k, vien) in sorted(manh.items()):
            dong.append(f'\t\t\t{t} = {{ joint = "{k}", center = {so(tam)}, size = {so(co)}' + (f', outline = "{vien}"' if vien else "") + " },\n")
        dong.append("\t\t},\n\t},\n")
    dong.append("} :: { [string]: Npc }\n")
    with open(os.path.join(RA, tep_ra), "w", encoding="utf-8") as f:
        f.write("".join(dong))


def main():
    tat = sorted(glob.glob(TEP + "/n*.glb"))
    dau = lambda t: int("".join(c for c in os.path.basename(t) if c.isdigit()))
    bang("NpcParts.luau", "Mảnh và khớp của 11 NPC căn cứ (stud), đo từ tệp .glb. Khớp: Dau quay ở cổ, Tay ở vai, Cang ở khuỷu; T là trái, P là phải.", [t for t in tat if dau(t) < 12])
    bang("NpcCrowdParts.luau", "Mảnh và khớp của người ngoại cảnh N12 đến N41 (stud), đo từ tệp .glb. Như NpcParts, thêm Chan quay ở hông cho người đi lại.", [t for t in tat if dau(t) >= 12])
    s = {}
    if os.path.exists(TEP + "/tai_len.json"):
        with open(TEP + "/tai_len.json", encoding="utf-8") as f:
            s = json.load(f)
    with open(RA + "/NpcIds.luau", "w", encoding="utf-8") as f:
        f.write(DAU.format("Mã asset Roblox của model NPC (sổ: assets/export/npc/tai_len.json).") + "return {")
        ids = [f"\t{k[:-4]} = {int(v['assetId'])},\n" for k, v in sorted(s.items()) if v.get("assetId")]
        f.write(("\n" + "".join(ids) if ids else "") + "} :: { [string]: number }\n")
    print(len(glob.glob(TEP + "/n*.glb")), "NPC,", len(ids), "mã asset")


if __name__ == "__main__":
    main()
