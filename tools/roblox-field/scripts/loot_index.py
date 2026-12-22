"""Build offline indexes from complete, verified Field loot directories."""

from pathlib import Path
import json, sys

sys.dont_write_bytecode = True
from loot_catalog import ITEMS

PAGE = """<!doctype html><html lang="vi"><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Field · @title</title>
<style>
*{box-sizing:border-box}body{margin:0 auto;padding:42px 5vw 70px;max-width:1600px;background:#f1f2ef;color:#1d2926;font:16px/1.5 system-ui,sans-serif}
header{display:flex;align-items:center;justify-content:space-between;color:#43554f;border-block:1px solid #bfc8c5;padding:14px 0}
b,small{font:600 13px/1.4 Consolas,monospace;letter-spacing:.07em}h1{font-size:clamp(32px,5vw,60px);letter-spacing:-.046em;margin:30px 0 0;line-height:1.13}
p{margin:10px 0 20px;color:#53615b}main{display:grid;gap:16px;grid-template-columns:repeat(auto-fill,minmax(min(240px,100%),1fr))}
article{border:1px solid #dee1db;background:white;border-radius:10px;overflow:hidden;padding:16px;display:flex;flex-direction:column}
img{width:100%;display:block;aspect-ratio:1;object-fit:contain}
a{color:#12624f;text-decoration:none}a:hover{text-decoration:underline}nav{display:flex;gap:12px;border-top:1px solid #e3e7e2;padding-top:14px;margin-top:auto;align-items:center}
nav a{font-weight:620;font-size:14px}nav a:first-child{padding:6px 14px;background:#174e41;color:white;border-radius:5px}
h2{font-size:19px;margin:8px 0 2px;line-height:1.24}article p{font-size:13px;margin:7px 0 15px}
small{font-size:12px;color:#4f665d}details{font-size:14px;margin-bottom:15px}summary{cursor:pointer;color:#346253}
</style>
<header><b>FIELD &nbsp;/&nbsp; R15</b><b>@count MẪU</b></header><h1>@title</h1>
<p>Chọn ảnh để xem ở kích thước gốc. Số đo theo ba trục X, Y, Z trong Blender, với 0,28 m mỗi stud.</p><main>@cards</main></html>
"""


def build(root, group):
    rows = [it for it in ITEMS if it.code.startswith(group)]
    title = "Đồ giá trị" if group == "V" else "Vật liệu chế tạo"
    base = root / rows[0].folder
    cards = []
    links = [
        f"# Field · {title}",
        "",
        "Tải tệp qua Git LFS rồi mở [mục lục ngoại tuyến](index.html). Mỗi ảnh lấy từ FBX nhập lại trong Blender. Tỷ lệ 0,28 m/stud. Kích thước vật phẩm và vị trí cầm là ước lượng cho thư viện R15.",
        "",
        "| Mã | Mẫu | Tam giác | X × Y × Z (stud) | Tệp |",
        "|---|---|---:|---|---|",
    ]
    for it in rows:
        path = base / it.id
        m = json.loads((path / "model.json").read_text())
        f = it.id + "/" + it.id
        for name in [f + ".png", f + ".fbx", f + ".blend", it.id + "/palette.png"]:
            if (base / name).stat().st_size < 200:
                raise ValueError(name)
        num = m["triangles"]
        dim = " × ".join(f"{v:.3f}" for v in m["studs"])
        links.append(
            f"| {it.code} | [{it.title}]({f}.png) | {num} | {dim} | [FBX]({f}.fbx) · [BLEND]({f}.blend) · [Atlas]({it.id}/palette.png) |"
        )
        cards.append(
            f"""<article><small>{it.code} · {it.name}</small><a href="{f}.png"><img src="{f}.png" loading="lazy" alt="{it.title}"></a>
<h2>{it.title}</h2><p>{num:,} tam giác<br>{dim} stud</p><details><summary>Chi tiết nhận diện</summary>{it.features}</details>
<nav><a href="{f}.fbx">FBX</a><a href="{f}.blend">BLEND</a><a href="{it.id}/palette.png">Atlas</a></nav></article>"""
        )
    for file, body in [
        ("README.md", "\n".join(links) + "\n"),
        (
            "index.html",
            PAGE.replace("@title", title)
            .replace("@count", str(len(rows)))
            .replace("@cards", "\n".join(cards)),
        ),
    ]:
        p = base / file
        if p.exists() and p.read_text("utf8") != body:
            raise FileExistsError(p)
        if not p.exists():
            p.write_text(body, "utf8", newline="\n")


if __name__ == "__main__":
    for k in "VM":
        build(Path(sys.argv[1]), k)
