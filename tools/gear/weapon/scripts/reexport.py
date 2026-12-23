"""Export an edited copy without rebuilding it from a recipe or modifying the source."""
import argparse
import json
from pathlib import Path
import shutil
import sys
import tempfile
import bpy

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import design
import reference
import geometry
import export


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--blend', type=Path, required=True)
    p.add_argument('--out', type=Path, help=f'Parent folder (default: {design.GAME_DIR})')
    p.add_argument('--full', action='store_true', help='Include verification.json')
    args = p.parse_args(sys.argv[sys.argv.index('--')+1:])
    source = args.blend.resolve()
    parent = design.output_parent(args, p)
    if source.suffix.lower() != '.blend' or not source.is_file():
        p.error('Pass an editable weapon.blend file')
    source_hash = design.sha(source)
    dest = parent/('fbx-'+source_hash[:12] if args.full else 'AK47')
    if args.full and dest.exists():
        raise FileExistsError(f'Export already exists. Use another --out: {dest}')
    spec = design.MODELS['ak47']
    stage = Path(tempfile.mkdtemp(prefix='.reexport-',dir=parent))
    try:
        copy = stage/'source.blend'
        shutil.copyfile(source,copy)
        bpy.ops.wm.open_mainfile(filepath=str(copy),load_ui=False,use_scripts=False)
        root, parts = reference.asset(spec)
        image = bpy.data.images['palette.png']
        if not image.packed_file:
            raise ValueError('Pack palette.png in the editable file before exporting')
        (stage/'palette.png').write_bytes(image.packed_file.data)
        stats, fbx = export.export_verified(stage, spec, root, parts, geometry.baked(parts),
                                            None if args.full else dest)
        if not args.full:
            export.publish_game(stage, dest, fbx)
            return
        copy.unlink()
        record = dict(source_sha256=source_hash, statistics=stats, fbx=fbx,
                      sha256={n:design.sha(stage/n) for n in ('weapon.fbx','palette.png')})
        (stage/'verification.json').write_text(json.dumps(record,indent=2),encoding='utf-8')
        stage.rename(dest)
        print('EXPORTED',dest)
    finally:
        if stage.exists():
            shutil.rmtree(stage)


if __name__ == '__main__':
    main()

