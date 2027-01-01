"""Non-destructive material proofs on the shared wearable UVs. No catalogue changes."""
import sys
from pathlib import Path
from finish import atlas
from kit import items, OUT

def make(groups, directory):
    directory.mkdir(exist_ok=True,parents=True)
    for size in (512,1024):
        palette=sorted({bytes(c[:3]).hex().upper() for key,_,_,parts in groups
                        if key.startswith('MU')==(size==512)
                        for p in parts for c in p.arrays(0)[2]})
        for style in 'ABC':
            for kind,data in atlas(palette,size,style).items():
                if kind!='orm':
                    (directory/f'{style}-{size}-{kind}.png').write_bytes(data)


if __name__=='__main__':
    make(list(items()),Path(sys.argv[1]) if len(sys.argv)>1 else OUT/'Swatch')
