"""The game's movement maths (Client/Motion) in Python, so that poses can be written and looked at in Blender.
Everything is in Roblox axes, measured from the root part: x = his right, y = up, z = behind him.
Angles are degrees away from the resting shape: x tips back or swings an arm forward, y turns left, z rolls or lifts an arm outwards.
"""
import math, os
import numpy as np

TREE = [("Root", "LowerTorso", None), ("Waist", "UpperTorso", "LowerTorso"), ("Neck", "Head", "UpperTorso")]
for s in ("Left", "Right"):
    TREE += [(s + "Hip", s + "UpperLeg", "LowerTorso"), (s + "Knee", s + "LowerLeg", s + "UpperLeg"), (s + "Ankle", s + "Foot", s + "LowerLeg"),
             (s + "Shoulder", s + "UpperArm", "UpperTorso"), (s + "Elbow", s + "LowerArm", s + "UpperArm"), (s + "Wrist", s + "Hand", s + "LowerArm")]
PART = {j: (a, b) for j, a, b in TREE}


def rx(d):
    c, s = math.cos(math.radians(d)), math.sin(math.radians(d))
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])


def ry(d):
    c, s = math.cos(math.radians(d)), math.sin(math.radians(d))
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])


def rz(d):
    c, s = math.cos(math.radians(d)), math.sin(math.radians(d))
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])


def ang(x=0, y=0, z=0):
    return rx(x) @ ry(y) @ rz(z)


def mat(r=None, p=None):
    m = np.eye(4)
    if r is not None:
        m[:3, :3] = r
    if p is not None:
        m[:3, 3] = p
    return m


def unit(v):
    return v / (np.linalg.norm(v) + 1e-9)


def smooth(a, b, x):
    t = min(max((x - a) / (b - a), 0), 1)
    return t * t * (3 - 2 * t)


def mix(a, b, t):
    return a + (b - a) * t


def sample(keys, t):
    a = b = keys[0]
    for i, k in enumerate(keys):
        if k[0] <= t:
            a, b = k, keys[min(i + 1, len(keys) - 1)]
    span = b[0] - a[0]
    k = (t - a[0]) / span if span > 0 else 0
    k = min(max(k, 0), 1)
    k = k ** 2.6 if len(b) > 2 and b[2] == "snap" else k * k * (3 - 2 * k)
    return a[1], b[1], k


def flow(keys, t):
    """Where a move is at t, for read(): a body flows through a key that lies on its way, and is only still where it turns back (Shared/Curve)."""
    i = max([n for n, q in enumerate(keys) if q[0] <= t] or [0])
    a, b = keys[i], keys[min(i + 1, len(keys) - 1)]
    z, c = keys[i - 1] if i else None, keys[i + 2] if i + 2 < len(keys) else None
    h = b[0] - a[0]
    return {"a": a[1], "b": b[1], "k": min(max((t - a[0]) / h, 0), 1) if h > 0 else 0, "h": h, "snap": len(b) > 2, "hard": len(a) > 2,
            "z": z and z[1], "hz": z and a[0] - z[0], "c": c[1] if c and len(c) < 3 else None, "hc": c and c[0] - b[0]}


def one(s, o, p, q, r):
    k, h = s["k"], s["h"]
    if s["snap"]:
        return p + (q - p) * k ** 2.6

    def through(d0, h0, d1, h1):
        if d0 * d1 <= 0:
            return 0
        w0, w1 = 2 * h1 + h0, h1 + 2 * h0
        return (w0 + w1) / (w0 / d0 + w1 / d1)
    i = u = 0
    if h > 0:
        d = (q - p) / h
        if o is not None:
            d0 = (p - o) / s["hz"]
            i = (math.copysign(min(2.6 * abs(d0), 2.6 * abs(d)), d) if d0 * d > 0 else 0) if s["hard"] else through(d0, s["hz"], d, h)
        if r is not None:
            u = through(d, h, (r - q) / s["hc"], s["hc"])
    return (2 * k ** 3 - 3 * k * k + 1) * p + (k ** 3 - 2 * k * k + k) * h * i + (3 * k * k - 2 * k ** 3) * q + (k ** 3 - k * k) * h * u


def read(s, name, base):
    p, q = s["a"].get(name), s["b"].get(name)
    if not (p or q):
        return None
    get = lambda d: None if d is None else d.get(name) or base
    o, r = get(s["z"]), get(s["c"])
    p, q = p or base, q or base
    return [one(s, None if o is None else o[j], p[j], q[j], None if r is None else r[j]) for j in range(len(base))]


def seat(keys, t):
    """Where the kill holds somebody: place, look, up (Moves.hold in the game)."""
    s = flow([(k[0], {"at": k[1], "look": k[2], "up": k[3]}) + (("snap",) if k[-1] == "snap" else ()) for k in keys], t)
    return [np.array(read(s, n, (0, 0, 0)), float) for n in ("at", "look", "up")]


def still(pose):
    return {"a": pose, "b": pose, "k": 0, "h": 0, "snap": False, "hard": False, "z": None, "hz": None, "c": None, "hc": None}


def thump(step, run):
    """The weight of a body over one step, -.5 (up) to .5 (sunk): it falls onto the foot, and is slowly pushed up again. 0 = the foot lands."""
    q, d = (step + .12) % 1, mix(.34, .52, run)
    return (smooth(0, d, q) if q < d else 1 - smooth(d, 1, q)) - .5


NONE = {"drop": 0, "surge": 0, "chest": 0, "roll": 0, "head": 0, "arm": 0, "lag": 0, "idle": 0}


def basis(d, n):
    z = unit(np.cross(d, n))
    return np.stack([d, np.cross(z, d), z], 1)


class Body:
    def __init__(self, joints, bones, tall, spec):
        """joints: joint name -> place; bones: extra bone -> (parent bone or part, place), parents first."""
        self.p, self.bones, self.G, self.spec = {k: np.array(v, float) for k, v in joints.items()}, bones, tall, spec
        p = self.p
        self.leg = np.linalg.norm(p["LeftKnee"] - p["LeftHip"]) + np.linalg.norm(p["LeftAnkle"] - p["LeftKnee"])

    def set(self, name, r, shift=None):
        part, up = PART[name]
        p = self.p[name]
        self.D[part] = (self.D[up] if up else np.eye(4)) @ mat(p=p) @ mat(r, shift) @ mat(p=-p)

    def at(self, part, p):
        return (self.D[part] @ np.append(p, 1))[:3]

    def solve(self, names, base, target, pole):
        h, k, a = [self.p[n] for n in names]
        v1, v2 = k - h, a - k
        l1, l2 = np.linalg.norm(v1), np.linalg.norm(v2)
        H = self.at(base, h)
        to = target - H
        reach = min(max(np.linalg.norm(to), abs(l1 - l2) + .02), (l1 + l2) * .998)
        u = unit(to)
        q = unit(pole - u * pole.dot(u))
        c = (l1 * l1 + reach * reach - l2 * l2) / (2 * reach)
        s = math.sqrt(max(0, l1 * l1 - c * c))
        K, A = H + u * c + q * s, H + u * reach
        n = np.cross(q, u)
        rn = np.cross(v1, v2)
        if np.linalg.norm(rn) < l1 * l2 * .06:
            ru = unit(a - h)
            rn = np.cross(pole - ru * pole.dot(ru), ru)
        rn = unit(rn)
        up = basis(unit(K - H), n) @ basis(unit(v1), rn).T
        lo = basis(unit(A - K), n) @ basis(unit(v2), rn).T
        return self.D[base][:3, :3].T @ up, up.T @ lo, lo

    def pose(self, speed=0, phase=0, act=None, t=0, pose=None, stun=0, kill=None, look=(0, 0, 0), time=0.0, k_pose=1.0, quad=0, count=None, kneel=0, fly=0, beat=0, told=1.0, full=0, dt=None, world=None):
        spec, G = self.spec, self.G
        self.D = {}
        self.dt, self.world, self.full, self.told = dt, np.eye(4) if world is None else world, full, told if count is not None else 0.
        run = smooth(6, 13, speed)
        mv = smooth(0, 5, speed)
        ph = phase * 2 * math.pi
        layers = []                                     # (where that move is, weight)
        if pose:
            q = spec["Poses"][pose]
            layers.append((still(q), k_pose))
        if count is not None:                           # counting: on his feet, and (kneel) down on the ground
            layers.append((flow(spec["Counting"]["keys"], count), told))
            layers.append((flow(spec["Counting"]["Down"], count), kneel * told))
        if act:
            d = spec["Acts"][act]
            w = smooth(0, d.get("blendIn", .08), t) * (1 - smooth(d["long"] - d.get("blendOut", .2), d["long"], t))
            layers.append((flow(d["keys"], t), w))
        if stun:
            layers.append((still(spec["Stunned"]), stun))
        if kill is not None:
            layers.append((flow(spec["Kill"], kill), min(1, kill * 16 + .001) if kill < .1 else 1))

        def layer(name, base):
            v = list(base)
            for s, w in layers:
                q = read(s, name, base) if w > 0 else None
                if q:
                    v = [mix(v[i], q[i], w) for i in range(3)]
            return v
        self.layer = layer
        stance = mix(.62, spec.get("stance", .42), run)
        stride = spec["stride"][0] + spec["stride"][1] * speed
        T = min(max(stride / max(speed, .1), .26), 1.5)
        beat, side = math.cos(2 * (ph - math.pi * stance)), math.cos(ph - math.pi * stance)
        breath = math.sin(time * spec["breath"][0] * 2 * math.pi)
        lean = run * spec["runLean"]
        px, py, pz = layer("Hips", (-spec["hunch"] * .35 - lean * .4 + fly * spec.get("airPitch", 0), 0, 0))
        hf, gal, two = spec.get("heft", NONE), spec.get("gallop"), mv * (1 - quad)
        late = hf["lag"] * math.pi                                               # the chest follows the hips, the head the chest, the hands the arms
        flex = math.sin(ph + gal["phase"]) if gal else 0
        rest = math.tanh(2.5 * math.sin(time * .5)) * (1 - mv) * hf["idle"]      # stands on one leg for a while, then on the other
        ox, oy, oz = layer("Shift", (0, 0, 0))
        if gal:
            px += quad * (gal["pitch"] + flex * gal["flex"])
        py -= spec["hipTurn"] * math.cos(ph) * two
        pz += spec["hipRoll"] * side * two + rest
        x = -spec["sway"] * G * side * two * (1 - run * .6) - .008 * G * rest
        y = -spec["crouch"] * G - spec["bob"] * G * beat * two * mix(.6, 1, run) + breath * .004 * G * (1 - mv)
        y -= hf["drop"] * G * thump(2 * phase, run) * two
        z = -hf["surge"] * G * math.sin(4 * math.pi * phase) * two               # every step is a push, and then a brake
        if gal:
            y += quad * (gal["drop"] * G + gal["bounce"] * G * math.sin(ph + gal["phase"] + 1.2))
            z += quad * gal["shift"] * G
        limp = spec.get("limp")                                                  # one foot is dragged, and the body sinks when it lands on it
        if limp:
            y -= limp["dip"] * G * max(0, -side * limp["side"]) * mv * (1 - .5 * run)
        rock = spec.get("rock", 0) * (1 - mv)                                    # sways where it stands, like a palm
        pz += rock * .35 * math.sin(time * .9)
        deep, trails, _ = layer("Under", (0, 0, 0))                              # down into the snow, feet and all; and his legs trail behind him
        deep, own = deep * G, min(max(trails, 0), 1)
        trails = max(fly, own)
        shift = np.array([x + ox * G, y + oy * G - deep, z + oz * G])
        hips = ang(px, py, pz)
        self.set("Root", hips, shift)
        # feet
        feet = []
        drop = 0
        arm = np.linalg.norm(self.p["LeftElbow"] - self.p["LeftShoulder"]) + np.linalg.norm(self.p["LeftWrist"] - self.p["LeftElbow"])
        order = gal["order"] if gal and quad > .5 else (0, .5, .5, 0)
        for s, sg, off, hand in (("Left", -1, order[0], 0), ("Right", 1, order[1], 0)) + ((("Left", -1, order[2], 1), ("Right", 1, order[3], 1)) if quad > 0 else ()):
            tip = self.p[s + "Ankle"]
            home = np.array([tip[0] * spec.get("wide", 1), -G, tip[2] + self.leg * spec.get("back", 0)])
            if hand:
                home = np.array([self.p[s + "Shoulder"][0] * gal["wide"], -G, -arm * gal["reach"]])
            fo = layer(s + "Step", (0, 0, 0))                                        # where a pose puts the foot: out, forward, turned out
            home = home + np.array([sg * fo[0], 0, -fo[1]])
            pos, up, pitch = home.copy(), 0, 0
            if mv > 0:
                p = (phase + off) % 1
                v = np.array([0, 0, -speed])
                if p < stance:
                    u = p / stance
                    pos = home + v * stance * T * (.5 - u)
                    pitch = -smooth(.5, 1, u) * mix(16, 38, run) + (1 - smooth(0, .22, u)) * mix(9, 4, run)
                else:
                    w = (p - stance) / (1 - stance)
                    wade = spec.get("wade", 0) * (1 - run * .65)                     # running, it has no time to hold the foot up
                    k = mix(w, w * w * (3 - 2 * w), .75)
                    lift = math.sin(math.pi * w ** .82)
                    if wade:                                                       # a wading bird: up, hold, then the toes go in first
                        k = mix(k, smooth(.12, .78, w), wade)
                        lift = mix(lift, smooth(0, .34, w) * (1 - smooth(.60, 1, w) ** 1.3), wade)
                    pos = home + v * stance * T * (k - .5)
                    up = G * mix(spec["lift"][0], spec["lift"][1], run) * lift * (.8 if hand else 1)
                    if limp and limp["side"] == sg:
                        up *= mix(limp["lift"], 1, .5 * run)
                    pitch = mix(mix(-16, -38, run), -mix(20, 58, run), math.sin(min(w * 2, 1) * math.pi / 2)) * (1 - smooth(.25, .8, w)) + mix(9, 4, run) * smooth(.6, 1, w)
                    if wade:
                        pitch = mix(pitch, -34 * smooth(0, .3, w) * (1 - smooth(.90, 1, w)), wade)
            if hand:
                turn = gal["palm"] + pitch * 1.1                                     # it rolls off over its fingers
                high = max(arm * .07, gal["hand"] * math.cos(math.radians(turn))) if "hand" in gal else arm * .2
                feet.append((s, sg, pos + np.array([0, up + high, 0]), ang(turn), 0, None))
                continue
            h = tip[1] + G
            ball = np.array([0, 0, -spec.get("ball", h * 1.6)])
            pitch *= spec.get("flick", 1)
            heel = layer("Heel", (0, 0, 0))[0]                                      # a long foot laid back, to sit low
            pitch += heel
            turn = ry(-sg * fo[2]) @ ang(pitch)
            goal = pos + np.array([0, up - deep, 0]) + ry(-sg * fo[2]) @ ball + turn @ (np.array([0, h, 0]) - ball)
            H = self.at("LowerTorso", self.p[s + "Hip"])
            far = np.hypot(*(goal - H)[[0, 2]])
            most = math.sqrt(max(0, (self.leg * .99) ** 2 - far * far))
            if up == 0:
                drop = max(drop, H[1] - (goal[1] + most))
            feet.append((s, sg, goal, turn, pitch - heel, heel))
        self.set("Root", hips, shift - np.array([0, min(drop, G * .22) * (1 - trails), 0]))
        # spine and head
        wx, wy, wz = layer("Waist", (fly * spec.get("airWaist", 0) - spec["hunch"] * .65 - lean * .6 - breath * spec["breath"][1], 0, mix(*spec.get("load", (0, 0)), run)))
        hang = wx
        if gal:
            wx += quad * (gal["waist"] - flex * gal["flex"] * 1.3)
        wx -= hf["chest"] * thump(2 * phase - hf["lag"], run) * two
        wy += (spec["hipTurn"] + spec["chestTurn"]) * math.cos(ph - late) * two
        wz -= (spec["hipRoll"] * 1.4 + hf["roll"]) * math.cos(ph - math.pi * stance - late) * two + rest * 1.6
        wz += rock * math.sin(time * .9 - .5)
        self.set("Waist", ang(wx, wy, wz))
        hx, hy, hz = layer("Head", (look[0] + spec.get("headPitch", 0), look[1], look[2]))
        steady = ang(hx + quad * (gal or {}).get("head", 0) - hf["head"] * thump(2 * phase - 2 * hf["lag"], run) * two, hy + hf["head"] * .4 * math.cos(ph - 2 * late) * two,
                     hz - hf["roll"] * .7 * math.cos(ph - math.pi * stance - 2 * late) * two)
        self.set("Neck", self.D["UpperTorso"][:3, :3].T @ steady)
        # legs
        for s, sg, goal, turn, pitch, heel in feet[:2]:
            if trails:                                                             # off the ground: the legs trail, or reach out with their talons
                h = self.at("LowerTorso", self.p[s + "Hip"])
                grab = layer("Talons", (0, 0, 0))[0]
                trail = h + np.array([sg * .08, -.62, .56 + sg * .1]) * self.leg
                reach = h + np.array([sg * .10, -.52 + sg * .05, -.74]) * self.leg
                trail, behind = mix(trail, reach, grab), ang(mix(-70, 38, grab))
                if own:                                                          # they follow his hips, head first or feet first, and don't hang from them
                    turned = self.D["LowerTorso"][:3, :3]
                    trail = mix(trail, h + turned @ (np.array([sg * .1, -.93 - sg * .03, .18]) * self.leg), own)
                    behind = slerp(behind, turned @ ang(-52), own)
                goal, turn = mix(goal, trail, trails), slerp(turn, behind, trails)
            ko = layer("Knees", (spec.get("kneeOut", .3), 0, 0))[0]
            pole = self.D["LowerTorso"][:3, :3] @ np.array([sg * ko, 0, -1.])
            pole = mix(pole, np.array([sg * ko, 0, -1.]), .6)
            r1, r2, low = self.solve([s + "Hip", s + "Knee", s + "Ankle"], "LowerTorso", goal, pole)
            self.set(s + "Hip", r1)
            self.set(s + "Knee", r2)
            self.set(s + "Ankle", low.T @ turn)
        # arms
        arms = spec["arms"]
        self.grip = {}
        for s, sg in (("Left", -1), ("Right", 1)):
            swing, after, last = [sg * math.cos(ph - q * late) * two for q in (.6, 2.2, 3.6)]
            jolt = hf["arm"] * thump(2 * phase - 1.5 * hf["lag"], run) * two
            amount = mix(arms["walk"], arms["run"], run)
            sx, sy, sz = layer(s + "Shoulder", (arms["shoulder"][0] - hang * arms["hang"] + swing * amount - jolt * .5, arms["shoulder"][1], arms["shoulder"][2] + 3 * run * two + jolt * .4 - rest * sg))
            if fly and "airArm" in spec:
                w = fly * (1 - max([0] + [q[1] for q in layers]))
                sx, sy, sz = mix(sx, spec["airArm"][0], w), mix(sy, spec["airArm"][1], w), mix(sz, spec["airArm"][2], w)
            slack = arms.get("loose")                                              # a dead arm: the elbow hardly moves, the hand and the fingers come late
            ex, ey, ez = layer(s + "Elbow", (arms["elbow"][0] + run * two * arms["pump"] + max(0, after if hf["arm"] else swing) * amount * (.6 if hf["arm"] else .5) * (slack[0] if slack else 1) + jolt, arms["elbow"][1], arms["elbow"][2]))
            qx, qy, qz = layer(s + "Wrist", (arms["wrist"][0] - (last * (slack[1] if slack else hf["arm"] * 1.6) if hf["arm"] else swing * 9), arms["wrist"][1], arms["wrist"][2]))
            r1, r2, r3 = ang(sx, sy * sg, sz * sg), ang(ex, ey * sg, ez * sg), ang(qx, qy * sg, qz * sg)
            g = layer(s + "Hand", (spec.get("grip", .25) + (slack[2] * math.cos(ph - 5 * late) * sg * two if slack else 0), 0, 0))
            if quad > 0:
                goal, tilt = feet[2 if s == "Left" else 3][2:4]
                q1, q2, low = self.solve([s + "Shoulder", s + "Elbow", s + "Wrist"], "UpperTorso", goal, np.array([sg * .55, .25, 1.]))
                r1, r2, r3 = slerp(r1, q1, quad), slerp(r2, q2, quad), slerp(r3, low.T @ tilt, quad)
                g = [mix(g[0], -.15, quad), mix(g[1], .5, quad), 0]
            carry = spec.get("carry", {}).get(s)
            if carry:                                                              # this hand keeps hold of something on its own back
                w = layer("Carry", (1, 0, 0))[0]
                if w > .001:
                    q1, q2, low = self.solve([s + "Shoulder", s + "Elbow", s + "Wrist"], "UpperTorso", self.at("UpperTorso", np.array(carry["at"], float)), self.D["UpperTorso"][:3, :3] @ np.array(carry["pole"], float))
                    q3 = low.T @ self.D["UpperTorso"][:3, :3] @ np.array(carry["turn"], float)
                    r1, r2, r3 = [slerp(a, b, w) for a, b in ((r1, q1), (r2, q2), (r3, q3))]
                    g = [mix(g[0], carry["grip"], w), mix(g[1], 0, w), 0]
            if count is not None:                                                  # one hand on the rim of the open sack, the other in it (Rim, Dig: seen from the middle of its mouth)
                goal = np.array(layer("Mouth", (0, 0, 0)), float) + layer("Dig" if s == "Left" else "Rim", (0, 0, 0))
                q1, q2, low = self.solve([s + "Shoulder", s + "Elbow", s + "Wrist"], "UpperTorso", goal, np.array(spec["Counting"]["pole"], float) * (-sg, 1, 1))
                d, n = np.array(layer(s + "Point", (0, 0, 0)), float), np.array(layer(s + "Face", (0, 0, 0)), float)
                if np.linalg.norm(d) > .1:                                         # which way the fingers point and the back of the hand looks, seen from his middle
                    d = unit(d)
                    r3 = slerp(r3, low.T @ basis(d, unit(n - d * n.dot(d))) @ basis(np.array([0, -1., 0]), np.array([sg, 0., 0])).T, told)
                r1, r2 = slerp(r1, q1, told), slerp(r2, q2, told)
            self.set(s + "Shoulder", r1)
            self.set(s + "Elbow", r2)
            self.set(s + "Wrist", r3)
            self.grip[s] = g
        self.jolt = hf.get("sack", 0) * thump(2 * phase - 2.2 * hf["lag"], run) * two, hf.get("sack", 0) * math.cos(ph - 2 * late) * two
        self.air = fly, beat
        self.extras(layer, feet[:2], time, mv, speed, ph)
        return self.D

    def bone(self, name, r=None, shift=None):
        up, p = self.bones[name]
        self.D[name] = self.D[up] @ mat(p=p) @ mat(r, shift) @ mat(p=-np.array(p))

    def sack(self, layer, turns):
        """El Silbon's sack off his shoulder (Held): it hangs on his right fist and points along SackDir. Fat = how full it is. Mouth, MouthDir = the open one."""
        if "Sack0" not in self.bones:
            return
        if "RimA0" in self.bones:
            return self.bag(layer, turns)
        up, p = self.bones["Sack0"]
        p, carry = np.array(p), self.spec["carry"]["Right"]
        U = self.D[up]

        def local(b, M):
            """bone() takes a turn and a shift around the bone's own place."""
            q = np.array(self.bones[b][1])
            L = np.linalg.inv(self.D[self.bones[b][0]]) @ M
            return L[:3, :3], (L @ np.append(q, 1))[:3] - q
        w = layer("Held", (0, 0, 0))[0]
        if w > .001 or layer("Carry", (1, 0, 0))[0] < .999:
            grip = self.p["RightWrist"] + np.array(carry["turn"]).T @ (p - np.array(carry["at"], float))        # the same spot, on his palm
            at = self.at("RightHand", grip)
            axis = unit(np.array(self.bones["Sack1"][1]) - p)
            d = unit(np.array(layer("SackDir", (.4, .1, .9)), float))
            n = np.array(layer("SackUp", (0, 1, 0)), float)
            r = basis(d, unit(n - d * n.dot(d))) @ basis(axis, unit(np.array([0, 1., 0]) - axis * axis[1])).T
            R = slerp(U[:3, :3], r, w)
            turns["Sack0"] = local("Sack0", mat(p=at) @ mat(R) @ mat(p=-p))
        fat = layer("Fat", (0, 0, 0))[0]
        for n, d in (("Left", (-1, 0, 0)), ("Right", (1, 0, 0)), ("Front", (0, 0, -1)), ("Back", (0, 0, 1))):
            turns["SackFat" + n] = (None, np.array(d, float) * fat)
        m, d = np.array(layer("Mouth", (0, 0, 0)), float), np.array(layer("MouthDir", (0, 1, 0)), float)
        d = unit(d)
        n = unit(np.array([1., 0, 0]) - d * d[0])
        turns["Open"] = local("Open", mat(np.stack([n, d, np.cross(n, d)], 1), m) @ mat(p=-np.array(self.bones["Open"][1])))
        self.open = layer("Opened", (0, 0, 0))[0]

    def bag(self, layer, turns):
        """The sack with weight: heft.py moves its points, the move only says where the hand is and what he wants. Called again after its own bones are set."""
        self.later = layer

    def carry(self):
        """Once all other bones are where they belong: where the sack hangs. Same as Motion:sack in the game."""
        from heft import Heft, arc
        layer, spec, U, W = self.later, self.spec, self.D["UpperTorso"], self.world
        names = ("Sack0", "Sack1", "Sack2", "Sack3")
        bag = spec["bag"]                                                              # its measurements: moves.py, bag()
        rest = np.array([self.p_bone(n) for n in names] + [bag["bottom"]])
        p, carry = rest[0], spec["carry"]["Right"]
        held, lead, exact = (min(max(layer(q, (0, 0, 0))[0], 0), 1) for q in ("Held", "Lead", "Exact"))
        grip = self.at("RightHand", self.p["RightWrist"] + np.array(carry["turn"]).T @ (p - np.array(carry["at"], float)))
        axis = unit(rest[1] - p)
        d, n = unit(np.array(layer("SackDir", (.4, .1, .9)), float)), np.array(layer("SackUp", (0, 1, 0)), float)
        r = basis(d, unit(n - d * n.dot(d))) @ basis(axis, unit(np.array([0, 1., 0]) - axis * axis[1])).T
        whole = mat(p=grip) @ mat(slerp(U[:3, :3], r, held)) @ mat(p=-p)
        # where the move wants it
        goals, rots, M = [], [], whole
        for i, q in enumerate(names):
            if i:
                j = rest[i]
                M = M @ mat(p=j) @ mat(ang(*layer(q, (0, 0, 0)))) @ mat(p=-j)
            goals.append((M @ np.append(rest[i], 1))[:3])
            rots.append(M[:3, :3])
        goals.append((M @ np.append(rest[4], 1))[:3])
        # open: it hangs from the middle of its mouth, his fist is at the edge of it, and it is shorter: the cloth that was gathered in his fist is the rim now
        op = max(min(max(layer("Opened", (0, 0, 0))[0] / .95, 0), 1), smooth(.6, 1, self.told))   # to count, it comes off his shoulder first and opens on the way down
        k = op * op * (3 - 2 * op)
        mouth, out = np.array(layer("Mouth", (0, 0, 0)), float), unit(np.array(layer("MouthDir", (0, 1, 0)), float))
        T = lambda q: (W @ np.append(q, 1))[:3]
        R, floor = W[:3, :3], W[1, 3] - self.G
        if not hasattr(self, "heft"):
            self.heft = Heft(rest, bag["radii"], stiff=bag["stiff"], omega=bag["loose"])
            self.longs = self.heft.long.copy()
        short, longs = 1., self.longs
        if k > 0:
            wide = self.longs - np.array([bag["knot"], 0, 0, 0])                          # open, the mouth is where the knot was: the end in his fist is rim now
            room = (T(mouth)[1] - floor - bag["radii"][4] * .8) / wide.sum()               # standing on the ground under his hand it has to fit in between
            least = mix(bag["short"], min(bag["short"], max(room, .42)), smooth(.3, .8, (R @ out)[1]))
            short, longs = mix(1, least, k), mix(self.longs, wide * least, k)
            s = np.concatenate([[0], np.cumsum(wide * least)])
            for i in range(5):
                goals[i] = mix(goals[i], mouth - out * s[i], k)
            back = arc(unit(rest[1] - rest[0]), -out)
            rots = [slerp(a, back, k) for a in rots]
        self.heft.long = longs
        lead = max((1 - held) ** 2, lead, k)                                           # over his shoulder and open on the ground he holds it; in between the move says how much
        drawn = R @ U[:3, :3] @ np.array([0, -62., 0])                                 # it was drawn hanging from an upright man: when he bends, it swings towards the ground
        G_ = [T(q) for q in goals]
        bodies = [(T(self.at("LowerTorso", (0, -.3, 0))), T(self.at("UpperTorso", (0, 2.4, 0))), .50), (T(self.at("Head", (0, 3.6, -.4))), T(self.at("Head", (0, 4.3, -.5))), .55)]
        for q in ("Left", "Right"):
            hip, knee, ankle = self.at("LowerTorso", self.p[q + "Hip"]), self.at(q + "UpperLeg", self.p[q + "Knee"]), self.at(q + "LowerLeg", self.p[q + "Ankle"])
            bodies += [(T(hip), T(knee), .30), (T(knee), T(ankle), .22)]
        self.wanted = (np.array(G_), lead, exact, k, short)
        self.chest = np.linalg.inv(W @ self.D["UpperTorso"])
        for _ in range(1 if self.dt else 150):                                        # a single picture: until it hangs still
            self.heft.step(self.dt or 1 / 60, G_, [R @ q for q in rots], lead, bodies, floor, self.full, exact, drawn)
        X, Q = [np.linalg.inv(W) @ np.append(x, 1) for x in self.heft.x], [R.T @ q for q in self.heft.R]
        here = {}
        for i, q in enumerate(names):
            here[q] = mat(p=X[i][:3]) @ mat(Q[i]) @ mat(p=-rest[i])
            self.D[q] = here[q]
        # its sides: rounder the more is in it, when its weight lies on the ground, and when it is pushed together
        fat = max(layer("Fat", (0, 0, 0))[0], self.full * .13) + .26 * self.heft.squash - .06 + .5 * (1 - short)
        for q, e in (("Left", (-1, 0, 0)), ("Right", (1, 0, 0)), ("Front", (0, 0, -1)), ("Back", (0, 0, 1))):
            self.D["SackFat" + q] = here["Sack2"] @ mat(p=np.array(e, float) * fat)
        # and its mouth
        from sack import rings, axes
        AT = bag["at"]
        C = np.array([[-1, 0, 0], [0, 0, 1], [0, 1, 0]], float)
        along = unit(X[1][:3] - X[0][:3])
        way = unit(mix(-along, out, k))
        turned = arc(unit(here["Sack0"][:3, :3] @ unit(rest[1] - rest[0])), -way) @ here["Sack0"][:3, :3]
        for q, (up, at, o) in rings().items():
            j, ring = int(q[4:]), 0 if q[3] == "A" else 1
            q0 = self.p_bone(q)
            shut = self.at(up, q0)
            ring_r = arc(here[up][:3, :3] @ C @ axes()[q[:4]], -way) @ here[up][:3, :3]      # the whole ring turned until it faces out of the mouth: nothing can flip over
            o = ring_r @ C @ o
            self.ringTurn = dict(getattr(self, "ringTurn", {}), **{q[:4]: math.degrees(math.acos(min(max((np.trace(ring_r @ here[up][:3, :3].T) - 1) / 2, -1), 1)))})
            wide = bag["open"][ring] * (1 + .07 * math.sin(3 * j * math.pi / 4 + 1))
            place = X[0][:3] - way * AT[ring] * short + o * wide + way * (.08 * math.sin(j * math.pi / 2) if ring == 0 else 0)
            self.D[q] = mat(p=mix(shut, place, k)) @ mat(slerp(here[up][:3, :3], ring_r, k)) @ mat(p=-q0)
        # the end he holds: shut it hangs out of his fist, open it is the bunch of rim nearest to his hand
        t0, knot = self.p_bone("SackTail"), rest[0] + unit(rest[1] - rest[0]) * bag["knot"]
        fist = self.at("RightHand", self.p["RightWrist"] + np.array(carry["turn"]).T @ (rest[0] - np.array(carry["at"], float))) - X[0][:3]
        fist = unit(fist - way * (fist @ way) + along * 1e-3)
        r0 = here["Sack0"][:3, :3]
        r1 = arc(r0 @ unit(unit(t0 - knot) * .4 + np.array([0, -1., 0])), unit(fist * .3 - way)) @ r0       # down the outside of the sack, under his hand
        self.D["SackTail"] = mat(p=mix(self.at("Sack0", knot), X[0][:3] + fist * (bag["open"][0] - .1), k)) @ mat(slerp(r0, r1, k)) @ mat(p=-knot)
        # the bones in it: deep in the bag while it is shut, up in its mouth when it is open
        rise = smooth(.45, 1, k)
        deep, axis = mix((X[2][:3] + X[3][:3]) / 2, X[0][:3], rise), unit(mix(unit(X[1][:3] - X[3][:3]), way, rise))
        side = unit(np.cross(axis, [0, 0, 1.]))
        self.open, self.D["Open"] = k, mat(np.stack([side, axis, np.cross(side, axis)], 1), deep) @ mat(p=-self.p_bone("Open"))

    def wings(self, layer, turns, time):
        """Two sheets hung on a net of joints (mothman/wings.py). Wings = how far open (0 a cloak, 1 spread), beat (degrees, + = forward), lift (degrees);
        Wrap = how far they close around whoever stands in front; LeftWing, RightWing = more of the same for one side."""
        from wings import ALONG, ACROSS
        W, (fly, t) = self.spec["wings"], self.air
        o, b, l = layer("Wings", (0, 1.2 * math.sin(time * .9), 0))
        wrap = layer("Wrap", (0, 0, 0))[0]
        for s, sg in (("Left", -1), ("Right", 1)):
            o1, b1, l1 = layer(s + "Wing", (0, 0, 0))
            rest = {n: self.p_bone(s + n) for n in ALONG}
            op = mix(o, 1, fly * (1 - layer("Tuck", (0, 0, 0))[0])) + o1
            now = {}
            hinge = rest["F0"]
            for n, p in rest.items():
                f, w = np.array(W["fold"][n]) * (sg, 1, 1), np.array(W["wrap"][n]) * (sg, 1, 1)
                q = mix(f, p, op)
                far = min(np.linalg.norm(p - hinge) / 13, 1)                          # the tips come late
                wave = math.sin(2 * math.pi * t - 1.9 * far)
                a = (b + b1) * (.45 + .55 * far) + fly * (1 - wrap) * W["beat"] * (wave if wave > 0 else -abs(wave) ** .7) * (.55 + .45 * far)
                q = hinge + ry(sg * a) @ rz(sg * (l + l1)) @ (q - hinge)
                now[n] = mix(q, w, wrap)
            for n in rest:
                def frame(P):
                    (a, c), (d, e) = ALONG[n], ACROSS[n]
                    u = unit(P[c] - P[a])
                    return basis(u, unit(np.cross(u, P[e] - P[d])))
                turns[s + n] = (frame(now) @ frame(rest).T, now[n] - rest[n])

    def p_bone(self, n):
        return np.array(self.bones[n][1], float)

    def extras(self, layer, feet, time, mv, speed, ph):
        turns = {}
        for s, sg in (("Left", 1), ("Right", -1)):
            g, fan = self.grip[s][0], self.grip[s][1]
            for f, th, c, sp in (("Thumb", -.7, ((6, 45), (4, 35), (0, 30)), 0), ("Index", 1, ((8, 62), (12, 58), (8, 40)), 13), ("Middle", 1, ((10, 66), (14, 60), (8, 42)), 0), ("Ring", 1, ((12, 70), (16, 62), (8, 42)), -13)):
                for i in range(3):
                    v = mix(*c[i], g) - (14 * fan if i == 0 and f != "Thumb" else 0)
                    turns["%sHand%s%d" % (s, f, i + 1)] = (ang(sp * fan if i == 0 else 0, 0, v * sg * th), None)
        for s, sg, goal, turn, pitch, heel in feet:
            turns[s + "ToeBase"] = (ang(min(max(-pitch, -10), 46) * .85 - heel), None)
        jaw = self.spec["jaw"]
        op, sl, _ = layer("Jaw", (jaw["rest"], 0, 0))
        turns["Jaw"] = (ang(-mix(jaw["shut"], jaw["wide"], op), sl), None)
        lp, _, _ = layer("Lips", (0, 0, 0))                                          # pushed forward and round, to whistle
        turns["LipTop"] = (ang(-8 * lp), np.array([0, -.004 * lp, -.050 * lp]))
        turns["LipLow"] = (ang(8 * lp), np.array([0, .006 * lp, -.050 * lp]))
        hx, hy, hz = layer("Hat", (0, 0, 0))
        dx, dy, dz = layer("HatSlip", (0, 0, 0))
        turns["Hat"] = (ang(hx, hy, hz), np.array([dx, dy, dz]))
        b = layer("Brim", (0, 0, 0))                                                 # front, back, sides: up is plus
        turns["HatFront"], turns["HatBack"] = (ang(b[0]), None), (ang(-b[1]), None)
        turns["HatLeft"], turns["HatRight"] = (ang(0, 0, -b[2]), None), (ang(0, 0, b[2]), None)
        self.sack(layer, turns)
        for i in (1, 2, 3):
            a, b, c = layer("Sack%d" % i, (0, 0, 0))
            turns["Sack%d" % i] = (ang(a + self.jolt[0] * (.5 + .25 * i), b, c + self.jolt[1] * .3 * i), None)
        turns["SackTail"] = (ang(*layer("SackTail", (0, 0, 0))), None)
        for i, (n, (part, k, wave, *jolt)) in enumerate(sorted(self.spec.get("hang", {}).items())):    # what hangs down, whatever the part it grows on does
            j, b = (jolt[0] if jolt else 0) * mv, layer(n, (0, 0, 0))
            turns[n] = (slerp(np.eye(3), self.D[part][:3, :3].T, k) @ ang(b[0] + wave * math.sin(time * 1.3 + i * 2.1) + j * math.sin(2 * ph - .9 + i * .8), b[1], b[2] + wave * math.cos(time * .9 + i) + .7 * j * math.cos(ph - .7 + i * .5)), None)
        if "wings" in self.spec:
            self.wings(layer, turns, time)
        for n in ("HairBack", "HairLeft", "HairRight"):
            r = self.D["Head"][:3, :3]
            turns[n] = (slerp(np.eye(3), r.T, .8), None)
        # loose cloth lies on whatever leg pushes it
        up = {}
        for s in ("Left", "Right"):
            d = self.D["LowerTorso"][:3, :3].T @ (self.at(s + "UpperLeg", self.p[s + "Knee"]) - self.at("LowerTorso", self.p[s + "Hip"]))
            up[s] = math.degrees(math.atan2(-d[2], -d[1]))
        f, bk = max(0, max(up.values())), max(0, -min(up.values()))
        turns["ShirtFront"], turns["ShirtBack"] = (ang(min(f, 95) * .85), None), (ang(-min(bk, 60) * .7), None)
        for s in ("Left", "Right"):
            r = self.D[s + "LowerLeg"][:3, :3]
            turns[s + "Hem"] = (slerp(np.eye(3), r.T, .25), None)
        for n in self.bones:
            r, sh = turns.get(n, (None, None))
            self.bone(n, r, sh)
        if hasattr(self, "later"):
            self.carry()


def slerp(a, b, t):
    r = a.T @ b
    c = min(max((np.trace(r) - 1) / 2, -1), 1)
    w = math.acos(c)
    if w < 1e-5:
        return a
    if w > math.pi - 1e-3:
        w -= 2e-3
    k = np.array([r[2, 1] - r[1, 2], r[0, 2] - r[2, 0], r[1, 0] - r[0, 1]])
    k = unit(k)
    K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]])
    return a @ (np.eye(3) + math.sin(w * t) * K + (1 - math.cos(w * t)) * K @ K)
