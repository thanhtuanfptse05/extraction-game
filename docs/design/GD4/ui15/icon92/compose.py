from pathlib import Path
import sys
sys.path.insert(0,"tools/icons")
import icon
from PIL import Image
dest=Path(__file__).parent
for path in sorted(Path('build/profile92').glob("wpn_*")):
    out=dest/(path.name+'.png')
    if not (path/'light.png').exists() or out.exists():continue
    icon.compose(str(path),str(out),crisp=True,gun=True)
    with Image.open(out) as img:
        l,t,r,b=img.getchannel("A").getbbox()
        assert min(l,t,512-r,512-b)>0
        print(path.name,r-l,b-t)
