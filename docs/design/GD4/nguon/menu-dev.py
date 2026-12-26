"""Vẽ menu dev chung (bản Dev): GD4-menu-dev-1-do-vat.png, -2-kinh-te.png, -3-dien-thoai.png.
Chạy: python3 ve.py <thư mục icon assets/export/icons> <ảnh GD4-chinh-sung-1-pc.png> <thư mục font Kanit> <thư mục ra>"""
import base64
import io
import subprocess
import sys
import tempfile

from PIL import Image

ICON, SUNG, FONT, RA = sys.argv[1:5]


def nhung(im, loai="png"):
    b = io.BytesIO()
    im.save(b, loai)
    return f"data:image/{loai};base64,{base64.b64encode(b.getvalue()).decode()}"


def icon(ma):
    im = Image.open(f"{ICON}/{ma}.png").convert("RGBA")
    im.thumbnail((200, 200))
    return f"<img src='{nhung(im)}'>"


def b64(path):
    return base64.b64encode(open(path, "rb").read()).decode()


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
:root{--ol:#4a5060;--tx:#2f2a26;--dim:#6a6055;--acc:#ff4d4d}
h1{font:800 32px/1.15 Kanit}h1+p{color:#9aa6ba;margin:8px 0 22px;font-size:16px;max-width:1200px}
.str,.ph>span:first-child,.ok,.se,.da{text-shadow:-2px -2px 0 var(--ol),2px -2px 0 var(--ol),-2px 2px 0 var(--ol),2px 2px 0 var(--ol),0 -2px 0 var(--ol),0 2px 0 var(--ol),-2px 0 0 var(--ol),2px 0 0 var(--ol),0 4px 0 var(--ol)}
.scene{position:relative;width:1600px;height:900px;border-radius:12px;overflow:hidden;background:linear-gradient(#c4c8d0 0 150px,#a9b0ba 150px 430px,#666c76 430px 435px,#7f858f 435px)}
.khoi{position:absolute;background:#949aa4;border:4px solid #666c76}
.panel{position:absolute;background:linear-gradient(#fff6d6,#f6e3a6);border:3px solid var(--ol);border-radius:18px;padding:14px;box-shadow:0 5px 0 var(--ol);color:var(--tx)}
.ph{display:flex;justify-content:space-between;align-items:center;font:800 19px/1 Kanit;color:#fff;margin-bottom:12px}.ph small{font:600 13px Kanit;color:var(--dim)}
.btn{height:44px;padding:0 16px;border-radius:12px;display:inline-flex;align-items:center;justify-content:center;gap:8px;font:800 17px/1 Kanit;white-space:nowrap;border:3px solid var(--ol);box-shadow:0 4px 0 var(--ol);color:#fff}
.btn kbd{font:700 12px/1 Kanit;padding:3px 6px;border-radius:4px;background:rgba(0,0,0,.22)}
.ok{background:linear-gradient(#7be86a,#3fc23f)}.se{background:linear-gradient(#5cc8ff,#2f9bf0)}.ne{background:linear-gradient(#f2f5fb,#cfd8e8);color:#4a5060}
.tabs{display:flex;gap:5px;flex-wrap:wrap}.tab{padding:0 11px;height:36px;display:flex;align-items:center;border-radius:9px;border:2px solid var(--ol);background:#fff;font:700 13.5px Kanit;white-space:nowrap}.tab.on{background:var(--ol);color:#fff}
.cao .tab{height:44px}
.cells{display:grid;gap:6px;grid-template-columns:repeat(auto-fill,62px)}.cell{position:relative;width:62px;height:62px;background:#fff;border:3px solid var(--ol);border-radius:12px;display:flex;align-items:center;justify-content:center;overflow:hidden}.cell img{width:42px;height:42px;object-fit:contain;margin-bottom:3px}
.cell i{position:absolute;left:0;right:0;bottom:0;height:5px}.boc{border-radius:15px}.boc.sel{outline:4px solid var(--acc);outline-offset:-1px}
.cell u{position:absolute;right:4px;top:4px;width:10px;height:10px;border-radius:9px;background:#ff9a3c;border:1px solid var(--ol)}
.o{height:44px;border:3px solid var(--ol);border-radius:12px;background:#fff;display:flex;align-items:center;padding:0 12px;color:#8a8378;font:600 15px Kanit}
.r{display:grid;grid-template-columns:1fr 84px 178px 34px;gap:8px;align-items:center;padding:3px 0;border-bottom:1px solid rgba(40,30,20,.22);font-size:15px}.r .g{color:var(--dim);font-size:13px;text-align:right}
.st{display:grid;grid-template-columns:44px 1fr 44px;height:44px}.st b{display:flex;align-items:center;justify-content:center;border:3px solid var(--ol);background:linear-gradient(#f2f5fb,#cfd8e8);font:800 22px Kanit;color:#4a5060}.st b:first-child{border-radius:11px 0 0 11px}.st b:last-child{border-radius:0 11px 11px 0}
.st i{font:800 16px Kanit;display:flex;align-items:center;justify-content:center;background:#fff;border:solid var(--ol);border-width:3px 0;color:#262b3a}.ch .st i{background:#ff9a3c;color:#2f1a00}.ch .nm{font-weight:800}
.un{width:32px;height:32px;border-radius:8px;border:2px solid var(--ol);background:#fff;display:flex;align-items:center;justify-content:center;font:800 17px Kanit;color:#4a5060}
.dot{position:absolute;width:26px;height:26px;border-radius:26px;background:#00b7ff;border:2px solid #fff;color:#10131a;font:800 13px/22px Kanit;text-align:center;z-index:5}
.gat{display:inline-block;width:58px;height:32px;border-radius:32px;border:3px solid var(--ol);background:#3fc23f;position:relative;flex:none}.gat i{position:absolute;right:2px;top:2px;width:22px;height:22px;border-radius:22px;background:#fff}
.leg{display:grid;grid-template-columns:1fr 1fr 1fr;gap:12px 26px;margin:20px 0 0;font-size:15.5px;color:#9aa6ba}.leg>div{display:grid;grid-template-columns:32px 1fr;gap:8px}.leg .dot{position:static}.leg b{color:#eef2f8}
.than{display:grid;grid-template-columns:118px 1fr;gap:14px;height:100%}
.ray{display:flex;flex-direction:column;gap:8px;border-right:2px solid rgba(40,30,20,.22);padding-right:12px}.ray .tab{height:54px;justify-content:center;font-size:16px}
.duoi{position:absolute;left:146px;right:14px;bottom:16px;display:flex;gap:10px}
.nhan{font:800 15px Kanit;margin:12px 0 6px}.mo{color:var(--dim);font:600 13px/1.35 Kanit}
.hop{background:rgba(255,255,255,.55);border:2px solid var(--ol);border-radius:12px;padding:9px 12px}.do{color:#b3201c;font-weight:800}
.hd{display:flex;align-items:center;gap:12px;margin-top:12px}.hd .cell{width:62px;flex:none}
"""
BAC = ["", "#FFFFFF", "#5BBF62", "#4C9BF0", "#A66BF0", "#F5C518", "#FF3B3B", "linear-gradient(90deg,#FF3B3B,#FF8A2A,#F5C518,#5BBF62,#4C9BF0,#A66BF0)"]
GAT = "<span class=gat><i></i></span>"
CANH = "<div class=khoi style='left:90px;top:230px;width:260px;height:200px'></div><div class=khoi style='left:470px;top:300px;width:170px;height:130px'></div>"


def cell(ma, bac, sel=False, sua=False):
    return f"<div class='boc{' sel' if sel else ''}'><div class=cell>{icon(ma)}<i style='background:{BAC[bac]};border-top:1px solid var(--ol)'></i>{'<u></u>' if sua else ''}</div></div>"


def tabs(ds, on, cao=""):
    return f"<div class='tabs {cao}'>" + "".join(f"<span class='tab{' on' if t == on else ''}'>{t}</span>" for t in ds) + "</div>"


def hang(ten, goc, so, doi=False):
    un = "<span class=un>↺</span>" if doi else "<span></span>"
    return f"<div class='r{' ch' if doi else ''}'><span class=nm>{ten}</span><span class=g>{'gốc ' + goc if goc else ''}</span><span class=st><b>−</b><i>{so}</i><b>+</b></span>{un}</div>"


def dot(n, x, y):
    return f"<span class=dot style='left:{x}px;top:{y}px'>{n}</span>"


def leg(ds):
    return "<div class=leg>" + "".join(f"<div><span class=dot>{i + 1}</span><span><b>{a}</b>: {b}</span></div>" for i, (a, b) in enumerate(ds)) + "</div>"


def ray(on):
    return "<div class=ray>" + "".join(f"<span class='tab{' on' if t == on else ''}'>{t}</span>" for t in ("Đồ vật", "Súng", "Kinh tế")) + "</div>"


def khung(on, than, them="", dau=True):
    d = f"<div class=ph><span>Menu dev</span><span style='display:flex;align-items:center;gap:10px'><small>Dùng số đã chỉnh</small>{GAT}</span></div>" if dau else ""
    return f"<div class=panel style='right:24px;top:22px;width:790px;height:850px'>{d}<div class=than style='height:744px'>{ray(on)}<div>{than}</div></div>{them}</div>"


BANSO = "<div style='display:flex;align-items:center;gap:6px;margin-top:12px'><b style='margin-right:4px'>Bản số</b>" + "".join(f"<span class='tab{' on' if t == 'Bản 1' else ''}' style='height:44px'>{t}</span>" for t in ("Gốc", "Bản 1", "Bản 2")) + "<span class=tab style='height:44px;border-style:dashed'>+ Bản mới</span></div>"
NUT = "<div class=duoi><span class='btn ok'>Lưu Bản 1</span><span class='btn ne'>Nạp bản gốc</span><span class='btn ne'>Xuất, nhập số</span><span class='btn ne' style='margin-left:auto'>Đóng <kbd>F4</kbd></span></div>"

GIAP = [("q1", 1), ("q2", 2), ("q3a", 3), ("q3b", 3), ("q4a", 4), ("q4b", 4), ("q5a", 5), ("q5b", 5), ("q6a", 6), ("q6b", 6), ("q7a", 7), ("q7b", 7)]
LUOI = "".join(cell(f"giap-mu/giap-{m}", b, m == "q4a", m in ("q4a", "q6b")) for m, b in GIAP)
DOVAT = f"""<div style='display:flex;gap:8px'><span class=o style='flex:1'>Tìm tên hoặc mã</span><span class=o style='width:200px;color:#262b3a;justify-content:space-between'>Giáp (12) <span>▾</span></span></div>
<div class=cells style='margin-top:12px'>{LUOI}</div>
<div class=hd>{cell('giap-mu/giap-q4a', 4)}<div style='flex:1'><b style='font:800 18px Kanit'>Giáp Lính thủy đánh bộ nhẹ</b><div class=mo>GT5, cấp 4. Đang có trong balo: 0</div></div></div>
<div style='display:flex;gap:10px;margin-top:10px;align-items:center'><span class=st style='width:150px'><b>−</b><i>1</i><b>+</b></span><span class='btn se'>Lấy vào balo</span><span class='btn ne'>Thả ra đất</span></div>
<div style='margin-top:16px'>{tabs(['Giá', 'Chỉ số', 'Chế và tháo'], 'Giá', 'cao')}</div><div style='margin-top:6px'>
{hang('Giá trị, tiền nhận khi bán', '440', '500', True)}{hang('NPC trang bị bán', '880', '1.000')}{hang('Mở ở mức quan hệ', '', '<span style="font-size:13px">Quen thuộc</span>')}</div>
<div class=hop style='margin-top:12px;font-size:14px'>Tự chế tốn 760, rẻ hơn mua 24%. <b style='color:#1c6b2b'>✓ Không hở giá</b></div>"""
MOT = f"""<h1>Menu dev, phần Đồ vật (PC)</h1><p>Một menu cho mọi thứ: lấy đồ, chỉnh đồ, chỉnh súng, chỉnh kinh tế. Bấm F4 để bật hoặc tắt lúc đang chơi, ở căn cứ hay trong trận. Chỉ có ở game Dev và Studio. Số trong hình là ví dụ.</p>
<div class=scene>{CANH}{khung('Đồ vật', DOVAT + BANSO, NUT)}
{dot(1, 775, 75)}{dot(2, 899, 72)}{dot(3, 899, 160)}{dot(4, 899, 345)}{dot(5, 899, 410)}{dot(6, 899, 470)}{dot(7, 899, 625)}{dot(8, 899, 688)}{dot(9, 899, 815)}</div>""" + leg([
    ("Ba phần", "Đồ vật, Súng, Kinh tế. Phần Súng giữ nguyên bản vẽ menu chỉnh súng, chỉ chuyển vào khung này."),
    ("Tìm món", "gõ tên hoặc mã, hoặc chọn nhóm. Có mọi món trong game."),
    ("Lưới món", "vạch màu là bậc. Chấm cam là món đang khác số gốc."),
    ("Lấy đồ", "chọn số lượng rồi lấy vào balo hoặc thả ra đất. Balo đầy thì báo, không làm mất đồ đang có."),
    ("Ba mục của món", "Giá; Chỉ số (cân nặng, số ô, độ bền, máu hồi, tùy loại đồ); Chế và tháo (số vật liệu)."),
    ("Dòng số", "bấm − + hoặc gõ số. Dòng cam là khác gốc, ↺ trả riêng dòng đó. Giá NPC bán tự theo giá trị."),
    ("Kiểm hở giá", "báo ngay nếu chế, tháo hoặc mua rồi bán lại mà có lãi."),
    ("Bản số", "một bản gồm giá và chỉ số của mọi món. Bản Gốc không sửa được. Riêng súng mỗi khẩu có bản riêng, như bản vẽ cũ."),
    ("Xuất, nhập số", "cùng một đoạn chữ với trang Mạng lưới đồ vật, chép qua lại được hai chiều."),
])

sung = Image.open(SUNG).convert("RGB")
# xóa số chú thích 3 của bản vẽ cũ nằm trong vùng cắt
for x in range(2842, 2904):
    sung.paste(sung.crop((2780, 500, 2781, 576)), (x, 500))
sung = sung.crop((1978, 396, 3216, 1966))
SUNGTHU = f"<div class=panel style='position:relative;width:790px;height:850px'><div class=ph><span>Menu dev</span><span style='display:flex;align-items:center;gap:10px'><small>Dùng số đã chỉnh</small>{GAT}</span></div><div class=than style='height:744px'>{ray('Súng')}<div><img style='width:619px;margin-left:-4px;margin-top:-6px' src='{nhung(sung)}'></div></div></div>"
KT = f"""{tabs(['Giá chung', 'Mốc lớn', 'Chênh các bậc', 'Súng', 'Hòm'], 'Giá chung', 'cao')}<div style='margin-top:6px'>
{hang('NPC bán gấp mấy lần giá mua lại', '2', '1,6', True)}{hang('Tự chế rẻ hơn mua (%)', '25', '25')}{hang('Món được chế rẻ hẳn (%)', '45', '45')}{hang('Vật liệu tháo ra đáng (%)', '70', '70')}{hang('Riêng món nên tháo (%)', '125', '125')}{hang('Bản vẽ súng, so với giá súng (%)', '20', '20')}</div>
<div class=hop style='margin-top:14px'><div style='display:flex;justify-content:space-between'><b>281 món đổi giá NPC bán</b><span class=do>! 5 món bị hở giá</span></div>
<div class=mo style='margin-top:6px'>Băng gạc lãi 4, Lựu đạn lon lãi 2,3, Bó pháo choáng lãi 2,5 và 2 món khác. Vẫn lưu được, nhưng chưa đưa vào game chính.</div></div>
<div class=hop style='margin-top:10px;display:grid;grid-template-columns:1fr auto;gap:4px 12px'><span>Mất bộ đồ cấp 4, số trận rẻ để gỡ</span><b class=do>3,0 (chốt 4)</b><span>Món sưu tầm bậc 7, số trận rẻ</span><b>9,3 (chốt 10)</b></div>"""
HAI = f"""<h1>Menu dev, phần Kinh tế và phần Súng (PC)</h1><p>Phần Kinh tế có cùng các số chung với trang Mạng lưới đồ vật. Kéo xong là áp cho cả server đang chơi, NPC đổi giá ngay.</p>
<div class=scene style='background:none;overflow:visible;height:862px'><div style='position:absolute;left:0;top:0'>{SUNGTHU}</div><div class=panel style='left:810px;top:0;width:790px;height:850px'><div class=ph><span>Menu dev</span><span style='display:flex;align-items:center;gap:10px'><small>Dùng số đã chỉnh</small>{GAT}</span></div><div class=than style='height:744px'>{ray('Kinh tế')}<div>{KT}{BANSO}</div></div>{NUT}</div>
{dot(1, -13, 60)}{dot(2, 1587, 110)}{dot(3, 1587, 440)}{dot(4, 1587, 540)}</div>""" + leg([
    ("Phần Súng", "nội dung lấy từ bản vẽ menu chỉnh súng, không đổi gì."),
    ("Số chung", "năm mục, giống phần Chỉnh số trên trang web."),
    ("Báo ngay", "đổi bao nhiêu món, món nào bị hở giá."),
    ("Mốc", "so với các mốc bạn chốt, để biết số mới có làm game dễ hay khó đi."),
])


def dt(on, than):
    ds = "".join(f"<span class='tab{' on' if t == on else ''}' style='height:44px;font-size:14px'>{t}</span>" for t in ("Đồ vật", "Súng", "Kinh tế"))
    return f"""<div class=scene style='width:780px;height:360px;background:linear-gradient(#c4c8d0 0 60px,#a9b0ba 60px 170px,#666c76 170px 173px,#7f858f 173px)'>
<div class=khoi style='left:30px;top:80px;width:100px;height:92px'></div><div class=panel style='left:10px;top:10px;width:46px;height:46px;padding:0;border-radius:12px;display:flex;align-items:center;justify-content:center;font-size:24px'>⚙</div>
<div class=panel style='right:8px;top:6px;width:560px;height:342px;padding:9px 11px'><div style='display:flex;gap:6px;align-items:center'>{ds}{GAT}<span class='btn ne' style='font-size:14px;margin-left:auto;padding:0 12px'>Đóng</span></div>{than}</div></div>"""


DT1 = dt("Đồ vật", f"<div style='display:flex;gap:6px;margin:9px 0'><span class=o style='flex:1'>Tìm tên hoặc mã</span><span class=o style='width:180px;color:#262b3a;justify-content:space-between'>Giáp (12) <span>▾</span></span></div><div class=cells>{LUOI}</div><div class=mo style='margin-top:10px'>Chạm một món để lấy hoặc chỉnh.</div>")
DT2 = dt("Đồ vật", f"""<div style='display:flex;gap:8px;align-items:center;margin:9px 0 7px'><span class='btn ne' style='padding:0 13px;font-size:20px'>‹</span><b style='flex:1;font:800 14px/1.2 Kanit'>Giáp Lính thủy đánh bộ nhẹ</b><span class=st style='width:128px'><b>−</b><i>1</i><b>+</b></span><span class='btn se' style='font-size:14px;padding:0 11px'>Lấy</span></div>
{tabs(['Giá', 'Chỉ số', 'Chế và tháo'], 'Giá', 'cao')}<div style='height:104px;overflow:hidden;font-size:13px;margin-top:4px'>{hang('Giá trị, tiền nhận khi bán', '440', '500', True)}{hang('NPC trang bị bán', '880', '1.000')}</div>
<div style='position:absolute;left:11px;right:11px;bottom:12px;display:flex;gap:7px;align-items:center'><span class='btn ok' style='font-size:14px;padding:0 12px'>Lưu</span><span class='btn ne' style='font-size:14px;padding:0 12px'>Nạp bản gốc</span><span class='btn ne' style='font-size:14px;padding:0 12px'>Xuất, nhập</span><b style='margin-left:auto;color:#1c6b2b;font-size:13px'>✓ Không hở giá</b></div>""")
BA = f"""<h1>Menu dev trên điện thoại (780 × 360)</h1><p>Mở bằng nút bánh răng. Danh sách và phần chỉnh tách thành hai bước cho vừa màn hình.</p><div style='display:flex;gap:40px'>{DT1}{DT2}</div>""" + leg([
    ("Bước 1, bên trái", "chọn món. Danh sách cuộn dọc."), ("Bước 2, bên phải", "lấy món và chỉnh số. Các dòng số cuộn dọc, ‹ quay lại danh sách."), ("Súng và Kinh tế", "cùng khung này, phần Súng theo bản vẽ điện thoại đã có.")])

tmp = tempfile.mkdtemp()
TEN = {"GD4-menu-dev-1-do-vat": MOT, "GD4-menu-dev-2-kinh-te": HAI, "GD4-menu-dev-3-dien-thoai": BA}
for n, h in TEN.items():
    open(f"{tmp}/{n}.html", "w").write(f"<!DOCTYPE html><meta charset=utf-8><style>{CSS}</style><body>{h}")
js = "const{chromium}=require('playwright');(async()=>{const b=await chromium.launch();for(const n of %s){const p=await b.newPage({viewport:{width:1680,height:600},deviceScaleFactor:2});await p.goto('file://%s/'+n+'.html');await p.evaluate(()=>document.fonts.ready);await p.screenshot({path:'%s/'+n+'.png',fullPage:true})}await b.close()})()" % (list(TEN), tmp, RA)
open(f"{tmp}/r.js", "w").write(js)
subprocess.run(["node", f"{tmp}/r.js"], check=True)
