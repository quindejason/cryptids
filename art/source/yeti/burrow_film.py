# burrow_film.py : the mound as it moves, rendered as a survivor sees it, without Studio.   b.sh yeti/burrow_film.py SHOT [every nth frame] [from s] [to s]
# The motion is the same as in Client/Burrow, number for number. Change it here, look at it, then change it there.
# How it works: nothing slides. The crust lies there in blocks, each on its own spot of the map. The bulge over his back goes THROUGH them: they crack apart in front of him,
# are lifted and leaned off its sides, and fall back behind him as rubble, with their own weight.
import sys, os, math, time
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import numpy as np

CELL = 2.35                       # studs from one block to the next
SOFT = 3.5                        # and from one heap of loose snow to the next. They lie under the blocks and hold them together
FRONT, WIDE, BACK = 5.4, 4.3, 3.4  # the bulge: so far ahead of him, to each side, and as high behind him
HIGH = 2.7                        # and so high
LOOSE = 1.38                      # so many times as far out the crust has already cracked
GRAVITY = 62
LEANS = .86                       # a block leans as much as the bulge under it is steep, nearly
THROWN = 9                        # studs a second: no block leaves the bulge faster than so
LIES, SINK = 6.0, 2.6
SWELL = 0.35                      # seconds before he bursts out: it swells
NAMES = ("BlockA", "BlockB", "BlockC", "BlockD", "BlockE")
SIZES = {"BlockA": 1, "BlockB": 1, "BlockC": 1.05, "BlockD": .95, "BlockE": 1.15}


def smooth(x):
    x = min(max(x, 0.0), 1.0)
    return x * x * (3 - 2 * x)


def bulge(u, w, swell=0.0, grow=1.0):
    """How high the snow stands there: u ahead of him, w to his right. The second number: how much of it is only cracks."""
    k = 1 + .22 * swell
    wide = WIDE * k * (1 if u > 0 else 1 - .22 * smooth(-u / 8))
    if u > 0:
        r = math.hypot(u / (FRONT * k), w / wide)
        fall = 1
    else:
        r = abs(w) / wide
        fall = 1 - smooth((-u - BACK * .3) / (BACK * 1.5))
    h = HIGH * grow * (1 + .75 * swell) * max(0, 1 - r * r) ** .85 * fall
    return h, max(0, min(1, (LOOSE - r) / (LOOSE - 1))) * fall


class Block:
    pass


class Mound:
    def __init__(self, ground, free=lambda at, frm: True, seed=3):
        self.ground, self.free, self.rng = ground, free, np.random.default_rng(seed)
        self.cells, self.list, self.fly, self.t = {}, [], [], 0.0
        self.sprays = []           # (born, at, v, size, life, seed)
        self.clod = 0.0
        self.mist = 0.0

    def cell(self, soft, i, j, head):
        rng = np.random.default_rng((i * 73856093 ^ j * 19349663 ^ soft * 83492791) & 0x7fffffff)
        b = Block()
        b.soft, size = soft, SOFT if soft else CELL
        x, y = (i + .5 * (j % 2) + rng.uniform(-.24, .24)) * size, (j + rng.uniform(-.24, .24)) * size * .92
        b.at = np.array([x, y])
        if not self.free(b.at, head):
            return None
        b.name = NAMES[int(rng.integers(5))]
        b.yaw, b.s = rng.uniform(0, 6.283), SIZES[b.name] * rng.uniform(.88, 1.14)
        b.k = rng.uniform(.80, 1.16)                 # some are thicker than others
        b.lean = np.clip(rng.normal(0, 1, 2), -1.8, 1.8)     # which way it tips by itself
        if soft:
            b.name, b.s, b.k, b.lean = "DriftA" if rng.random() < .5 else "DriftB", rng.uniform(.9, 1.12), rng.uniform(.80, .96), b.lean * .2
        b.g, b.n = self.ground(x, y)
        b.y, b.v, b.top = -.95 if soft else -.28, 0.0, 0.0
        b.tip = np.zeros(2)                          # how far it leans, as the slope of its top
        b.off = np.zeros(2)
        b.age, b.done, b.rest = 0.0, None, None
        b.thrown = None
        return b

    def step(self, dt, head, way, speed, swell=0.0, live=True, grow=1.0):
        self.t += dt
        right = np.array([way[1], -way[0]])
        if live:
            reach = max(FRONT, WIDE) * LOOSE * 1.25
            for soft, size in ((0, CELL), (1, SOFT)):
                n = int(reach / size) + 2
                ci, cj = int(math.floor(head[0] / size)), int(math.floor(head[1] / (size * .92)))
                for j in range(cj - n, cj + n + 1):
                    for i in range(ci - n, ci + n + 1):
                        if (soft, i, j) not in self.cells:
                            d = np.array([(i + .5 * (j % 2)) * size, j * size * .92]) - head
                            if bulge(float(d @ way), float(d @ right), swell)[1 - soft] > 0:
                                b = self.cell(soft, i, j, head)
                                self.cells[(soft, i, j)] = b
                                if b:
                                    b.key = (soft, i, j)
                                    self.list.append(b)
        for b in list(self.list):
            want, crack = 0.0, 0.0
            if live:
                d = b.at + b.off - head
                u, w = float(d @ way), float(d @ right)
                want, crack = bulge(u, w, swell, grow)
                want *= b.k
            old = b.y
            if live and crack > 0 and b.done is not None and want > .5:      # he comes over his own trail again
                b.done = None
            tremble = 0.0
            if crack > 0:
                b.top = max(b.top, want)
                tremble = (.05 + .10 * swell) * crack * math.sin(self.t * (31 + 9 * b.k) + b.yaw * 7)
                h = 0.35
                sx = (bulge(u + h, w, swell, grow)[0] - bulge(u - h, w, swell, grow)[0]) / (2 * h)
                sw = (bulge(u, w + h, swell, grow)[0] - bulge(u, w - h, swell, grow)[0]) / (2 * h)
                slope = way * sx + right * sw                                  # the way up
                lift = min(want / HIGH, 1.4)
                target = np.clip(slope, -1.1, 1.1) * LEANS + b.lean * (.05 + .30 * lift)
                b.tip += (target - b.tip) * (1 - math.exp(-16 * dt))
                push = right * np.sign(w) * .55 * lift + way * .5 * lift        # the plough: aside, and a little along
                b.off += (push - b.off) * (1 - math.exp(-6 * dt)) if lift > np.linalg.norm(b.off) else 0
            support = want - .95 if b.soft else want + .16 * crack + tremble - .28 * (1 - min(crack * 3, 1))
            if b.rest is None and b.top > .3 and (not live or u < -BACK * .5):
                side = abs(w) / WIDE if live else .5                             # behind him it lies lower in the middle: he took the snow away from there
                bank = .14 + .62 * math.exp(-((side - .55) / .30) ** 2)
                b.rest = bank * ((.8 if b.soft else .55 + .8 * self.rng.random()) * min(b.top / HIGH * 1.25, 1)) - (.45 if b.soft else 0)
                b.lies = b.lean * (.6 if b.soft else .34)
            low = max(support, (b.rest or 0) if b.rest is not None else support)
            if b.y < low:                                                       # pushed up: it follows at once
                b.v = min((low - b.y) / max(dt, 1e-3), 26)
                b.y = min(low, b.y + 26 * dt)
                b.v = min(b.v, THROWN)
            else:                                                               # nothing holds it: it falls by its own weight
                b.v -= GRAVITY * dt
                b.y += b.v * dt
                if b.y < low:
                    b.y, b.v = low, -b.v * .16 if b.v < -7 else 0.0
            if crack <= 0:
                if b.rest is None:
                    b.rest = min(b.y, .12) if b.top < .3 else .3
                    b.lies = b.lean * .06
                    b.rest = min(b.rest, -.5) if b.soft else b.rest
                b.done = 0.0 if b.done is None else b.done + dt
                b.tip += (b.lies - b.tip) * (1 - math.exp(-9 * dt))
                late = b.done - LIES - b.yaw * .18
                if late > 0:
                    b.rest = b.rest - dt * (b.top * .22 + .75) / SINK * 1.2
                    b.y = min(b.y, b.rest)
                    if b.y < (-1.2 if b.soft else -.55):
                        self.list.remove(b)
                        del self.cells[b.key]
        self.air(dt)
        if live and speed > 5:
            self.clod -= dt
            while self.clod < 0:
                self.clod += 1 / (6 + speed * .7)
                a = self.rng.uniform(-1.25, 1.25)
                out = way * math.cos(a) + right * math.sin(a)
                at = head + way * FRONT * .55 * math.cos(a) + right * WIDE * .62 * math.sin(a)
                z = bulge(FRONT * .55 * math.cos(a), WIDE * .62 * math.sin(a))[0]
                self.throw(at, z + .35, out * self.rng.uniform(3, 8) + way * speed * .55, self.rng.uniform(5, 13), self.rng.choice((.35, .5, .7)) * self.rng.uniform(.8, 1.2))
            self.mist -= dt
            while self.mist < 0:
                self.mist += 1 / 95
                side = 1 if self.rng.random() < .5 else -1
                f = self.rng.uniform(-.2, .8)
                at = head + way * FRONT * f + right * side * WIDE * (.75 - .35 * max(f, 0))
                z = self.ground(*at)[0] + .5
                self.sprays.append([self.t, np.array([*at, z]), np.array([*(right * side * self.rng.uniform(4, 9) + way * speed * .35), self.rng.uniform(7, 17)]), self.rng.uniform(.7, 1.4), self.rng.uniform(.5, 1.1), self.rng.uniform(0, 6)])
                if self.rng.random() < .3:
                    at = head - way * self.rng.uniform(0, 4) + right * self.rng.uniform(-2.5, 2.5)
                    self.sprays.append([self.t, np.array([*at, self.ground(*at)[0] + 1.6]), np.array([*(way * speed * .2 + self.rng.uniform(-2, 2, 2)), self.rng.uniform(3, 9)]), self.rng.uniform(1.8, 2.8), self.rng.uniform(1.2, 2.2), self.rng.uniform(0, 6)])

    def throw(self, at, z, v, up, s, name=None):
        g = self.ground(*at)[0]
        self.fly.append(dict(name=name or ("ClodA", "ClodB", "ClodC")[int(self.rng.integers(3))], at=np.array([at[0], at[1], g + z]), v=np.array([v[0], v[1], up]), s=s,
                             rot=self.rng.uniform(0, 6, 3), spin=self.rng.uniform(-8, 8, 3), t=0.0, down=None))

    def air(self, dt):
        for f in list(self.fly):
            f["t"] += dt
            if f["down"] is None:
                f["v"][2] -= GRAVITY * dt
                f["at"] += f["v"] * dt
                f["rot"] += f["spin"] * dt
                g = self.ground(f["at"][0], f["at"][1])[0]
                if f["v"][2] < 0 and f["at"][2] < g + .12 * f["s"]:
                    f["at"][2] = g + .12 * f["s"]
                    if f["v"][2] < -14 and f["s"] < 1.4 and not f.get("hop"):    # one hop, then it lies
                        f["v"] *= np.array([.45, .45, -.22])
                        f["hop"] = True
                    else:
                        f["down"] = f["t"]
            elif f["t"] - f["down"] > 4:
                f["at"][2] -= dt * .8
                if f["t"] - f["down"] > 6:
                    self.fly.remove(f)

    def burst(self, head):
        """He comes out: the middle flies, the ring round it is leaned outwards and stays as the wall of a crater."""
        for b in list(self.list):
            d = b.at + b.off - head
            r = float(np.linalg.norm(d))
            out = d / max(r, .01)
            if r < 3.0 and not b.soft:
                self.list.remove(b)
                del self.cells[b.key]
                self.throw(b.at + b.off, b.y, out * self.rng.uniform(4, 9), self.rng.uniform(16, 27), b.s * self.rng.uniform(.38, .62), b.name)
            elif r < 3.0:                                                     # the hole: the loose snow falls back into it
                b.rest, b.top, b.done, b.lies = -1.15, 2.5, 0.0, b.lean * 0
            elif r < 7.5:
                k = (1 - (r - 3.0) / 4.5) * (.72 if b.soft else 1)
                b.rest = (-.75 if b.soft else .25) + 1.25 * k
                b.y, b.v = max(b.y, b.rest), 9 * k
                b.lies = -out * (.95 * k + .1) + b.lean * .1      # its top looks outwards
                b.off = b.off + out * .8 * k
                b.top, b.done = 2.5, 0.0
        for i in range(26):
            a = i / 26 * 6.283 + self.rng.uniform(-.1, .1)
            out = np.array([math.cos(a), math.sin(a)])
            self.throw(head + out * 1.5, 1.2, out * self.rng.uniform(4, 15), self.rng.uniform(14, 33), self.rng.uniform(.4, .95), None if i % 4 else "PlateA")
        g = self.ground(*head)[0]
        for i in range(80):
            a = self.rng.uniform(0, 6.283)
            out = np.array([math.cos(a), math.sin(a)])
            self.sprays.append([self.t, np.array([*(head + out * self.rng.uniform(0, 2.5)), g + .6]), np.array([*(out * self.rng.uniform(2, 17)), self.rng.uniform(6, 36)]), self.rng.uniform(1.6, 3.2), self.rng.uniform(.8, 2.3), self.rng.uniform(0, 6)])


def matrix(b):
    """Where a block is: its top turned to `tip` (the slope), on the ground's own slope."""
    from mathutils import Matrix, Vector
    n = Vector((-b.tip[0] + b.n[0], -b.tip[1] + b.n[1], 1)).normalized()
    x = Vector((math.cos(b.yaw), math.sin(b.yaw), 0))
    y = n.cross(x).normalized()
    x = y.cross(n)
    m = Matrix((x, y, n)).transposed().to_4x4() @ Matrix.Scale(b.s, 4)
    m.translation = (b.at[0] + b.off[0], b.at[1] + b.off[1], b.g + b.y)
    return m


# ---------------------------------------------------------------- the pictures
def film(out, shot, every=1, t0=0.0, t1=99.0):
    import bpy, forge, burrow, kit
    from mathutils import Matrix, Vector, Euler
    W, H = int(os.environ.get("RW", 960)), int(os.environ.get("RH", 540))
    forge.LOOK = True
    kinds = list(NAMES) + ["DriftA", "DriftB", "ClodA", "ClodB", "ClodC", "PlateA", "Pit"]
    made = forge.build(burrow.PROPS, kinds)
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    sc.eevee.taa_render_samples = 10
    src = {n: next(iter(o.values())) for n, o in made.items()}
    look = forge.look_of("Snow", out)
    for o in src.values():
        o.data.materials.clear()
        o.data.materials.append(look)
        o.hide_render = True

    hill = shot == "slope"
    def height(x, y):
        z = .30 * math.sin(x * .11 + 1) * math.cos(y * .09) + .16 * math.sin(x * .31 + y * .23)
        if hill:
            z += 13 * smooth((x + 34) / 62)
        return z
    def ground(x, y):
        e = .8
        return height(x, y), (-(height(x + e, y) - height(x - e, y)) / (2 * e), -(height(x, y + e) - height(x, y - e)) / (2 * e))

    # his way: points he goes through, one speed. Where it ends he stops, waits, swells and comes out
    PATH = dict(near=[(-50, 30), (-30, 22), (-14, 25), (0, 15), (6, 7), (24, 2), (52, 6)], far=[(-46, 40), (-20, 52), (4, 44), (22, 52), (50, 46)],
                slope=[(-44, 16), (-20, 20), (0, 15), (20, 21), (44, 17)], burst=[(-30, 44), (-12, 32), (-5, 20), (1, 13)])[shot]
    P = [np.array(p, float) for p in PATH]
    P = [2 * P[0] - P[1]] + P + [2 * P[-1] - P[-2]]
    pts = []
    for i in range(1, len(P) - 2):
        a, b, c, d = P[i - 1:i + 3]
        for k in range(40):
            t = k / 40
            pts.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    pts = np.array(pts + [P[-2]])
    far = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(pts, axis=0), axis=1))])
    where = lambda s: np.array([np.interp(s, far, pts[:, 0]), np.interp(s, far, pts[:, 1])])

    rocks = {"near": [(12, 12.5, 2.2), (-22, 17, 3)], "slope": [(-9, 21.5, 3.2), (9, 13.5, 2.6), (30, 24, 4)], "far": [(-8, 53, 3), (12, 41, 2)], "burst": [(-19, 33, 2.6), (9, 24, 3)]}[shot]
    free = lambda at, frm: all(math.hypot(at[0] - x, at[1] - y) > r * .8 for x, y, r in rocks)
    M = Mound(ground, free)

    # the pass at night
    bpy.ops.mesh.primitive_grid_add(x_subdivisions=260, y_subdivisions=260, size=400)
    floor = bpy.context.object
    me = floor.data
    for v in me.vertices:
        v.co.z = height(v.co.x, v.co.y)
    me.shade_smooth()
    col = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
    col.data.foreach_set("color", np.tile([((v / 255 + .055) / 1.055) ** 2.4 for v in (204, 212, 226)] + [1], len(me.vertices)).astype(np.float32))
    uv = me.uv_layers[0]
    uv.name = "UVMap"
    for l in me.loops:
        uv.data[l.index].uv = me.vertices[l.vertex_index].co[:2]
    me.materials.append(look)
    def paint(name, rgb, rough=.9):
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        b = next(x for x in m.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
        b.inputs["Base Color"].default_value, b.inputs["Roughness"].default_value = (*rgb, 1), rough
        return m
    stone, wood = paint("Stone", (.045, .05, .06)), paint("Wood", (.03, .022, .018))
    for i, (x, y, r) in enumerate(rocks):
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=r, location=(x, y, height(x, y) + r * .15))
        o = bpy.context.object
        rr = np.random.default_rng(i)
        for v in o.data.vertices:
            v.co *= float(rr.uniform(.8, 1.15))
        o.scale.z = .8
        o.data.materials.append(stone)
    rr = np.random.default_rng(12)
    for i in range(34):                                                     # bare trunks far behind, for size
        a, d = rr.uniform(-.2, math.pi + .2), rr.uniform(64, 110)
        x, y = d * math.cos(a), d * math.sin(a)
        bpy.ops.mesh.primitive_cone_add(vertices=7, radius1=.9, radius2=.15, depth=26, location=(x, y, height(x, y) + 12))
        bpy.context.object.data.materials.append(wood)

    w = sc.world = bpy.data.worlds.new("Night")
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value, bg.inputs[1].default_value = (.10, .16, .34, 1), .34
    moon = bpy.data.objects.new("Moon", bpy.data.lights.new("Moon", "SUN"))
    moon.data.energy, moon.data.color, moon.data.angle, moon.rotation_euler = .85, (.62, .76, 1), .02, (math.radians(56), 0, math.radians(-58))
    lamp = bpy.data.objects.new("Lamp", bpy.data.lights.new("Lamp", "SPOT"))
    lamp.data.energy, lamp.data.color, lamp.data.spot_size, lamp.data.spot_blend, lamp.data.shadow_soft_size = 11000, (1, .93, .80), math.radians(62), .9, .1
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    for o in (moon, lamp, cam):
        sc.collection.objects.link(o)
    lamp.hide_render = shot == "far"
    sc.camera = cam
    cam.data.sensor_fit, cam.data.angle, cam.data.clip_end = "VERTICAL", math.radians(70 if shot != "far" else 58), 900
    sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = W, H, 100
    sc.view_settings.view_transform = "Standard"

    # snow in the air: soft round pictures that look at the camera
    N = 64
    yy, xx = np.mgrid[0:N, 0:N] / (N - 1) * 2 - 1
    r = np.hypot(xx, yy)
    n = sum(np.sin(xx * a + b) * np.cos(yy * c + d) for a, b, c, d in rr.uniform(2, 9, (8, 4))) / 8
    alpha = np.clip(1 - r, 0, 1) ** 1.3 * np.clip(.72 + n, 0, 1)
    im = bpy.data.images.new("Puff", N, N, alpha=True)
    im.pixels = np.dstack([np.ones((N, N, 3)), alpha]).astype(np.float32).ravel()
    mist = bpy.data.materials.new("Mist")
    mist.use_nodes = True
    t = mist.node_tree
    b = next(x for x in t.nodes if x.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value, b.inputs["Roughness"].default_value = (.72, .78, .88, 1), 1
    tex, info, mul = t.nodes.new("ShaderNodeTexImage"), t.nodes.new("ShaderNodeObjectInfo"), t.nodes.new("ShaderNodeMath")
    tex.image, mul.operation = im, "MULTIPLY"
    t.links.new(tex.outputs[1], mul.inputs[0])
    t.links.new(info.outputs["Alpha"], mul.inputs[1])
    t.links.new(mul.outputs[0], b.inputs["Alpha"])
    if hasattr(mist, "surface_render_method"):
        mist.surface_render_method = "BLENDED"
    bpy.ops.mesh.primitive_plane_add(size=1)
    card = bpy.context.object
    card.data.materials.append(mist)
    card.hide_render = True

    pool, used = {}, {}
    def show(kind, m, alpha=None):
        k = used.get(kind, 0)
        used[kind] = k + 1
        L = pool.setdefault(kind, [])
        if k >= len(L):
            o = bpy.data.objects.new(kind, card.data if kind == "Mist" else src[kind].data)
            if kind == "Mist":
                o.visible_shadow = False
            sc.collection.objects.link(o)
            L.append(o)
        L[k].matrix_world, L[k].hide_render = m, False
        if alpha is not None:
            L[k].color = (1, 1, 1, alpha)

    him = None
    if shot == "burst":
        import pose as POSE
        blend = os.path.join(out, "rigged.blend")
        with bpy.data.libraries.load(blend) as (a, b):
            b.objects = a.objects
        root = bpy.data.objects.new("Him", None)
        sc.collection.objects.link(root)
        for o in b.objects:
            sc.collection.objects.link(o)
            if o.parent is None:
                o.parent = root
        him = (root, bpy.data.objects["Rig"], POSE.body(), [o for o in b.objects if o.type == "MESH"])
        print("HIM", [(o.name, [m.name for m in o.data.materials]) for o in him[3]][:6])
    eye0 = dict(near=(8, -9, 0), far=(0, -6, 0), slope=(2, -8, 0), burst=(3, -7, 0))[shot]
    speed, s, v, look_at = 22.5, 0.0, 22.5, None
    f, T, stop, came, pit = 0, 0.0, None, None, None
    total = far[-1] / speed + (4.2 if shot == "burst" else 0)
    head, way = where(0), np.array([1.0, 0])
    os.makedirs(os.path.join(out, "film"), exist_ok=True)
    while T < min(total, t1):
        for _ in range(2):                                                  # the game's own 60 steps a second
            dt = 1 / 60
            T += dt
            swell, live = 0.0, came is None
            if shot == "burst":
                left = far[-1] - s
                v = min(speed, max(0, left * 5))
                if left < .4 and stop is None:
                    stop = T
                if stop is not None and came is None:
                    swell = smooth((T - stop - .45) / SWELL)
                    if T - stop > .45 + SWELL:
                        came = T
                        M.burst(head)
                        live = False
                        g, nn = ground(*head)
                        pit = Matrix.Translation((*head, g))
            s = min(s + v * dt, far[-1])
            new = where(s)
            if np.linalg.norm(new - head) > .02:
                want = (new - head) / np.linalg.norm(new - head)
                way = way + (want - way) * (1 - math.exp(-10 * dt))
                way = way / np.linalg.norm(way)
            head = new
            M.step(dt, head, way, v, swell, live, min(T / .3, 1))
        f += 1
        gz = height(*head)
        eye = np.array([eye0[0], eye0[1], height(eye0[0], eye0[1]) + 4.6])
        aim = np.array([*(head + way * 1.5), gz + (2.4 if came is None else 3.5)])
        look_at = aim if look_at is None else look_at + (aim - look_at) * .22
        if f % every or T < t0:
            continue
        cam.location = Vector(eye)
        q = (Vector(look_at) - Vector(eye)).to_track_quat("-Z", "Y")
        cam.rotation_euler = q.to_euler()
        lamp.matrix_world = Matrix.Translation(Vector(eye) + q @ Vector((.9, -.9, -.6))) @ q.to_matrix().to_4x4()
        used.clear()
        for b in M.list:
            show(b.name, matrix(b))
        for c in M.fly:
            show(c["name"], Matrix.Translation(c["at"]) @ Euler(c["rot"]).to_matrix().to_4x4() @ Matrix.Scale(c["s"], 4))
        if pit:
            show("Pit", pit)
        if him:
            for o in him[3]:
                o.hide_render = came is None
            if came is not None:
                to = eye[:2] - head
                him[0].matrix_world = Matrix.Translation((*head, gz)) @ Matrix.Rotation(math.atan2(to[0], -to[1]), 4, "Z")
                POSE.put_all(him[1], him[2].pose(act="Burst", t=min(T - came, 1.5)))
        face = q.to_matrix().to_4x4()
        M.sprays = [x for x in M.sprays if M.t - x[0] < x[4]]
        for born, at, vel, size, life, turn in M.sprays:
            a = M.t - born
            k = a / life
            p = at + vel * (1 - math.exp(-3 * a)) / 3 + np.array([0, 0, -4.5 * a * a])
            p[2] = max(p[2], height(p[0], p[1]) + .3)
            show("Mist", Matrix.Translation(p) @ face @ Matrix.Rotation(turn, 4, "Z") @ Matrix.Scale(size * (1 + 2.6 * k), 4), .42 * (1 - k) ** 1.2)
        for kind, L in pool.items():
            for o in L[used.get(kind, 0):]:
                o.hide_render = True
        sc.render.filepath = os.path.join(out, "film", "%s_%04d.png" % (shot, f))
        bpy.ops.render.render(write_still=True)
        time.sleep(float(os.environ.get("REST", 0)))                       # leaves the graphics card to whoever plays on this PC
    print("BLOCKS now", len(M.list), "in the air", len(M.fly), "mist", len(M.sprays), "seconds", round(T, 2))


if __name__ == "__main__":
    out, shot, *a = sys.argv[sys.argv.index("--") + 1:]
    film(out, shot, int(a[0]) if a else 1, *map(float, a[1:3]))
