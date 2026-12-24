"""The game's movement maths (Client/Motion) in Python, so that poses can be written and looked at in Blender.
Everything is in Roblox axes, measured from the root part: x = his right, y = up, z = behind him.
Angles are degrees away from the resting shape: x tips back or swings an arm forward, y turns left, z rolls or lifts an arm outwards.
"""
import math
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

    def pose(self, speed=0, phase=0, act=None, t=0, pose=None, stun=0, kill=None, look=(0, 0, 0), time=0.0, k_pose=1.0):
        spec, G = self.spec, self.G
        self.D = {}
        run = smooth(6, 13, speed)
        mv = smooth(0, 5, speed)
        ph = phase * 2 * math.pi
        layers = []                                     # (keys a, keys b, how far between, weight)
        if pose:
            q = spec["Poses"][pose]
            layers.append((q, q, 0, k_pose))
        if act:
            d = spec["Acts"][act]
            a, b, k = sample(d["keys"], t)
            w = smooth(0, d.get("blendIn", .08), t) * (1 - smooth(d["long"] - d.get("blendOut", .2), d["long"], t))
            layers.append((a, b, k, w))
        if stun:
            layers.append((spec["Stunned"], spec["Stunned"], 0, stun))
        if kill is not None:
            a, b, k = sample(spec["Kill"], kill)
            layers.append((a, b, k, min(1, kill * 16 + .001) if kill < .1 else 1))

        def layer(name, base):
            v = list(base)
            for a, b, k, w in layers:
                p, q = a.get(name), b.get(name)
                if w > 0 and (p or q):
                    p, q = p or base, q or base
                    v = [mix(v[i], mix(p[i], q[i], k), w) for i in range(3)]
            return v
        self.layer = layer
        stance = mix(.62, spec.get("stance", .42), run)
        stride = spec["stride"][0] + spec["stride"][1] * speed
        T = min(max(stride / max(speed, .1), .26), 1.5)
        beat, side = math.cos(2 * (ph - math.pi * stance)), math.cos(ph - math.pi * stance)
        breath = math.sin(time * spec["breath"][0] * 2 * math.pi)
        lean = run * spec["runLean"]
        px, py, pz = layer("Hips", (-spec["hunch"] * .35 - lean * .4, 0, 0))
        ox, oy, oz = layer("Shift", (0, 0, 0))
        py -= spec["hipTurn"] * math.cos(ph) * mv
        pz += spec["hipRoll"] * side * mv
        x = -spec["sway"] * G * side * mv * (1 - run * .6)
        y = -spec["crouch"] * G - spec["bob"] * G * beat * mv * mix(.6, 1, run) + breath * .004 * G * (1 - mv)
        limp = spec.get("limp")                                                  # one foot is dragged, and the body sinks when it lands on it
        if limp:
            y -= limp["dip"] * G * max(0, -side * limp["side"]) * mv * (1 - .5 * run)
        rock = spec.get("rock", 0) * (1 - mv)                                    # sways where it stands, like a palm
        pz += rock * .35 * math.sin(time * .9)
        shift = np.array([x + ox * G, y + oy * G, oz * G])
        hips = ang(px, py, pz)
        self.set("Root", hips, shift)
        # feet
        feet = []
        drop = 0
        for s, sg, off in (("Left", -1, 0), ("Right", 1, .5)):
            tip = self.p[s + "Ankle"]
            home = np.array([tip[0] * spec.get("wide", 1), -G, tip[2] + self.leg * spec.get("back", 0)])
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
                    up = G * mix(spec["lift"][0], spec["lift"][1], run) * lift
                    if limp and limp["side"] == sg:
                        up *= mix(limp["lift"], 1, .5 * run)
                    pitch = mix(mix(-16, -38, run), -mix(20, 58, run), math.sin(min(w * 2, 1) * math.pi / 2)) * (1 - smooth(.25, .8, w)) + mix(9, 4, run) * smooth(.6, 1, w)
                    if wade:
                        pitch = mix(pitch, -34 * smooth(0, .3, w) * (1 - smooth(.90, 1, w)), wade)
            h = tip[1] + G
            ball = np.array([0, 0, -spec.get("ball", h * 1.6)])
            pitch *= spec.get("flick", 1)
            heel = layer("Heel", (0, 0, 0))[0]                                      # a long foot laid back, to sit low
            pitch += heel
            turn = ry(-sg * fo[2]) @ ang(pitch)
            goal = pos + np.array([0, up, 0]) + ry(-sg * fo[2]) @ ball + turn @ (np.array([0, h, 0]) - ball)
            H = self.at("LowerTorso", self.p[s + "Hip"])
            far = np.hypot(*(goal - H)[[0, 2]])
            most = math.sqrt(max(0, (self.leg * .99) ** 2 - far * far))
            if up == 0:
                drop = max(drop, H[1] - (goal[1] + most))
            feet.append((s, sg, goal, turn, pitch - heel, heel))
        self.set("Root", hips, shift - np.array([0, min(drop, G * .22), 0]))
        # spine and head
        wx, wy, wz = layer("Waist", (-spec["hunch"] * .65 - lean * .6 - breath * spec["breath"][1], 0, 0))
        wy += (spec["hipTurn"] + spec["chestTurn"]) * math.cos(ph) * mv
        wz -= spec["hipRoll"] * 1.4 * side * mv
        wz += rock * math.sin(time * .9 - .5)
        self.set("Waist", ang(wx, wy, wz))
        hx, hy, hz = layer("Head", (look[0] + spec.get("headPitch", 0), look[1], look[2]))
        steady = ang(hx, hy, hz)
        self.set("Neck", self.D["UpperTorso"][:3, :3].T @ steady)
        # legs
        for s, sg, goal, turn, pitch, heel in feet:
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
            swing = sg * math.cos(ph) * mv
            amount = mix(arms["walk"], arms["run"], run)
            sx, sy, sz = layer(s + "Shoulder", (arms["shoulder"][0] - wx * arms["hang"] + swing * amount, arms["shoulder"][1], arms["shoulder"][2] + 3 * run * mv))
            ex, ey, ez = layer(s + "Elbow", (arms["elbow"][0] + run * mv * arms["pump"] + max(0, swing) * amount * .5, arms["elbow"][1], arms["elbow"][2]))
            qx, qy, qz = layer(s + "Wrist", (arms["wrist"][0] - swing * 9, arms["wrist"][1], arms["wrist"][2]))
            r1, r2, r3 = ang(sx, sy * sg, sz * sg), ang(ex, ey * sg, ez * sg), ang(qx, qy * sg, qz * sg)
            g = layer(s + "Hand", (spec.get("grip", .25), 0, 0))
            carry = spec.get("carry", {}).get(s)
            if carry:                                                              # this hand keeps hold of something on its own back
                w = layer("Carry", (1, 0, 0))[0]
                if w > .001:
                    q1, q2, low = self.solve([s + "Shoulder", s + "Elbow", s + "Wrist"], "UpperTorso", self.at("UpperTorso", np.array(carry["at"], float)), self.D["UpperTorso"][:3, :3] @ np.array(carry["pole"], float))
                    q3 = low.T @ self.D["UpperTorso"][:3, :3] @ np.array(carry["turn"], float)
                    r1, r2, r3 = [slerp(a, b, w) for a, b in ((r1, q1), (r2, q2), (r3, q3))]
                    g = [mix(g[0], carry["grip"], w), mix(g[1], 0, w), 0]
            self.set(s + "Shoulder", r1)
            self.set(s + "Elbow", r2)
            self.set(s + "Wrist", r3)
            self.grip[s] = g
        self.extras(layer, feet, time, mv, speed, ph)
        return self.D

    def bone(self, name, r=None, shift=None):
        up, p = self.bones[name]
        self.D[name] = self.D[up] @ mat(p=p) @ mat(r, shift) @ mat(p=-np.array(p))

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
        for i in (1, 2, 3):
            turns["Sack%d" % i] = (ang(*layer("Sack%d" % i, (0, 0, 0))), None)
        turns["SackTail"] = (ang(*layer("SackTail", (0, 0, 0))), None)
        for i, (n, (part, k, wave, *jolt)) in enumerate(sorted(self.spec.get("hang", {}).items())):    # what hangs down, whatever the part it grows on does
            j, b = (jolt[0] if jolt else 0) * mv, layer(n, (0, 0, 0))
            turns[n] = (slerp(np.eye(3), self.D[part][:3, :3].T, k) @ ang(b[0] + wave * math.sin(time * 1.3 + i * 2.1) + j * math.sin(2 * ph - .9 + i * .8), b[1], b[2] + wave * math.cos(time * .9 + i) + .7 * j * math.cos(ph - .7 + i * .5)), None)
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
