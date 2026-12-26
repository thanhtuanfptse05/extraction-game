"""Ghép bảng trình duyệt của một khẩu, cùng một kiểu cho mọi khẩu.
  python tools/models/sung/bang.py <khẩu> <ảnh mẫu> --chong chong.png --anh "Lắp mặc định=build/sung/x_lap.png" --anh "Tháo rời=build/sung/x_thao.png" --ra bang.png [--ghi "dòng số đo"]
Ô 1 là ảnh mẫu, ô 2 là ảnh chụp kiểu so (nếu có), ô 3 là ảnh chồng bóng dáng, rồi tới các ảnh --anh theo thứ tự."""
import sys,os,argparse
D=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,D)
from PIL import Image,ImageDraw,ImageFont
from nen import nen
ap=argparse.ArgumentParser();ap.add_argument('khau');ap.add_argument('mau');ap.add_argument('--so');ap.add_argument('--chong');ap.add_argument('--anh',action='append',default=[]);ap.add_argument('--ghi',action='append',default=[]);ap.add_argument('--ten');ap.add_argument('--ra',default='bang.png');a=ap.parse_args()
F=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',s)
mo=lambda f:(lambda i:nen(f).convert('RGB') if i.mode=='RGBA' else i.convert('RGB'))(Image.open(f))
o=[('Ảnh mẫu',a.mau)]+([('Dựng lại, cùng máy ảnh',a.so)] if a.so else [])+([('Chồng bóng dáng (đỏ: chỉ ảnh mẫu, xanh: chỉ bản dựng, tím: trùng)',a.chong)] if a.chong else [])+[tuple(x.split('=',1)) for x in a.anh]
W,H,L,T=1344,756,24,110+34*len(a.ghi);h=(len(o)+1)//2;B=Image.new('RGB',(2*W+3*L,T+h*(H+58+L)),(244,246,248));d=ImageDraw.Draw(B)
d.text((L,24),a.ten or a.khau,font=F(46),fill=(24,28,34))
for i,g in enumerate(a.ghi): d.text((L,88+34*i),g,font=F(24),fill=(74,82,94))
for i,(t,f) in enumerate(o):
    x=L+(i%2)*(W+L);y=T+(i//2)*(H+58+L);im=mo(f);im.thumbnail((W,H),Image.LANCZOS);d.text((x,y+8),t,font=F(28),fill=(24,28,34));B.paste(im,(x+(W-im.width)//2,y+52+(H-im.height)//2))
B.save(a.ra);print(a.ra,B.size)
