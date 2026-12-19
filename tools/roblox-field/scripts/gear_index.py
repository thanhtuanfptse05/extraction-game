"""Produce portable set pages with relative links. No symlinks or duplicate masters."""
from pathlib import Path
from urllib.parse import quote
import html
import json

PRIMARY = {"C1":"05", "C2":"17", "C3":"01", "C4":"07", "C5":"16", "C6":"14", "C7":"24"}
LABELS = {"helmet":"Mũ", "armor":"Giáp", "armor-kit":"Bộ sửa giáp", "helmet-kit":"Bộ sửa mũ", "pack":"Balo"}
TONE = ["Cát", "Ô liu", "Xanh thép", "Đồng", "Than chì", "Chàm", "Đỏ son"]


def title(item):
    kind, code = item["kind"], item["code"]
    if kind.endswith("-kit"):
        return LABELS[kind] + (" Combo" if item["tier"] == "C7" else "")
    parts = Path(item["folder"]).name.split("_")
    if kind == "pack":
        return f"{code} · {parts[1]} {parts[2]}"
    if kind == "armor" or code.startswith("H"):
        return code + " · " + " ".join(parts[2:])
    return " ".join(parts[1:])


def groups(data, rows, grouped):
    result = []
    for tier, colors in data["palettes"].items():
        selection = [r for r in rows if r["tier"] == tier]
        if not selection:
            continue
        worn = {r["code"]:r for r in selection if r["kind"] == "worn"}
        def folder(item):
            base = tier if grouped else ".."
            return base + "/" + item["folder"] + "/"
        cards = []
        for item in selection:
            kind = item["kind"]
            if kind == "worn":
                continue
            prefix = folder(item)
            image = next(k for k in item["files"] if k.endswith(".png") and k not in ("palette.png", "front.png", "side.png"))
            links = {k.upper():prefix+next(f for f in item["files"] if f.endswith("."+k)) for k in ("fbx","blend")}
            if kind == "pack" and item["code"] in worn:
                links["R15"] = folder(worn[item["code"]])+"backpack.fbx"
            cards.append(dict(kind=kind, code=item["code"], slot=LABELS[kind], name=title(item), preview=prefix+image, links=links))
        def priority(c):
            if c["kind"] == "helmet":
                return 0 if c["code"]==tier else 5
            if c["kind"] == "pack":
                return 4 if c["code"] == PRIMARY[tier] else 6
            return {"armor":1, "armor-kit":2, "helmet-kit":3}[c["kind"]]
        cards.sort(key=priority)
        result.append(dict(tier=tier, name=TONE[int(tier[1])-1], colors=colors, cards=cards))
    return result


def markdown(sets):
    yield "README.md", "\n".join([
        "# Field · Trang bị theo bộ", "",
        "Chọn cấp để xem ba mũ, một giáp thân không túi ngực, hai bộ sửa và các balo phối màu. Cấp của balo ở đây chỉ dùng để phối đồ. Các bản đeo R15 nằm cạnh mẫu trưng bày.", "",
        "| Bộ | Mũ | Giáp | Balo theo mã |",
        "| --- | --- | --- | --- |",
        *[f'| [{g["tier"]} · {g["name"]}]({g["tier"]}/README.md) | ![{g["tier"]}]({quote(g["cards"][0]["preview"])}) | ![Giáp]({quote(g["cards"][1]["preview"])}) {g["cards"][1]["name"]} | '+", ".join(c["code"] for c in g["cards"] if c["kind"]=="pack")+" |" for g in sets],
        "", "Sau khi tải các tệp Git LFS, mở [index.html](index.html) để xem từng bộ trên máy.", ""
    ])
    for group in sets:
        lines = [f'# {group["tier"]} · {group["name"]}', "", "[Tất cả các bộ](../README.md)", "",
                 "| Xem trước | Trang bị | Tệp |", "| --- | --- | --- |"]
        for c in group["cards"]:
            label = c["name"] if c["kind"].endswith("-kit") else c["slot"] + " " + c["name"]
            links = " · ".join(f"[{k}](../{quote(p)})" for k,p in c["links"].items())
            lines.append(f'| <img src="../{quote(c["preview"])}" alt="{html.escape(label)}" width="160"> | {label} | {links} |')
        yield group["tier"]+"/README.md", "\n".join(lines)+"\n"


def page(sets):
    base = Path(__file__).resolve().parents[1]/"assets"/"sets.html"
    return base.read_text(encoding="utf-8").replace("__SETS__", json.dumps(sets, ensure_ascii=False, separators=(",",":")).replace("<",r"\u003c"))


def publish(data, rows, dest, grouped):
    sets = groups(data, rows, grouped)
    pages = dict(markdown(sets))
    pages["index.html"] = page(sets)
    for rel, content in pages.items():
        path = dest/rel
        if not path.resolve().is_relative_to(dest.resolve()):
            raise ValueError(f"Invalid path {path}")
        if path.exists() and path.read_text(encoding="utf-8") != content:
            raise ValueError(f"Edited index {path}. Generate a new set in an empty folder.")
    for rel, content in pages.items():
        path = dest/rel
        if not path.exists():
            path.parent.mkdir(parents=True, exist_ok=True)
            with path.open("x", encoding="utf-8", newline="\n") as stream:
                stream.write(content)
