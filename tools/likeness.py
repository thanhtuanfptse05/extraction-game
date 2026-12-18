"""Đo độ giống giữa ảnh render của model và ảnh mẫu bằng độ trùng đường bao.

Chạy bằng Python của Blender (không cần cài thêm gì):

    blender -b -P tools/likeness.py -- <ảnh mẫu> <ảnh render> [--moc 0.93] [--out <ảnh bản đồ lệch>]

- Ảnh mẫu: vật trên nền sáng (hoặc nền trong suốt).
- Ảnh render: model một màu xám, NỀN TRONG SUỐT, máy ảnh trực giao đúng góc brief ghi.

Hai ảnh không cần cùng cỡ hay cùng vị trí: công cụ tự căn theo khung bao của vật rồi dò
lệch và tỉ lệ tốt nhất. Vì vậy con số chỉ nói về DÁNG nhìn từ góc đó, không nói về cỡ thật,
bề dày hay chi tiết bên trong.

In ra một dòng `DO_TRUNG=<0..1> ...`. Có `--moc` mà thấp hơn mốc thì thoát với mã 1.
Bản đồ lệch: xám là chỗ trùng, đỏ là chỗ ảnh mẫu có mà model thiếu, xanh là chỗ model thừa.
"""

import argparse
import sys

import bpy
import numpy as np


def load(path):
    img = bpy.data.images.load(path, check_existing=False)
    w, h = img.size
    if w == 0 or h == 0:
        raise SystemExit(f"Không đọc được ảnh: {path}")
    px = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(px)
    bpy.data.images.remove(img)
    return px.reshape(h, w, 4)[::-1]  # hàng 0 là mép trên


def mask_of(px, light_bg):
    alpha = px[:, :, 3]
    if float(alpha.min()) < 0.5:  # ảnh có nền trong suốt
        return alpha > 0.5
    return px[:, :, :3].min(axis=2) < light_bg  # nền sáng: vật là chỗ tối hơn ngưỡng


def bbox(m):
    ys, xs = np.nonzero(m)
    if len(xs) == 0:
        raise SystemExit("Ảnh không có vật nào (mặt nạ rỗng). Kiểm tra nền của ảnh.")
    return xs.min(), xs.max() + 1, ys.min(), ys.max() + 1


def place(m, scale, ox, oy, shape):
    """Đặt mặt nạ m lên khung `shape`: phóng `scale`, góc trái trên của m nằm ở (ox, oy)."""
    h, w = shape
    ys = np.floor((np.arange(h) - oy) / scale).astype(np.int64)
    xs = np.floor((np.arange(w) - ox) / scale).astype(np.int64)
    oky = (ys >= 0) & (ys < m.shape[0])
    okx = (xs >= 0) & (xs < m.shape[1])
    out = np.zeros(shape, dtype=bool)
    out[np.ix_(oky, okx)] = m[np.ix_(ys[oky], xs[okx])]
    return out


def iou(a, b):
    union = np.count_nonzero(a | b)
    return np.count_nonzero(a & b) / union if union else 0.0


def best_fit(ref, ren):
    rx0, rx1, ry0, ry1 = bbox(ref)
    mx0, mx1, my0, my1 = bbox(ren)
    crop = ren[my0:my1, mx0:mx1]
    base = (rx1 - rx0) / (mx1 - mx0)  # cho bề ngang khung bao bằng nhau
    span = max(2, round(0.03 * (rx1 - rx0)))
    best = (-1.0, base, 0, 0)
    # dò thô rồi dò mịn quanh điểm tốt nhất
    for scales, step in (
        ([base * (1 + k / 100) for k in range(-4, 5, 2)], max(1, span // 4)),
        (None, 1),
    ):
        if scales is None:
            scales = [best[1] * (1 + k / 200) for k in range(-2, 3)]
            centre = (best[2], best[3])
            offsets = range(-max(2, span // 4), max(2, span // 4) + 1)
        else:
            centre = (0, 0)
            offsets = range(-span, span + 1, step)
        for s in scales:
            cw, ch = crop.shape[1] * s, crop.shape[0] * s
            ox0 = (rx0 + rx1) / 2 - cw / 2
            oy0 = (ry0 + ry1) / 2 - ch / 2
            for dy in offsets:
                for dx in offsets:
                    ddx, ddy = centre[0] + dx, centre[1] + dy
                    v = iou(ref, place(crop, s, ox0 + ddx, oy0 + ddy, ref.shape))
                    if v > best[0]:
                        best = (v, s, ddx, ddy)
    v, s, ddx, ddy = best
    cw, ch = crop.shape[1] * s, crop.shape[0] * s
    fitted = place(crop, s, (rx0 + rx1) / 2 - cw / 2 + ddx, (ry0 + ry1) / 2 - ch / 2 + ddy, ref.shape)
    return v, s, ddx, ddy, fitted


def save_diff(ref, fitted, path):
    h, w = ref.shape
    out = np.ones((h, w, 4), dtype=np.float32)
    out[ref & fitted, :3] = (0.59, 0.59, 0.61)
    out[ref & ~fitted, :3] = (0.90, 0.24, 0.20)
    out[fitted & ~ref, :3] = (0.16, 0.43, 0.90)
    img = bpy.data.images.new("likeness_diff", w, h, alpha=True)
    img.pixels.foreach_set(out[::-1].ravel())
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def main():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else sys.argv[1:]
    ap = argparse.ArgumentParser(description="Đo độ trùng đường bao giữa ảnh render và ảnh mẫu.")
    ap.add_argument("ref", help="ảnh mẫu")
    ap.add_argument("render", help="ảnh render xám, nền trong suốt")
    ap.add_argument("--moc", type=float, default=None, help="mốc phải đạt, ví dụ 0.93")
    ap.add_argument("--out", default=None, help="nơi lưu ảnh bản đồ lệch")
    ap.add_argument("--nen-sang", type=float, default=0.71, help="ngưỡng tách vật khỏi nền sáng của ảnh mẫu (0..1)")
    a = ap.parse_args(argv)

    ref = mask_of(load(a.ref), a.nen_sang)
    ren = load(a.render)
    if float(ren[:, :, 3].min()) >= 0.5:
        raise SystemExit("Ảnh render phải có nền trong suốt (bật film_transparent, lưu PNG RGBA).")
    v, s, dx, dy, fitted = best_fit(ref, ren[:, :, 3] > 0.5)
    if a.out:
        save_diff(ref, fitted, a.out)
    print(f"DO_TRUNG={v:.4f} ti_le={s:.4f} lech_x={dx} lech_y={dy} thieu={np.count_nonzero(ref & ~fitted)} thua={np.count_nonzero(fitted & ~ref)}")
    if a.moc is not None and v < a.moc:
        print(f"CHUA_DAT: {v:.4f} < moc {a.moc:.2f}")
        sys.exit(1)


if __name__ == "__main__":
    main()
