"""Dựng bàn quy hoạch chung: lấy bàn Cửa Hầm đang dùng, ghép thêm chọn place, phân tích và so với Studio.

    python3 tools/ban-2d/dung_ban.py <Quy-hoach-Cua-Ham.html> <ra.html> <thư mục tạm>

Thư mục tạm chứa kết quả của chay_do.js (<mã>-lop.json) và chay_so.js (<mã>-so.json) cho từng place.
"""
import base64
import gzip
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
RA = os.path.join(HERE, "..", "..", "docs", "design", "map-moi", "ban-2d")
NGUON = {
    "can-cu": "Đọc từ tệp tải về của place căn cứ bản 153, ngày 01/01/2027.",
    "ho-marlow": "Đọc từ tệp tải về của place trận bản 85, ngày 01/01/2027.",
}


def doc(*p):
    with open(os.path.join(*p), encoding="utf8") as f:
        return f.read()


def main(ban, ra, tam):
    html, the = doc(ban), []
    assert "bd-do" not in html, "tệp này đã ghép rồi, cần bàn gốc"
    for ma, nguon in NGUON.items():
        lop, ket = json.loads(doc(tam, ma + "-lop.json")), json.loads(doc(RA, ma + "-do.json"))
        for v in lop.values():
            v["d"] = base64.b64encode(gzip.compress(base64.b64decode(v["d"]), 9, mtime=0)).decode()
        goi = dict(P=json.loads(doc(RA, ma + ".json")), do=dict(ket, lop=lop), so=json.loads(doc(tam, ma + "-so.json")), docLuc=nguon)
        the.append('<script type="application/json" id="bd-%s">%s</script>' % (ma, json.dumps(goi, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")))
    bo_do = doc(HERE, "do.js")
    the += ['<script type="text/plain" id="bd-do">%s</script>' % bo_do, *("<script>%s</script>" % s for s in (bo_do, doc(HERE, "so.js"), doc(HERE, "ban.js")))]
    html = html.replace("</style>", "\n" + doc(HERE, "ban.css") + "</style>", 1)
    i = html.rindex("</body>")
    with open(ra, "w", encoding="utf8") as f:
        f.write(html[:i] + "\n".join(the) + html[i:])
    print(ra, os.path.getsize(ra) // 2**20, "MB")


if __name__ == "__main__":
    main(*sys.argv[1:4])
