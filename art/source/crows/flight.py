# flight.py : what the flock of "A murder of crows" does, three seconds, one take (28 Dec 2026).
#   python flight.py -- <folder with Crow of crow.py> table        CrowFlight.luau (Shared/CrowFlight), played by Client/Crows
#   python flight.py -- <folder> film catcher|beside|above [frames]   pictures of it: f_000.png ..
# Somebody lies at 0, 0, 0; whoever caught them stands at -y and looks this way. z is up, studs.
#   0.00  the first caw is far off: ten of them fall out of the dark from every side, in one turning ring
#   0.75  the ring closes to a black column round the body. Three are down already and tear at it
#   1.15  the old one lands on top, facing whoever did this, wings half open
#   1.90  all of them burst away at once, up and out. Only he stays, and calls right at you
#   2.55  and he comes straight at your face, and past it
import sys, os, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
LONG, FPS, SIZE, OLD = 3.0, 20, .82, 1.3                    # OLD: the old one is a good deal bigger
FLY, PECK = 10, 3
V = lambda *a: np.array(a, float)
unit = lambda a: a / (np.linalg.norm(a) + 1e-9)
R = np.random.default_rng(11)
S = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(min(1, max(0, (x - a) / (b - a))))
CHANNELS = ["lift", "sweep", "elbow", "wrist", "fan", "hand", "neck", "head", "jaw", "tail", "leg"]          # degrees


def curve(keys, t):
    """through (time, value) keys, without corners (a monotone cubic: it never swings past a key)"""
    ts = [k[0] for k in keys]; vs = [np.atleast_1d(np.array(k[1], float)) for k in keys]
    if t <= ts[0]: return vs[0]
    if t >= ts[-1]: return vs[-1]
    i = max(j for j in range(len(ts) - 1) if ts[j] <= t)
    d = [(vs[j + 1] - vs[j]) / (ts[j + 1] - ts[j]) for j in range(len(ts) - 1)]
    def m(j):
        if j == 0: return d[0]
        if j == len(d): return d[-1]
        a, b = d[j - 1], d[j]; return np.where(a * b > 0, 2 * a * b / (a + b + 1e-12), 0)
    h = ts[i + 1] - ts[i]; x = (t - ts[i]) / h
    return (2 * x ** 3 - 3 * x ** 2 + 1) * vs[i] + (x ** 3 - 2 * x * x + x) * h * m(i) + (-2 * x ** 3 + 3 * x * x) * vs[i + 1] + (x ** 3 - x * x) * h * m(i + 1)


def flap(ph, power=1.):
    """one beat: ph 0 = wings up. Down it goes stretched out and the hand bends up behind it; up again it is folded, the fingers apart"""
    c, s = math.cos(ph), math.sin(ph); up = max(0, -s) ** .8; down = max(0, s)
    return dict(lift=(10 + 46 * c) * power, sweep=(10 * down - 20 * up) * power, elbow=44 * up * power, wrist=-50 * up * power, fan=(8 * down - 34 * up) * power, hand=(24 * down - 20 * up) * power, tail=6 * c)


REST = dict.fromkeys(CHANNELS, 0.)
GLIDE = {**REST, "lift": 9, "hand": 6, "leg": 62}
TUCK = {**REST, "lift": 2, "sweep": -24, "elbow": 46, "wrist": -58, "fan": -34, "leg": 66}                       # a dive
MANTLE = {**REST, "lift": 22, "sweep": -26, "elbow": 52, "wrist": -62, "fan": -44, "hand": -26, "tail": -8}      # on the ground, wings half open over what it has
SHUT = {**REST, "lift": -16, "sweep": -44, "elbow": 84, "wrist": -98, "fan": -72, "hand": -12, "tail": 4}
def blend(a, b, t): return {k: a.get(k, 0) * (1 - t) + b.get(k, 0) * t for k in CHANNELS}


def look(fwd, up=(0, 0, 1)):
    """columns: the bird's x, y, z. It looks along -y"""
    y = -unit(fwd); x = unit(np.cross(y, up)); return np.stack([x, y, np.cross(x, y)], 1)
def turn(axis, deg):
    a = math.radians(deg); x, y, z = unit(V(*axis)); c, s = math.cos(a), math.sin(a); C = 1 - c
    return np.array([[c + x * x * C, x * y * C - z * s, x * z * C + y * s], [y * x * C + z * s, c + y * y * C, y * z * C - x * s], [z * x * C - y * s, z * y * C + x * s, c + z * z * C]])


def polar(a, r, z): return V(math.cos(a) * r, math.sin(a) * r, z)


def ringer(i):
    a0 = i / FLY * 2 * math.pi + R.uniform(-.2, .2); late = R.uniform(0, .13); h = .9 + (i * 7 % FLY) / FLY * 4.6; far = R.uniform(11, 14); hz = R.uniform(4.0, 4.9); ph0 = R.uniform(0, 6.28); out = R.uniform(-.25, .25)
    az = [(0, a0), (.62, a0 + 1.45), (1.25, a0 + 4.1), (1.9, a0 + 7.5), (2.3, a0 + 8.35 + out), (3.0, a0 + 8.7 + out)]
    rr = [(0, far), (.62, 4.1), (1.25, 2.7), (1.88, 2.3), (2.3, 6.2), (3.0, 20)]
    zz = [(0, 6 + h * .8), (.62, 2.4 + h * .6), (1.25, h), (1.88, h * .85 + .3), (2.3, 3.5 + h), (3.0, 12 + h * 1.3)]
    def at(t):
        t = t - late * (1 - S(1.2, 1.9, t)); return polar(curve(az, t)[0], curve(rr, t)[0], curve(zz, t)[0])
    def pose(t):
        dive, burst = 1 - S(.35, .75, t), S(1.8, 1.95, t)
        return blend(blend({**flap(ph0 + t * hz * 2 * math.pi, .9), "leg": 60}, TUCK, .75 * dive), {**flap(ph0 + t * hz * 2 * math.pi * 1.0, 1.15), "leg": 60}, burst)
    return at, pose, None


def pecker(i):
    a = (.55, 2.55, 4.05)[i]; spot = polar(a, (.95, 1.0, .9)[i], (1.02, .98, .9)[i]); down = (.72, .82, .92)[i]; ph0 = i * 1.3; go = 1.86 + i * .04
    start = polar(a + .7, 11, 6 + i); near = polar(a + .15, 3.4, 2.6)
    end = polar(a + .25, 19, 14 + 2 * i); mid = polar(a + .1, 4.6, 5.)
    def at(t): return curve([(0, start), (down - .22, near), (down, spot), (go, spot), (go + .3, mid), (3.0, end)], t)
    hits = [down + .20 + k * .27 for k in range(4)]
    def pose(t):
        ph = ph0 + t * 4.5 * 2 * math.pi
        air = blend({**flap(ph), "leg": 60}, TUCK, .7 * (1 - S(.25, down - .3, t)))
        brake = {**flap(ph, .8), "sweep": 22, "hand": 14, "tail": -34, "leg": -18}
        p = blend(air, brake, S(down - .28, down - .1, t))
        dab = max([0] + [math.exp(-((t - h) / .055) ** 2) for h in hits if h < go - .08]); rip = max([0] + [math.exp(-((t - h - .11) / .05) ** 2) for h in hits if h < go - .08])
        sit = {**MANTLE, "lift": 22 + 9 * math.sin(t * 17 + i) + 10 * rip, "neck": 46 * dab - 22 * rip, "head": 34 * dab - 14 * rip, "jaw": 26 * max(0, dab - .5) + 10 * rip}
        p = blend(p, sit, S(down - .06, down + .10, t))
        return blend(p, {**flap(ph, 1.2), "leg": 40}, S(go - .06, go + .06, t))
    def stand(t):                                              # how much it stands, which way it looks, and how steep
        dab = max([0] + [math.exp(-((t - h) / .06) ** 2) for h in hits if h < go - .08])
        return S(down - .3, down, t) * (1 - S(go, go + .2, t)), -unit(spot * V(1, 1, 0)), -38 * S(down - .32, down - .14, t) * (1 - S(down - .02, down + .12, t)) + 24 * dab - 6
    return at, pose, stand


def oldone():
    spot = V(0, .1, 1.72); down, go = 1.15, 2.56
    def at(t): return curve([(0, V(9, 13, 13)), (.55, V(4.6, 7.5, 7.2)), (.93, V(.9, 2.3, 3.4)), (down, spot), (2.42, spot), (go, spot + V(0, .05, -.10)), (2.74, V(.15, -2.2, 3.9)), (3.0, V(1.7, -9.5, 8.8))], t)
    def pose(t):
        ph = t * 3.9 * 2 * math.pi
        air = {**GLIDE, "lift": 14 + 4 * math.sin(t * 9), "tail": -4}
        p = blend(air, {**flap(ph, .9), "sweep": 26, "hand": 16, "tail": -40, "leg": -20}, S(down - .34, down - .12, t))
        settle = math.exp(-max(0, t - down) * 7) * math.cos(max(0, t - down) * 26)
        p = blend(p, {**MANTLE, "lift": 26 + 16 * settle, "neck": -12, "head": -4 + 6 * math.sin(t * 5), "tail": -8}, S(down - .05, down + .12, t))
        p = blend(p, {**SHUT, "lift": -4, "neck": -16, "head": -6 + 16 * S(1.62, 1.68, t) - 16 * S(1.80, 1.86, t)}, S(1.45, 1.7, t) * (1 - S(1.90, 2.02, t)))                  # it folds, and tilts its head at you
        call = S(1.96, 2.06, t) * (1 - S(2.32, 2.42, t)); shake = math.sin(t * 60) * call
        p = blend(p, {**MANTLE, "lift": 50 + 3 * shake, "sweep": -8, "elbow": 22, "wrist": -26, "fan": -10, "hand": 6, "neck": -20, "head": -24, "jaw": 36 + 4 * shake, "tail": 14}, call)   # the call: all of him leans into it
        p = blend(p, {**MANTLE, "lift": 58, "sweep": -14, "elbow": 40, "wrist": -44, "neck": 6, "tail": 20}, S(2.42, 2.52, t))                                                   # he ducks, wings up,
        return blend(p, {**flap((t - go + .02) * 4.3 * 2 * math.pi, 1.25), "jaw": 24, "leg": 30}, S(go - .03, go + .05, t))                                                      # and comes
    def stand(t):
        call = S(1.96, 2.06, t) * (1 - S(2.32, 2.42, t))
        return S(down - .35, down, t) * (1 - S(go, go + .12, t)), V(.06, -1, 0), -44 * S(down - .36, down - .14, t) * (1 - S(down - .02, down + .14, t)) - 20 - 16 * call - 8 * S(2.42, 2.52, t)
    return at, pose, stand


def flock():
    """[bird][key] = (place, turn as a matrix, pose)"""
    out = []; N = int(LONG * FPS) + 1; H = 1 / 240
    for at, pose, stand in [ringer(i) for i in range(FLY)] + [pecker(i) for i in range(PECK)] + [oldone()]:
        keys = []; last = None
        for k in range(N):
            t = k / FPS; p = at(t)
            a, b = max(H, min(LONG - H, t)), H
            v = (at(a + b) - at(a - b)) / (2 * b); acc = (at(min(LONG, a + .04)) - 2 * at(a) + at(max(0, a - .04))) / .0016
            fwd = unit(v) if np.linalg.norm(v) > .6 else (last if last is not None else V(0, -1, 0)); last = fwd
            side = acc - fwd * acc.dot(fwd); up = unit(V(0, 0, 1) * 30 + np.clip(side, -90, 90) * .55)                       # it leans into its turn
            m = look(fwd, up)
            if stand:
                w, way, pitch = stand(t)
                if w > 0:
                    q = look(way) @ turn((1, 0, 0), pitch); u, _, vt = np.linalg.svd(m * (1 - w) + q * w); m = u @ np.diag([1, 1, np.linalg.det(u @ vt)]) @ vt
            keys.append((p, m, pose(t)))
        out.append(keys)
    return out


def bones(p):
    """the pose as turns about the axes of the resting bird, bone by bone: [(bone, matrix)]"""
    o = [("Neck", turn((1, 0, 0), p["neck"])), ("Head", turn((1, 0, 0), p["head"])), ("Jaw", turn((1, 0, 0), p["jaw"])), ("Tail", turn((1, 0, 0), p["tail"])), ("LegL", turn((1, 0, 0), p["leg"])), ("LegR", turn((1, 0, 0), p["leg"]))]
    for e, s in ((1, "L"), (-1, "R")):
        o += [("Wing" + s + "1", turn((0, 1, 0), e * p["lift"]) @ turn((0, 0, 1), e * p["sweep"])), ("Wing" + s + "2", turn((0, 0, 1), e * p["elbow"])), ("Wing" + s + "3", turn((0, 1, 0), e * p["hand"]) @ turn((0, 0, 1), e * p["wrist"])), ("Wing" + s + "4", turn((0, 0, 1), e * p["fan"]))]
    return o


def table(out):
    """two letters a number, 0..8099. In Roblox's axes: (-x, z, y)"""
    A = "".join(chr(c) for c in range(35, 127) if chr(c) not in "\\]")[:90]; C = np.array([[-1, 0, 0], [0, 0, 1], [0, 1, 0]], float)
    def put(x, lo, hi):
        n = int(round((min(hi, max(lo, x)) - lo) / (hi - lo) * 8099)); return A[n // 90] + A[n % 90]
    birds = []
    for keys in flock():
        s = []; q0 = None
        for p, m, pose in keys:
            p, m = C @ p, C @ m @ C.T
            w = math.sqrt(max(0, 1 + m[0, 0] + m[1, 1] + m[2, 2])) / 2
            K = np.array([[m[0, 0] - m[1, 1] - m[2, 2], 0, 0, 0], [m[0, 1] + m[1, 0], m[1, 1] - m[0, 0] - m[2, 2], 0, 0], [m[0, 2] + m[2, 0], m[1, 2] + m[2, 1], m[2, 2] - m[0, 0] - m[1, 1], 0], [m[2, 1] - m[1, 2], m[0, 2] - m[2, 0], m[1, 0] - m[0, 1], m[0, 0] + m[1, 1] + m[2, 2]]]) / 3
            q = np.linalg.eigh(K)[1][:, 3]
            if q0 is not None and q.dot(q0) < 0: q = -q
            q0 = q
            s += [put(x, -24, 24) for x in p] + [put(x, -1, 1) for x in q] + [put(pose[c], -120, 120) for c in CHANNELS]
        birds.append("".join(s))
    with open(os.path.join(out, "CrowFlight.luau"), "w") as f:
        f.write("--!nocheck\n--[[ Written by art/source/crows/flight.py: don't change it here. Where every bird of the catch effect \"A murder of crows\" is and what its wings do, %d times a\n     second. Two letters a number (base 90 from #, without \\ and ]). A key: place (3, -24..24 studs), turn (4, a quaternion, -1..1), pose (%d, -120..120 degrees). ]]\n" % (FPS, len(CHANNELS)))
        f.write("return {\n\tFps = %d, Long = %.2f, Size = %.2f, Old = %.2f,\n\tPose = { %s },\n\tBirds = { -- %d in the ring, %d that tear at the body, and the old one\n" % (FPS, LONG, SIZE, OLD, ", ".join('"%s"' % c for c in CHANNELS), FLY, PECK))
        for b in birds: f.write("\t\t[[%s]],\n" % b)
        f.write("\t},\n}\n")
    print("TABLE", sum(map(len, birds)), "letters")


def film(out, view, frames):
    import bpy, crow
    from mathutils import Matrix, Vector
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene
    birds = [crow.crow(out, "Crow%d" % i) for i in range(FLY + PECK + 1)]; F = flock()
    def mat(name, c, r=.9):
        m = bpy.data.materials.new(name); m.use_nodes = True; p = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); p.inputs["Base Color"].default_value = (*c, 1); p.inputs["Roughness"].default_value = r; return m
    bpy.ops.mesh.primitive_plane_add(size=120); bpy.context.object.data.materials.append(mat("Snow", (.34, .38, .44)))
    for at, sz in (((0, .2, .5), (.95, 1.5, .5)), ((.1, -1.9, .45), (.5, .5, .45)), ((-1.2, .5, .3), (.35, 1.1, .3)), ((1.2, .4, .3), (.35, 1.1, .3)), ((-.45, 2.5, .35), (.4, 1.3, .35)), ((.5, 2.5, .35), (.4, 1.3, .35))):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, location=at); o = bpy.context.object; o.scale = sz; o.data.materials.append(bpy.data.materials.get("Coat") or mat("Coat", (.16, .07, .05)))
    w = bpy.data.worlds.new("w"); s.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.045, .06, .09, 1)
    for at, pw, c, z in (((-6, -7, 11), 1500, (.75, .85, 1), 5), ((7, 9, 7), 1500, (.6, .75, 1), 4)):
        l = bpy.data.lights.new("l", "AREA"); l.energy, l.size, l.color = pw, z, c; q = bpy.data.objects.new("l", l); s.collection.objects.link(q); q.location = at; q.rotation_euler = (Vector((0, 0, 1)) - q.location).to_track_quat("-Z", "Y").to_euler()
    cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); s.collection.objects.link(cam); s.camera = cam
    at, to, lens = {"catcher": ((0, -7.2, 7.4), (0, .4, 1.5), 24), "beside": ((10.5, -4.5, 3.4), (0, 0, 2.6), 27), "above": ((2, -3, 15), (0, 0, 0), 26), "low": ((-3.2, -6.5, 1.6), (0, 0, 2.2), 24)}[view]
    cam.location = at; cam.rotation_euler = (Vector(to) - cam.location).to_track_quat("-Z", "Y").to_euler(); cam.data.lens = lens
    s.render.engine = "CYCLES"; s.cycles.samples = 10; s.render.resolution_x, s.render.resolution_y = 768, 432; s.view_settings.view_transform = "Standard"; s.view_settings.exposure = .4; s.render.use_persistent_data = True
    rest = {k: birds[0][1].data.bones[k].matrix_local.copy() for k in crow.BONES}
    for n in frames:
        t = n / 24; k = min(len(F[0]) - 1.001, t * FPS); i = int(k); u = k - i
        for (o, ar), keys in zip(birds, F):
            (p0, m0, a0), (p1, m1, a1) = keys[i], keys[i + 1]; p = p0 * (1 - u) + p1 * u; x, _, y = np.linalg.svd(m0 * (1 - u) + m1 * u); m = x @ y
            ar.matrix_world = Matrix.Translation(Vector(p)) @ Matrix(m.tolist()).to_4x4() @ Matrix.Scale(OLD if o is birds[-1][0] else SIZE, 4)
            done = {}; turns = dict(bones(blend(a0, a1, u)))
            for b, (par, a, _) in crow.BONES.items():
                h = Vector(a); M = (done[par] if par else Matrix()) @ Matrix.Translation(h) @ Matrix(turns.get(b, np.eye(3)).tolist()).to_4x4() @ Matrix.Translation(-h); done[b] = M
                pb = ar.pose.bones[b]; pb.matrix_basis = (rest[b].inverted() @ ((done[par].inverted() if par else Matrix()) @ M) @ rest[b])
        s.render.filepath = os.path.join(out, view, "f_%03d.png" % n); bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    if a[1] == "table": table(a[0])
    else: film(a[0], a[2], [int(x) for x in a[3].split(",")] if len(a) > 3 else range(72))
