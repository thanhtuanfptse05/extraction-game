"""Đặt ảnh chụp nền trong lên nền xanh xám nhạt của phòng chụp."""
from PIL import Image
def nen(p,w=None,tren=(200,214,221),duoi=(212,220,227)):
    a=Image.open(p).convert('RGBA');W,H=a.size;g=Image.new('RGB',(1,H));px=g.load()
    for y in range(H):
        t=y/H;px[0,y]=tuple(round(u+(v-u)*t) for u,v in zip(tren,duoi))
    g=g.resize((W,H)).convert('RGBA');g.alpha_composite(a);g=g.convert('RGB')
    return g.resize((w,round(H*w/W)),1) if w else g
if __name__=='__main__':
    import sys;nen(sys.argv[1]).save(sys.argv[2])
