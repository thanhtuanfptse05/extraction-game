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
# Bàn gốc có bốn mặt bằng. Bàn chung chỉ giữ mặt bằng đang chạy (bản 04) làm Sảnh game (Tuán chốt 01/01/2027).
# Khóa lưu riêng, để sửa ở bàn này không ghi đè bản lưu của bàn gốc.
CHI_MOT_BAN = [
    ("'cua-ham.v3.'", "'ban-2d.v1.'", 1),
    ("of plans.entries())", "of [...plans.entries()].slice(3))", 2),
    ("plans.map(report)", "plans.slice(3).map(p=>report(p,3))", 1),
    ("plans.map(p=>({power", "plans.slice(3).map(p=>({power", 1),
    ("plans=d.plans;tab=[0,1,2,3].includes(d.tab)?d.tab:0;", "plans=[initial(0),initial(0),plans[2],d.plans[3]];tab=3;", 1),
    ("JSON lưu cả bốn bản. Ảnh PNG và cảnh GLB dùng bản đang mở. ZIP có cả bốn bản, trang tương tác và toàn bộ hình học.", "JSON, ảnh PNG, cảnh GLB và ZIP đều là mặt bằng Sảnh game đang mở.", 1),
    ("bo-cuc.json lưu được cả bốn bản.", "bo-cuc.json lưu mặt bằng Sảnh game.", 1),
    ("03 là bản chữ nhật cũ. ", "", 1),
    # danh sách Đã đặt của map trận có gần chín nghìn món: chỉ liệt kê 300 món đầu, tìm theo tên để thu hẹp
    ("$('count').textContent=filtered.length+' mục'", "$('count').textContent=filtered.length+' mục';if(filtered.length>300){filtered.length=300;$('count').textContent+=', hiện 300'}", 1),
    ("<h2>04 · Dưới chân núi</h2>", "<h2>Sảnh game</h2>", 1),
]

LOI_DAU = """
<!--
BẢN 2D CỦA HAI MAP: SẢNH GAME VÀ HỒ MARLOW. 1 đơn vị bằng 1 stud.
Dành cho AI (Codex, Claude, Antigravity...) được Tuán gửi tệp này để sửa bố cục:
  - ĐỪNG sửa tệp HTML này (57 MB, dựng bằng máy). Mọi thay đổi ghi vào tệp thay-doi.js nằm cạnh nó.
  - Đọc HUONG-DAN-AI.md trong cùng thư mục: cách xem món, cách ghi, cách đo lại.
  - Lưu thay-doi.js xong, ai mở hay tải lại trang này đều thấy bản mới.
-->
"""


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
    for cu, moi, so in CHI_MOT_BAN:
        assert html.count(cu) == so, (cu, html.count(cu))
        html = html.replace(cu, moi)
    cho = "<!doctype html>"
    assert html.startswith(cho)
    html = cho + LOI_DAU + html[len(cho):].replace("</title>", '</title><script src="thay-doi.js"></script>', 1)
    with open(os.path.join(RA, "ho-marlow-mau.webp"), "rb") as f:
        anh = base64.b64encode(f.read()).decode()
    the.append('<script type="application/json" id="bd-mau">%s</script>' % doc(RA, "ho-marlow-mau.json").strip())
    the.append('<script type="text/plain" id="bd-mau-anh">data:image/webp;base64,%s</script>' % anh)
    bo_do = doc(HERE, "do.js")
    the += ['<script type="text/plain" id="bd-do">%s</script>' % bo_do, *("<script>%s</script>" % s for s in (bo_do, doc(HERE, "phuong_an.js"), doc(HERE, "so.js"), doc(HERE, "tran.js"), doc(HERE, "ban.js")))]
    html = html.replace("</style>", "\n" + doc(HERE, "ban.css") + "</style>", 1)
    i = html.rindex("</body>")
    with open(ra, "w", encoding="utf8") as f:
        f.write(html[:i] + "\n".join(the) + html[i:])
    print(ra, os.path.getsize(ra) // 2**20, "MB")


if __name__ == "__main__":
    main(*sys.argv[1:4])
