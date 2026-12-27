"""Pictures of El Silbón moving. act.py OUT NAME view shot shot ... ; a shot is what:value, joined by commas:
  walk:16,phase:.25   act:Swing,t:.62   pose:Count   stun:1   kill:1.2   A dummy the size of a player stands in front of him with +man."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy
from mathutils import Matrix, Vector
from motion import Body, PART, ang
from moves import SPEC
from rig import skeleton

G = 6.05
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
    a = max([k for k in ks if k[0] <= t] or ks[:1], key=lambda k: k[0])
    b = next((k for k in ks if k[0] > t), a)
    w = (t - a[0]) / (b[0] - a[0]) if b[0] > a[0] else 0
    at, look, up = [np.array(a[i], float) * (1 - w) + np.array(b[i], float) * w for i in (1, 2, 3)]
    f = look / np.linalg.norm(look)
    r = np.cross(f, up)
    r /= np.linalg.norm(r)
    T = np.eye(4)
    T[:3, :3], T[:3, 3] = np.stack([r, np.cross(r, f), -f], 1), at
    G = np.array([[-1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 6.05], [0, 0, 0, 1.]])        # game studs from his root -> Blender
    F = np.array([[-1, 0, 0, 0], [0, 0, 1, -3], [0, 1, 0, 0], [0, 0, 0, 1.]])          # the figure as built -> its own studs
    for o, m in zip(obs, rest):
        o.matrix_world = Matrix((G @ T @ F).tolist()) @ m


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


HELD = SPEC["Counting"]["bones"]          # what he takes out of the sack, one after the other


def bones(kit_glb):
    """The bones for the counting: one of each for his hand, and four that stick out of the open sack."""
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=kit_glb)
    m = bpy.data.materials.new("bone")
    m.use_nodes = True
    next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (.70, .60, .42, 1)
    m.diffuse_color = (.70, .60, .42, 1)
    got = {}
    for o in set(bpy.data.objects) - before:
        if o.type != "MESH":
            o.hide_render = True
            continue
        bpy.context.view_layer.update()
        o.data.transform(o.matrix_world)
        o.parent, o.matrix_world = None, Matrix()
        o.data.materials.clear()
        o.data.materials.append(m)
        o.hide_render = True
        got[o.name.split(".")[0].replace("_Solid", "")] = o
    hand = [got[n] for n, k in HELD]
    out = []
    for n, k, at in SPEC["Counting"]["inside"]:
        o = got[n].copy()
        bpy.context.scene.collection.objects.link(o)
        out.append((o, k, np.array(at, float)))
    return hand, out


def put_bones(D, hand, out, which, open_, own=1):
    """hand: along the thumb of his left hand. out: from the middle of the sack's mouth, x across, y out of it."""
    from rig import skeleton
    x90 = np.array([[1, 0, 0, 0], [0, 0, 1, 0], [0, -1, 0, 0], [0, 0, 0, 1]], float)       # a bone as built (along x, z up) -> game axes
    c = SPEC["Counting"]
    for i, (o, (n, k)) in enumerate(zip(hand, HELD)):
        o.hide_render = i != which
        g = np.array(c["hold"], float)
        r = np.eye(4)
        r[:3, :3] = ang(*g[3:6]) @ np.array([[0, 0, 1.], [0, 1, 0], [-1, 0, 0]])           # its length goes along -z, where the thumb is
        at = np.eye(4)
        at[:3, 3] = B0.p["LeftWrist"] + g[:3]
        o.matrix_world = Matrix((CI @ D["LeftHand"] @ at @ r @ np.diag([k * own] * 3 + [1.]) @ x90).tolist())
    J = B0.bones["Open"][1]
    for o, k, v in out:
        o.hide_render = not open_
        at, r = np.eye(4), np.eye(4)
        at[:3, 3] = np.array(J) + v[:3]
        r[:3, :3] = ang(*v[3:6]) @ np.array([[0, -1., 0], [1, 0, 0], [0, 0, 1]])           # its length goes out of the mouth
        o.matrix_world = Matrix((CI @ D["Open"] @ at @ r @ np.diag([k, k, k, 1.]) @ x90).tolist())


B0 = None


def main(a):
    global B0
    from show import shot
    out, name, view, shots = a[0], a[1], a[2], a[3:]
    bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend")
    rig = bpy.data.objects["Rig"]
    B = B0 = body()
    hand, out_ = bones(os.environ.get("BONES", out + "/../bf/BoneKit.glb"))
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
        for n, on in (("Sack", B.open < .5), ("SackOpen", B.open >= .5), ("SackInside", B.open >= .5)):
            bpy.data.objects[n].hide_render = not on
        put_bones(B.D, hand, out_, int(do["count"] / SPEC["Counting"]["every"]) % 3 if "count" in do and SPEC["Counting"]["shown"][0] < do["count"] % SPEC["Counting"]["every"] < SPEC["Counting"]["shown"][1] else -1, "count" in do and B.open >= .5)
        if man and "kill" in do:
            held(man, stand, do["kill"])
        views = view.split("+")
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
