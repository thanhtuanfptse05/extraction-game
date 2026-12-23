"""Ghép ID asset và dữ liệu cảnh vào khuôn, ghi dung-canh.luau. Chạy sau khi tai_len.py đã gửi xong thư mục tai-len."""
import json, os, sys
D = os.path.dirname(os.path.abspath(__file__))
doc = lambda *p: open(os.path.join(D, *p), encoding="utf-8").read()
so = json.loads(doc("tai-len", "tai_len.json"))
ids = {os.path.splitext(k)[0]: v["assetId"] for k, v in so.items() if v.get("assetId")}
can = set(json.loads(doc("tai-len", "so-do.json"))) | {"troi_ben", "troi_tren", "troi_duoi"}
if can - set(ids): sys.exit(f"thiếu ID: {sorted(can - set(ids))}")
chua = [k for k, v in so.items() if v.get("duyet") != "Approved"]
if chua: print("chưa duyệt:", chua)
canh = doc("canh.luau").split("return ", 1)[1].strip()
ra = doc("dung-canh.mau.luau").replace("--[[IDS]] {}", "{" + ",".join(f"{k}={ids[k]}" for k in sorted(can)) + "}").replace("--[[CANH]] {}", canh)
open(os.path.join(D, "dung-canh.luau"), "w", encoding="utf-8", newline="\n").write(ra)
print("đã ghi dung-canh.luau,", len(ra), "ký tự")
