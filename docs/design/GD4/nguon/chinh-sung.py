"""Vẽ bảng chỉnh súng (bản Dev): GD4-chinh-sung-1-pc.png, GD4-chinh-sung-2-dien-thoai.png.
Chạy: python3 chinh-sung.py <thư mục ảnh súng> <thư mục font Kanit (@fontsource/kanit/files)> <thư mục ra>"""
import base64
import json
import subprocess
import sys
import tempfile

ANH, FONT, RA = sys.argv[1:4]


def b64(path):
    return base64.b64encode(open(path, "rb").read()).decode()


def anh(ma):
    return f"<img src='data:image/png;base64,{b64(f'{ANH}/{ma}.png')}'>"


FACES = "".join(
    f"@font-face{{font-family:Kanit;font-weight:{w};src:url(data:font/woff2;base64,{b64(f'{FONT}/kanit-{s}-{w}-normal.woff2')});unicode-range:{r}}}"
    for w in (500, 600, 700, 800)
    for s, r in (
        ("latin", "U+0000-00FF,U+2000-206F,U+2212,U+2190-2193"),
        ("vietnamese", "U+0102-0103,U+0110-0111,U+0128-0129,U+0168-0169,U+01A0-01A1,U+01AF-01B0,U+0300-0309,U+0323,U+1EA0-1EF9,U+20AB"),
    )
)
CSS = FACES + """
*{box-sizing:border-box;margin:0;padding:0}body{background:#10131a;color:#eef2f8;font:600 15px/1.3 Kanit;padding:40px;width:1680px}
h1{font:800 32px/1.1 Kanit}h1+p{color:#9aa6ba;margin:8px 0 22px;font-size:16px}
.str,.ph,.btn{text-shadow:-2px -2px 0 var(--ol),2px -2px 0 var(--ol),-2px 2px 0 var(--ol),2px 2px 0 var(--ol),0 -2px 0 var(--ol),0 2px 0 var(--ol),-2px 0 0 var(--ol),2px 0 0 var(--ol),0 4px 0 var(--ol)}
:root{--ol:#4a5060;--tx:#2f2a26;--dim:#6a6055;--acc:#ff4d4d}
.scene{position:relative;width:1600px;height:900px;border-radius:12px;overflow:hidden;background:linear-gradient(#c4c8d0 0 150px,#a9b0ba 150px 430px,#666c76 430px 435px,#7f858f 435px)}
.b{position:absolute;background:#949aa4;border:4px solid #666c76}.b em{position:absolute;left:50%;top:-28px;transform:translateX(-50%);font:700 14px Kanit;color:#fff;white-space:nowrap}
.panel{position:absolute;background:linear-gradient(#fff6d6,#f6e3a6);border:3px solid var(--ol);border-radius:18px;padding:14px;box-shadow:0 5px 0 var(--ol);color:var(--tx)}
.ph{display:flex;justify-content:space-between;align-items:center;font:800 19px/1 Kanit;color:#fff;margin-bottom:10px}.ph small{font:600 13px Kanit;color:var(--dim);text-shadow:none}
.btn{height:44px;padding:0 16px;border-radius:12px;display:inline-flex;align-items:center;justify-content:center;gap:8px;font:800 17px/1 Kanit;white-space:nowrap;border:3px solid var(--ol);box-shadow:0 4px 0 var(--ol);color:#fff}
.btn kbd{font:700 12px/1 Kanit;padding:3px 6px;border-radius:4px;background:rgba(0,0,0,.22);text-shadow:none}
.ok{background:linear-gradient(#7be86a,#3fc23f)}.se{background:linear-gradient(#5cc8ff,#2f9bf0)}.ne{background:linear-gradient(#f2f5fb,#cfd8e8);color:#4a5060;text-shadow:none}
.tabs{display:flex;gap:5px;flex-wrap:wrap;margin:10px 0 8px}.tab{padding:0 10px;height:36px;display:flex;align-items:center;border-radius:9px;border:2px solid var(--ol);background:#fff;font:700 13.5px Kanit}.tab.on{background:var(--ol);color:#fff}
.cells{display:flex;gap:6px;flex-wrap:wrap}.cell{position:relative;width:88px;height:62px;background:#fff;border:3px solid var(--ol);border-radius:12px;display:flex;align-items:center;justify-content:center}.cell img{max-width:74px;max-height:36px;margin-bottom:12px}.cell span{position:absolute;bottom:2px;font:700 11px Kanit;color:#262b3a}.cell.sel{outline:4px solid var(--acc)}
.cell u{position:absolute;right:4px;top:4px;width:9px;height:9px;border-radius:9px;background:#ff9a3c}
.r{display:grid;grid-template-columns:1fr 76px 178px 34px;gap:8px;align-items:center;padding:3px 0;border-bottom:1px solid rgba(40,30,20,.22);font-size:15px}.r .g{color:var(--dim);font-size:13px;text-align:right}
.st{display:grid;grid-template-columns:44px 1fr 44px;height:44px}.st b{display:flex;align-items:center;justify-content:center;border:3px solid var(--ol);background:linear-gradient(#f2f5fb,#cfd8e8);font:800 22px Kanit;color:#4a5060}.st b:first-child{border-radius:11px 0 0 11px}.st b:last-child{border-radius:0 11px 11px 0}
.st i{font:800 16px Kanit;display:flex;align-items:center;justify-content:center;background:#fff;border:solid var(--ol);border-width:3px 0;color:#262b3a}.ch .st i{background:#ff9a3c;color:#2f1a00}.ch .nm{font-weight:800}
.un{width:32px;height:32px;border-radius:8px;border:2px solid var(--ol);background:#fff;display:flex;align-items:center;justify-content:center;font:800 17px Kanit;color:#4a5060}
.kq{display:grid;grid-template-columns:auto auto;gap:3px 18px;font-size:15px}.kq b{text-align:right;font-weight:800}
.dot{position:absolute;width:26px;height:26px;border-radius:26px;background:#00b7ff;border:2px solid #fff;color:#10131a;font:800 13px/22px Kanit;text-align:center;z-index:5}
.leg{display:grid;grid-template-columns:1fr 1fr 1fr;gap:12px 26px;margin-top:20px;font-size:15.5px;color:#9aa6ba}.leg div{display:grid;grid-template-columns:32px 1fr;gap:8px}.leg .dot{position:static}.leg b{color:#eef2f8}
"""


def hang(ten, goc, so, doi=False):
    un = "<span class=un>↺</span>" if doi else "<span></span>"
    return f"<div class='r{' ch' if doi else ''}'><span class=nm>{ten}</span><span class=g>gốc {goc}</span><span class=st><b>−</b><i>{so}</i><b>+</b></span>{un}</div>"


def cell(ma, ten, sel=False, sua=False):
    return f"<div class='cell{' sel' if sel else ''}'>{anh(ma)}<span>{ten}</span>{'<u></u>' if sua else ''}</div>"


def tabs(ds, on):
    return "<div class=tabs>" + "".join(f"<span class='tab{' on' if t == on else ''}'>{t}</span>" for t in ds) + "</div>"


NHOM = ["Súng lục", "Tiểu liên", "Shotgun", "Súng trường", "Bắn tỉa", "Súng máy"]
MUC = ["Chung", "Sát thương", "Kiểm soát", "Thao tác", "Ổn định", "Chính xác", "Phụ kiện"]
TRUONG = cell("ak_47", "AK-47") + cell("m4a1", "M4A1", True, True) + cell("aug", "AUG") + cell("scar_l", "SCAR-L", False, True)
BIA = "".join(
    f"<div class=b style='left:{x}px;top:{430 - h}px;width:{h * .56:.0f}px;height:{h}px'><em class=str>{d} stud</em></div>"
    for x, h, d in ((110, 250, 15), (330, 150, 40), (490, 90, 90), (610, 60, 160), (710, 44, 220))
)
KQ = """<div class=ph>Kết quả bắn thử<small>bia 100 máu, giáp cấp 4</small></div><div class=kq><span>Bia cách</span><b>40 stud</b><span>Hạ bia sau</span><b>1,08 giây</b><span>Trúng</span><b>11 / 14 viên</b><span>Sát thương mỗi giây</span><b>92</b></div>"""


def leg(ds):
    return "<div class=leg>" + "".join(f"<div><span class=dot>{i + 1}</span><span><b>{a}</b>: {b}</span></div>" for i, (a, b) in enumerate(ds)) + "</div>"


def dot(n, x, y):
    return f"<span class=dot style='left:{x}px;top:{y}px'>{n}</span>"


PC = f"""<h1>Bảng chỉnh súng · PC</h1><p>Chỉ có ở bản Dev và trong Studio, chỉ người trong danh sách được mở. Bản chính không có bảng này. Các con số trong hình là ví dụ.</p>
<div class=scene>{BIA}
<div class=panel style='left:24px;bottom:28px;width:330px'>{KQ}<div class=tabs style='margin:12px 0 0'><span class=tab>Không giáp</span><span class='tab on'>Cấp 4</span><span class=tab>Đạn cấp 4</span></div></div>
<div class=panel style='right:24px;top:22px;width:640px;height:850px'>
<div class=ph><span>Chỉnh súng</span><small>đang sửa 2 khẩu</small></div>
{tabs(NHOM, 'Súng trường')}<div class=cells>{TRUONG}<span class='btn ok' style='margin-left:auto;height:62px'>Cầm thử</span></div>
{tabs(MUC, 'Thao tác')}
{hang('Nâng ngắm (ms)', '280', '250', True)}{hang('Trễ bắn sau khi chạy (ms)', '200', '200')}{hang('Tốc độ đi (%)', '94', '94')}{hang('Tốc độ đi khi ngắm (%)', '60', '60')}{hang('Thay đạn (giây)', '1,9', '2,1', True)}{hang('Rút súng (giây)', '0,58', '0,58')}{hang('Cất súng (giây)', '0,46', '0,46')}
<div style='position:absolute;left:14px;right:14px;bottom:16px;display:flex;gap:10px'><span class='btn ok'>Lưu</span><span class='btn se'>Xuất số</span><span class='btn ne'>Trả M4A1 về gốc</span><span class='btn ne' style='margin-left:auto'>Đóng <kbd>F4</kbd></span></div></div>
{dot(1, 905, 72)}{dot(2, 905, 130)}{dot(3, 1420, 130)}{dot(4, 905, 188)}{dot(5, 905, 240)}{dot(6, 905, 818)}{dot(7, 10, 650)}{dot(8, 96, 140)}</div>"""
PC += leg([
    ("Nhóm súng", "sáu nhóm như trong tài liệu chỉ số."),
    ("Chọn khẩu", "chấm cam là khẩu đã sửa khác số gốc."),
    ("Cầm thử", "đưa ngay khẩu đang chọn vào tay, không cần có trong balo, không tốn đạn."),
    ("Mục chỉ số", "mục Chung và năm tab của khung đã duyệt, thêm mục Phụ kiện để lắp thử từng món."),
    ("Dòng chỉ số", "bấm − + hoặc gõ số. Có tác dụng từ viên kế tiếp. Dòng cam là đã sửa, ↺ trả về gốc."),
    ("Lưu và Xuất số", "Lưu để lần sau vào vẫn còn. Xuất số hiện một đoạn chữ để chép gửi Claude ghi vào game."),
    ("Kết quả bắn thử", "đo mỗi lần hạ một bia, chọn được cấp giáp của bia và cấp đạn."),
    ("Bãi thử", "năm bia ở 15, 40, 90, 160 và 220 stud, chỉ dựng ở bản Dev."),
])
DT = f"""<h1>Bảng chỉnh súng · điện thoại (780 × 360)</h1><p>Cùng chức năng với PC. Bảng chiếm nửa phải, nửa trái vẫn thấy bia; đóng bảng để bắn, bấm nút bánh răng để mở lại.</p>
<div style='zoom:2;width:780px'><div class=scene style='width:780px;height:360px;background:linear-gradient(#c4c8d0 0 60px,#a9b0ba 60px 170px,#666c76 170px 173px,#7f858f 173px)'>
<div class=b style='left:60px;top:70px;width:56px;height:100px'></div><div class=b style='left:170px;top:112px;width:32px;height:58px'></div><div class=b style='left:240px;top:138px;width:18px;height:32px'></div>
<div class=panel style='left:10px;bottom:14px;width:236px;padding:9px 11px;font-size:12px'><div class=kq style='font-size:12.5px;gap:0 10px'><span>Bia 40 stud, giáp cấp 4</span><b>1,08 giây</b><span>Trúng</span><b>11 / 14 viên</b></div></div>
<div class=panel style='right:8px;top:6px;width:470px;height:342px;padding:9px 11px'>
<div style='display:flex;gap:6px;align-items:center'><span class=st style='width:200px'><b>‹</b><i>M4A1</i><b>›</b></span><span class='btn ok' style='font-size:14px;padding:0 10px'>Cầm thử</span><span class='btn ne' style='font-size:14px;margin-left:auto;padding:0 12px'>Đóng</span></div>
<div class=tabs style='flex-wrap:nowrap;overflow:hidden;margin:9px 0 5px'>{''.join(f"<span class='tab{' on' if t == 'Thao tác' else ''}' style='height:44px;font-size:12px;padding:0 8px;white-space:nowrap'>{t}</span>" for t in MUC)}</div>
<div style='height:150px;overflow:hidden;font-size:13px'>{hang('Nâng ngắm (ms)', '280', '250', True)}{hang('Trễ sau khi chạy (ms)', '200', '200')}{hang('Tốc độ đi (%)', '94', '94')}</div>
<div style='position:absolute;left:11px;right:11px;bottom:12px;display:flex;gap:8px'><span class='btn ok' style='font-size:14px'>Lưu</span><span class='btn se' style='font-size:14px'>Xuất số</span><span class='btn ne' style='font-size:14px'>Về gốc</span></div></div></div></div>"""
DT += leg([
    ("Chọn khẩu", "bấm ‹ › để sang khẩu khác, bấm vào tên để mở danh sách 20 khẩu."),
    ("Danh sách chỉ số", "cuộn dọc; hàng mục cuộn ngang. Mọi chỗ bấm từ 44 trở lên, trừ ↺."),
    ("Bắn thử", "đóng bảng thì cụm nút bắn hiện lại như bình thường, số đã sửa vẫn giữ."),
]).replace("<span class=dot>1</span>", "<span class=dot>•</span>").replace("<span class=dot>2</span>", "<span class=dot>•</span>").replace("<span class=dot>3</span>", "<span class=dot>•</span>")

tmp = tempfile.mkdtemp()
for n, h in (("GD4-chinh-sung-1-pc", PC), ("GD4-chinh-sung-2-dien-thoai", DT)):
    open(f"{tmp}/{n}.html", "w").write(f"<!DOCTYPE html><meta charset=utf-8><style>{CSS}</style><body>{h}")
js = "const{chromium}=require('playwright');(async()=>{const b=await chromium.launch();for(const n of %s){const p=await b.newPage({viewport:{width:1680,height:600},deviceScaleFactor:2});await p.goto('file://%s/'+n+'.html');await p.evaluate(()=>document.fonts.ready);await p.screenshot({path:'%s/'+n+'.png',fullPage:true})}await b.close()})()" % (
    json.dumps(["GD4-chinh-sung-1-pc", "GD4-chinh-sung-2-dien-thoai"]), tmp, RA)
open(f"{tmp}/r.js", "w").write(js)
subprocess.run(["node", f"{tmp}/r.js"], check=True)
