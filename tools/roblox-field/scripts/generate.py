"""Route a single Field category into an isolated Blender process per invocation."""

from pathlib import Path
import runpy
import sys

CATEGORIES = ("backpack", "armor", "helmet", "weapon")
ROOT = Path(__file__).resolve().parents[1]


def main():
    args = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    if not args or args[0] in ("-h", "--help", "--list"):
        print("Field: choose", ", ".join(CATEGORIES))
        print("Pass <category> --help to see that generator's arguments.")
        return
    role, *rest = args
    if role not in CATEGORIES:
        raise ValueError("Unknown field category " + role)
    path = ROOT / "modules" / role / "scripts" / "generate.py"
    sys.dont_write_bytecode = True
    sys.argv = [str(path), "--", *rest]
    runpy.run_path(str(path), run_name="__main__")


if __name__ == "__main__":
    main()
