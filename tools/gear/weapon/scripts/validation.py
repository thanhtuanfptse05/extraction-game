"""Validate the evaluated surfaces, then compare the FBX round trip in world coordinates."""
import bmesh
import numpy as np
from mathutils.bvhtree import BVHTree
from design import digest


def validate_pivot(root):
    if not np.allclose(np.array(root.matrix_world), np.eye(4), atol=2e-6, rtol=0):
        raise ValueError('Grip must be at the world origin with +Y forward and +Z up')


def mesh_data(name, me, world):
    me.calc_loop_triangles()
    bm = bmesh.new()
    try:
        bm.from_mesh(me)
        bm.normal_update()
        if (not bm.faces or bm.calc_volume(signed=True) <= 0 or
                any(not e.is_manifold or not e.is_contiguous for e in bm.edges) or
                any(not v.link_faces for v in bm.verts) or
                bmesh.ops.find_doubles(bm, verts=list(bm.verts), dist=1e-7)['targetmap']):
            raise ValueError('Open, inverted, loose or duplicate geometry: '+name)
    finally:
        bm.free()
    coords = np.array([tuple(world @ v.co) for v in me.vertices])
    if not np.isfinite(coords).all() or not me.uv_layers.active:
        raise ValueError('Invalid position or missing UV: '+name)
    uvs = np.array([tuple(x.uv) for x in me.uv_layers.active.data])
    if not np.isfinite(uvs).all() or uvs.min() < -1e-6 or uvs.max() > 1.000001:
        raise ValueError('Invalid UV range: '+name)
    for t in me.loop_triangles:
        a,b,c = uvs[list(t.loops)]
        p,q = b-a,c-a
        if t.area <= 1e-13 or abs(p[0]*q[1]-p[1]*q[0]) < 1e-13:
            raise ValueError('Degenerate triangle or UV: '+name)
    faces = [tuple(p.vertices) for p in me.polygons]
    bvh = BVHTree.FromPolygons(coords.tolist(), faces)
    if any(i<j and set(faces[i]).isdisjoint(faces[j]) for i,j in bvh.overlap(bvh)):
        raise ValueError('Self intersection: '+name)
    # A vertex can occur on both sides of a seam. Keep all distinct UVs.
    pairs = sorted(set((loop.vertex_index, *uv) for loop,uv in zip(me.loops, uvs)))
    info = dict(vertices=len(coords), triangles=len(me.loop_triangles), material=me.materials[0].name,
                origin=list(world.translation))
    data = dict(world_positions=coords.tolist(), faces=faces, uv=uvs.tolist(),
                smooth=[f.use_smooth for f in me.polygons], material=info['material'])
    return info, data, bvh, (coords, np.array(pairs))


def audit(meshes, spec):
    parts, full, trees, samples = {}, {}, {}, {}
    for name,(mesh,mat) in sorted(meshes.items()):
        parts[name], full[name], trees[name], samples[name] = mesh_data(name,mesh,mat)
    total = sum(p['vertices'] for p in parts.values())
    tris = sum(p['triangles'] for p in parts.values())
    if [len(parts), total, tris] != spec['counts']:
        raise ValueError('Unexpected mesh, vertex or triangle count')
    linked = {next(iter(trees))}
    while True:
        new = {n for n in trees if n not in linked and any(trees[n].overlap(trees[k]) for k in linked)}
        if not new:
            break
        linked.update(new)
    if len(linked) != len(trees):
        raise ValueError('Detached components: '+str(set(trees)-linked))
    points = np.vstack([p[0] for p in samples.values()])
    bounds = np.ptp(points, axis=0)/.28
    if not np.allclose(bounds, spec['size_studs'], atol=.003, rtol=0):
        raise ValueError('Scale or orientation differs from the R6 reference')
    info = dict(meshes=len(parts), vertices=total, triangles=tris, dimensions_studs=bounds.round(6).tolist(),
                components=parts, geometry_sha256=digest(full), passed=True)
    return info, samples


def compare(before, after, a, b):
    if a.keys() != b.keys():
        raise ValueError('FBX part names changed')
    position = uv = pivot = 0.
    for name in a:
        src,dst = before['components'][name],after['components'][name]
        for attr in ('vertices','triangles','material'):
            if src[attr] != dst[attr]:
                raise ValueError('Changed '+attr+' on '+name)
        pivot = max(pivot,float(np.max(np.abs(np.subtract(src['origin'],dst['origin'])))))
        for u,v in zip(a[name],b[name]):
            if u.shape != v.shape:
                raise ValueError('FBX vertex or UV count changed: '+name)
        position = max(position, float(np.max(np.abs(a[name][0]-b[name][0]))))
        uv = max(uv, float(np.max(np.abs(a[name][1]-b[name][1]))))
    if max(position, uv, pivot) > 2e-6:
        raise ValueError(f'FBX drift: positions {position}, UV {uv}, origins {pivot}')
    return dict(max_position_error_m=position, max_uv_error=uv, max_origin_error_m=pivot,
                meshes=after['meshes'], vertices=after['vertices'], triangles=after['triangles'],
                dimensions_studs=after['dimensions_studs'], checks_passed=True)

