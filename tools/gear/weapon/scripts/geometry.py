"""Drive the approved planar cuts, leave protected shapes and secondary bevels alone."""
import bpy


def set_chamfer(root, parts, spec, scale):
    controlled = {spec['prefix'] + n + '_LOD0' for names in spec['controls'].values() for n in names}
    actual = {o.name for o in parts if o.data.shape_keys}
    if actual != controlled or any(o.modifiers for o in parts):
        raise ValueError('Unexpected chamfer targets or live modifiers')
    root['chamfer_scale'] = scale
    root.update_tag()
    bpy.context.view_layer.update()
    a, b = spec['base_ratio'], spec['target_ratio']
    weight = (scale*b-a)/(b-a)
    for obj in parts:
        if obj.name in controlled:
            k = obj.data.shape_keys
            if len(k.key_blocks) != 2 or abs(k.key_blocks[1].value - weight) > 2e-6:
                raise ValueError('Unresolved shape key ' + obj.name)
    return dict(weight=round(weight, 8), targets=len(actual), prototype_scale=round(scale*b, 9))


def baked(parts):
    """Get independent evaluated data for static FBX. The editable objects are never applied."""
    dg = bpy.context.evaluated_depsgraph_get()
    result = {}
    for obj in parts:
        evaluated = obj.evaluated_get(dg)
        mesh = bpy.data.meshes.new_from_object(evaluated, preserve_all_data_layers=True, depsgraph=dg)
        result[obj.name] = (mesh, evaluated.matrix_world.copy())
    return result

