"""Ghép bảng hình 11 NPC. python tools/models/npc/bang.py THU_MUC_ANH TEP_RA (chạy chup.py trước)."""

import ast
import os
import sys

from PIL import Image, ImageDraw, ImageFont

vao, ra = sys.argv[1:3]
nguon = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "npc.py"), encoding="utf8").read()
TEN = [(c.args[0].value, c.args[1].value) for f in ast.parse(nguon).body if isinstance(f, ast.FunctionDef) for c in f.decorator_list if c.func.id == "npc"]
CHU = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 30)
RONG, CAO, DAU = 760, 800, 54
b = Image.new("RGB", (RONG * 4, (CAO + DAU) * 3), "#A9C6D8")
d = ImageDraw.Draw(b)
for i, (ma, ten) in enumerate(TEN):
    x, y = i % 4 * RONG, i // 4 * (CAO + DAU)
    d.rectangle((x, y, x + RONG - 4, y + DAU), fill="#F5C530")
    d.text((x + 18, y + 9), f"N{int(ma[1:])}. {ten}", font=CHU, fill="#1E2230")
    t = Image.open(os.path.join(vao, f"{ma}-truoc.png")).convert("RGBA").crop((20, 60, 680, 860))
    s = Image.open(os.path.join(vao, f"{ma}-sau.png")).convert("RGBA").crop((20, 60, 680, 860)).resize((264, 320), Image.LANCZOS)
    b.paste(s, (x + RONG - 270, y + DAU + CAO - 326), s)
    b.paste(t, (x - 30, y + DAU), t)
b.save(ra)
