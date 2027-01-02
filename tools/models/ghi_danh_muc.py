"""Ghi danh mục model của game từ bảng số đo (phiếu docs/demos/GD1.7-dua-model-vao-game.md). Không cần Blender.

  python tools/models/ghi_danh_muc.py

Đọc:
  tools/models/so_do_gd1.json       bảng số đo do tools/models/chuan_hoa.py sinh
  assets/export/tai_len.json        sổ tải lên của tools/models/tai_len.py (nếu có): mã asset của model, icon, ảnh texture
Ghi:
  src/Shared/Models/Catalog.luau    danh mục theo hợp đồng Contracts/Assets (code đọc qua tên, không đo lại)
  docs/design/model/GD1/bang-so-do.md  bảng số đo cho người đọc
Dòng quân sự dùng index và mã Roblox trong quan_su.py. Bảng GĐ1 giữ số đo lịch sử.
"""

import json
import os
import sys

from quan_su import add_packs, replace_gear

GOC = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
SO_DO = os.path.join(GOC, "tools", "models", "so_do_gd1.json")
SO_TAI = os.path.join(GOC, "assets", "export", "tai_len.json")
CATALOG = os.path.join(GOC, "src", "Shared", "Models", "Catalog.luau")
BANG = os.path.join(GOC, "docs", "design", "model", "GD1", "bang-so-do.md")


def so(x):
    s = f"{x:.4f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def vec(v):
    return "{ " + ", ".join(so(x) for x in v) + " }"


def ma_asset(so_tai, rel):
    e = so_tai.get(rel)
    if e and e.get("assetId") and e.get("state") == "xong":
        return int(e["assetId"])
    return None


def luau(models, so_tai):
    d = []
    d.append("--!strict")
    d.append("-- Danh mục model (hợp đồng Contracts/Assets). SINH BỞI tools/models/ghi_danh_muc.py, không sửa tay:")
    d.append("-- sửa số trong tools/models/danh_sach_gd1.json, chạy tools/models/chuan_hoa.py rồi ghi_danh_muc.py.")
    d.append("-- Trục Roblox, stud. Điểm gắn tính từ tâm hộp bao của mảnh (gốc của MeshPart).")
    d.append("-- assetId nil: chưa tải lên hoặc chưa ghi sổ; code nhận khối xám đúng cỡ, đúng tên điểm (Models/Spawner).")
    d.append("-- Logic thuần: test Lune đọc được (tests/Data.spec.luau, tests/Models.spec.luau).")
    d.append("")
    d.append('local Assets = require("../Contracts/Assets")')
    d.append("")
    d.append("local list: { Assets.ModelEntry } = {")
    for m in models:
        d.append("\t{")
        d.append(f'\t\tid = "{m["id"]}",')
        d.append(f'\t\tkind = "{m["kind"]}",')
        d.append(f"\t\tsize = {vec(m['size'])},")
        d.append(f"\t\ttris = {m['tris']},")
        d.append("\t\tpieces = {")
        for p in m["pieces"]:
            bp = f'"{p["bodyPoint"]}"' if p["bodyPoint"] else "nil"
            d.append(f'\t\t\t{{ name = "{p["name"]}", bodyPoint = {bp}, size = {vec(p["size"])} }},')
        d.append("\t\t},")
        d.append("\t\tpoints = {")
        for ten in sorted(m["points"]):
            p = m["points"][ten]
            d.append(f'\t\t\t{ten} = {{ piece = "{p["piece"]}", pos = {vec(p["pos"])}, rot = {vec(p["rot"])} }},')
        d.append("\t\t},")
        a = m.get("assetId") or ma_asset(so_tai, f"models/{m['id']}.fbx")
        i = m.get("iconId") or ma_asset(so_tai, f"icons/{m['id']}.png")
        if a:
            d.append(f"\t\tassetId = {a},")
        if i:
            d.append(f"\t\ticonId = {i},")
        d.append(f'\t\tsource = "{m["source"]}",')
        d.append("\t},")
    d.append("}")
    d.append("")
    d.append("-- Tâm hộp bao của từng mảnh trong khung của model (đồ mặc: thân R15 đứng, chân ở y = 0), để dựng các")
    d.append("-- mảnh đúng chỗ của nhau khi chưa gắn lên người, và để dựng khối xám.")
    d.append("local centers: { [string]: { [string]: Assets.Vec3 } } = {")
    for m in models:
        cs = ", ".join(f"{p['name']} = {vec(p['center'])}" for p in m["pieces"])
        d.append(f"\t{m['id']} = {{ {cs} }},")
    d.append("}")
    d.append("")
    d.append("-- Ảnh texture tải riêng (cách dự phòng khi Roblox không lấy texture nhúng trong FBX): mã model -> mã ảnh.")
    d.append("local textures: { [string]: number } = {")
    for m in models:
        t = m.get("colorMap") or ma_asset(so_tai, f"textures/{m['id']}.png")
        if t:
            d.append(f"\t{m['id']} = {t},")
    d.append("}")
    d.append("")
    d.append("local byId: { [string]: Assets.ModelEntry } = {}")
    d.append("for _, entry in list do")
    d.append("\tbyId[entry.id] = entry")
    d.append("end")
    d.append("")
    d.append("return {")
    d.append("\tlist = list,")
    d.append("\tbyId = byId,")
    d.append("\tcenters = centers,")
    d.append("\ttextures = textures,")
    d.append("}")
    return "\n".join(d) + "\n"


NHOM = {"sung": "Súng", "dao": "Dao", "giap": "Giáp thân", "mu": "Mũ", "balo": "Balo", "cam": "Đồ cầm tay"}


def bang(models, so_tai):
    d = ["# Bảng số đo model GĐ1", ""]
    d.append("Sinh bởi `tools/models/ghi_danh_muc.py` từ `tools/models/so_do_gd1.json`, không sửa tay.")
    d.append("Trục Roblox, stud: X sang phải, Y lên, -Z là mặt trước. Điểm gắn tính từ tâm hộp bao của mảnh.")
    d.append("Ảnh kiểm từng món: `assets/renders/GD1/<mã>.png`; icon: `assets/export/icons/<mã>.png`.")
    d.append("")
    d.append("| Mã model | Nhóm | Nguồn | Cỡ (x, y, z) | Tam giác | Tỉ lệ | Mảnh | Điểm gắn | Mã asset | Cảnh báo |")
    d.append("|---|---|---|---|---|---|---|---|---|---|")
    for m in models:
        manh = "; ".join(f"{p['name']}" + (f" → {p['bodyPoint']}" if p["bodyPoint"] else "") for p in m["pieces"])
        diem = "; ".join(f"{k} {vec(v['pos'])}" for k, v in sorted(m["points"].items()))
        a = ma_asset(so_tai, f"models/{m['id']}.fbx")
        nguon = m["source"].replace("assets/models/Model Game/", "")
        d.append(
            f"| `{m['id']}` | {NHOM[m['loai']]} | {nguon} | {vec(m['size'])} | {m['tris']} | {m['scale']} | {manh} | {diem} | "
            f"{a or 'chưa tải'} | {'; '.join(m['warnings'])} |"
        )
    d.append("")
    tong = sum(m["tris"] for m in models)
    d.append(f"Tổng {len(models)} model, {tong} tam giác.")
    return "\n".join(d) + "\n"


def main():
    models = json.load(open(SO_DO, encoding="utf-8"))["models"]
    so_tai = json.load(open(SO_TAI, encoding="utf-8")) if os.path.exists(SO_TAI) else {}
    os.makedirs(os.path.dirname(BANG), exist_ok=True)
    current = add_packs(replace_gear(models), so_tai)
    with open(CATALOG, "w", encoding="utf-8", newline="\n") as f:
        f.write(luau(current, so_tai))
    with open(BANG, "w", encoding="utf-8", newline="\n") as f:
        f.write(bang(models, so_tai))
    co_id = sum(1 for m in current if m.get("assetId") or ma_asset(so_tai, f"models/{m['id']}.fbx"))
    print(f"ghi {len(current)} model vào {os.path.relpath(CATALOG, GOC)}; {co_id} món đã có mã asset")
    return 0


if __name__ == "__main__":
    sys.exit(main())
