"""Offline distribution builder. From repo root after extract.py and measure.py."""
from pathlib import Path
import base64,json,re
home=Path(__file__).resolve().parent
stage=Path('build/qh')
mods=stage/'models'
nodes=stage/'node_modules'
sources=json.loads((stage/'raw/sources.json').read_text())
cats={}
def add(k,n,cat,note='',ports=None):
    a=json.loads((mods/(k+'.json')).read_text())
    a.update(name=n,cat=cat,note=note,source=sources[k]['source'])
    if a['source']=='prop_base_yard.blend':
        a['source']='Can-Cu-85-Bao-Duong.zip / prop_base_yard.blend'
    if ports: a['ports']=ports
    cats[k]=a
main='Cụm chính'
add('command','Khu chỉ huy & bảo dưỡng',main,'Bản 85% • sân, nhà chỉ huy, lều nhiệm vụ, quầy sự kiện, trạm liên lạc và khu bảo dưỡng.')
add('mountain','Núi & căn cứ ngầm',main,'Núi 09 và hầm 04F là một khối cố định, gồm đường vào. Đã bỏ nền chụp ảnh.')
add('range','Trường bắn',main,'Bảy làn bắn, sảnh chờ, mái che và khu bia.')
add('tavern','Quán rượu & giải trí',main,'Không gian tụ họp và giải trí của cư dân.')
add('cars','Bãi xe & đoàn xe',main,'Khu tập kết và chuẩn bị khởi hành.')
add('farm','Nông trại & sinh hoạt',main,'Sân chung, vườn và chuồng nuôi.')
add('infra','Hạ tầng & hậu cần',main,'Sáu cụm tiện ích theo bố trí trình diễn, đã loại nền xem thử.')
for i,n in enumerate(['Sân, hàng rào & bảo dưỡng','Nhà chỉ huy','Lều nhiệm vụ','Quầy sự kiện','Trạm vô tuyến']):
    add(['yard','hq10','hq11','hq12','hq13'][i],n,'Chỉ huy','Đã nằm trong cụm chỉ huy 85%.')
for i,n in enumerate(['Xử lý & cấp nước','Nhà kính & cây trồng','Chăn nuôi & chế biến','Năng lượng & nhiên liệu','Bếp, vệ sinh & sửa chữa','Thu gom nước xám']):
    add('infra'+str(i+1),n,'Hạ tầng','Một phần của cụm hạ tầng và hậu cần.')
for i,n in enumerate('Buồng tôn|Hiên bạt|Nhà mái lệch|Gác cầu thang|Hiên gỗ|Sân phơi|Bồn nước|Nhà góc|Gác xép|Sân mái bạt|Nhà bếp|Nhà vườn|Thềm phòng sau|Gác tôn nhỏ|Nhà ôm hiên|Gác ven dốc|Sóng vô tuyến|Gác cầu gỗ|Nhà sàn|Sân phơi đôi'.split('|')):
    add('res'+str(i+1),f'Nhà {i+1:02d} · {n}','Nhà dân','Nhà dân có thể tách, xoay và nhóm lại.')
stalls=re.findall(r"^begin\('[^']+','([^']+)'",Path('../extraction-game-sanh-can-cu/assets/source/prop_market.py').read_text(encoding='utf8'),re.M)
assert len(stalls)==18
for i,n in enumerate(stalls): add('market'+str(i+1),n,'Phố chợ','Quầy số '+str(i+1)+' trong bộ chợ.')
for k,n,origin in [('wall','Tường tiêu chuẩn',32),('tower','Tháp canh liền tường',0),('repair','Tường gia cố',16),('power','Tường dây điện',-16),('canvas','Tường bạt',-32),('door','Cửa phụ',36),('gate','Cổng hai cánh',0),('post','Cột chống',40),('corner','Góc 90°',44),('line','Tuyến 5 nhịp',0),('perimeter','Cổng đôi & góc sân',0)]:
    add(k,n,'Vành đai','Bộ V3 • tim hai cột mỗi nhịp tường cách nhau 16 stud.')
    a=cats[k]
    length=12 if k=='gate' else 40 if k=='line' else 8
    ends=[(-length,0),(length,0)]
    if k in ['corner','post']: ends=[(0,0)]
    if k=='perimeter': ends=[(-44,0),(44,-16)]
    a['ports']=[[round(origin+x-a['cx'],4),round(y-a['cy'],4)] for x,y in ends]
add('turnwall','Góc kèm nhịp tường','Vành đai','Cột góc và nhịp liền kề lấy từ cụm cổng đã ghép.')
a=cats['turnwall']
a['ports']=[[44-a['cx'],z-a['cy']] for z in (0,-16)]
for k,label in json.loads((home/'east.json').read_text(encoding='utf8')).items():
    add('kit_'+k,label,'Hậu cần','Mô-đun từ bộ chỉ huy.')
for k,label in [('se_recon','Trinh sát & liên lạc'),('se_pad','Bãi đáp trực thăng cũ'),('se_relief','Trạm phát nhu yếu phẩm'),('se_dock','Bến hàng'),('se_burner','Lò đốt')]:
    add(k,label,'Hậu cần','Đông Nam 04 · đo cả cụm từ Blender.')
add('se_plaza','Quảng trường trung tâm',main,'Sân Ø 80 stud. Chỉ các chi tiết nhô cao mới cản đường.')
add('range04','Trường bắn 04',main,'Mặt tiền cửa ngầm, không tính đá thử và nền xem trước.')
add('shelter','Hầm 04F & cửa hầm',main,'Phần lõi tách từ núi 09. Không đặt thêm cụm núi cũ ở đây.')
for parts in json.loads((home/'daily.json').read_text(encoding='utf8')).values():
    for k,label in parts.items():
        add('unit_'+k,label,'Sản xuất','Mô-đun sinh hoạt đo theo hình học gốc.')
for k,label in json.loads((home/'districts.json').read_text(encoding='utf8')).items():
    add('unit_'+k,label,'Sản xuất','Tách từ bộ hạ tầng. Kích thước đo trực tiếp từ mesh.')
assert set(cats)==set(sources)-{'infra0'}
for a in cats.values():
    assert a['w']>0 and a['d']>0 and a['poly']
import measure
from plaza04s import prepare
measure.dest=stage/'04s'
measure.dest.mkdir(exist_ok=True)
prepare(cats['se_plaza'])
from courts04t import add_courts
add_courts(cats)
archive={k:base64.b64encode(((measure.dest if k in ('se_plaza','shelter','unit_raised_bed') or k not in sources else mods)/(k+'.glb.gz')).read_bytes()).decode() for k in cats}
def read(p): return p.read_text(encoding='utf8')
html=read(home/'index.html')
for key,val in [('CSS',read(home/'style.css')),('CLIP',read(nodes/'clipper-lib/clipper.js')),('ZIP','/* '+read(nodes/'fflate/LICENSE')+' */\n'+read(nodes/'fflate/umd/index.js')),('CAT',json.dumps(cats,ensure_ascii=False,separators=(',',':'))),('BINS',json.dumps(archive)),('APP',"const aiPrompt="+json.dumps(read(home/'PHAN-TICH-AI.md'),ensure_ascii=False)+";\n"+'const gridSeed='+read(home/'power04s.json')+';\n'+read(home/'grid04s.js')+'\n'+read(home/'layout.js')+"\n"+read(home/'foothill.js')+'\n'+read(home/'app.js')),('EXPORT',read(home/'export.js'))]:
    html=html.replace('@@'+key+'@@',val)
out=Path('build/Quy-hoach-Cua-Ham.html')
out.write_text(html,encoding='utf8')
print(len(cats),out,out.stat().st_size)
