"""Build portable links from each existing Gun directory to one shared Ammo pack."""

import argparse
import json
from pathlib import Path
import os
import sys

sys.dont_write_bytecode = True
from ammo_catalog import PACKS, GUNS


def pages(root):
    rows = []
    cards = []
    result = {}
    library = root / "Ammo"
    heading = "# Field · 13 loại đạn cho 27 mẫu súng\n\n"
    table = "| STT | Đạn | Model | Súng dùng chung |\n|---|---|---|---|\n"
    for p in PACKS:
        name = p.id
        prefix = f"{name}/{name}"
        guns = p.guns.split()
        gunlinks = []
        thumbnails = []
        for g in guns:
            target = root / "Gun" / g
            for ext in [".blend", ".fbx", ".png"]:
                if not (target / (g + ext)).is_file():
                    raise FileNotFoundError(target / (g + ext))
            gunlinks.append(f"[{g}](../Gun/{g}/)")
            thumbnails.append(
                f'<a href="../Gun/{g}/" title="Mở thư mục {g}"><img src="../Gun/{g}/{g}.png" alt="">{g}</a>'
            )
            result[target / "README.md"] = (
                f"# {g} · {p.title}\n\n"
                f"[![{p.title}](../../Ammo/{prefix}.png)](../../Ammo/{name}/)\n\n"
                f"[Mở bộ đạn {p.code[:2]}](../../Ammo/{name}/) · [FBX](../../Ammo/{prefix}.fbx) · "
                f"[Blender](../../Ammo/{prefix}.blend) · [Tra các loại đạn khác](../../Ammo/README.md)\n"
            )
        for suffix in (".blend", ".fbx", ".png"):
            if not (library / (prefix + suffix)).is_file():
                raise FileNotFoundError(library / (prefix + suffix))
        if not (library / name / "palette.png").is_file():
            raise FileNotFoundError(name + "/palette.png")
        rows.append(
            dict(
                id=name,
                caliber=p.title,
                guns=guns,
                preview=prefix + ".png",
                fbx=prefix + ".fbx",
                blend=prefix + ".blend",
            )
        )
        table += (
            f"| {p.code[:2]} | [{p.title}]({name}/) | [Ảnh]({prefix}.png) · [FBX]({prefix}.fbx) · [BLEND]({prefix}.blend) | "
            + ", ".join(gunlinks)
            + " |\n"
        )
        cards.append(f"""<article id="{name}"><div><span>{p.code[:2]}</span><h2>{p.title}</h2></div>
          <a href="{prefix}.png"><img class="main" alt="{p.title}" src="{prefix}.png"></a>
          <nav><a href="{name}/">Mở thư mục</a><a href="{prefix}.blend">BLEND</a><a href="{prefix}.fbx">FBX</a></nav>
          <section>{"".join(thumbnails)}</section></article>""")
    result[library / "compatibility.json"] = (
        json.dumps(
            dict(packs=rows, byGun={g: p.id for g, p in sorted(GUNS.items())}), indent=2, ensure_ascii=False
        )
        + "\n"
    )
    result[library / "README.md"] = (
        heading
        + "Mỗi loại có một thư mục dùng chung. Tên súng trùng với thư mục trong Gun. Khi tải từ GitHub, dùng Git LFS để lấy đủ tệp và mở [index.html](index.html) trên máy.\n\n"
        + table
        + "\n[Tra theo tên súng trong JSON](compatibility.json)\n"
    )
    result[library / "index.html"] = TEMPLATE.replace("<!--cards-->", "\n".join(cards))
    return result


TEMPLATE = """<!doctype html>
<html lang="vi"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Field · Súng và đạn</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#edf1ee;font:16px/1.4 'Segoe UI',Arial,sans-serif;color:#17352e}
header{background:#123c33;color:white}header>div,main{max-width:1460px;margin:auto;padding:24px 3.5%}
header>div,article div,nav{display:flex;align-items:center;gap:14px;flex-wrap:wrap}
header>div{justify-content:space-between}small{font:600 13px monospace;letter-spacing:2px;color:#acdbbc}
h1,h2{margin:0;letter-spacing:-.5px}h1{font-size:clamp(23px,3vw,35px)}h2{font-size:21px}
input{padding:12px 16px;width:min(340px,100%);font:inherit;border:none;border-radius:9px}
main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(320px,100%),1fr));gap:20px}
article{background:white;border:1px solid #d1dcd4;border-radius:14px;overflow:hidden}
article div{border-bottom:1px solid #e5ebe7;padding:13px 17px;gap:10px}
span{font:bold 14px monospace;color:#32634f;background:#e4f1e7;padding:6px 9px;border-radius:5px}
.main{width:100%;height:245px;object-fit:contain;display:block}
nav{border-block:1px solid #e5ebe7;justify-content:space-between;margin:0 15px;padding:12px 0;font-weight:600;font-size:14px}
a{color:#126249;text-decoration:none}a:hover{text-decoration:underline;color:#8c481f}
section{display:flex;flex-wrap:wrap;gap:6px 10px;padding:12px 10px;justify-content:center}
section a{display:block;font:600 13px 'Segoe UI',sans-serif;text-align:center;color:#2c433a;min-width:75px}
section img{display:block;width:85px;height:44px;object-fit:contain;margin:auto}p{text-align:center}
</style>
<header><div><div><small>FIELD &nbsp; / &nbsp; MODEL GAME</small><h1>13 loại đạn cho 27 mẫu súng</h1></div>
<input type="search" placeholder="Tìm tên súng hoặc loại đạn…" aria-label="Tìm tên súng hoặc loại đạn"></div></header>
<main><!--cards--></main><p hidden>Không tìm thấy mẫu phù hợp.</p>
<script>
const norm=t=>t.toLowerCase().replaceAll('×','x').replace(/[^a-z0-9]/g,'')
document.querySelector('input').oninput=e=>{
 let shown=0,term=norm(e.target.value)
 const exact=Array.from(document.querySelectorAll('section a')).find(a=>norm(a.textContent)===term)
 for(const item of document.querySelectorAll('article')){
   item.hidden=exact ? !item.contains(exact) : ![item.id,...Array.from(item.querySelectorAll('h2,section a'),a=>a.textContent)].some(v=>norm(v).includes(term))
   if(!item.hidden)shown++
 }
 document.querySelector('p').hidden=shown>0
}
</script></html>
"""

if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--library", type=Path, required=True, help="Model Game folder with Ammo and Gun")
    cli.add_argument("--verify-only", action="store_true")
    args = cli.parse_args()
    root = args.library.resolve()
    files = pages(root)
    todo = []
    for path, s in files.items():
        if not path.resolve().is_relative_to(root) or path.is_symlink():
            raise ValueError(path)
        if os.path.lexists(path):
            if path.read_text(encoding="utf8") != s:
                raise FileExistsError("Preserve edited file: " + str(path))
        elif args.verify_only:
            raise FileNotFoundError(path)
        else:
            todo.append((path, s))
    for path, s in todo:
        with path.open("x", encoding="utf8", newline="\n") as f:
            f.write(s)
    print("Checked 13 packs, 27 gun links, wrote", len(todo), "files")
