"""Paints Ember heart: charcoal that has split, with the fire showing through. paint.py OUT Bone | Skin | Core | Fur
Besides colour, normal and roughness each sheet gets <Sheet>_glow.png: Roblox's emissive mask (one channel). There the colour picture shines by itself,
so the cracks are painted in the colours of fire and everything else is nearly black in the mask."""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from sculpt import fbm, noise, ridged, Along
from project import Canvas, blur, fill
from fur import draw


def S(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def cells(P, size, seed, warp=.30):
    """Cracks as in burnt wood: how far each place is from the edge between two blocks (in studs, 0 on the edge), and a number for its block."""
    Q = P / size
    x, y, z = Q.T
    Q = Q + warp * np.stack([noise(x * 1.7, y * 1.7, z * 1.7, seed + i) for i in range(3)], 1) + .10 * np.stack([noise(x * 5, y * 5, z * 5, seed + 5 + i) for i in range(3)], 1)
    I = np.floor(Q).astype(np.int64)
    a, b, who = np.full(len(Q), 9.0, np.float32), np.full(len(Q), 9.0, np.float32), np.zeros(len(Q), np.float32)
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            for k in (-1, 0, 1):
                c = I + (i, j, k)
                h = (c[:, 0] * 73856093 ^ c[:, 1] * 19349663 ^ c[:, 2] * 83492791) + seed * 7919
                r = [((h * m + 12345) % 1000003) / 1000003 for m in (7919, 104729, 15485863 % 1000003)]
                d = np.linalg.norm(c + .15 + .7 * np.stack(r, 1) - Q, axis=1).astype(np.float32)
                n = d < a
                b = np.where(n, a, np.minimum(b, d))
                who = np.where(n, r[0], who)
                a = np.where(n, d, a)
    return (b - a) * size * .5, who


FIRE = np.array([[.05, .012, .006], [.34, .035, .008], [.86, .17, .012], [1.0, .48, .06], [1.0, .82, .38]])          # from nearly out to white hot


def fire(t):
    t = np.clip(t, 0, 1) * (len(FIRE) - 1)
    i = np.minimum(t.astype(int), len(FIRE) - 2)
    return FIRE[i] + (FIRE[i + 1] - FIRE[i]) * (t - i)[:, None]


def heat_of(name, P, N):
    """0 cold to 1: where the fire is close under the skin."""
    x, y, z = P.T
    if name == "Torso":
        d = np.linalg.norm((P - body.HEART) / (1, 1, 1.25), axis=1)
        spine = S(.55, .15, np.abs(x)) * S(.3, .6, y) * .55 * S(6.2, 7.0, z)
        throat = S(.42, .10, np.abs(x)) * S(-.4, -1.2, y) * .8
        return np.clip(np.maximum.reduce([.80 * S(1.25, .50, d), spine, throat, .24 * S(6.9, 6.2, z)]), 0, 1)
    if name == "LeftArm":
        return np.clip(np.maximum(.72 * S(5.2, 3.0, z), .50 * S(7.6, 8.4, z)) + .10, 0, 1)
    if name == "LeftLeg":
        return np.clip(np.maximum(.66 * S(1.4, .1, z), .40 * S(3.4, 4.0, z) * S(4.7, 4.0, z)) + .06, 0, 1)
    if name == "Antlers":
        return np.clip(np.maximum(.60 * S(1.2, .3, np.abs(x)) * S(10.1, 9.4, z), .70 * S(10.45, 11.0, z)) + .20, 0, 1)
    a, u, v = body.local(x, y, z)
    sock = min_eye(P)
    return np.clip(np.maximum.reduce([.55 * S(.30, .12, sock), .45 * S(1.05, 1.45, u) * S(.16, .02, np.abs(a)), .45 * S(.3, .0, u), .25 * np.ones_like(u)]), 0, 1)


def min_eye(P):
    return np.min([np.linalg.norm(P - body.W(s * .300, .548, .176), axis=1) for s in (-1, 1)], 0)


def run(out, sheet):
    t0 = time.time()
    C = Canvas(spec, out, sheet)
    G = np.zeros((C.n, C.n), np.float32)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name)
        x, y, z = P.T
        fine, wide = fbm(x * 15, y * 15, z * 15, 201, 4), fbm(x * 1.8, y * 1.8, z * 1.4, 205, 3)
        heat = heat_of(name, P, N)
        big = {"Torso": .27, "LeftArm": .20, "LeftLeg": .27, "Head": .23, "Jaw": .16, "Antlers": .22, "Core": .13}[name]
        Q = P.copy()
        Q[:, 2] *= .55 if name in ("LeftArm", "LeftLeg") else .8                                     # long limbs split lengthways
        e1, w1 = cells(Q, big, 11)
        e2, w2 = cells(Q, big * .42, 23)
        ash = np.clip(.45 * N[:, 2] + .30 * w1 + .55 * fbm(x * 4, y * 4, z * 4, 31, 3) + .35 * np.clip(edge, 0, 1), 0, 1)      # pale ash lies on top and on the edges
        c = np.array([.060, .054, .052]) * (.70 + .55 * w1 + .30 * w2 + .35 * fine)[:, None]
        c = c * (1 - .62 * ash[:, None]) + np.array([.335, .320, .305]) * (.62 * ash * (.85 + .4 * fine))[:, None]
        r = .82 - .22 * (1 - ash) * w2
        H = -.012 * S(.030, .0, e1) - .006 * S(.012, .0, e2) + .003 * fine + .004 * (w1 - .5) * S(.0, .03, e1)
        if name in ("Head", "Jaw"):                                                                                         # the skull stays bone, scorched from below
            burnt = np.clip(.10 + .50 * wide + .30 * fine + .85 * heat - .35 * np.clip(N[:, 2] + .15, 0, 1), 0, 1)
            if name == "Head":
                a, u, v = body.local(x, y, z)
                ear = (np.abs(x) > .30) & (y > -1.36) & (z > 9.02)
                burnt = np.where(ear, 1, burnt)
                sock = S(.155, .10, min_eye(P))
                ring = np.min([np.linalg.norm(P - body.W(s * .325, .525, .195), axis=1) for s in (-1, 1)], 0)                 # a spark in the middle of a dull coal
                eye = np.min([np.linalg.norm(P - body.W(s * .245, .535, .165), axis=1) for s in (-1, 1)], 0)
            bone = np.array([.50, .435, .36]) * (1 + .22 * fine + .14 * wide)[:, None]
            c = bone * (1 - burnt[:, None]) + c * burnt[:, None]
            H *= .75
        width = (.0022 + .0085 * heat ** 1.5) * np.clip(1 + 1.1 * noise(x * 3, y * 3, z * 3, 41), .25, 2.2)
        t1 = S(width * 2.1, width * .15, e1) * S(.10, .42, heat + .16 * noise(x * 2.3, y * 2.3, z * 2.3, 43))                  # not every crack burns
        t2 = S(width * 1.1, .0, e2) * S(.50, .85, heat) * .72
        t = np.clip(np.maximum(t1, t2) * (.40 + .46 * heat), 0, 1)
        halo = S(width * 5 + .010, 0, e1) * S(.25, .8, heat) * .20                                                             # the edge of a block glows from what is beside it
        if name == "Torso":
            cage = S(6.95, 7.15, z) * S(8.25, 8.05, z) * S(.62, .45, y)                                                         # its ribs stay black against the glow: only the widest cracks go on over them
            t = t * (1 - cage) + cage * S(width * 1.0, 0, e1) * S(.25, .7, noise(x * 2.6, y * 2.6, z * 2.6, 44) * .5 + .5) * .52
            halo = halo * (1 - cage)
            away = (P - (0, .03, 7.6)) / (np.linalg.norm(P - (0, .03, 7.6), axis=1, keepdims=True) + 1e-6)
            t = np.maximum(t, cage * .36 * S(.45, -.25, np.einsum('ij,ij->i', N, away)))                                        # the flanks of the ribs catch the light from inside
        if name == "Torso":                                                                                                  # inside the cage it is one oven
            inside = ((x / .625) ** 2 + ((y - .03) / .565) ** 2 + ((z - 7.62) / .82) ** 2 < 1) & (np.einsum("ij,ij->i", N, P - (0, .03, 7.6)) < 0)
            t = np.where(inside, np.clip(.40 + .34 * noise(x * 4, y * 4, z * 4, 47) - .18 * S(7.7, 8.3, z) - .25 * w1 * S(.0, .02, e1), .12, .66), t)
            lip = S(.70, .55, np.sqrt((x / .9) ** 2 + ((z - 7.6) / 1.1) ** 2)) * (y < -.2) * np.clip(1 - ao * 1.5, 0, 1)
            t = np.maximum(t, .30 * lip * (1 - .6 * cage))
        elif name == "LeftArm":
            q = [np.array(p[2]) for p, _ in body.FINGERS.values()]
            e_ = [np.array(p[3]) for p, _ in body.FINGERS.values()]
            hot, claw = np.zeros(len(P)), np.zeros(len(P))
            for a0, b0 in zip(q, e_):
                ax, L = (b0 - a0) / np.linalg.norm(b0 - a0), np.linalg.norm(b0 - a0)
                s = (P - a0) @ ax
                off = np.linalg.norm(P - a0 - np.outer(s, ax), axis=1)
                on = (off < .16) * (s < L * 1.2)
                claw, hot = np.maximum(claw, S(.045, .085, s) * on), np.maximum(hot, S(.10, L * .95, s) * on)
            c = c * (1 - claw)[:, None] + np.array([.045, .034, .032]) * claw[:, None]                                        # like iron out of the forge: the points are the hottest
            t = np.maximum(t * (1 - .7 * claw), (.16 + .80 * hot ** 1.2) * claw * (.86 + .2 * noise(x * 30, y * 30, z * 9, 95)))
            r = r * (1 - claw) + .42 * claw
        elif name == "LeftLeg":
            hoof = S(.47, .43, z - .30 * (y + .40) * (y > -.40)) * (y < .16)
            t = np.maximum(t * (1 - .5 * hoof), hoof * S(.07, .0, z) * .45)
            c = c * (1 - .5 * hoof)[:, None]
        elif name == "Antlers":
            A = Along([p for side in (body.LEFT, body.RIGHT) for p, _ in side])
            g = A.grain(x, y, z, 4.2, 1.6, 77, 4, True)                                                                      # they burn along the grain, and at every point
            t = np.maximum(t * .8, S(.86, .99, g) * S(.25, .75, heat) * .62)
            t = np.maximum(t, S(10.80, 11.2, z) * .66 * (.75 + .5 * noise(x * 12, y * 12, z * 5, 78)))
            H += -.008 * np.clip(g - .6, 0, 1) * 2
        elif name == "Head":
            t = np.maximum(t * (.25 + .6 * burnt) * (1 - sock), S(.108, .098, eye) * (.40 + .52 * S(.050, .012, ring)))
            c = c * (1 - .85 * sock)[:, None]
            nose = S(1.12, 1.26, u) * (1 - S(.078, .098, np.abs(a))) * (1 - S(.085, .135, v)) * (u < 1.62)
            t = np.maximum(t * (1 - nose), nose * .30 * S(1.52, 1.25, u))
        elif name == "Jaw":
            a, u, v = body.local(x, y, z)
            t = np.maximum(t * .5, .32 * S(-.10, -.04, v) * S(.09, .03, np.abs(a)))
        elif name == "Core":
            deep = np.linalg.norm((P - body.HEART) / (.25, .23, .30), axis=1)
            near = S(1.9, .9, deep)
            t = np.clip(np.maximum(S(.055, .0, e1) * (.55 + .45 * near), .50 * near + .22 * noise(x * 9, y * 9, z * 9, 53) - .34 * w1), 0, 1)
            halo = 0 * t
        else:
            inside = None
        shade = .30 + .70 * np.clip(ao, 0, 1) ** .8
        c = c * shade[:, None] + fire(np.full(len(P), .42)) * np.reshape(halo, (-1, 1)) * .35
        on = S(.03, .22, t)[:, None]
        C.col[m] = c * (1 - on) + fire(t) * on
        G[m] = np.clip(np.maximum(S(.02, .5, t) * (.35 + .65 * t), halo * .22), 0, 1)
        C.H[m], C.rough[m] = H * (1 - .3 * on[:, 0]), np.clip(r, .3, 1)
        print(name, m.sum(), "burning %.1f%%" % (100 * (t > .3).mean()), "%.1fs" % (time.time() - t0), flush=True)
    C.save()
    kit.save(out + "/%s_glow.png" % sheet, np.clip(fill(G[..., None], C.good)[..., 0], 0, 1))


def fur(out):
    """Singed: black, and the last bit of many hairs still glows."""
    draw(out, [dict(root=(.030, .026, .025), tip=(.105, .088, .078) if q < 6 else (.56, .115, .016)) for q in range(8)])
    c = kit.load(out + "/Fur_color.png")
    h, w = c.shape[:2]
    red = np.clip((c[..., 0] - 2.2 * c[..., 1]) * 4.0, 0, 1) * (c[..., 3] > .1)
    down = np.linspace(0, 1, h)[:, None]
    G = red * S(.62, .98, down) * (np.arange(w)[None] >= w * 3 // 4) * .8
    k = G[..., None] ** .7
    c[..., :3] = c[..., :3] * (1 - k) + np.array([1.0, .34, .035]) * k
    dull = (1 - k) * np.clip(red, 0, 1)[..., None]
    c[..., :3] = c[..., :3] * (1 - .55 * dull)
    kit.save(out + "/Fur_color.png", c)
    kit.save(out + "/Fur_glow.png", G)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    fur(a[0]) if a[1] == "Fur" else run(a[0], a[1])
