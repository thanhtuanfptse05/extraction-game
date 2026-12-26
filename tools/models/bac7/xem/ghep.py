"""Ghép trang xem động tác ngắm của đồ bậc 7 thành một thư mục mở được bằng máy chủ tĩnh.

  python tools/models/bac7/xem/ghep.py --mon THU_MUC --lib THU_MUC --ra THU_MUC

--mon: nơi `dung.py --nhe` ghi dữ liệu 14 món và `tay`. --lib: `examples/js` của gói npm three@0.128 (trang tự tải
three.min.js r128 từ cdnjs). Ra: index.html, icon.webp, mon/. Mở: python -m http.server trong thư mục ra.
"""

import argparse
import json
import os
import shutil

from PIL import Image

DAY = os.path.dirname(os.path.abspath(__file__))
GOC = os.path.abspath(os.path.join(DAY, "..", "..", "..", ".."))
ICON = os.path.join(GOC, "assets", "export", "icons", "do-suu-tam")
XEM = {"dt30": 4.9, "dt31": 5.8, "yt27": 4.6, "yt28": 4.3, "dc30": 4.0, "dc31": 4.3, "gd29": 4.9, "mn28": 1, "mn29": 1, "mn30": 1, "tb24": 5.2, "tb25": 5.0, "nl25": 3.6, "nl26": 5.2}  # giây có tư thế mở, dùng khi xoay tự do
DAU = {"dt": "ĐT", "yt": "YT", "dc": "DC", "gd": "GD", "mn": "MN", "tb": "TB", "nl": "NL"}
LIB = ["shaders/CopyShader", "shaders/LuminosityHighPassShader", "postprocessing/EffectComposer", "postprocessing/RenderPass", "postprocessing/ShaderPass", "postprocessing/UnrealBloomPass"]


def doc(tep):
    with open(tep, encoding="utf-8") as f:
        return f.read()


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--mon", required=True)
    p.add_argument("--lib", required=True)
    p.add_argument("--ra", required=True)
    a = p.parse_args()
    os.makedirs(os.path.join(a.ra, "mon"), exist_ok=True)
    lib = "\n".join(doc(os.path.join(a.lib, x + ".js")) for x in LIB).replace("</script", "<\\/script")
    ten = {k: DAU[k[:2]] + k[2:] for k in XEM}
    may = "".join(doc(os.path.join(DAY, x)) for x in ("may.js", "dien.js", "chay.js"))
    may += f"\nconst THU_TU={json.dumps(ten, ensure_ascii=False)};for(const [k,v] of Object.entries({json.dumps(XEM)}))DIEN[k].xem=v;\n"
    with open(os.path.join(a.ra, "index.html"), "w", encoding="utf-8") as f:
        f.write(doc(os.path.join(DAY, "trang.html")).replace("/*THU_VIEN*/", lib).replace("/*MAY*/", may))
    for k in [*XEM, "tay"]:
        shutil.copy(os.path.join(a.mon, k + ".json"), os.path.join(a.ra, "mon"))
        for d, co in (("mau", 1024), ("chat", 512)):
            im = Image.open(os.path.join(a.mon, f"{k}-{d}.png")).convert("RGB")
            im.resize((co, co), Image.BOX).save(os.path.join(a.ra, "mon", f"{k}-{d}.webp"), quality=88)
    im = Image.new("RGBA", (176 * len(XEM), 176))
    for i, k in enumerate(XEM):
        im.alpha_composite(Image.open(os.path.join(ICON, k + ".png")).convert("RGBA").resize((168, 168), Image.LANCZOS), (176 * i + 4, 4))
    im.save(os.path.join(a.ra, "icon.webp"), quality=90)


if __name__ == "__main__":
    main()
