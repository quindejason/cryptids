"""The white one: a white Bigfoot's hide with nobody in it. The hood of it gapes where the face was, its own teeth still in the rim, and two cold lights hang in the
dark behind them. Down the front it was cut open when it was skinned, and somebody laced it up again; the lacing gives. Outline, joints and size are Bigfoot's own."""
import sys, os
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from sculpt import Field, V, fbm, ridged, noise, rot
from look import load, field
import kit
bigfoot = load("bigfoot", "body")
globals().update({k: v for k, v in vars(bigfoot).items() if not k.startswith("_")})
LIGHTS = [V(s * .150, -.500, 8.600) for s in (-1, 1)]
# the opening: half its width at every height, and how far forward its edge lies
GAPE = ([8.07, 8.13, 8.25, 8.45, 8.62, 8.76, 8.85], [.06, .17, .255, .285, .275, .20, .06])
# the cut in its front: height, middle, half its width
CUT = ([4.75, 4.95, 5.4, 5.9, 6.4, 6.9, 7.3, 7.55], [.05, .04, -.03, .03, .05, -.02, .02, .0], [.01, .06, .13, .19, .225, .205, .13, .01])


def cut_at(z):
    return np.interp(z, CUT[0], CUT[1]), np.interp(z, CUT[0], CUT[2], 0, 0)


def rim(n=30):
    """the edge of the hood, as a ring of places"""
    z = np.concatenate([np.linspace(8.075, 8.845, n // 2), np.linspace(8.845, 8.075, n // 2)[1:-1]]); s = np.r_[np.ones(n // 2), -np.ones(n // 2 - 2)]; w = np.interp(z, *GAPE)
    return [V(a * b, -.80 - .10 * np.cos((c - 8.46) * 3.2) + .55 * abs(a * b) ** 1.4, c) for a, b, c in zip(s, w, z)]


def head():
    f = field(bigfoot.head)
    f.ball((0, -1.02, 8.40), (.42, .30, .34), .10, how="cut")                                            # the muzzle is gone
    f.ball((0, -.86, 8.46), (.40, .16, .46), .06, how="cut")
    f.ball((0, -.62, 8.46), (.335, .58, .375), .05, how="cut")                                           # and there is nothing behind it
    f.ball((0, -.30, 8.50), (.38, .40, .40), .08, how="cut")
    f.chain([(0, -.35, 8.3), (0, -.10, 7.9), (0, .05, 7.6)], [.28, .26, .22], .1, how="cut")
    R = rim(); f.curve(R + R[:2], [.050 + .012 * np.sin(i * 1.9) for i in range(len(R) + 2)], .055, n=4)      # its edge, dried and rolled over
    for i in range(15):                                                                                 # puckered
        a = i / 15 * 2 * np.pi + .1; m = R[int(i / 15 * len(R))]; out = V(m[0] * 1.25 + .02 * np.sign(m[0]), m[1] + .14, 8.46 + (m[2] - 8.46) * 1.28); f.curve([m, (m + out) / 2 + V(0, -.02, 0), out], [.016, .014, .004], .03, n=4, how="cut")
    f.shift(lambda x, y, z: .010 * fbm(x * 9, y * 9, z * 9, 5) - .012 * np.clip(ridged(x * 6, y * 6, z * 7, 8, 3) - .72, 0, 1) * 3, far=.1); return kit.from_field("Head", f)


def fangs(up):
    """its teeth, still where they were: they stick out of the rim, inwards"""
    out = []
    for i, x in enumerate(np.linspace(-.20, .20, 7) if up else np.linspace(-.17, .17, 6)):
        long = (.20 if i in (1, 5) else .10) if up else (.15 if i in (1, 4) else .085); w = abs(x) / .285
        z = 8.835 - .20 * w ** 2.2 if up else 8.105 + .10 * w ** 2; y = -.900 + .22 * w ** 2; g = 1 if up else -1
        a, b, c = V(x, y + .04, z + .05 * g), V(x * 1.02, y - .045, z - .35 * long * g), V(x * .98, y - .02 + .02 * (i % 2), z - long * g); r = .040 if long > .12 else .031
        out += [(a, b, r, r * .85), (b, c, r * .85, .005)]
    return out


UPPER, LOWER = fangs(True), fangs(False)


def upper(vox=.0095):
    f = Field((-.36, -1.08, 8.42), (.36, -.35, 9.0), vox)
    for a, b, ra, rb in UPPER: f.bone(a, b, ra, rb, .008)
    for i, p in enumerate(LIGHTS): f.ball(p, (.052, .052, .060), .004); f.chain([p + V(0, .02, 0), p + V(.01, .06, -.05), p + V(-.01, .10, -.12)], [.026, .018, .006], .02)       # the lights, and what trails behind them
    return kit.from_field("Upper", f)


def lower(vox=.0095):
    f = Field((-.34, -1.08, 7.95), (.34, -.55, 8.40), vox)
    for a, b, ra, rb in LOWER: f.bone(a, b, ra, rb, .008)
    return kit.from_field("Lower", f)


def torso():
    f = field(bigfoot.torso)
    # hollow, and open in front
    f.stack([7.75, 7.3, 6.8, 6.2, 5.6, 5.0, 4.7], [0] * 7, [.10] * 7, [.35, .78, .86, .74, .68, .55, .25], [.35, .74, .80, .74, .68, .52, .25], .1, 2.2, how="cut")
    s_, (x, y, z) = f.window((-.5, -1.6, 4.6), (.5, .0, 7.7)); m, w = cut_at(z); ragged = .025 * noise(x * 0 + 1, y * 0, z * 6, 12) + .012 * noise(x * 0 + 1, y * 0, z * 17, 13); f.f[s_] = np.maximum(f.f[s_], -np.maximum(np.abs(x - m) - w - ragged, y + .05)).astype(np.float32)
    H = np.linspace(4.95, 7.42, 12)
    def lip(s, z, more=0.):
        m, w = cut_at(z); p = f.hit(V(m + s * (w + .10 + more), -2.2, z), V(0, 1, 0), 2.6); return p if p is not None else V(m + s * (w + .10 + more), -.95, z)
    E = {s: [lip(s, z) for z in H] for s in (-1, 1)}
    for s in (-1, 1): f.curve([p + V(-s * .05, -.015, 0) for p in E[s]], [.03, .055, .065, .070, .075, .075, .075, .070, .070, .065, .055, .03], .05, n=5)                       # the hide rolled outwards along the cut
    Z = np.linspace(5.05, 7.30, 9); g = np.random.default_rng(3)
    for i, (a, b) in enumerate(zip(Z, Z[1:])):                                                         # sinew, crosswise; one has torn and hangs
        for s in (-1, 1):
            p, q = lip(s, a, .10), lip(-s, b, .10); mid = (p + q) / 2 + V(0, -.05 - .02 * (s > 0), -.03)
            if i == 4 and s > 0: f.curve([p + V(0, .05, 0), p + V(-s * .08, -.07, 0), p + V(-s * .13, -.09, -.18), p + V(-s * .11, -.08, -.40)], [.024, .024, .020, .010], .008, n=6); continue
            f.curve([p + V(s * .02, .06, 0), p + V(0, -.035, 0), mid, q + V(0, -.035, 0), q + V(-s * .02, .06, 0)], [.022, .025, .022, .025, .022], .008, n=6)
    for s in (-1, 1):
        for z in Z: p = lip(s, z, .10); f.ball(p + V(s * .035, -.01, 0), (.042, .05, .042), .015, how="cut")                                                              # the holes it goes through
    return kit.from_field("Torso", f)


PARTS = {**bigfoot.PARTS, "Head": head, "Upper": upper, "Lower": lower, "Torso": torso}
