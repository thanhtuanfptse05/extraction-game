"""Verify actual shader connections and the single shared sRGB paint atlas."""
import hashlib


def inspect(parts, atlas, imported=False):
    shaders, textures = {}, {}
    for obj in parts:
        if len(obj.material_slots) != 1:
            raise ValueError('Expected one surface per part: '+obj.name)
        mat = obj.active_material
        if mat.name in shaders:
            continue
        bsdf = next(n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
        src = bsdf.inputs['Base Color'].links[0].from_node
        if src.type != 'TEX_IMAGE':
            raise ValueError('Direct image input required: '+mat.name)
        image = src.image
        if tuple(image.size) != (2048, 2048) or image.colorspace_settings.name != 'sRGB':
            raise ValueError('Wrong resolution or color space')
        if image.packed_file:
            data = image.packed_file.data
        elif imported:
            import bpy
            from pathlib import Path
            loaded = Path(bpy.path.abspath(image.filepath)).resolve()
            if loaded != atlas.resolve():
                raise ValueError('FBX resolved texture outside the export')
            data = loaded.read_bytes()
        else:
            raise ValueError('Pack the atlas in the editable .blend')
        if data != atlas.read_bytes():
            raise ValueError('Texture differs from palette.png')
        textures[image.name] = image
        shaders[mat.name] = {key:round(float(bsdf.inputs[key].default_value), 6)
                             for key in ('Roughness', 'Metallic', 'Specular IOR Level')}
    if len(shaders) != 2 or len(textures) != 1:
        raise ValueError('Expected two finishes sharing one paint atlas')
    image = next(iter(textures.values()))
    if not imported:
        image.filepath_raw = '//palette.png'
        for entry in image.packed_files:
            entry.filepath = '//palette.png'
    return dict(materials=shaders, palette={'file':'palette.png', 'size':list(image.size),
                'space':image.colorspace_settings.name, 'packed':bool(image.packed_file),
                'sha256':hashlib.sha256(data).hexdigest()})

