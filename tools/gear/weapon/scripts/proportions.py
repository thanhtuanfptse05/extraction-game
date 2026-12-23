"""Proportion cards and orthographic checks for static Field Weapon concepts. Stdlib only."""
import argparse
import json
import math
from pathlib import Path
import sys
import unicodedata

DATA = Path(__file__).resolve().parents[1] / "references" / "proportions.json"
LABELS = {"h": "Cao / dài (bên)", "w": "Rộng / dài (trên)",
          "forearm": "Ốp / dài (bên)", "tube": "Bề dày một ống / dài (bên)"}


def key(text):
    text = unicodedata.normalize("NFKD", text.lower().replace("đ", "d"))
    return "".join(ch for ch in text if ch.isalnum())


def profiles(db):
    items, aliases = {}, {}
    for name, entry in db["profiles"].items():
        base = dict(entry)
        alt = base.pop("alternative", None)
        items[name] = base
        if alt:
            items[alt["id"]] = {**base, "aliases": [], **alt}
    for name, entry in items.items():
        for spelling in (name, entry["name"] if "id" not in entry else name, *entry["aliases"]):
            if aliases.setdefault(key(spelling), name) != name:
                raise ValueError("Ambiguous name: " + spelling)
        assert sum(entry["zones"]) == 100 and len(entry["zones"]) == 3
        assert entry["length"][1] in ("mm", "in") and entry["length"][0] > 0
        assert all(0 < entry[k][0] <= entry[k][1] < 100 for k in LABELS if k in entry)
    return items, aliases


def dimensions(db, p, scale):
    val, unit = p["length"]
    mm = round(val * (25.4 if unit == "in" else 1), 4)
    ak = db["anchors"]["ak47"]
    life = mm / db["unit_mm_per_stud"]
    art = mm / ak["reference_mm"] * ak["size_xyz_studs"][1]
    target = art if scale == "collection" else life
    def interval(k):
        return [round(v * target / 100, 4) for v in p[k]]
    return dict(reference_mm=mm, one_to_one_studs=round(life, 4),
                collection_studs=round(art, 4), scale=scale,
                target_y_studs=target, suggested_x_studs=interval("w"),
                suggested_z_studs=interval("h"))


def span(bounds):
    return f"{bounds[0]:g}–{bounds[1]:g}"


def art_prompt(p):
    rear, core, front = p["zones"]
    if rear:
        ratio = (f"In the side silhouette allow about {rear:g}% of its length for the rear stock, "
                 f"{core:g}% for the central body and {front:g}% for the entire forward group, "
                 "including its fore-end.")
    else:
        ratio = f"The boxy body occupies the rear {core:g}% of the silhouette, the forward group {front:g}%."
    if "forearm" in p:
        ratio += (f" The wood under the front spans only {span(p['forearm'])}% of total length. "
                  f"Keep the visible side thickness of one tube near {sum(p['tube'])/2:g}% of total length.")
    return ("Single hand-painted low-poly Roblox R6 game prop, a 2D concept illustration. "
            + p["brief"] + "\n" + ratio +
            f" Side silhouette height roughly {sum(p['h'])/2:.2f}% of overall length. "
            "Draw the visual proportions naturally, with stylization in the bevels, brushwork and color. "
            "Use the approved collection renders for paint and lighting only. Narrow flat chamfers, "
            "restrained edge catches, broken directional brush strokes and soft contact shading. "
            "Cool charcoal-violet steel with silver reflections. On wood use warm amber strokes and brick shadows. "
            "Near-orthographic front three-quarter view, entire item centered with clear margins on a pure white "
            "16:9 background, soft studio shadow. No labels, numbers, logos, ruler, human figure or extra objects.")


def fit_reference(p, ref, parser):
    """Use the observed side silhouette when available, without changing any saved preset."""
    if min(ref) < 0 or min(ref[1:]) <= 0 or not math.isfinite(sum(ref)) or ref[3] >= sum(ref[:3]):
        parser.error("Kiểm tra bốn số đo hình bên tham chiếu.")
    if (ref[0] == 0) != (p["zones"][0] == 0):
        parser.error("Báng trong tham chiếu khác trạng thái của hồ sơ.")
    fractions = [n / sum(ref[:3]) * 100 for n in ref]
    zones = fractions[:3]
    h = fractions[3]
    return {**p, "zones": zones, "h": [h * .95, h * 1.05],
            "basis": "ref-side", "observed_side": ref}


def checks(args, p, dims, parser):
    side, top = args.side, args.top
    extra = args.forearm is not None or args.tube is not None
    if (extra or args.openings is not None) and "count" not in p:
        parser.error("Các kiểm tra ốp, ống và số miệng dành cho hai mẫu shotgun.")
    if extra and not side:
        parser.error("Cần --side cùng đơn vị với --forearm và --tube.")
    if args.projection == "three-quarter" and (side or top or extra or args.ref_side):
        parser.error("Góc 3/4 có thu ngắn. Chỉ đo trên hình chiếu bên hoặc trên trực giao đúng trục.")
    results = []
    def check(label, x, lo, hi, unit="%"):
        ok = lo - 1e-8 <= x <= hi + 1e-8
        results.append(dict(metric=label, value=round(x, 4), bounds=[round(lo, 4), round(hi, 4)],
                            unit=unit, status="OK" if ok else "REVIEW"))
    def percent(label, value, total, limits):
        if value >= total:
            parser.error(f"Số đo không hợp lệ cho {label}. Kiểm tra trục, đơn vị và mốc.")
        check(label, value / total * 100, *limits)
    if side:
        if side[0] < 0 or min(side[1:]) <= 0 or not math.isfinite(sum(side)):
            parser.error("Số đo phải dương. Riêng báng gập có thể có chiều dài phần nhô ra bằng 0.")
        total = sum(side[:3])
        for i, title in enumerate(("Sau", "Thân", "Trước")):
            target = p["zones"][i]
            delta = 0 if target == 0 else (2 if "count" in p and i == 1 else 3)
            percent(title, side[i], total, (max(0, target - delta), target + delta))
        percent(LABELS["h"], side[3], total, p["h"])
        if extra:
            for k in ("forearm", "tube"):
                val = getattr(args, k)
                if val is not None:
                    if k == "forearm" and val > side[2]:
                        parser.error("Ốp nằm trong phần trước, kiểm tra lại mốc chia.")
                    percent(LABELS[k], val, total, p[k])
    if top:
        percent(LABELS["w"], top[1], top[0], p["w"])
    if args.openings is not None:
        check("Số miệng nhìn rõ", args.openings, p["count"], p["count"], "")
    if args.bounds:
        width, length, height = args.bounds
        check("Rộng X / dài Y (3D)", width / length * 100, *p["w"])
        check("Cao Z / dài Y (3D)", height / length * 100, *p["h"])
    if args.bounds or args.studs is not None:
        length = args.bounds[1] if args.bounds else args.studs
        target = dims["target_y_studs"]
        check("Dài Y", length, target * .97, target * 1.03, " stud")
    return results

def positive(raw):
    n = float(raw)
    if not math.isfinite(n) or n <= 0:
        raise argparse.ArgumentTypeError("Cần số hữu hạn lớn hơn 0.")
    return n


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description="Tỷ lệ ngoại hình R6. Không dựng, ghi hay sửa model.")
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--list", action="store_true", help="Các hồ sơ concept và hai mốc FBX.")
    mode.add_argument("--model", help="Tên hoặc mã mẫu, xem --list.")
    parser.add_argument("--scale", choices=["collection", "1:1"], default="collection")
    parser.add_argument("--json", action="store_true", help="Dữ liệu và kết quả kiểm dạng JSON.")
    parser.add_argument("--prompt", action="store_true", help="Thêm gợi ý prompt minh họa.")
    parser.add_argument("--projection", choices=["orthographic", "three-quarter"], default="orthographic")
    parser.add_argument("--side", nargs=4, type=float, metavar=("REAR", "BODY", "FRONT", "HEIGHT"),
                        help="Ba đoạn không chồng và chiều cao, trên cùng hình chiếu bên trực giao.")
    parser.add_argument("--ref-side", nargs=4, type=float, metavar=("REAR", "BODY", "FRONT", "HEIGHT"),
                        help="Ưu tiên số đo của ảnh tham chiếu ngang đúng biến thể thay cho tỷ lệ phác thảo.")
    parser.add_argument("--top", nargs=2, type=positive, metavar=("LENGTH", "WIDTH"),
                        help="Chiều dài và rộng trên cùng hình chiếu trên trực giao.")
    parser.add_argument("--forearm", type=positive, help="Chiều dài ốp gỗ shotgun, cùng đơn vị với --side.")
    parser.add_argument("--tube", type=positive, help="Bề dày ngoài một ống trên hình bên của shotgun.")
    parser.add_argument("--openings", type=int, choices=range(3), help="Số miệng thấy rõ trên concept shotgun.")
    scale_input = parser.add_mutually_exclusive_group()
    scale_input.add_argument("--bounds", nargs=3, type=positive, metavar=("X","Y","Z"),
                             help="Kích thước đã đo của model ở trục dự án, rộng dài cao (stud).")
    scale_input.add_argument("--studs", type=positive, help="Chiều dài Y vật phẩm trong game, stud.")
    args = parser.parse_args()
    db = json.loads(DATA.read_text(encoding="utf-8"))
    items, aliases = profiles(db)
    if args.list:
        if args.prompt or any(v is not None for v in (args.ref_side, args.side, args.top, args.forearm, args.tube, args.openings, args.studs, args.bounds)):
            parser.error("Dùng --model để kiểm hoặc lấy prompt.")
        if args.json:
            print(json.dumps({"anchors": db["anchors"], "profiles": {
                k: {**p, **dimensions(db, p, args.scale)} for k, p in items.items()}}, ensure_ascii=False, indent=2))
        else:
            print("Mốc đã duyệt (stud, X × Y × Z)")
            for a in db["anchors"].values():
                print(a["name"], " × ".join(map(str, a["size_xyz_studs"])))
            print(f"\nConcept đề xuất · {args.scale} · Y (stud) · Sau / Thân / Trước (%) · Biến thể")
            for k, p in items.items():
                mm = dimensions(db, p, args.scale)
                print(f"{k:15} {mm['target_y_studs']:6.3f}    {str(p['zones']):15}  {p['variant']}")
        return 0
    name = aliases.get(key(args.model))
    if not name:
        parser.error("Không có hồ sơ concept này. Xem --list. AK-47 và Glock 17 là mốc riêng. "
                     "Với biến thể khác, tra đúng nguồn trước khi gán tỷ lệ.")
    p = dict(items[name], basis="art")
    if args.ref_side:
        p = fit_reference(p, args.ref_side, parser)
    dims = dimensions(db, p, args.scale)
    results = checks(args, p, dims, parser)
    status = "REVIEW" if any(r["status"] == "REVIEW" for r in results) else ("OK" if results else "GUIDE")
    output = dict(p, id=name, **dims, checks=results, status=status)
    if args.prompt:
        output["prompt"] = art_prompt(p)
    if args.json:
        print(json.dumps(output, ensure_ascii=False, indent=2))
    else:
        print(f"{p['name']} · {p['category']} · {p['variant']}")
        print(f"{dims['reference_mm']:g} mm | 1:1 {dims['one_to_one_studs']} stud | bộ R6 {dims['collection_studs']} stud")
        print(p["source"], p["url"])
        print(*p["crosscheck"])
        if "reference_xz_mm" in p:
            print("X và Z trong catalog (mm)", *p["reference_xz_mm"])
        if args.ref_side:
            print("Đã dùng tỷ lệ dọc và chiều cao từ --ref-side cho lần này.")
        print(f"Gợi ý {args.scale} (stud) · X {span(dims['suggested_x_studs'])} · Y {dims['target_y_studs']:.4f} · Z {span(dims['suggested_z_studs'])}")
        print("Sau / Thân / Trước (% chiều dài)", *(f"{n:g}" for n in p["zones"]), "·", p["landmarks"])
        print(" · ".join(f"{label} {span(p[k])}%" for k, label in LABELS.items() if k in p))
        if "count" in p:
            print("Số miệng cần thấy", p["count"])
        print("Chỉ đối chiếu những số đo đã nhập.")
        for r in results:
            print(f"{r['status']:6} {r['metric']} {r['value']:g}{r['unit']} | {span(r['bounds'])}{r['unit']}")
        if args.prompt:
            print("\n" + output["prompt"])
    return 1 if status == "REVIEW" else 0


if __name__ == "__main__":
    raise SystemExit(main())
