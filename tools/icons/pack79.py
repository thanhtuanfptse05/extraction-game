"""Build lazy, compressed Roblox images from the original PNGs."""
import base64
import json
import subprocess
from pathlib import Path
from PIL import Image, ImageChops, ImageFilter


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
    if not key.startswith("ui_"):
        # Filter luminance inside the silhouette. Avoid halos at transparent edges.
        y,cb,cr = im.convert("YCbCr").split()
        alpha = im.getchannel("A")
        mask = alpha.filter(ImageFilter.MinFilter(3))
        # Limit the second sharpening pass on gun edges, including the wide HUD view.
        percent = 95 if size <= 104 else 105
        if key.startswith("wpn_"):
            percent = 65 if size <= 104 else 72
        sharp = y.filter(ImageFilter.UnsharpMask(radius=1.25,percent=percent,threshold=3))
        rgb = Image.merge("YCbCr",(Image.composite(sharp,y,mask),cb,cr)).convert("RGBA")
        rgb.putalpha(alpha)
        im = rgb
    return im


def tray_pixels(im):
    # Restore fine detail lost in the final UI sampling pass. Limit the
    # luminance correction and keep it away from transparent boundaries.
    alpha = im.getchannel("A")
    rgb = im.convert("RGB")
    y = rgb.convert("L")
    diff = ImageChops.subtract(y, y.filter(ImageFilter.GaussianBlur(0.88)), offset=128)
    limit = 32 if im.width == 96 else 20
    delta = diff.point([128 + max(-limit, min(limit, round((v-128)*1.35)))
                        for v in range(256)])
    mask = alpha.filter(ImageFilter.MinFilter(3))
    delta = Image.composite(delta, Image.new("L", im.size, 128), mask)
    rgb = ImageChops.add(rgb, Image.merge("RGB", (delta,)*3), offset=-128)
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
        raw.append(base64.b64encode(pixels).decode())
        sizes.append(im.size)
encoder = """
const fs = require('node:fs'),z = require('node:zlib')
const rows=JSON.parse(fs.readFileSync(0,'utf8'))
process.stdout.write(JSON.stringify(rows.map(x=>z.zstdCompressSync(Buffer.from(x,'base64'),{params:{[z.constants.ZSTD_c_compressionLevel]:12}}).toString('base64'))))
"""
packed = json.loads(subprocess.run(["node","-e",encoder],input=json.dumps(raw).encode(),capture_output=True,check=True).stdout)
header = "--!strict\n-- Generated by tools/icons/pack79.py\nreturn {\n"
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
lines = []
for code,key in sorted({**{k:k for k in keys},**aliases}.items()):
    page,w,h=index[key]
    lines.append(f'\t["{code}"] = {{ "P{page}", "{key}", {w}, {h} }},')
(dest/"init.luau").write_text(header+"\n".join(lines)+"\n}\n",encoding="utf8",newline="\n")
print(len(mapping),"items",len(index),"images",len(pages),"modules",sum(map(len,pages)),"bytes")
subprocess.run(["stylua", str(dest/"init.luau")], check=True)
assert (dest/"init.luau").stat().st_size < 200000
