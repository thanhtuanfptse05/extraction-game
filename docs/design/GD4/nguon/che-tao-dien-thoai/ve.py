# Vẽ bảng chế tạo trên điện thoại. Chạy trong thư mục này: python3 ve.py && node chup.js ../../GD4-che-tao-dien-thoai.png
import re, pathlib
here = pathlib.Path(__file__).parent
css = re.search(r'<style>(.*?)</style>', (here / '../../nang-phong-sua-giap-ui.html').read_text(), re.S)[1]
IC = '../../../../../assets/export/icons/do-tieu-hao/'
MI = '../../ui15/icons/'
TIER = {1: '#C9C7BE', 2: '#5BBF62', 3: '#4C9BF0', 4: '#9A5CE0', 5: '#F5C518'}
extra = '''
body{width:1800px;padding:30px}
.ph{width:844px;height:390px}.ph .side .win-header{height:46px;padding:7px 12px 5px 16px}.ph .win-title{font-size:18px}
.ph .side .win-body{margin:5px 7px 7px;padding:7px;gap:7px}.ph .win-shell,.ph .win-inner{height:100%}
.big{height:44px}.big .face{font-size:16px}.sq{width:44px;height:44px}.sq .face{padding:0;font-size:22px}
.cols{flex:1;display:grid;grid-template-columns:318px 1fr;gap:8px;min-height:0}.tray{min-height:0;overflow:hidden;position:relative}
.list{display:flex;flex-direction:column;gap:6px;position:absolute;left:8px;right:16px;top:8px}
.it{height:54px;padding:4px 9px}.it .nm{font-size:15px}.it .wh{font-size:13px}.it.off{background:#E6E3DA}.it.off img{opacity:.45}.it.off .nm{color:#77736a}
.ic{width:42px;height:42px;border-bottom-width:4px}.rail{position:absolute;right:5px;top:8px;bottom:8px;width:6px;border-radius:3px;background:#CCC8BC}.thumb{position:absolute;left:0;right:0;top:0;height:34%;border-radius:3px;background:#2C323D}
.m{display:flex;align-items:center;gap:9px;height:38px;border-bottom:1.5px solid #cfcabd;font-size:15px;font-weight:700}.m img{width:32px;height:32px}.m b{margin-left:auto;font-size:16px;font-weight:800}
.ok{color:var(--grn-base)}.hd{display:flex;align-items:center;gap:10px}.hd .n{font-size:18px;font-weight:800;line-height:1.1}.hd .s{font-size:13px;font-weight:700;color:var(--text-sub)}
.foot{margin-top:auto;display:flex;gap:7px;align-items:center}.qty{font-size:20px;font-weight:800;min-width:30px;text-align:center}
.chk1{font-size:15px;font-weight:700;display:flex;gap:8px;align-items:center;min-height:30px}.chk1 i{font-style:normal;font-weight:900;width:18px}
.no{color:var(--red)}.row{gap:32px}.cap{font-size:18px}.notes{font-size:17px}.notes h3{font-size:19px}
'''
def btn(t, c, cls='big', st=''): return f'<button class="btn btn-{c} {cls}" style="{st}"><span class="face">{t}</span></button>'
def win(title, body, mid=''):
    return f'''<div class="frame ph bg-base"><div class="backdrop-dim"></div><div class="side" style="left:50px;top:5px;width:744px;height:380px"><div class="win-shell" style="width:100%;height:100%"><div class="win-inner">
<div class="win-header"><div class="win-title">{title}</div>{mid}<div class="header-right">{btn('×','red','sq','height:38px')}</div></div>
<div class="header-seam"><div class="hi"></div><div class="lo"></div></div><div class="win-body">{body}</div></div></div></div></div>'''
def chips(on): return '<div style="display:flex;gap:6px;margin-left:auto">' + ''.join(btn(t, 'grn' if i == on else 'neu', '', 'height:38px') for i, t in enumerate(['Tất cả', 'Chế được', 'Đang khóa'])) + '</div>'
def item(img, tier, name, sub, cls=''): return f'<div class="it {cls}"><div class="ic" style="border-bottom-color:{TIER[tier]}"><img src="{IC}{img}.png"></div><div><div class="nm">{name}</div><div class="wh">{sub}</div></div></div>'
def mat(img, name, have, need): return f'<div class="m"><img src="{MI}{img}.png">{name}<b class="{"ok" if have >= need else "no"}">{have} / {need}</b></div>'
def lst(sel, rows): return '<div class="tray"><div class="list">' + ''.join(item(*r, cls=('sel ' if i == sel else '') + c) for i, (r, c) in enumerate(rows)) + '</div><div class="rail"><div class="thumb"></div></div></div>'
def detail(h, mats, foot, note): return f'<div class="tray" style="display:flex;flex-direction:column;gap:5px">{h}<div>{mats}</div><div class="note" style="font-size:13px">{note}</div><div class="foot">{foot}</div></div>'
def head(img, tier, n, s): return f'<div class="hd"><div class="ic" style="width:48px;height:48px;border-bottom-color:{TIER[tier]}"><img src="{IC}{img}.png"></div><div><div class="n">{n}</div><div class="s">{s}</div></div></div>'
rows = [(('ct1', 1, 'Băng gạc', 'Chế được 12 lượt'), ''), (('ct8', 2, 'Bộ chỉnh hình', 'Thiếu nguyên liệu'), ''), (('ct4', 2, 'Túi cứu thương', 'Chế được 4 lượt'), ''), (('ct7', 2, 'Bộ sơ cứu', 'Chế được 4 lượt'), ''), (('ct10', 3, 'Gói cứu thương quân y', 'Cần bàn cấp 2'), 'off')]
qty = lambda n, minus='neu', plus='neu': btn('−', minus + (' dis' if minus == 'neu' and n == 1 else ''), 'sq') + f'<span class="qty">{n}</span>' + btn('+', plus, 'sq') + btn('Tối đa', 'neu', 'big')
a = win('Bàn Y Tế · Cấp 1', '<div class="cols">' + lst(2, rows) + detail(head('ct4', 2, 'Túi cứu thương', 'Nhận 2 × Túi cứu thương'), mat('m2', 'Vải', 12, 6) + mat('m10', 'Dung dịch sát trùng', 4, 2), qty(2) + btn('Chế 2 lượt', 'grn', 'big', 'flex:1'), 'Lấy từ balo và rương kho. Đầy balo thì phần dư vào hòm nhận đồ.') + '</div>', chips(0))
b = win('Bàn Y Tế · Cấp 1', '<div class="cols">' + lst(1, rows) + detail(head('ct8', 2, 'Bộ chỉnh hình', 'Nhận 1 × Bộ chỉnh hình'), mat('m2', 'Vải', 12, 1) + mat('m10', 'Dung dịch sát trùng', 4, 1) + mat('m4', 'Băng keo', 6, 1) + mat('m5', 'Gỗ', 0, 1), btn('Thiếu nguyên liệu', 'neu dis', 'big', 'flex:1'), '') + '</div>', chips(0))
c = win('Nâng Bàn Y Tế · Cấp 1 → 2', '<div class="cols"><div class="tray" style="display:flex;flex-direction:column;gap:4px"><div class="sec" style="font-size:14px">Điều kiện</div><div class="chk1 ok"><i>✓</i>Bàn cấp 1</div><div class="chk1 no"><i>×</i>Phòng bậc 2 (đang bậc 1)</div><div class="sec" style="font-size:14px;margin-top:8px">Được gì</div><div class="note" style="font-size:15px;color:#161920">Mở thêm công thức cấp 2, giữ công thức cũ.</div></div>' + detail('<div class="sec" style="font-size:14px">Vật liệu nâng cấp</div>', mat('m7', 'Dây đồng', 14, 10) + mat('m25', 'Vòng bi', 8, 20) + mat('m6', 'Nhựa', 22, 15) + mat('m10', 'Dung dịch sát trùng', 4, 10) + mat('m23', 'Bánh răng', 11, 10), btn('Phòng chưa đủ bậc', 'neu dis', 'big', 'flex:1'), '') + '</div>')
html = f'''<!doctype html><html lang="vi"><meta charset="utf-8"><title>Bảng chế tạo trên điện thoại</title><style>{css}{extra}</style><body>
<h1>Bảng chế tạo trên điện thoại</h1><div class="sub" style="font-size:17px">Tuán duyệt 01/01/2027. Chỉ đổi bố cục trên điện thoại, máy tính giữ nguyên. Số nguyên liệu lấy từ công thức đang có.</div>
<div class="row"><div><div class="cap">1. Chế tạo, đủ nguyên liệu</div>{a}</div><div><div class="cap">2. Chế tạo, thiếu nguyên liệu</div>{b}</div></div>
<div class="row"><div><div class="cap">3. Nâng bàn</div>{c}</div><div class="notes" style="width:844px;flex:none;margin-top:32px"><h3>Khác bản hiện tại</h3><ul>
<li>Cả bảng đang bị thu nhỏ còn chưa tới một nửa: chữ nhỏ nhất cao 5 điểm, nút 17 điểm. Bản này chữ nhỏ nhất 13, nút cao 38 đến 44.</li>
<li>Công thức xếp thành danh sách một cột, mỗi dòng ghi luôn chế được mấy lượt hay thiếu gì.</li>
<li>Nguyên liệu ghi gọn “đang có / cần”, gộp balo và rương, thay cho ba cột Balo, Rương, Cần.</li>
<li>Ba nút lọc nằm trên thanh tiêu đề để dành chỗ cho danh sách.</li>
<li>Nút không bấm được thì ghi luôn lý do.</li></ul>
<h3>Giữ nguyên</h3><ul><li>Luật chế, số lượng, phí. Thẻ Sửa của Bàn Trang Bị theo bản đã duyệt; Bàn Trang Bị có thêm hai thẻ Chế tạo và Sửa ở chỗ tên bàn.</li></ul></div></div></body></html>'''
(here / 'ban-ve.html').write_text(html)
