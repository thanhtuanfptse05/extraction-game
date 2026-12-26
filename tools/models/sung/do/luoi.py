"""Phủ lưới tọa độ súng lên ảnh mẫu để đọc số đo. python do/luoi.py <khẩu> <ảnh mẫu> [--y 0] [--ra luoi.png] [--k 3]
Đường xanh là x (đậm mỗi 1 đơn vị = 100 mm), đường đỏ là z (đậm mỗi 0,5). --y: mặt phẳng đặt lưới (0 = giữa súng, âm = má phải)."""
import sys,os,math,argparse,importlib
D=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[D,os.path.dirname(D),os.path.join(os.path.dirname(D),'khau')]
from PIL import Image,ImageDraw,ImageFont
ap=argparse.ArgumentParser();ap.add_argument('khau');ap.add_argument('anh');ap.add_argument('--y',type=float,default=0);ap.add_argument('--ra',default='luoi.png');ap.add_argument('--k',type=int,default=3);a=ap.parse_args()
import bpy;K=importlib.import_module(a.khau);import may_anh;M=may_anh.cua(K);x0,x1,z0,z1=K.ANH_MAU['luoi']
print('góc xoay thừa %.2f độ (gần 0 là góc lệch, góc chúc đúng); %.1f điểm ảnh một đơn vị'%(math.degrees(M.g),M.s/M.D))
r=Image.open(a.anh).convert('RGB');k=a.k;R=r.resize((r.width*k,r.height*k),Image.LANCZOS);d=ImageDraw.Draw(R,'RGBA');F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',7*k)
i=0;x=x0
while x<=x1+1e-6:
    p,q=M.chieu((x,a.y,z0))*k,M.chieu((x,a.y,z1))*k;dam=abs(x-round(x))<1e-6;d.line([*p,*q],fill=(0,140,255,200 if dam else 75),width=2 if dam else 1)
    if dam: d.text(q-[8,9*k],'%g'%x,font=F,fill=(0,70,200,255))
    x+=.2
z=z0
while z<=z1+1e-6:
    p,q=M.chieu((x0,a.y,z))*k,M.chieu((x1,a.y,z))*k;dam=abs(z*2-round(z*2))<1e-6;d.line([*p,*q],fill=(255,50,50,210 if dam else 70),width=2 if dam else 1)
    if dam: d.text(p-[20*k,4*k],'%g'%z,font=F,fill=(200,0,0,255))
    z+=.1
R.save(a.ra);print(a.ra,R.size)
