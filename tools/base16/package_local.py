"""Archive the clean builds, approved planner and offline mesh dependency. Local only."""
import hashlib
import zipfile
from pathlib import Path

from terrain import ROOT, OUT, QH


def digest(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def package():
    build = ROOT / "build/Base16B-16.03"
    files = {n: build / n for n in ("ExtractionGame-Base.rbxl", "ExtractionGame.rbxl")}
    files["scene.json"] = OUT / "scene.json"
    assets = sorted((OUT / "CuaHam16B").glob("*.mesh"))
    assert len(assets) == 1260
    files.update({"CuaHam16B/" + p.name: p for p in assets})
    files["Install-LocalMeshes.ps1"] = Path(__file__).with_name("Install-LocalMeshes.ps1")
    files["README.md"] = Path(__file__).with_name("README.md")
    folder = ROOT.parent / "extraction-game-quy-hoach/build"
    for name in ("Quy-hoach-Cua-Ham.html", "Quy-hoach-Cua-Ham-truoc-16B.html"):
        files[name] = folder / name
    assert digest(files["Quy-hoach-Cua-Ham.html"]) == digest(QH / "Cua-Ham-16B-16.03.html")
    hashes = {n: digest(p) for n, p in files.items()}
    archive = build / "Extraction16B-16.03-Local.zip"
    with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED, compresslevel=4) as z:
        for n, p in files.items():
            z.write(p, n)
        z.writestr("SHA256SUMS.txt", "".join(f"{v}  {n}\n" for n, v in hashes.items()))
    with zipfile.ZipFile(archive) as z:
        assert z.testzip() is None
        for name, expected in hashes.items():
            with z.open(name) as f:
                assert hashlib.file_digest(f, "sha256").hexdigest() == expected
    checksum = digest(archive)
    archive.with_suffix(".zip.sha256").write_text(checksum + "\n", encoding="ascii")
    print(archive.name, len(files), archive.stat().st_size, checksum)


if __name__ == "__main__":
    package()
