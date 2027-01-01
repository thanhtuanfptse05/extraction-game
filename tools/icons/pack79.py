"""Build lazy, compressed Roblox images from the original PNGs."""
import base64
import json
import subprocess
import re
import sys
from pathlib import Path
from PIL import Image, ImageFilter


def prepare(im, key, size):
    # Original icons already include the approved ink, margins and shading.
    if files[key].parent.name != "cx074":
        return im.resize((size, size), Image.Resampling.LANCZOS)
    if not key.startswith("ui_"):
        # Keep the original aspect ratio while spending more pixels on the subject.
        x,y,r,b = im.getchannel("A").getbbox()
        margin = max(0,min(x,y,im.width-r,im.height-b)-10)
        im = im.crop((margin,margin,im.width-margin,im.height-margin))
    im = im.resize((size,size),Image.Resampling.LANCZOS)
    # C-series gun and attachment art has its own ink and highlights. Downsample only once.
    if not key.startswith(("ui_", "wpn_", "item_att_")):
        # Filter luminance inside the silhouette. Avoid halos at transparent edges.
        y,cb,cr = im.convert("YCbCr").split()
        alpha = im.getchannel("A")
        mask = alpha.filter(ImageFilter.MinFilter(3))
        percent = 95 if size <= 104 else 105
        sharp = y.filter(ImageFilter.UnsharpMask(radius=1.25,percent=percent,threshold=3))
        rgb = Image.merge("YCbCr",(Image.composite(sharp,y,mask),cb,cr)).convert("RGBA")
        rgb.putalpha(alpha)
        im = rgb
    return im


def tray_pixels(im):
    alpha = im.getchannel("A")
    rgb = im.convert("RGB")
    # A separate alpha plane keeps all original coverage values. No dithering
    # on tiny icons. Palette length is inferred from the decompressed size.
    indexed = rgb.quantize(colors=192 if im.width == 96 else 64,
                           method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    palette = bytes(indexed.getpalette()[:3*(indexed.getextrema()[1]+1)])
    return palette + indexed.tobytes() + alpha.tobytes()


root = Path("assets/export/icons")
dest = Path("src/Client/UI/IconPixels")
dest.mkdir(exist_ok=True)
files = {p.stem:p for p in root.rglob("*.png")}
# Prefer the current, explicitly selected artwork over earlier drafts of the same keys.
field = {p.stem: p for p in (root/"giap-mu/quan-su-v2").glob("*.png")}
assert len(field) == 24
files.update(field)
defs = json.loads(Path("build/items79.json").read_text(encoding="utf8"))
assert len(defs)==540
aliases = {}
mapping = {}
retired = {"gear_flashlight", "gear_headlamp"}
for d in defs:
    name = d["id"]
    if name in retired:
        continue
    if name.startswith("item_bp_"):
        key = "blueprint"
    elif d["kind"] in ("attachment","gun") or name.startswith(("item_xp_book","item_quest_")):
        key = name
    else:
        key = next(k for k in (d.get("key"),name,d.get("fallback")) if k in files)
    if d.get("code") in ("M1", "M2", "M3", "M4", "M7", "M8", "N2"):
        # Keep the legacy lookup key but use the outlined material artwork.
        files[key] = files[d["code"].lower()]
    mapping[name] = key
    if d.get("code"):
        aliases[d["code"]] = key
    if d["kind"]=="gun":
        aliases[name+"_wide"] = name
for key in files:
    if key.startswith("ui_"):
        aliases[key] = key
aliases.update(mapping)
assert len(mapping)==538
Path("build/map79.json").write_text(json.dumps(mapping, indent=2))
keys = sorted(set(aliases.values()))
keys += ["small_" + k for k in keys if not k.startswith("ui_")]
aliases.update({"small_"+k:"small_"+v for k,v in aliases.items() if k.endswith("_wide")})
# Trade uses fixed 84/35 px slots with 10 px padding and PC scaling up to 1.25x in QA. Pre-filter once from
# approved originals so the GPU does not skip thin strokes during minification.
trays = {prefix + k: k for prefix in ("tray_", "touch_") for k in sorted(set(mapping.values()))}
keys.extend(trays)
if "--field" in sys.argv:
    keys = [k for k in keys if trays.get(k, k.removeprefix("small_")) in field]
    assert len(keys) == 96
raw = []
sizes = []
for variant in keys:
    key = trays.get(variant, variant.removeprefix("small_"))
    with Image.open(files[key]) as im:
        assert im.size==(512,512) or key.startswith("ui_"), key
        im = im.convert("RGBA")
        wide = key.startswith("wpn_")
        size = 256 if wide else 128 if key.startswith("ui_") else 208
        if variant != key:
            size = 144 if wide else 64
        if variant in trays:
            size = 96 if variant.startswith("tray_") else 60 if wide else 25
        im = prepare(im, key, size)
        if wide:
            _,a,_,b = im.getchannel("A").getbbox()
            pad = 1 if variant in trays else 3
            im = im.crop((0,max(0,a-pad),size,min(size,b+pad)))
        assert im.getbbox()
        pixels = tray_pixels(im) if variant in trays else im.tobytes()
        raw.append([variant in trays, base64.b64encode(pixels).decode()])
        sizes.append(im.size)
encoder = """
const fs = require('node:fs'),z = require('node:zlib')
const rows=JSON.parse(fs.readFileSync(0,'utf8'))
function compress(bytes, level) {
    return z.zstdCompressSync(bytes, {params:{[z.constants.ZSTD_c_compressionLevel]:level}})
}
function pack([tray, text]) {
    const rgba = Buffer.from(text, 'base64')
    // Preserve the approved tray palettes. Else try exact RGB indexing only.
    let mode = tray ? 'P' : 'R'
    let best = compress(rgba, 12)
    const dense = compress(rgba, 17)
    if (dense.length < best.length) best = dense
    if (!tray) {
        const n = rgba.length / 4
        const planes = Buffer.alloc(rgba.length)
        const colors = new Map(), indices = Buffer.alloc(n)
        for (let i = 0; i < n; i++) {
            const j = 4*i, g = rgba[j+1]
            planes[i] = rgba[j] - g
            planes[n+i] = g
            planes[2*n+i] = rgba[j+2] - g
            planes[3*n+i] = rgba[j+3]
            if (colors.size <= 256) {
                const rgb = rgba.readUIntLE(j, 3)
                if (!colors.has(rgb)) colors.set(rgb, colors.size)
                indices[i] = colors.get(rgb)
            }
        }
        if (colors.size <= 256) {
            const palette = Buffer.alloc(3*colors.size)
            for (const [rgb, i] of colors) palette.writeUIntLE(rgb, 3*i, 3)
            const indexed = compress(Buffer.concat([palette, indices, planes.subarray(3*n)]), 17)
            if (indexed.length < best.length) { best = indexed; mode = 'P' }
        }
        // Subtract adjacent bytes in each plane modulo 256 (no rounding).
        for (let i = planes.length-1; i > 0; i--) if (i % n) planes[i] -= planes[i-1]
        const delta = compress(planes, 17)
        // Avoid extra client work for marginal savings.
        if (delta.length < best.length * 0.95) { best = delta; mode = 'D' }
    }
    return mode + best.toString('base64')
}
process.stdout.write(JSON.stringify(rows.map(pack)))
"""
packed = json.loads(subprocess.run(["node","-e",encoder],input=json.dumps(raw).encode(),capture_output=True,check=True).stdout)
header = "--!strict\n-- Generated by tools/icons/pack79.py\nreturn {\n"
# A scoped refresh keeps unrelated icons on their existing pages.
if "--field" in sys.argv:
    pending = dict(zip(keys, packed))
    changes = {}
    def update(match):
        name = match[1]
        return f'["{name}"] = "{pending.pop(name)}"' if name in pending else match[0]
    for page in dest.glob("P[0-9]*.luau"):
        old = page.read_text(encoding="utf8")
        new = re.sub(r'\["([^"]+)"\] = "[^"]+"', update, old)
        if old != new:
            changes[page] = new
    assert not pending
    for page, data in changes.items():
        print(page.name, len(data))
        assert len(data)<199990, "Page full. Rebuild all icons without --field."
    for page, data in changes.items():
        page.write_text(data,encoding="utf8",newline="\n")
    meta = dest / "init.luau"
    text = meta.read_text(encoding="utf8")
    # Include codes for gear available only outside the shop.
    ids = {key: val for key, val in aliases.items() if val in field}
    assert len(ids) == 48
    for key, val in sorted(ids.items()):
        row = f'index["{key}"] = index["{val}"]'
        if row not in text:
            assert f'index["{key}"] =' not in text
            text = text.replace("return index", row + "\nreturn index")
    meta.write_text(text,encoding="utf8",newline="\n")
    sys.exit(0)
pages = [header]
index = {}
for key, (w,h), data in zip(keys,sizes,packed):
    row = f'\t["{key}"] = "{data}",\n'
    if len(pages[-1])+len(row)>190000:
        pages.append(header)
    pages[-1] += row
    index[key]=(len(pages),w,h)
for i, page in enumerate(pages,1):
    assert len(page)<199990
    (dest/f"P{i}.luau").write_text(page+"}\n",newline="\n")
for path in dest.glob("P[0-9]*.luau"):
    if int(path.stem[1:])>len(pages):
        path.unlink()
# Group identical page/size metadata. Aliases share immutable lookup rows.
def render_index(index, aliases):
    groups = {}
    for key, dims in sorted(index.items()):
        groups.setdefault(dims, []).append(key)
    lines = [
        "--!strict", "-- Generated by tools/icons/pack79.py",
        "local index: { [string]: { string | number } } = {}",
        "local function add(page: string, w: number, h: number, keys: string)",
        '    for _, key in string.split(keys, " ") do',
        "        index[key] = {page, key, w, h}",
        "    end", "end",
    ]
    for (page,w,h), names in groups.items():
        assert all(k and " " not in k for k in names)
        joined = " ".join(names)
        lines.append(f'add("P{page}", {w}, {h}, "{joined}")')
    for code, key in sorted(aliases.items()):
        if code != key:
            assert key in index and code not in index
            lines.append(f'index["{code}"] = index["{key}"]')
    return "\n".join(lines + ["return index", ""])


(dest/"init.luau").write_text(render_index(index, aliases),encoding="utf8",newline="\n")
print(len(mapping),"items",len(index),"images",len(pages),"modules",sum(map(len,pages)),"bytes")
subprocess.run(["stylua", str(dest/"init.luau")], check=True)
assert (dest/"init.luau").stat().st_size < 200000
