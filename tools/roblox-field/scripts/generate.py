"""Route reviewed Field presets and historical builders, one category per invocation."""
from pathlib import Path
import runpy
import sys

CATEGORIES = ("sets", "chest-rig", "backpack", "armor", "helmet", "weapon", "ammo", "containers", "loot")
ROOT = Path(__file__).resolve().parents[1]


def main():
    args = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:]
    if not args or args[0] in ("-h", "--help", "--list"):
        print("Field: choose", ", ".join(CATEGORIES))
        print("Use sets --list, <category> --help or <category> --legacy --help.")
        return
    role, *rest = args
    if role not in CATEGORIES:
        raise ValueError("Unknown field category " + role)
    sys.dont_write_bytecode = True
    sys.path.insert(0, str(ROOT / "scripts"))
    if role == "containers":
        sys.path.insert(0, str(ROOT / "modules" / "containers"))
        from run import run
        run(rest)
        return
    if role == "loot":
        import loot
        loot.run(rest)
        return
    if role == "ammo":
        import ammo
        ammo.run(rest)
        return
    if role == "chest-rig":
        import chest_rigs
        chest_rigs.run(rest)
        return
    import gear
    if gear.handles(role, rest):
        gear.run(role, rest)
        return
    path = ROOT / "modules" / role / "scripts" / "generate.py"
    if not path.is_file():
        raise ValueError("This builder needs the full local skill. Approved sets are available using sets --tier all.")
    sys.argv = [str(path), "--", *(x for x in rest if x != "--legacy")]
    runpy.run_path(str(path), run_name="__main__")


if __name__ == "__main__":
    main()
