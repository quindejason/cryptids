"""Pictures of a creature moving. pose.py CREATURE OUT NAME view shot shot ... ; a shot is what:value, joined by commas:
  walk:16,phase:.25   act:Swing,t:.62   pose:Loom   stun:1   kill:1.2   A dummy the size of a player stands in front with +man (and is held in a kill).
  cam=x/y/z/high/width/height frames it; eyes = what the one it has caught sees, look = the same with the head turned to its face, as in the game (FOV=82). The creature's folder has spec.py (TALL), moves.py (SPEC) and rig.py (skeleton)."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
if "--" in sys.argv and os.path.basename(sys.argv[sys.argv.index("-P") + 1] if "-P" in sys.argv else "") == "pose.py":
    sys.path[:0] = [HERE, os.path.join(HERE, "..", sys.argv[sys.argv.index("--") + 1])]
import kit, bpy, spec
from mathutils import Matrix, Vector
from motion import Body, PART, seat, lifted
from moves import SPEC
from rig import skeleton

G = spec.TALL
C = np.array([[-1, 0, 0, 0], [0, 0, 1, -G], [0, 1, 0, 0], [0, 0, 0, 1]], float)          # Blender place -> Roblox place, from the root
CI = np.linalg.inv(C)


def body():
    J = skeleton()
    r = lambda h: (C @ np.append(h, 1))[:3]
    joints = {j: r(J[a][1]) for j, (a, b) in PART.items()}
    bones = {n: (p, r(h)) for n, (p, h) in J.items() if n not in {a for a, b in PART.values()}}
    order, done = {}, {a for a, b in PART.values()}
    while len(order) < len(bones):
        for n, v in bones.items():
            if n not in order and v[0] in done:
                order[n] = v
                done.add(n)
    return Body(joints, order, G, SPEC)


def read(q):
    """walk:16,phase:.25 -> what Body.pose wants."""
    o = {}
    for kv in q.split(","):
        k, v = kv.split(":")
        o[{"walk": "speed"}.get(k, k)] = v if k in ("act", "pose") else float(v)
    return o


def put_all(rig, D):
    """Sets every bone from its parent's new place, so that no refresh is needed in between."""
    W = {}
    for b in rig.data.bones:
        W[b.name] = Matrix((CI @ D[b.name] @ C).tolist()) @ b.matrix_local
    for b in rig.pose.bones:
        rest = b.bone.matrix_local
        if b.parent:
            loc = (b.parent.bone.matrix_local.inverted() @ rest).inverted() @ W[b.parent.name].inverted() @ W[b.name]
        else:
            loc = rest.inverted() @ W[b.name]
        b.matrix_basis = loc
    bpy.context.view_layer.update()


def dummy(at=(0, -3.2, 0)):
    """A player-sized figure, 5 studs."""
    m = bpy.data.materials.new("man")
    m.diffuse_color = (.35, .45, .62, 1)
    m.use_nodes = True
    next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (.12, .17, .28, 1)
    obs = []
    for c, s in (((0, 0, 4.5), (.6, .6, .6)), ((0, 0, 3.1), (1, .5, 1)), ((-.75, 0, 3.1), (.45, .5, 1)), ((.75, 0, 3.1), (.45, .5, 1)), ((-.27, 0, 1), (.48, .5, 1)), ((.27, 0, 1), (.48, .5, 1))):
        bpy.ops.mesh.primitive_cube_add(size=2, location=Vector(at) + Vector(c))
        o = bpy.context.active_object
        o.scale = [v * (1 if i != 2 else 1) for i, v in enumerate(s)] if s[0] != 1 else (1, .5, 1)
        if s[0] != 1 and s[0] != .6:
            o.scale = (s[0], .5, 1)
        o.data.materials.append(m)
        obs.append(o)
    return obs


def held(obs, rest, t):
    """Puts the figure where the kill holds it, as Moves.hold does in the game."""
    ks = SPEC["Victim"]["keys"]
    if ks[0][0] > 0:                                                            # from where they stood, in front of it
        ks = [(0, (0, 3 - G, -SPEC["Victim"].get("from", 6)), (0, 0, 1), (0, 1, 0))] + list(ks)
    at, look, up = seat(ks, t)
    at = at + np.array([0, lifted(SPEC, t), 0])
    f = look / np.linalg.norm(look)
    r = np.cross(f, up)
    r /= np.linalg.norm(r)
    T = np.eye(4)
    T[:3, :3], T[:3, 3] = np.stack([r, np.cross(r, f), -f], 1), at
    R = np.array([[-1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, G], [0, 0, 0, 1.]])        # game studs from his root -> Blender
    F = np.array([[-1, 0, 0, 0], [0, 0, 1, -3], [0, 1, 0, 0], [0, 0, 0, 1.]])          # the figure as built -> its own studs
    held.eye = (R @ T)
    for o, m in zip(obs, rest):
        o.matrix_world = Matrix((R @ T @ F).tolist()) @ m


def fast(size, high, at, view):
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    s = sc.display.shading
    s.light, s.color_type = "STUDIO", "TEXTURE"
    s.show_cavity, s.cavity_type = True, "BOTH"
    s.show_shadows = False
    s.show_backface_culling = False
    s.background_type = "WORLD"
    if not sc.world:
        sc.world = bpy.data.worlds.new("w")
    sc.world.color = (.16, .17, .19)
    s.studiolight_intensity = 2.0 if hasattr(s, "studiolight_intensity") else 1
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.exposure = .9


def looking(E, B):
    """The caught one's head as the game turns it (Client/Eyes, lastLook): towards the creature's face, as far as a neck goes."""
    face = np.array([[-1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, G], [0, 0, 0, 1.]]) @ np.append(B.at("Head", B.p["Neck"] + np.array([0, .5, -.6])), 1)
    want = np.linalg.inv(E) @ face - np.array([0, 1.6, -.2, 1])
    want = want[:3] / np.linalg.norm(want[:3])
    off = np.arccos(np.clip(-want[2], -1, 1))
    axis = np.array([want[1], -want[0], 0])
    if np.linalg.norm(axis) < 1e-3:
        return E
    much = min(off, np.radians(42)) * np.clip((2.9 - off) / .7, 0, 1)
    T = np.eye(4)
    T[:3, :3] = np.array(Matrix.Rotation(much, 3, Vector(axis)))
    H = np.eye(4)
    H[:3, 3] = 0, 1.6, -.2
    return E @ H @ T @ np.linalg.inv(H)


def through(path, E, size, man):
    sc = bpy.context.scene
    cam = bpy.data.objects.get("Eye") or bpy.data.objects.new("Eye", bpy.data.cameras.new("Eye"))
    if cam.name not in sc.collection.objects:
        sc.collection.objects.link(cam)
    cam.data.type, cam.data.sensor_fit, cam.data.angle, cam.data.clip_start = "PERSP", "VERTICAL", np.radians(float(os.environ.get("FOV", "72"))), .05
    at, right, up, back = E @ np.array([0, 1.6, -.2, 1]), E[:3, 0], E[:3, 1], E[:3, 2]
    m = np.eye(4)
    m[:3, 0], m[:3, 1], m[:3, 2], m[:3, 3] = right, up, back, at[:3]
    if np.linalg.det(m[:3, :3]) < 0:                                           # Roblox to Blender turns the picture round once
        m[:3, 0] *= -1
    cam.matrix_world = Matrix(m.tolist())
    for o in man:
        o.hide_render = True
    sc.camera = cam
    sc.render.resolution_x, sc.render.resolution_y = size
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
    for o in man:
        o.hide_render = False
    return kit.load(path)


def main(a):
    from render import shot
    out, name, view, shots = a[1], a[2], a[3], a[4:]
    bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend")
    rig = bpy.data.objects["Rig"]
    B = body()
    fast(None, None, None, None)
    bpy.ops.mesh.primitive_plane_add(size=60)
    fl = bpy.data.materials.new("floor")
    fl.diffuse_color = (.10, .10, .11, 1)
    bpy.context.active_object.data.materials.append(fl)
    man = dummy() if "+man" in shots else []
    bpy.context.view_layer.update()
    stand = [Matrix.Translation((0, 3.2, 0)) @ o.matrix_world for o in man]
    pics = []
    size, at, high = (420, 560), (0, -.6, 5.6), 13.2
    for q in [s for s in shots if s.startswith("cam=")]:
        v = [float(x) for x in q[4:].split("/")]
        at, high, size = tuple(v[:3]), v[3], (int(v[4]), int(v[5])) if len(v) > 5 else size
    for q in shots:
        if q.startswith("+") or q.startswith("cam="):
            continue
        do = read(q)
        put_all(rig, B.pose(**do))
        if man and "kill" in do:
            held(man, stand, do["kill"])
        views = view.split("+")
        if "look" in views:                                                    # the same with the head turned to its face, as the game does it
            pics.append(through(out + "/_a_%s.png" % name, looking(held.eye, B), size, man))
            continue
        if "eyes" in views:                                                    # through the eyes of the one it has caught
            pics.append(through(out + "/_a_%s.png" % name, held.eye, size, man))
            continue
        for vv in views:
            pics.append(shot(out + "/_a_%s.png" % name, vv, at, high, size))
    rows = []
    per = int(os.environ.get("PER", "6"))
    for i in range(0, len(pics), per):
        r = pics[i:i + per]
        r += [np.zeros_like(r[0])] * (per - len(r)) if len(pics) > per else []
        rows.append(np.concatenate([p[:, :, :3] for p in r], 1))
    kit.save(out + "/act_%s.png" % name, np.concatenate(rows, 0))


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1:])
