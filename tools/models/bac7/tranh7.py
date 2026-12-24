"""Hình tĩnh nướng vào ảnh màu: sọc cảnh báo, nhãn. Không có chữ."""

import math
import os

from PIL import Image, ImageDraw

HINH = {}


def hinh(ten, w=512, h=512):
    def ghi(f):
        HINH[ten] = (f, w, h)
        return f

    return ghi


def ve(ten, thu_muc):
    f, w, h = HINH[ten]
    im = Image.new("RGB", (w * 2, h * 2), "#808080")
    f(ImageDraw.Draw(im), w * 2, h * 2)
    p = os.path.join(thu_muc, f"_tranh_{ten}_{os.getpid()}.png")
    im.resize((w, h), Image.LANCZOS).save(p)
    return p


@hinh("soctron")
def _(d, w, h):
    d.rectangle((0, 0, w, h), fill="#4B546A")
    for i in range(12):
        d.pieslice((w * 0.02, h * 0.02, w * 0.98, h * 0.98), 30 * i, 30 * i + 15, fill="#FFC93C")
        d.pieslice((w * 0.02, h * 0.02, w * 0.98, h * 0.98), 30 * i + 15, 30 * i + 30, fill="#262B38")
    d.ellipse((w * 0.2, h * 0.2, w * 0.8, h * 0.8), fill="#363D4E")


@hinh("soc", 1024, 128)
def _(d, w, h):
    d.rectangle((0, 0, w, h), fill="#FFC93C")
    for i in range(-1, 12):
        x = i * w / 11
        d.polygon([(x, h), (x + w / 22, h), (x + w / 22 + h, 0), (x + h, 0)], fill="#262B38")


@hinh("lua")
def _(d, w, h):
    d.rectangle((0, 0, w, h), fill="#F5F2EA")
    d.polygon([(w * 0.5, h * 0.03), (w * 0.97, h * 0.5), (w * 0.5, h * 0.97), (w * 0.03, h * 0.5)], fill="#262B38")
    d.polygon([(w * 0.5, h * 0.09), (w * 0.91, h * 0.5), (w * 0.5, h * 0.91), (w * 0.09, h * 0.5)], fill="#E2483C")
    q = [(0, -0.5), (0.3, -0.38), (0.38, -0.08), (0.24, 0.18), (0.16, 0.05), (0.06, 0.55), (-0.18, 0.22), (-0.22, 0.02), (-0.32, 0.12), (-0.38, -0.14), (-0.26, -0.4)]
    d.polygon([(w * (0.5 + 0.5 * x), h * (0.5 - 0.5 * y)) for x, y in q], fill="#FFF6E0")
    d.polygon([(w * (0.5 + 0.24 * x), h * (0.62 - 0.24 * y)) for x, y in q], fill="#FFC93C")


@hinh("thap")
def _(d, w, h):
    d.rectangle((0, 0, w, h), fill="#46B36B")
    d.rounded_rectangle((w * 0.38, h * 0.14, w * 0.62, h * 0.86), w * 0.05, fill="#F5F2EA")
    d.rounded_rectangle((w * 0.14, h * 0.38, w * 0.86, h * 0.62), w * 0.05, fill="#F5F2EA")


@hinh("dongho")
def _(d, w, h):
    d.rectangle((0, 0, w, h), fill="#F8F4E8")
    for a, b, c in ((140, 260, "#46B36B"), (260, 330, "#FFC93C"), (330, 400, "#E2483C")):
        d.arc((w * 0.1, h * 0.1, w * 0.9, h * 0.9), a, b, fill=c, width=int(w * 0.09))
    for i in range(11):
        a = math.radians(140 + 26 * i)
        c, s = math.cos(a), math.sin(a)
        d.line((w * (0.5 + 0.28 * c), h * (0.5 + 0.28 * s), w * (0.5 + 0.36 * c), h * (0.5 + 0.36 * s)), fill="#262B38", width=int(w * 0.022))
