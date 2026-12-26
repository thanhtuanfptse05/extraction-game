"""Nhãn in trên món tiêu hao: vẽ bằng SVG, chụp ra PNG trong thư mục nhan/ để dán lên khối trong mon_th.py.

  python tools/icons/do_tieu_hao/nhan.py        (cần node và playwright)

Không có chữ thật, không có chữ thập đỏ. Chữ trên nhãn chỉ là vạch.
"""

import math
import os
import subprocess

DAY = os.path.dirname(os.path.abspath(__file__))
MUC = "#26293D"


# Hình nhỏ: tâm (x, y), cỡ s, trục y đi xuống
def thap(x, y, s):
    b, a = s * 0.17, s / 2
    return f"M{x - b} {y - a}h{2 * b}v{a - b}h{a - b}v{2 * b}h{b - a}v{a - b}h{-2 * b}v{b - a}h{b - a}v{-2 * b}h{a - b}z"


def tia(x, y, s):
    p = [(0.18, -0.5), (-0.3, 0.08), (-0.02, 0.08), (-0.16, 0.5), (0.32, -0.1), (0.04, -0.1)]
    return "M" + "L".join(f"{x + a * s} {y + b * s}" for a, b in p) + "Z"


def giot(x, y, s):
    return (
        f"M{x} {y - 0.55 * s}C{x + 0.12 * s} {y - 0.25 * s} {x + 0.36 * s} {y - 0.02 * s} {x + 0.36 * s} {y + 0.16 * s}"
        f"A{0.36 * s} {0.36 * s} 0 0 1 {x - 0.36 * s} {y + 0.16 * s}C{x - 0.36 * s} {y - 0.02 * s} {x - 0.12 * s} {y - 0.25 * s} {x} {y - 0.55 * s}Z"
    )


def tim(x, y, s):
    return (
        f"M{x} {y + 0.45 * s}C{x - 0.75 * s} {y - 0.05 * s} {x - 0.5 * s} {y - 0.5 * s} {x - 0.22 * s} {y - 0.42 * s}"
        f"Q{x - 0.06 * s} {y - 0.38 * s} {x} {y - 0.22 * s}Q{x + 0.06 * s} {y - 0.38 * s} {x + 0.22 * s} {y - 0.42 * s}"
        f"C{x + 0.5 * s} {y - 0.5 * s} {x + 0.75 * s} {y - 0.05 * s} {x} {y + 0.45 * s}Z"
    )


def khien(x, y, s):
    return f"M{x} {y - 0.52 * s}L{x + 0.42 * s} {y - 0.36 * s}V{y}Q{x + 0.38 * s} {y + 0.34 * s} {x} {y + 0.52 * s}Q{x - 0.38 * s} {y + 0.34 * s} {x - 0.42 * s} {y}V{y - 0.36 * s}Z"


def tron(x, y, r):
    return f"M{x - r} {y}a{r} {r} 0 1 0 {2 * r} 0a{r} {r} 0 1 0 {-2 * r} 0z"


def o(x, y, w, h):
    return f"M{x} {y}h{w}v{h}h{-w}z"


def ta(x, y, s):
    d = o(x - 0.24 * s, y - 0.07 * s, 0.48 * s, 0.14 * s)
    for k in (-1, 1):
        d += o(x + k * 0.29 * s - 0.08 * s, y - 0.34 * s, 0.16 * s, 0.68 * s) + o(x + k * 0.44 * s - 0.06 * s, y - 0.21 * s, 0.12 * s, 0.42 * s)
    return d


def ngam(x, y, s):
    r = 0.34 * s
    d = tron(x, y, r) + f"M{x - 0.23 * s} {y}a{0.23 * s} {0.23 * s} 0 1 1 {0.46 * s} 0a{0.23 * s} {0.23 * s} 0 1 1 {-0.46 * s} 0z" + tron(x, y, 0.09 * s)
    d += o(x - 0.055 * s, y - 0.5 * s, 0.11 * s, 0.22 * s) + o(x - 0.055 * s, y + 0.28 * s, 0.11 * s, 0.22 * s)
    return d + o(x - 0.5 * s, y - 0.055 * s, 0.22 * s, 0.11 * s) + o(x + 0.28 * s, y - 0.055 * s, 0.22 * s, 0.11 * s)


def dan(x, y, s):
    d = ""
    for i in (-1, 0, 1):
        a, b = x + i * 0.31 * s, y + (0.06 * s if i else 0)
        d += f"M{a - 0.11 * s} {b + 0.42 * s}V{b - 0.08 * s}Q{a - 0.1 * s} {b - 0.34 * s} {a} {b - 0.46 * s}Q{a + 0.1 * s} {b - 0.34 * s} {a + 0.11 * s} {b - 0.08 * s}V{b + 0.42 * s}Z"
    return d


def p(d, c, them=""):
    return f'<path d="{d}" fill="{c}" {them}/>'


def net(d, c, w):
    return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'


def vach(x, y, w, n, c, day=9, cach=20):
    """Dòng chữ giả."""
    return "".join(p(o(x, y + i * cach, w * (1, 0.82, 0.93, 0.6)[i % 4], day), c) for i in range(n))


def ma_vach(x, y, h, c=MUC):
    q, d = (4, 9, 3, 6, 11, 4, 3, 8, 5), ""
    for i, w in enumerate(q):
        d += o(x, y, w, h)
        x += w + (5, 4, 7)[i % 3]
    return p(d, c)


def cam(x, y, r, vo="#F07F1C", ruot="#FFD27A", mui="#FF9A2E"):
    """Lát cam."""
    s = p(tron(x, y, r), vo) + p(tron(x, y, r * 0.86), "#FFF1CE") + p(tron(x, y, r * 0.8), ruot)
    for i in range(8):
        a, b = math.radians(45 * i + 5), math.radians(45 * i + 40)
        m = (a + b) / 2
        s += p(f"M{x + r * 0.12 * math.cos(m)} {y + r * 0.12 * math.sin(m)}L{x + r * 0.74 * math.cos(a)} {y + r * 0.74 * math.sin(a)}A{r * 0.74} {r * 0.74} 0 0 1 {x + r * 0.74 * math.cos(b)} {y + r * 0.74 * math.sin(b)}Z", mui)
    return s


NHAN = {}


def nhan(ten, w, h, nen, ruot):
    NHAN[ten] = (w, h, f'<rect width="{w}" height="{h}" fill="{nen}"/>{ruot}')


GIAY = "#F3EEDF"
# lọ thuốc
nhan("ct3", 620, 340, GIAY, p(o(0, 0, 620, 64), "#C8642A") + p(o(0, 64, 620, 10), "#8E3F16") + p(o(206, 112, 208, 78), "#5E7F96")
     + net("M232 172L262 134L288 160L318 128L350 172L388 140", GIAY, 10) + vach(206, 214, 208, 4, "#A9794E", 10, 26) + ma_vach(450, 226, 84) + vach(30, 120, 130, 6, "#B9B09A"))
for ma, c, d in (("ct5", "#2F6FC0", tia(310, 178, 210)), ("ct9", "#2E8A47", thap(248, 178, 128) + tia(376, 178, 176)), ("ct12", "#6A3DB4", thap(310, 178, 172))):
    nhan(ma, 620, 340, GIAY, p(o(0, 0, 620, 30) + o(0, 310, 620, 30), c) + p(o(0, 42, 620, 8), c) + p(d, c) + vach(28, 96, 120, 7, "#B9B09A", 9, 26) + ma_vach(480, 200, 84) + vach(480, 96, 110, 3, "#B9B09A", 9, 26))
# ống nhanh: mảng nhãn dưới cửa sổ
for ma, c, d in (("cn1", "#C2412F", giot(100, 104, 132)), ("cn2", "#2E8A4C", tim(100, 104, 136)), ("cn3", "#2F6FC4", thap(100, 100, 140)), ("cn4", "#6A3DB4", thap(100, 100, 140))):
    nhan(ma, 200, 200, "#E9E6DC", p(d, c))
# ống tăng sức: hai nhãn, trên là vạch chữ, dưới là biểu tượng
for ma, c, d in (("ts1", "#B4521A", ta), ("ts2", "#A3361C", ta), ("ts3", "#1B6F9C", tia), ("ts4", "#234C9E", tia), ("ts5", "#5D3AA4", khien), ("ts6", "#A8283E", giot),
                 ("ts7", "#167264", ngam), ("ts8", "#343B4E", dan), ("ts9", "#2B7A3A", tim)):
    nhan(ma, 260, 300, GIAY, p(o(0, 0, 260, 22) + o(0, 278, 260, 22), c) + p(d(130, 150, 190), c))
nhan("ts_chu", 260, 220, "#E9E6DC", vach(30, 30, 120, 6, "#6B7184", 11, 28) + ma_vach(176, 30, 150))
# đồ ăn
nhan("da3", 500, 640, "#C99A5E", p(o(0, 0, 500, 640), "#CFA268") + p(o(0, 90, 500, 16) + o(0, 560, 500, 16), "#8E5A2A") + p(tron(250, 300, 150), "#F3E3BF") + p(tron(250, 300, 118), "#C98A44")
     + "".join(p(f"M{x} {y}l26 -10l16 18l-22 18z", "#5B3219") for x, y in ((170, 260), (230, 220), (300, 250), (200, 330), (262, 300), (318, 320), (250, 370))) + vach(130, 486, 240, 2, "#8E5A2A", 14, 30))
nhan("da7", 700, 260, "#F0E2B8", p(o(0, 0, 700, 26) + o(0, 234, 700, 26), "#C98A2A") + net("M120 130H470", "#A86B1C", 12)
     + "".join(p(f"M{x} 122q24 -58 78 -58q-8 50 -78 58z M{x} 138q24 58 78 58q-8 -50 -78 -58z", "#D8952E") for x in (170, 232, 294, 356)) + p("M470 130q30 -32 72 0q-42 32 -72 0z", "#D8952E") + vach(580, 76, 90, 4, "#A86B1C", 11, 32))
nhan("da13", 520, 380, "#E9DDB8", p(o(0, 0, 520, 34), "#5F5B38") + net("M170 316V180M130 84V140Q130 180 170 180T210 140V84M170 84V168", "#5F5B38", 20) + net("M330 316V190", "#5F5B38", 20)
     + p("M318 200V84Q382 96 372 200Z", "#5F5B38") + vach(430, 90, 64, 7, "#A59C74", 9, 30))
nhan("da13hop", 700, 220, "#C9543B", p(o(0, 52, 700, 116), "#F0DDB0") + p("M270 80h120q22 0 22 30t-22 34h-120q-22 0 -22 -34t22 -30z", "#C46A54") + net("M300 84v56M340 84v56M380 84v56", "#8E3F30", 7) + vach(470, 84, 110, 3, "#A5814C", 9, 24))
# nước
nhan("nu1", 760, 330, "#2A8F86", p(o(0, 0, 760, 20) + o(0, 310, 760, 20), "#17635C") + p(tron(380, 165, 112), "#E8F4F2") + p(giot(380, 172, 158), "#3AA0D8") + p("M344 190q6 36 38 40", "none", 'stroke="#BFE6F7" stroke-width="12" stroke-linecap="round"')
     + vach(560, 90, 130, 6, "#8FD0C8", 9, 26) + vach(70, 90, 130, 6, "#8FD0C8", 9, 26))
nhan("nu2", 760, 300, "#2E70C2", p("M0 210Q130 150 260 210T520 210T780 210V300H0Z", "#1C4F92") + p("M0 236Q130 180 260 236T520 236T780 236V300H0Z", "#5FA8E8") + p(giot(380, 122, 150), "#F2F7FA") + p(giot(470, 152, 70), "#BFE0F7") + vach(570, 60, 120, 4, "#A9CDF2", 9, 26) + ma_vach(84, 60, 84, "#A9CDF2"))
nhan("nu3", 760, 900, "#E8702A", p("M0 690Q190 600 380 690T760 690V900H0Z", "#C24E16") + p("M0 740Q190 650 380 740T760 740V900H0Z", "#FFB347") + cam(380, 410, 190) + p("M452 214q40 -92 150 -92q-22 96 -150 92z", "#4F9A3E") + net("M466 206q50 -52 112 -70", "#2E6B26", 9)
     + "".join(p(tron(x, y, r), "#FFD9A8") + p(tron(x - r * .3, y - r * .3, r * .3), "#FFF4E0") for x, y, r in ((160, 160, 34), (250, 90, 20), (640, 330, 26), (600, 560, 36), (150, 570, 26), (120, 400, 18), (330, 790, 26), (520, 810, 34), (420, 110, 22))))
nhan("nu5", 600, 860, "#F08F24", p("M0 640Q150 560 300 640T600 640V860H0Z", "#2F7F42") + p("M0 690Q150 610 300 690T600 690V860H0Z", "#54A84E") + cam(300, 380, 180) + p("M360 196q40 -84 140 -84q-20 90 -140 84z", "#4F9A3E") + net("M374 190q46 -48 100 -62", "#2E6B26", 8)
     + p(o(60, 60, 480, 60), "#F7DFA8") + vach(100, 80, 400, 1, "#B0641A", 20) + p(giot(110, 560, 60) + giot(500, 560, 46), "#FFD27A"))
nhan("nu7", 760, 900, "#5A3520", p(o(0, 190, 760, 480), "#E9D5AC") + p(o(0, 190, 760, 16) + o(0, 654, 760, 16), "#C28A34") + p(o(0, 160, 760, 12) + o(0, 688, 760, 12), "#C28A34")
     + '<g transform="rotate(28 380 430)">' + p("M380 250a118 172 0 1 0 .1 0z", "#6E3F20") + p("M330 290q-50 60 -44 150", "none", 'stroke="#96613A" stroke-width="16" stroke-linecap="round"') + net("M392 262q-70 90 0 168t-14 160", "#2F190C", 20) + "</g>" + vach(590, 290, 120, 9, "#B39A6B", 10, 32) + ma_vach(60, 500, 110, "#7A5A34")
     + net("M320 110q-20 -24 0 -48M380 110q-20 -24 0 -48M440 110q-20 -24 0 -48", "#C28A34", 11))
nhan("nu8", 760, 330, "#EDF0F1", p("M0 0H760V44Q570 100 380 50T0 60Z", "#E8702A") + p(giot(300, 196, 150), "#2C86C4") + p(tia(446, 194, 176), "#E8702A") + vach(580, 130, 120, 6, "#9AA6B4", 9, 26) + vach(60, 130, 120, 6, "#9AA6B4", 9, 26))
nhan("nu10", 760, 620, "#35704A", p(o(0, 40, 760, 10) + o(0, 570, 760, 10), "#BFD9A0") + net("M380 500V300", "#D3E8B4", 18) + p("M380 330C250 330 214 236 214 176C320 170 392 226 380 330Z", "#BFE0A0") + p("M380 300C386 190 470 140 556 146C556 240 494 310 380 300Z", "#A3CF82")
     + net("M372 320Q320 240 250 200M392 292Q440 214 524 172", "#35704A", 9) + net("M270 470q40 -30 80 0M410 470q40 -30 80 0", "#8FBF74", 9))
nhan("nu11", 520, 620, "#3E92C4", p(o(20, 20, 480, 580), "#4BA3D6") + p(giot(210, 300, 230), "#EAF6FC") + p("M160 340q10 46 52 52", "none", 'stroke="#A9D6EE" stroke-width="16" stroke-linecap="round"') + "".join(p(o(420 - (44 if i % 2 else 0), 90 + i * 58, 40 + (44 if i % 2 else 0), 9), "#DDF0FA") for i in range(8)) + vach(130, 500, 200, 3, "#BFE2F4", 10, 28))
nhan("ct10", 300, 300, "#E9E6DC", p(thap(150, 150, 200), "#2F8F54"))


def main():
    ra = os.path.join(DAY, "nhan")
    os.makedirs(ra, exist_ok=True)
    trang = '<!DOCTYPE html><meta charset="utf-8"><body style="margin:0">' + "".join(
        f'<svg id="{t}" width="{w}" height="{h}" viewBox="0 0 {w} {h}" style="display:block">{r}</svg>' for t, (w, h, r) in NHAN.items())
    js = (
        "const{chromium}=require('playwright');(async()=>{const b=await chromium.launch(),p=await b.newPage({viewport:{width:800,height:950}});"
        "let h='';for await(const c of process.stdin)h+=c;await p.setContent(h);for(const i of await p.$$eval('svg',s=>s.map(x=>x.id)))"
        "await(await p.$('#'+i)).screenshot({path:process.argv[1]+'/'+i+'.png'});await b.close()})()"
    )
    goc = subprocess.run(["npm", "root", "-g"], capture_output=True, text=True).stdout.strip()
    subprocess.run(["node", "-e", js, ra], input=trang, text=True, check=True, env={**os.environ, "NODE_PATH": goc})


if __name__ == "__main__":
    main()
