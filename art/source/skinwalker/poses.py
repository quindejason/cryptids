"""Puts the rigged Skinwalker into a pose and takes its picture. poses.py -- OUT what   (crawl | night | sheet | wire)"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, body, spec
from mathutils import Matrix, Vector
from sculpt import V, rot
from render import light, shot


class Puppet:
    def __init__(self):
        self.rig = bpy.data.objects["Rig"]
        self.R = {}

    def turn(self, name, R, at=None):
        """Turns a bone to R, counted from how it rests, in the world. Its joint stays on its parent."""
        b = self.rig.pose.bones[name]
        bpy.context.view_layer.update()
        p = b.head.copy() if at is None else Vector(at)
        self.R[name] = np.asarray(R)
        b.matrix = Matrix.Translation(p) @ Matrix(np.asarray(R).tolist()).to_4x4() @ b.bone.matrix_local.to_3x3().to_4x4()
        bpy.context.view_layer.update()

    def limb(self, upper, lower, goal, pole):
        """Two bones that reach for a place, with the bend towards pole."""
        B = self.rig.pose.bones
        bpy.context.view_layer.update()
        a = np.array(B[upper].head)
        g, pole = np.asarray(goal, float), np.asarray(pole, float)
        r0, r1 = [np.array(B[n].bone.tail_local - B[n].bone.head_local) for n in (upper, lower)]
        l0, l1 = np.linalg.norm(r0), np.linalg.norm(r1)
        d = g - a
        L = min(np.linalg.norm(d), (l0 + l1) * .995)
        d /= np.linalg.norm(d)
        x = (l0 ** 2 - l1 ** 2 + L ** 2) / (2 * L)
        h = np.sqrt(max(l0 ** 2 - x ** 2, 0))
        q = pole - a
        q -= d * q.dot(d)
        q /= np.linalg.norm(q)
        mid = a + d * x + q * h

        def frame(v, side):
            v = v / np.linalg.norm(v)
            s = side - v * side.dot(v)
            s /= np.linalg.norm(s)
            return np.stack([v, s, np.cross(v, s)], 1)
        bend = r0 / l0 - r1 / l1                                                    # which way this limb bends as it rests
        if np.linalg.norm(bend - r0 / l0 * bend.dot(r0 / l0)) < .02:
            bend = V(0, 1, 0)
        self.turn(upper, frame(mid - a, q) @ frame(r0, bend).T)
        self.turn(lower, frame(a + d * L - mid, q) @ frame(r1, bend).T)


def crawl(p):
    """The trail camera picture: it has just stopped and looks at you."""
    p.turn("LowerTorso", rot(x=66, z=5), (.05, 2.35, 2.72))
    p.turn("Spine", rot(x=80, z=3))
    p.turn("UpperTorso", rot(x=88, y=0, z=-3))
    p.turn("Neck1", rot(x=60))
    p.turn("Head", rot(x=3, y=-4, z=-2))
    p.turn("Jaw", rot(x=9) @ rot(x=3, y=-4, z=-2))
    c = p.R["UpperTorso"]
    p.turn("LeftClavicle", rot(y=-20) @ c)
    p.turn("RightClavicle", rot(y=22) @ c)
    p.limb("RightUpperArm", "RightLowerArm", (-1.50, -.35, .50), (-2.0, 1.9, 2.4))
    p.limb("LeftUpperArm", "LeftLowerArm", (3.55, -1.15, .50), (3.2, 1.2, 4.2))
    hands = {"Right": rot(z=8) @ rot(x=-72), "Left": rot(z=38) @ rot(x=-72)}
    for s, R in hands.items():
        p.turn(s + "Hand", R)
        k = 1 if s == "Left" else -1
        for n, splay in (("Thumb", -34), ("Index", -13), ("Middle", -2), ("Ring", 9), ("Pinky", 20)):
            f = R @ rot(y=-splay * k)
            for i, bend in enumerate((-4, 20, 30) if n != "Thumb" else (-14, 8, 14)):
                p.turn("%sHand%s%d" % (s, n, i + 1), f @ rot(x=-bend + 14))
    p.limb("RightUpperLeg", "RightLowerLeg", (-.98, 2.95, .74), (-1.7, -1.5, 1.6))
    p.limb("LeftUpperLeg", "LeftLowerLeg", (.95, 3.55, .74), (1.6, -1.0, 1.6))
    for s, z in (("Left", 14), ("Right", -16)):
        p.turn(s + "Foot", rot(z=z) @ rot(x=32))
        p.turn(s + "ToeBase", rot(z=z) @ rot(x=-4))


def stage():
    """Hard light from above and cold light from behind, as on the other monsters' pictures."""
    light("studio", 5, 26)
    for o in [o for o in bpy.data.objects if o.type == "LIGHT"]:
        bpy.data.objects.remove(o)
    next(n for n in bpy.context.scene.world.node_tree.nodes if n.type == "BACKGROUND").inputs[0].default_value = (.035, .037, .042, 1)
    for at, size, power, c in (((-6, -8, 14), 2.0, 1500, (1, .95, .88)), ((8, -5, 6), 5, 200, (.75, .85, 1)), ((5, 9, 12), 2.5, 1300, (.72, .84, 1)), ((-9, 6, 8), 2.5, 600, (.8, .88, 1))):
        l = bpy.data.lights.new("l", "AREA")
        l.size, l.energy, l.color = size, power, c
        o = bpy.data.objects.new("l", l)
        o.location = at
        o.rotation_euler = (Vector((0, 0, 5)) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
        bpy.context.scene.collection.objects.link(o)


def scene_night():
    """Its own infrared flash, from right beside the lens: that is what makes the eyes blaze."""
    sc = bpy.context.scene
    light("night", 2, 48)
    for o in [o for o in bpy.data.objects if o.type == "LIGHT"]:
        bpy.data.objects.remove(o)
    l = bpy.data.lights.new("flash", "SPOT")
    l.energy, l.spot_size, l.shadow_soft_size, l.spot_blend = 5200, 1.1, .12, .9
    o = bpy.data.objects.new("flash", l)
    o.location = (.2, -13.0, 4.0)
    o.rotation_euler = (Vector((.3, 0, 2)) - o.location).to_track_quat("-Z", "Y").to_euler()
    sc.collection.objects.link(o)
    g = np.random.default_rng(2)
    m = bpy.data.materials.new("ground"); m.use_nodes = True
    T = m.node_tree
    b = next(n for n in T.nodes if n.type == "BSDF_PRINCIPLED")
    n, r = T.nodes.new("ShaderNodeTexNoise"), T.nodes.new("ShaderNodeValToRGB")
    n.inputs["Scale"].default_value, n.inputs["Detail"].default_value = 9, 12
    r.color_ramp.elements[0].color, r.color_ramp.elements[1].color = (.004, .004, .004, 1), (.10, .10, .10, 1)
    r.color_ramp.elements[0].position, r.color_ramp.elements[1].position = .35, .75
    T.links.new(n.outputs[0], r.inputs[0]); T.links.new(r.outputs[0], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = .95
    bpy.ops.mesh.primitive_grid_add(x_subdivisions=220, y_subdivisions=220, size=60, location=(0, 14, 0))
    f = bpy.context.active_object
    p = kit.coords(f)
    from sculpt import fbm
    p[:, 2] = -.06 + .10 * fbm(p[:, 0] * .7, p[:, 1] * .7, 0 * p[:, 0], 5, 5) + .05 * g.random(len(p)) + .5 * np.clip((p[:, 1] - 0) / 30, 0, 1)
    kit.set_coords(f, p)
    f.data.materials.append(m)
    for i in range(46):
        x, y = g.uniform(-14, 14), g.uniform(6, 30)
        rr = g.uniform(.10, .34)
        bpy.ops.mesh.primitive_cylinder_add(radius=rr, depth=26, location=(x, y, 12), rotation=(g.normal(0, .03), g.normal(0, .03), 0))
        bpy.context.active_object.data.materials.append(m)
    for i in range(170):
        x, y = g.uniform(-7, 7), g.uniform(-6, 9)
        if abs(x) < 1.5 and y > -1:
            continue
        L = g.uniform(.2, .8)
        bpy.ops.mesh.primitive_cylinder_add(vertices=4, radius=.008 + .010 * g.random(), depth=L, location=(x, y, .05 + L * .2), rotation=(g.uniform(.6, 1.5), 0, g.uniform(0, 6.3)))
        bpy.context.active_object.data.materials.append(m)
    e = bpy.data.materials.new("shine"); e.use_nodes = True                         # what a trail camera makes of an animal's eye
    b = next(n for n in e.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Emission Color"].default_value, b.inputs["Emission Strength"].default_value = (1, 1, 1, 1), 2.2
    q = bpy.data.objects["Eyes"]
    q.data.materials.clear(); q.data.materials.append(e)


def main(out, what):
    bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend")
    p = Puppet()
    F = lambda n: out + "/_p_%s.png" % n
    if what == "crawl":
        crawl(p)
        stage()
        row = [shot(F(i), v, at, h, (640, 560)) for i, (v, at, h) in enumerate(((("front"), (.9, 0, 2.2), 6.2), ("three2", (.6, 1, 2.1), 6.8), ("left", (0, 1.2, 2.1), 6.6)))]
        kit.save(out + "/crawl.png", np.concatenate(row, 1)[..., :3])
        pts = lambda n: [o for o in (n,)]
        dg = bpy.context.evaluated_depsgraph_get()
        e = bpy.data.objects["Body"].evaluated_get(dg).to_mesh()
        a = np.empty(len(e.vertices) * 3, np.float32); e.vertices.foreach_get("co", a); a = a.reshape(-1, 3)
        print("lowest", a[:, 2].min().round(2), "highest", a[:, 2].max().round(2), "wide", a[:, 0].min().round(2), a[:, 0].max().round(2))
    elif what == "night":
        crawl(p)
        scene_night()
        a = shot(out + "/night.png", (.03, -1, .10), (.85, 0, 2.35), 9.6, (900, 1080), lens=42)
        g = np.random.default_rng(1)
        k = a[..., :3].mean(2)
        k = np.clip(k * 1.12, 0, 1) ** 1.12 + g.normal(0, .016, k.shape)
        kit.save(out + "/night.png", np.repeat(np.clip(k, 0, 1)[..., None], 3, 2))
    elif what == "sheet":
        stage()
        H = tuple(body.HEAD + (0, 0, -.03))
        S = (560, 860)
        top = [shot(F("s%d" % i), v, (0, -.1, 4.7), 10, S) for i, v in enumerate(("front", "left", "back", "three2"))]
        face = shot(F("face"), (.22, -1, .02), H, 1.62, S)
        crawl(p)
        low = [shot(F("c%d" % i), v, at, h, S) for i, (v, at, h) in enumerate((("three2", (.6, .8, 2.1), 7.4 * 860 / 560), ("front", (1.2, 0, 2.0), 8.0 * 860 / 560)))]
        ink = bpy.data.materials.new("ink"); ink.use_nodes = True
        next(n for n in ink.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (.01, .01, .012, 1)
        clay = bpy.data.materials.new("clay"); clay.use_nodes = True
        next(n for n in clay.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (.55, .55, .57, 1)
        for n in spec.PARTS:
            o = bpy.data.objects[n]
            w = kit.copy(o, n + "Wire")
            for q, m in ((o, clay), (w, ink)):
                q.data.materials.clear(); q.data.materials.append(m)
            k = w.modifiers.new("w", "WIREFRAME"); k.thickness, k.use_replace, k.use_even_offset = .009, True, False
        for b in p.rig.pose.bones:
            b.matrix_basis = Matrix()
        wire = shot(F("wire"), "three2", (0, -.1, 4.7), 10, S)
        kit.save(out + "/sheet.png", np.concatenate([np.concatenate(top, 1), np.concatenate([face] + low + [wire], 1)], 0)[..., :3])
    elif what == "glb":
        for n in list(p.rig.pose.bones):
            for c in list(n.constraints):
                n.constraints.remove(c)
        bpy.ops.object.select_all(action="DESELECT")
        for n in spec.PARTS + ["Rig"]:
            bpy.data.objects[n].select_set(True)
        bpy.ops.export_scene.gltf(filepath=out + "/Skinwalker.glb", export_format="GLB", use_selection=True, export_yup=True, export_skins=True, export_def_bones=True, export_animations=False, export_image_format="AUTO")
        print("file %.1f MB" % (os.path.getsize(out + "/Skinwalker.glb") / 1e6))


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    main(a[0], a[1])
