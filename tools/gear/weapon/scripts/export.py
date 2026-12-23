"""Static evaluated meshes only, with a grip pivot, linked PNG and a clean-room FBX import."""
import bpy
import materials
import preview
import validation


def portable_paths(file):
    """Blender writes absolute file metadata even with RELATIVE. Keep only the two basenames."""
    from io_scene_fbx import data_types, encode_bin, parse_fbx
    from pathlib import Path

    source, version = parse_fbx.parse(str(file))
    writers = {code: 'add_' + key.lower() for key,code in vars(data_types).items()
               if key.isupper() and type(code) is int}
    def copy(node):
        out = encode_bin.FBXElem(node.id)
        for code, value in zip(node.props_type, node.props):
            if code == data_types.STRING and value.lower().endswith((b'.png',b'.blend')):
                value = Path(value.decode('utf-8')).name.encode('utf-8')
            getattr(out, writers[code])(value)
        out.elems.extend(copy(child) for child in node.elems)
        return out
    normalized = copy(source)
    encode_bin.write(str(file), normalized, version)
    if str(file.parent).encode('utf-8') in file.read_bytes():
        raise ValueError('Absolute staging path in FBX')



def export_verified(folder, spec, root, parts, meshes, game_dest=None):
    validation.validate_pivot(root)
    stats, samples = validation.audit(meshes, spec)
    surfaces = materials.inspect(parts, folder/'palette.png')
    bpy.ops.object.select_all(action='DESELECT')
    root.select_set(True)
    bpy.context.view_layer.objects.active = root
    # These temporary objects exist only until scene reset.
    for obj in parts:
        name = obj.name
        obj.name = 'Editable_' + name
        me, transform = meshes[name]
        static = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(static)
        static.parent = root
        static.matrix_world = transform
        static.select_set(True)
    bpy.context.view_layer.update()
    file = folder/(game_dest.name + '.fbx' if game_dest else 'weapon.fbx')
    bpy.ops.export_scene.fbx(filepath=str(file), use_selection=True, object_types={'EMPTY', 'MESH'},
        use_mesh_modifiers=True, mesh_smooth_type='FACE', use_triangles=True, add_leaf_bones=False,
        axis_forward='-Z', axis_up='Y', apply_scale_options='FBX_SCALE_UNITS', apply_unit_scale=True,
        bake_anim=False, path_mode='RELATIVE', use_custom_props=False)
    portable_paths(file)
    result, signature = verify_file(file, spec, stats, samples, surfaces)
    if game_dest is not None and game_dest.exists():
        existing = game_dest/file.name
        atlas = game_dest/'palette.png'
        if (game_dest.is_symlink() or not existing.is_file() or not atlas.is_file()
                or atlas.read_bytes() != (folder/'palette.png').read_bytes()):
            raise FileExistsError(f'Different or incomplete game files at {game_dest}. Nothing overwritten.')
        try:
            _, prior = verify_file(existing, spec, stats, samples, surfaces)
        except (ValueError, RuntimeError, KeyError, OSError) as error:
            raise FileExistsError(f'Existing model differs or failed verification at {game_dest}. Nothing overwritten.') from error
        if prior != signature:
            raise FileExistsError(f'Different model at {game_dest}. Nothing overwritten.')
        result['reused'] = True
    return stats, result


def verify_file(file, spec, stats, samples, surfaces):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(file), use_image_search=False)
    bpy.context.view_layer.update()
    scene = bpy.context.scene
    anchor = scene.objects[spec['root']]
    validation.validate_pivot(anchor)
    imported = [o for o in scene.objects if o.type=='MESH']
    if anchor.type!='EMPTY' or len(scene.objects)!=len(imported)+1 or bpy.data.actions:
        raise ValueError('Extra objects or animation in FBX')
    if any(o.parent != anchor or o.data.shape_keys or any(len(p.vertices)!=3 for p in o.data.polygons)
           for o in imported):
        raise ValueError('FBX hierarchy, shape keys or triangles failed')
    checked = materials.inspect(imported, file.parent/'palette.png', imported=True)
    if set(surfaces['materials']) != set(checked['materials']):
        raise ValueError('FBX material names changed')
    after, converted = validation.audit({o.name:(o.data, o.matrix_world.copy()) for o in imported}, spec)
    result = validation.compare(stats, after, samples, converted)
    result.update(pivot=anchor.name, axis_forward='-Z', axis_up='Y', texture=checked['palette'],
                  material_names=sorted(checked['materials']), studio_objects=0, static=True)
    return result, (after, checked)


def publish_game(stage, dest, fbx):
    """Publish the model, atlas and one matching render together."""
    model = dest.name + '.fbx'
    if fbx.get('reused'):
        preview.add_missing(dest/model)
        print('REUSED', dest, flush=True)
        return
    package = stage/'game'
    package.mkdir()
    preview.render(stage/model, stage).rename(package/(dest.name + '.png'))
    for name in (model, 'palette.png'):
        (stage/name).rename(package/name)
    package.rename(dest)
    print('CREATED', dest, flush=True)

