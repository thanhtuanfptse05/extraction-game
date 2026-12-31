"""Rebuild the item icon pages from the PNG library, including CX-074."""
from pathlib import Path
import subprocess
import sys

root = Path(__file__).resolve().parents[2]
(root / "build").mkdir(exist_ok=True)
subprocess.run(["lune", "run", "tools/icons/catalog79"], cwd=root, check=True)
subprocess.run([sys.executable, "tools/icons/pack79.py"], cwd=root, check=True)
