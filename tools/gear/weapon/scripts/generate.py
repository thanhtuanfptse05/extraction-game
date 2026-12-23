"""Build one approved Roblox R6 prop per invocation or reconstruct its recipe."""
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
import export
import geometry
import materials
import reference
import studio
import validation


def build(folder, d, game_dest=None):
    spec = design.MODELS[d['model']]
    root, parts = reference.open_copy(folder, d)
    adjustment = geometry.set_chamfer(root, parts, spec, d['geometry']['chamfer_scale'])
    paint = materials.inspect(parts, folder/'palette.png')
    rig = studio.settings(d)
    if game_dest is None:
        studio.save(folder, d)
    stats, fbx = export.export_verified(folder, spec, root, parts, geometry.baked(parts), game_dest)
    if game_dest is not None:
        return dict(design=d, chamfer=adjustment, surface=paint, studio=rig, statistics=stats, fbx=fbx)
    # Reload the actual deliverable before rendering. The FBX verifier discarded the working scene.
    bpy.ops.wm.open_mainfile(filepath=str(folder/'weapon.blend'), load_ui=False, use_scripts=False)
    root, parts = reference.asset(spec)
    validation.validate_pivot(root)
    meshes = geometry.baked(parts)
    if validation.audit(meshes, spec)[0] != stats or materials.inspect(parts, folder/'palette.png') != paint:
        raise ValueError('Saved Blender data does not match source evaluation')
    if studio.settings(d) != rig:
        raise ValueError('Camera or light changed on reload')
    margins = studio.render(folder,d,meshes)
    record = dict(skill_version=design.VERSION, recipe_version=design.FORMAT, design=d,
                  blender=bpy.app.version_string, prototype_sha256=spec['source_sha256'],
                  chamfer=adjustment, surface=paint, studio=rig, frame_margins=margins,
                  statistics=stats, fbx=fbx, sha256={f:design.sha(folder/f) for f in design.FILES})
    record['record_hash'] = design.digest(record)
    (folder/'recipe.json').write_text(json.dumps(record,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    return record


def check_replay(source, record):
    if source and any(source[key] != record[key] for key in ('design','chamfer','surface','studio','statistics')):
        raise ValueError('Replay diverged from the saved model, studio or materials')


def publish(parent, d, replay):
    key = design.digest([design.VERSION, d])[:10]
    final = parent / ("weapon-%s-%s-%s" % (d['model'],d['seed'],key))

    def reuse():
        try:
            m = design.load_recipe(final/'recipe.json')
            if (final.is_symlink() or m['design'] != d or
                    any(design.sha(final/f) != m['sha256'][f] for f in design.FILES)):
                raise ValueError('changed files')
            check_replay(replay, m)
        except (ValueError, TypeError, OSError, KeyError) as err:
            raise ValueError(f'Existing output changed. Nothing overwritten. Select another --out: {final}') from err
        print('REUSED',final,flush=True)
        return final

    if final.exists():
        return reuse()
    stage = Path(tempfile.mkdtemp(prefix='.weapon-',dir=parent))
    try:
        record = build(stage, d)
        check_replay(replay, record)
        try:
            stage.rename(final)
        except OSError:
            if final.is_dir():
                return reuse()
            raise
        print('CREATED', final, flush=True)
        return final
    finally:
        if stage.exists():
            shutil.rmtree(stage)


def main():
    p = argparse.ArgumentParser(description=__doc__,allow_abbrev=False)
    p.add_argument('--out', type=Path, help=f'Parent folder (default: {design.GAME_DIR})')
    p.add_argument('--full', action='store_true', help='Include editable files, renders and recipe')
    p.add_argument('--model',choices=sorted(design.MODELS))
    p.add_argument('--seed',type=int,choices=[0])
    p.add_argument('--chamfer-scale',type=float,help='1.0 = approved V2.3, allowed 0.80 to 1.20')
    p.add_argument('--replay',type=Path)
    args = p.parse_args(sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [])
    if bpy.app.version[:2] != (5,3):
        raise RuntimeError('Use Blender 5.3.x')
    replay = None
    if args.replay:
        if any(x is not None for x in (args.model, args.seed, args.chamfer_scale)):
            p.error('--replay cannot override model, seed or chamfer scale')
        replay = design.load_recipe(args.replay)
        d = replay['design']
    else:
        d = design.design(args.model or 'ak47', args.seed or 0,
                          args.chamfer_scale if args.chamfer_scale is not None else 1.)
    parent = design.output_parent(args, p)
    if args.full:
        publish(parent, d, replay)
        return
    dest = parent/d['model'].upper()
    with tempfile.TemporaryDirectory(prefix='.weapon-', dir=parent) as tmp:
        stage = Path(tmp)
        record = build(stage, d, dest)
        check_replay(replay, record)
        export.publish_game(stage, dest, record['fbx'])


if __name__ == '__main__':
    main()

