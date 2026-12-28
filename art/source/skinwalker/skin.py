"""The skin of somebody he has been: empty, torn open down the front, as he jumps out of it. A real sheet of cloth in the shape of a survivor (Game/Avatars: everybody is the same
size), thrown back and dropped by Blender's cloth. skin.py -- OUT sim    then skin_bones.py -- OUT. OUT/skin/sim.npz: every frame, and which region each point belongs to.
Places as in Blender: 1 = a stud, z up, front = -y."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import bpy, bmesh, kit
from mathutils import Matrix, Vector
out = sys.argv[sys.argv.index("--") + 1]
os.makedirs(out + "/skin", exist_ok=True)
FPS, LONG, G = 60, 100, 3.36                                   # height of the root over the ground
R = np.radians
kit.fresh()
rng = np.random.default_rng(4)


def box(size, at, turn=(0, 0, 0), pivot=None, bevel=.22):
    """One limb. pivot: the joint it turns round."""
    bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.active_object
    m = Matrix.Translation(Vector(at)) @ Matrix.Diagonal((*size, 1))
    if pivot is not None:
        T = Matrix.Translation(Vector(pivot))
        m = T @ Matrix.Rotation(R(turn[0]), 4, "X") @ Matrix.Rotation(R(turn[1]), 4, "Y") @ Matrix.Rotation(R(turn[2]), 4, "Z") @ T.inverted() @ m
    o.data.transform(m)
    kit.apply(o, "BEVEL", width=bevel, segments=3)
    return o


# the moment it tears: chest out, arms thrown wide, head back
P = []
P.append(box((1.95, .86, 2.02), (0, 0, G - .10)))
P.append(box((1.12, 1.12, 1.14), (0, .10, G + 1.60), (-16, 0, 0), (0, 0, G + 1.0), .34))
P.append(box((.55, .55, .5), (0, .03, G + 1.0), bevel=.1))
for s in (-1, 1):
    P.append(box((.92, .82, 2.62), (s * 1.50, 0, G - .27), (12, -s * 52, 0), (s * 1.10, 0, G + .62), .26))
    P.append(box((.92, .84, 2.35), (s * .52, 0, G - 2.12), (0, -s * 7, 0), (s * .5, 0, G - 1.0), .22))
o = kit.join("Skin", P)
kit.apply(o, "REMESH", mode="VOXEL", voxel_size=.115)
kit.apply(o, "SMOOTH", factor=.5, iterations=6)
kit.apply(o, "REMESH", mode="VOXEL", voxel_size=.112)
kit.apply(o, "SMOOTH", factor=.5, iterations=2)
p = kit.coords(o)

# regions, by where a point is on the body before it falls: 0 head and neck, 1 shirt, 2 arms and hands, 3 trousers, 4 shoes
reg = np.where(p[:, 2] < .62, 4, np.where(p[:, 2] < G - 1.02, 3, 1))
reg[(p[:, 2] > G + 1.02) & (np.abs(p[:, 0]) < .78)] = 0
for s in (-1, 1):
    d = np.array([s * np.sin(R(52)), 0, -np.cos(R(52))]); q = p - np.array([s * 1.10, 0, G + .62])
    t = q @ d; far = np.linalg.norm(q - t[:, None] * d, axis=1)
    arm = (np.sign(p[:, 0]) == s) & (np.abs(p[:, 0]) > 1.02) & (t > 0) & (far < .95) & (p[:, 2] > G - 1.7)
    reg[arm] = np.where(t[arm] > 1.12, 2, 1)

# holes: two eyes, a mouth, and the tear from under the chin down to between the legs, ragged
bm = bmesh.new(); bm.from_mesh(o.data)
face_at = Matrix.Translation((0, 0, G + 1.0)) @ Matrix.Rotation(R(-16), 4, "X") @ Matrix.Translation((0, 0, -(G + 1.0)))
inv = face_at.inverted()
dead = []
for f in bm.faces:
    c = f.calc_center_median(); h = inv @ c
    front = c.y < 0
    eye = h.y < -.2 and any(((h.x - s * .235) / .135) ** 2 + ((h.z - (G + 1.72)) / .17) ** 2 < 1 for s in (-1, 1))
    mouth = h.y < -.2 and (h.x / .24) ** 2 + ((h.z - (G + 1.33)) / .11) ** 2 < 1
    z = c.z
    wide = .10 + .10 * np.sin(z * 5.3) ** 2 + .05 * np.sin(z * 17)
    wide *= np.clip((z - (G - 1.05)) / .5, .25, 1) * np.clip((G + 1.12 - z) / .35, .2, 1) + .15
    tear = front and G - 1.12 < z < G + 1.12 and abs(c.x + .07 * np.sin(z * 4.1)) < wide
    if eye or mouth or tear:
        dead.append(f)
lay = bm.verts.layers.int.new("reg")
bm.verts.ensure_lookup_table()
for v in bm.verts:
    v[lay] = int(reg[v.index])
bmesh.ops.delete(bm, geom=dead, context="FACES")
bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
for _ in range(7):                                             # the edges run smoothly, only the tear stays a little ragged
    ends = {v: [e.other_vert(v).co for e in v.link_edges if e.is_boundary] for v in bm.verts if v.is_boundary}
    new = {v: v.co.lerp(sum(n, Vector()) / len(n), .45) for v, n in ends.items() if n}
    for v, c in new.items():
        v.co = c
bm.to_mesh(o.data); bm.free()
reg = np.array([d.value for d in o.data.attributes["reg"].data])
p0 = kit.coords(o).copy()
print("points", len(p0), "faces", len(o.data.polygons))

# it is thrown back by the leap: a strong wind from the front for a moment, strongest at the chest, then only its own weight
sc = bpy.context.scene
sc.render.fps = FPS; sc.frame_start, sc.frame_end = 1, LONG
sc.gravity = (0, 0, -34)
bpy.ops.mesh.primitive_plane_add(size=40); floor = bpy.context.active_object
floor.modifiers.new("c", "COLLISION"); floor.collision.thickness_outer = .035; floor.collision.cloth_friction = 22; floor.collision.damping = .9
for fr, y, z in ((1, 62, -8), (6, 50, -12), (13, 16, -26), (22, 0, -34)):   # the push of his feet: the shoes hold on to the ground, the rest goes over backwards
    sc.gravity = (0, y, z); sc.keyframe_insert("gravity", frame=fr)
bpy.ops.object.effector_add(type="TURBULENCE", location=(0, 0, 2)); t = bpy.context.active_object
t.field.strength, t.field.size, t.field.noise = 5, .8, 1
m = o.modifiers.new("cloth", "CLOTH"); c = m.settings
c.quality, c.mass, c.air_damping = 12, .25, .6
c.tension_stiffness = c.compression_stiffness = 14; c.shear_stiffness = 6; c.bending_stiffness = .12
c.tension_damping = c.compression_damping = 4; c.bending_damping = .4
k = m.collision_settings
k.collision_quality, k.distance_min = 4, .03; k.use_self_collision, k.self_distance_min = True, .035
g = o.vertex_groups.new(name="Soles"); g.add([int(i) for i in np.nonzero(p0[:, 2] < .30)[0]], 1, "REPLACE"); c.vertex_group_mass = "Soles"   # his shoes stay where he stood
m.point_cache.frame_start, m.point_cache.frame_end = 1, LONG
F = []
for fr in range(1, LONG + 1):
    sc.frame_set(fr)
    e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    a = np.empty(len(e.vertices) * 3, np.float32); e.vertices.foreach_get("co", a); F.append(a.reshape(-1, 3).copy())
F = np.array(F)
quads = [tuple(f.vertices) for f in o.data.polygons]
tri = np.array([t for q in quads for t in ([q[:3]] if len(q) == 3 else [(q[0], q[1], q[2]), (q[0], q[2], q[3])])])
np.savez_compressed(out + "/skin/sim.npz", F=F, tri=tri, reg=reg)
for i in (0, 10, 20, 35, 60, LONG - 1):
    print(i, "low %.2f high %.2f  y %.2f..%.2f  x %.2f..%.2f" % (F[i][:, 2].min(), F[i][:, 2].max(), F[i][:, 1].min(), F[i][:, 1].max(), F[i][:, 0].min(), F[i][:, 0].max()))
