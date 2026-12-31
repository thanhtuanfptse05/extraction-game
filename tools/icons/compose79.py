"""Compose every CX-074 layer set with the approved outline and antialiasing."""
from pathlib import Path
from PIL import Image
import icon

dest = Path("assets/export/icons/cx074")
dest.mkdir(exist_ok=True)
for folder in sorted(Path("build/icons79").iterdir()):
    if folder.name.startswith("wpn_"):
        continue  # Only the approved side profiles from profile92 are used.
    last = folder / "light.png"
    output = dest / (folder.name + ".png")
    if not last.exists() or (output.exists() and output.stat().st_mtime > max(last.stat().st_mtime,Path(icon.__file__).stat().st_mtime,Path(__file__).stat().st_mtime)):
        continue
    icon.compose(str(folder), str(output), crisp=True)
    with Image.open(output) as img:
        l,t,r,b = img.getchannel("A").getbbox()
        assert img.size == (512,512) and min(l,t,512-r,512-b)>0, output
    print(folder.name, flush=True)
