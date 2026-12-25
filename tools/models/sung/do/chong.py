"""Chồng bóng dáng ảnh chụp lên ảnh mẫu, tính phần trùng (IoU). python do/chong.py <ảnh chụp kiểu so .png> <ảnh mẫu> [--vung x0,y0,x1,y1] [--ra chong.png]
Ảnh chụp kiểu "so" đi kèm tệp _moc.json ghi hai mốc của súng trên ảnh chụp và trên ảnh mẫu; hai ảnh được khớp theo hai mốc đó.
Đỏ: chỉ có ở ảnh mẫu. Xanh: chỉ có ở ảnh chụp. Tím: trùng. --vung giới hạn vùng tính theo điểm ảnh của ảnh mẫu (khi ảnh mẫu còn vật khác)."""
import sys,os,json,math,argparse,numpy as np
from PIL import Image
ap=argparse.ArgumentParser();ap.add_argument('chup');ap.add_argument('anh');ap.add_argument('--vung');ap.add_argument('--ra',default='chong.png');a=ap.parse_args()
def mat_na(im):
    """Vật trên nền xanh xám nhạt: tối, hoặc ngả ấm (gỗ), hoặc xám trung tính chưa tới mức trắng."""
    x=np.asarray(im.convert('RGB')).astype(np.int16);v=x.max(2);return (v<150)|(x[...,0]-x[...,2]>30)|((x[...,2]-x[...,0]<8)&(v<235))
ref=Image.open(a.anh).convert('RGB');W,H=ref.size;mr=mat_na(ref)
t=Image.open(a.chup).convert('RGBA');mc=json.load(open(a.chup[:-4]+'_moc.json'));pa,pb=np.array(mc['a']),np.array(mc['b']);PA,PB=np.array(mc['mau_a']),np.array(mc['mau_b'])
k=np.linalg.norm(PA-PB)/np.linalg.norm(pa-pb);g=math.atan2(*(PA-PB)[::-1])-math.atan2(*(pa-pb)[::-1]);cg,sg=math.cos(g),math.sin(g);Ri=np.array([[cg,sg],[-sg,cg]])/k;off=pa-Ri@PA
t2=t.transform((W,H),Image.AFFINE,(Ri[0,0],Ri[0,1],off[0],Ri[1,0],Ri[1,1],off[1]),resample=Image.BICUBIC);c=np.asarray(t2)[...,3]>128
if a.vung:
    x0,y0,x1,y1=map(int,a.vung.split(','));v=np.zeros_like(mr);v[y0:y1,x0:x1]=True;mr&=v;c&=v
print('trùng %.1f%% | tỉ lệ khớp %.3f, xoay %.2f độ'%(100*(c&mr).sum()/(c|mr).sum(),k,math.degrees(g)))
O=np.full((H,W,3),255,np.uint8);O[mr&~c]=(230,90,80);O[c&~mr]=(70,120,220);O[c&mr]=(90,60,90);Image.fromarray(O).save(a.ra)
