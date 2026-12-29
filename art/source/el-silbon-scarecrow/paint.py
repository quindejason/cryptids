"""Paints the scarecrow. paint.py OUT Cloth | Straw      (OUT/free: the folder of the free El Silbón, OUT/straw: what tools/lowpoly.py made of his own parts)
Cloth: the free one's pictures of shirt, trousers, sleeves, hat and sack with other cloth on them: a red checked shirt, patched trousers, a hat of yellow straw.
Straw: his own parts, and four spots of plain straw for the blades that rig.py puts on him. Straw_glow.png: the fire behind his face, the only thing on him that shines."""
import sys, os
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from sculpt import fbm, noise, ridged
from project import Canvas, fill
from look import save_glow
S = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
FIRE = [(0, (.30, .035, .004)), (.35, (.86, .24, .02)), (.7, (1., .60, .10)), (1, (1., .90, .52))]                    # from the edge to the heart of it
OF = ["Head", "Chest", "LeftArm", "LeftFoot", "Trousers", "Shirt", "LeftSleeve", "Hat", "Sack"]                      # as the free one's sheets number them


def over(c, k, d): k = np.reshape(k, (-1, 1)); return c * (1 - k) + np.asarray(d) * k
def ramp(t): return np.stack([np.interp(t, [k for k, _ in FIRE], [c[i] for _, c in FIRE]) for i in range(3)], 1)


def weave(u, v, d, seed=0):
    """coarse sacking: threads u across and v up, d studs apart. brightness about 1, and the height"""
    u, v = u / d, v / d; a, b = np.abs(np.sin(np.pi * u)), np.abs(np.sin(np.pi * v)); up = (np.floor(u) + np.floor(v)) % 2; h = np.where(up > .5, a * (.65 + .35 * b), b * (.65 + .35 * a))
    slub = .12 * noise(np.floor(u) * .7, v * .12, 0 * u, 601 + seed) + .12 * noise(u * .12, np.floor(v) * .7, 0 * u, 602 + seed); return .62 + .46 * h + slub, h


def sacking(P, N, seed, d=.024):
    """threads that lie in the cloth: seen from the side it faces"""
    x, y, z = P.T; w = np.abs(N) ** 4; w /= w.sum(1, keepdims=True); a, b, c = weave(y, z, d, seed), weave(x, z, d, seed), weave(x, y, d, seed); return [w[:, 0] * a[i] + w[:, 1] * b[i] + w[:, 2] * c[i] for i in (0, 1)]


def check(u, v, t, wide=.235):
    """a checked flannel shirt, washed out. u across, v up. Bands of dark over red, where they cross it is black; a thin yellow line in each red one"""
    a, b = (u / wide) % 1, (v / wide) % 1; A, B = S(.0, .03, a) * S(.5, .47, a), S(.0, .03, b) * S(.5, .47, b); line = np.maximum(S(.028, .014, np.abs(a - .75)), S(.028, .014, np.abs(b - .75)))
    c = np.ones((len(u), 1)) * (.36, .070, .048); c = over(c, .66 * A, (.050, .040, .042)); c = over(c, .66 * B, (.050, .040, .042)); return over(c, .55 * line, (.46, .36, .19)) * t[:, None]


def cloth(out):
    free = out + "/free/"; L = lambda k: np.load(free + "bake_Cloth_%s.npy" % k); pos, obj, sh = L("POSITION"), L("OBJ"), L("SHADE"); own = np.round(sh[..., 2] * 16).astype(int); good = own > 0
    pic = lambda k: np.asarray(Image.open(free + "Cloth_%s.png" % k).convert("RGB"), float) / 255; col, rough = pic("color"), pic("rough")[..., 0]
    for i, name in enumerate(OF):
        m = own == i + 1
        if not m.any(): continue
        P = pos[m][:, :3].astype(float); N = obj[m][:, :3] * 2 - 1; x, y, z = P.T; c = col[m]; fine, wide = fbm(x * 14, y * 14, z * 14, 431, 3), fbm(x * 1.7, y * 1.7, z * 1.7, 433, 3); g = c.mean(1); t = np.clip(g / np.median(g), .25, 1.9) ** .85     # the light and dirt of the old picture
        run = S(.25, .7, ridged(x * 5, y * 5, z * .5, 605, 3) - .25 + .3 * wide) * S(.6, .1, np.abs(N[:, 2]))                                                              # where years of rain ran down him
        bend = .03 * noise(x * 3, y * 3, z * 3, 604); dirt = S(.05, .55, wide + .5 * fine)
        if name in ("Shirt", "LeftSleeve"):
            q = np.arctan2(x, -(y + .12)) * .82 if name == "Shirt" else np.arctan2(y, x - 1.0) * .24; c = check(q + bend, z + bend * .7, t, .235 if name == "Shirt" else .188); fade = S(-.1, .6, wide + .4 * fine); c = over(c, .42 * fade, c.mean(1, keepdims=True) * (1.35, 1.12, .92) + .035); c = over(c, .30 * S(8.6, 9.2, z + .3 * wide), (.24, .19, .15)); c = over(c, .62 * S(-.15, .5, wide + .7 * fine) * S(8.4, 5.9, z), (.105, .074, .048)); c = c * (1 - .45 * run)[:, None]
            if name == "Shirt": k = (np.abs(x - .525) < .20) * (np.abs(z - 8.0) < .21) * (y < -.3); a, _ = sacking(P, N, 3); c = over(c, k * .96, np.array([.44, .33, .18]) * (a * t)[:, None])                              # the pocket is a scrap of sacking
        elif name == "Trousers":
            tw = .90 + .16 * np.sin((x + y + z * 1.7) * 210); c = np.array([.105, .102, .108]) * (t * tw * (1 + .5 * wide))[:, None]; c = over(c, .35 * S(-.1, .5, fine + wide), (.21, .20, .20)); c = over(c, .75 * S(3.4, .9, z + .9 * wide), np.array([.175, .125, .078]) * t[:, None])
            for x0, x1, z0, z1, kind in ((-.88, -.34, 3.80, 4.68, 0), (-.93, -.36, 2.92, 3.66, 1), (.50, .86, 4.05, 4.85, 1)):                                                                                       # patches: they are raised in the free one's cloth
                k = (x + .03 * noise(z * 5, 0 * x, 0 * y, 1 + kind) > x0) * (x < x1) * (z > z0) * (z < z1) * (y < 0); a, _ = sacking(P, N, 5); d = np.array([.46, .34, .18]) * (a * t)[:, None] if kind else check(x, z, t, .17); c = over(c, k * .97, d)
        elif name == "Hat":
            rad = np.hypot(x, y + .84); c = np.array([.415, .315, .150]) * (t ** 1.25 * (1 + .40 * wide + .25 * fine))[:, None]; c = over(c, .55 * S(-.05, .5, wide + .4 * fine), np.array([.225, .175, .110]) * t[:, None]); c = over(c, .75 * S(1.02, 1.36, rad + .22 * wide + .10 * fine), np.array([.115, .080, .050]) * t[:, None])          # grey from the weather, rotten at the edge
            band = S(.095, .070, np.abs(z - 10.47 - .02 * noise(x * 4, y * 4, 0 * x, 606))) * (rad < .62); a, _ = sacking(P, N, 9, .030); c = over(c, .95 * band, np.array([.190, .140, .085]) * (a * t)[:, None])                                                          # and a strip of sacking round it
        else:
            a, _ = sacking(P, N, 7, .030); c = np.array([.40, .30, .170]) * (a * t * (1 + .35 * wide))[:, None]; c = over(c, S(1.0, 1.0, z) * .5 * dirt, (.15, .105, .065)); q = body.V(-1.55, 1.55, 7.55); k = (np.abs(x - q[0] + .05 * noise(z * 4, 0 * x, 0 * x, 8)) < .30) * (np.abs(z - q[2] + .04 * noise(x * 4, 0 * x, 0 * x, 9)) < .30) * (N[:, 1] > .1)
            rim = np.maximum(np.abs(x - q[0]), np.abs(z - q[2])); c = over(c, k * .95, check(x, z, t, .17)); c = over(c, k * S(.030, .020, np.abs(rim - .265)) * (np.sin((x + z) * 60) > .1) * (np.abs(np.abs(x - q[0]) - np.abs(z - q[2])) > .02), (.62, .52, .33)); bone = S(.40, .50, g) * S(.09, .06, col[m].std(1)) * S(.28, .36, g / t.clip(.6)); c = over(c, bone * .75, col[m] * (.95, .88, .72))
        col[m] = np.clip(c, 0, 1); rough[m] = np.clip(rough[m], .6, 1); print(name, col[m].mean(0).round(3), flush=True)
    kit.save(out + "/Cloth_color.png", fill(np.float32(col), good)); kit.save(out + "/Cloth_rough.png", np.float32(rough)); Image.open(free + "Cloth_normal.png").save(out + "/Cloth_normal.png")


def straw(out):
    C = Canvas(spec, out + "/straw", "Straw"); G = np.zeros((C.n, C.n), np.float32)
    for name in spec.PARTS:
        m, P, N, ao, edge = C.part(name); x, y, z = P.T; fine, wide = fbm(x * 30, y * 30, z * 30, 611, 3), fbm(x * 3.2, y * 3.2, z * 3.2, 612, 3); g = np.zeros(len(P)); dark = (.40 + .60 * np.clip(ao, 0, 1) ** .9) * (1 + .22 * edge)
        if name in ("Head", "Chest", "LeftFoot"):
            a, h = sacking(P, N, 11, .021 if name == "Head" else .030); c = np.array([.565, .420, .225]) * (a * (1 + .30 * wide + .10 * fine))[:, None]; stain = S(.10, .55, wide + .35 * fine + (.25 if name == "LeftFoot" else 0) * S(.5, 0, z)); c = over(c, .55 * stain, (.19, .125, .070)); r = .93 - .05 * h; H = .0035 * h
            thread = (.70, .60, .40)
            if name == "Head":
                e = np.minimum(body.eye(x, z, -1), body.eye(x, z, 1)); lip = np.abs(z - body.mouth(x)) - body.gape(x); lip = np.where(np.abs(x) < body.WIDE, lip, 9); front = y < -.62
                ends = S(1.55, 1.0, e) * front; c = over(c, .80 * ends ** 1.6, (.030, .018, .012)); c = over(c, .75 * S(.070, .0, lip) * front, (.030, .018, .012))                     # scorched round the holes
                stitch = np.zeros(len(P))
                for t in body.STITCH: X = t * body.WIDE; stitch = np.maximum(stitch, S(.024, .015, np.abs(x - X)) * S(.090, .078, np.abs(z - body.mouth(X))))
                proud = S(.35, .6, edge * .5 + ao) ; seam = S(.020, .010, np.abs(x - .012 * np.sin(z * 9))) * (z > 9.70) * front; c = over(c, .6 * seam, (.10, .065, .035))
                # the floor of the holes burns. How far it is from the rim says how hot it is; it licks upwards
                lick = .16 * noise(x * 14, z * 9, 0 * x, 621) + .10 * noise(x * 34, z * 20, 0 * x, 622); inE = S(1.02, .93, e) * front; hotE = np.clip(1.10 - e * .95 + lick, .08, 1); inM = S(.004, -.004, lip) * front * (stitch < .5); hotM = np.clip(.52 + .30 * S(0, -.035, lip) + lick - .55 * S(.18, .33, np.abs(x)), .08, 1)
                wall = np.clip(-N[:, 1], 0, 1); hot = np.maximum(hotE * inE, hotM * inM) * (.55 + .45 * wall); k = np.maximum(inE, inM); c = over(c, k, ramp(hot)); g = k * (.25 + .75 * hot); r = np.where(k > .5, .6, r)
                c = over(c, stitch * S(.050, .030, np.abs(lip)) * front * (1 - inE), np.array(thread) * .50); near = np.exp(-np.clip(e - 1, 0, 9) ** 2 / .06) * front * (1 - k); near = np.maximum(near, .8 * np.exp(-np.clip(lip, 0, 9) ** 2 / .0008) * front * (1 - k)); c = over(c, .30 * near, (.60, .17, .02)); g = np.maximum(g, .16 * near * (.4 + .6 * h))                                              # the cloth round them lets some of it through
                rope = (np.abs(z - body.ROPE) < .10) * S(.55, .85, 1) + ((np.abs(x - .08) < .14) & (z < 9.32) & (y < -.86)); tw = .5 + .5 * np.sin((np.arctan2(x, -(y + .6)) * 5 + z * 55) * 4); c = over(c, .92 * np.clip(rope, 0, 1), np.array([.50, .37, .19]) * (.55 + .55 * tw)[:, None])
        elif name == "LeftArm":
            t = (7.35 - z) / 1.47; grain = ridged(np.arctan2(y + .18 * t, x - 1.03 - .13 * t) * 4, z * 1.4, x * 6, 613, 3); c = np.array([.235, .165, .105]) * (.62 + .75 * grain + .4 * wide)[:, None]; c = over(c, .45 * S(.05, .5, wide + .4 * fine), (.33, .31, .26)); c = over(c, .7 * S(5.05, 4.65, z), (.080, .052, .034)); H = .004 * grain; r = np.full(len(P), .9)
            cord = np.max([S(.075, .060, np.abs(z - zc)) for zc in (6.985,)] + [S(.125, .110, np.abs(z - 5.935))], 0) * S(.10, .35, edge + .25); c = over(c, .9 * cord, np.array([.50, .37, .19]) * (.65 + .5 * (.5 + .5 * np.sin(np.arctan2(y, x - 1.1) * 40 + z * 90)))[:, None])
        else:
            grain = ridged(z * 1.2, x * 1.2, y * 14 + (x - .05) * 9 * (z < 8.75) + z * 9 * (np.abs(x - .05) > .14), 614, 3); c = np.array([.300, .245, .190]) * (.50 + .75 * grain + .35 * wide)[:, None]; H = .005 * grain; r = np.full(len(P), .92); broken = S(1.10, 1.30, x) + S(-.30, -.42, x) + S(7.15, 6.9, z); c = over(c, .6 * np.clip(broken, 0, 1), np.array([.50, .37, .21]) * (.6 + .6 * grain)[:, None])
            rope = (np.maximum(np.abs(x - .045), np.abs(z - 8.965)) < .235) & (y > .682); dx, dz = x - .045, z - 8.965; sg = np.where(dx * dz > 0, 1, -1); al, cr = (dx * sg + dz) / 1.414, (dz - dx * sg) / 1.414; tw = np.abs(np.cos(np.pi * cr / .042)) ** .5 * (.55 + .45 * np.sin(al * 150 + cr * 90)); c = over(c, .93 * rope, np.array([.52, .39, .20]) * (.55 + .55 * tw)[:, None]); nail = np.hypot(x - .92, z - 9.03) < .046; c = over(c, nail * .9, (.16, .075, .04))
        C.col[m] = np.clip(c * np.where(g > .2, 1, dark)[:, None], 0, 1); C.rough[m] = np.clip(r, .1, 1); C.H[m] = H; G[m] = np.clip(g, 0, 1)
    for i, k in enumerate(((.56, .42, .19), (.45, .325, .14), (.66, .53, .28), (.29, .205, .100))): C.patch("straw%d" % i, k, .85, 40, .3)
    C.out = out; C.save(); save_glow(out, "Straw", C, G)
    for i in range(4): os.replace(out + "/straw/spot_straw%d.npy" % i, out + "/spot_straw%d.npy" % i) if os.path.exists(out + "/straw/spot_straw%d.npy" % i) else None


if __name__ == "__main__":
    out, what = sys.argv[sys.argv.index("--") + 1:][:2]; {"Cloth": cloth, "Straw": straw}[what](out)
