import sys, os
from PIL import Image, ImageDraw, ImageFilter, ImageChops
import numpy as np
M = sys.argv[1]
out = sys.argv[2]
items = {
 'armor1':'armor/C1_Lightweight/preview.png','armor2':'armor/C2_Operator/preview.png','armor3':'armor/C3_Assault/preview.png',
 'armor4':'armor/C4_Guardian/preview.png','armor5':'armor/C5_Breacher/preview.png','armor6':'armor/C6_Sentinel/preview.png','armor7':'armor/C7_Juggernaut/preview.png',
 'helmet1':'helmet/C1_Scout/preview.png','helmet2':'helmet/C2_Operator/preview.png','helmet3':'helmet/C3_Assault/preview.png','helmet4':'helmet/C4_Guardian/preview.png',
 'helmet5':'helmet/C5_Breacher/preview.png','helmet6':'helmet/C6_Sentinel/preview.png','helmet7':'helmet/C7_Juggernaut/preview.png',
 'pistol':'Gun/Glock17/Glock17.png','smg':'Gun/MP5/MP5.png','shotgun':'Gun/Remington870/Remington870.png','rifle':'Gun/AK47/AK47.png',
 'rifle2':'Gun/M4A1/M4A1.png','sniper':'Gun/SVD/SVD.png','lmg':'Gun/M249/M249.png','knife':'Knife/KABARUSMC/KABARUSMC.png',
 'pack20':'balo/03_SandFox_20L/preview.png','pack30':'balo/15_Coyote_30L/preview.png','pack80':'balo/08_Mammoth_80L/preview.png',
 'repairA':'armor repair kit/ArmorRepairKitC4/ArmorRepairKitC4.png','repairH':'armor repair kit/HelmetRepairKitC2/HelmetRepairKitC2.png',
 'can':'food/CannedMeat/CannedMeat.png','water':'drink/WaterBottle/WaterBottle.png','energy':'drink/EnergyDrink/EnergyDrink.png',
}
for i, f in enumerate(sorted(os.listdir(os.path.join(M,'chest rig'))), 1):
    items['rig%d' % i] = 'chest rig/%s/preview.png' % f
for f in os.listdir(os.path.join(M,'medical')):
    items['med_'+f] = 'medical/%s/%s.png' % (f, f)
only = set(sys.argv[3:])
for key, rel in items.items():
    if only and key not in only: continue
    p = os.path.join(M, rel)
    im = Image.open(p).convert('RGB')
    w, h = im.size
    work = im.copy()
    seeds = [(0,0),(w-1,0),(0,h-1),(w-1,h-1),(w//2,0),(w//2,h-1),(0,h//2),(w-1,h//2),(w//4,0),(3*w//4,0),(w//4,h-1),(3*w//4,h-1)]
    for s in seeds:
        px = work.getpixel(s)
        if px == (255,0,255): continue
        if sum(px) < 600: continue  # border not background-like
        ImageDraw.floodfill(work, s, (255,0,255), thresh=22)
    a = np.array(work).astype(int)
    o = np.array(im).astype(int)
    bg = (a[:,:,0]==255)&(a[:,:,1]==0)&(a[:,:,2]==255)
    neutral = ((o.max(2)-o.min(2)) < 9) & (o.min(2) > 196)
    cand = bg | neutral
    ci = Image.new('L', im.size, 0); ci.paste(Image.fromarray((cand*255).astype('uint8')))
    # vùng nhạt trung tính nối với nền (bóng đổ dưới chân món)
    ys, xs = np.nonzero(bg)
    seed = (int(xs[0]), int(ys[0]))
    ImageDraw.floodfill(ci, seed, 128, thresh=0)
    conn = np.array(ci) == 128
    mask = ~conn
    alpha = Image.fromarray((mask*255).astype('uint8')).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    rgba = im.convert('RGBA'); rgba.putalpha(alpha)
    bbox = alpha.point(lambda v: 255 if v > 40 else 0).getbbox()
    rgba = rgba.crop(bbox)
    rgba.thumbnail((256,256), Image.LANCZOS)
    rgba.save(os.path.join(out, key + '.png'))
    print(key, rgba.size)
