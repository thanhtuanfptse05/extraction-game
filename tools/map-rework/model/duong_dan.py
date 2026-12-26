"""Đường dẫn dùng chung cho các công cụ model. Mọi chỗ riêng của từng máy đặt qua biến môi trường.

BPY_DIR        thư mục cài bpy (pip install --target), bỏ trống nếu bpy đã nằm trong Python
MAP_KIT_BLEND  thư mục chứa các tệp .blend của bộ phong cách (cover_obstacles.blend, ...)
MAP_STYLE      tệp style.toml, bỏ trống thì tự tìm trong style/ của repo
MAP_OUT        thư mục ghi ảnh tạm, bỏ trống thì dùng thư mục tạm của hệ thống
"""
import os
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
sys.path.insert(0, str(HERE))
if os.environ.get("BPY_DIR"):
    sys.path.insert(0, os.environ["BPY_DIR"])


def style():
    if os.environ.get("MAP_STYLE"):
        return os.environ["MAP_STYLE"]
    for p in (REPO / "style/style.toml", REPO / "style/candidates/faceted-clay-daylight/style.toml"):
        if p.exists():
            return str(p)
    raise SystemExit("Không thấy style.toml. Đặt MAP_STYLE.")


def kit_blend(name="*.blend"):
    d = os.environ.get("MAP_KIT_BLEND")
    if not d:
        raise SystemExit("Đặt MAP_KIT_BLEND là thư mục chứa các tệp .blend của bộ phong cách.")
    return str(Path(d) / name)


def tam(name):
    d = Path(os.environ.get("MAP_OUT") or tempfile.gettempdir())
    d.mkdir(parents=True, exist_ok=True)
    return str(d / name)
