"""Paints Black ice: ice that has lain so long that no light comes back out of it, but for the lamp inside. paint.py OUT Face | Hide | Fur (Fur also makes the pane)
<Sheet>_glow.png: where the colour picture shines by itself."""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from body import S, V, MID, HOLE, FRONT, far_from, bowed, FACE, LAMP, HAND, TURN, K, from_head
from sculpt import fbm, noise, ridged, spline
from project import Canvas, fill
from fur import draw
from look import save_glow, load
own = load("yeti", "paint")
RAMP = np.array([[.006, .012, .018], [.014, .040, .060], [.085, .120, .130], [.56, .40, .17], [1.0, .80, .42], [1.0, .96, .80]])          # the lamp from far off through ice, to right in front of it


def lamp(t): t = np.clip(t, 0, 1) * (len(RAMP) - 1); i = np.minimum(t.astype(int), len(RAMP) - 2); return RAMP[i] + (RAMP[i + 1] - RAMP[i]) * (t - i)[:, None]
def over(c, k, d): k = np.reshape(k, (-1, 1)); return c * (1 - k) + np.asarray(d) * k


def ice(P, N, ao, edge, snow=1.):
    x, y, z = P.T; fine, mid = fbm(x * 21, y * 21, z * 21, 301, 3), fbm(x * 4, y * 4, z * 4, 303, 3); face = noise(N[:, 0] * 2.6 + 5, N[:, 1] * 2.6, N[:, 2] * 2.6, 305)                      # every flat side has its own depth
    c = np.array([.014, .024, .036]) * (1 + .75 * face + .35 * mid)[:, None]; c = over(c, .75 * np.clip(edge - .10, 0, 1), (.150, .290, .370)); c = over(c, .32 * np.clip(face, 0, 1) ** 1.5, (.030, .085, .115))
    sheet = np.abs(noise(x * 1.9 + .6 * z, y * 1.9, z * 1.9 - .5 * x, 307)); flaw = S(.022, .003, sheet) * S(-.1, .45, noise(x * 1.1, y * 1.1, z * 1.1, 308)) * np.clip(.65 + .8 * fine, 0, 1); c = over(c, .75 * flaw, (.42, .56, .64))      # white sheets where it cracked and healed
    air = S(.58, .70, noise(x * 17, y * 17, z * 17, 309)) * S(.1, .5, noise(x * 2.2, y * 2.2, z * 2.2, 310)); c = over(c, .6 * air, (.36, .47, .53))
    dust = snow * np.clip(1.5 * N[:, 2] - .62 + .55 * mid + .3 * fine, 0, 1); c = over(c, .85 * dust, (.58, .64, .70)); return c, np.clip(.20 + .10 * fine + .55 * dust + .25 * air + .15 * flaw, .12, 1), .0022 * mid - .004 * flaw


def climber(P, N, ao, edge):
    x, y, z = P.T; fine, mid = fbm(x * 24, y * 24, z * 24, 321, 3), fbm(x * 6, y * 6, z * 6, 323, 3); q = (P - FACE) @ TURN / K; a, b, d = q.T; r = .75 + 0 * x
    c = np.array([.250, .046, .034]) * (1 + .12 * fine + .30 * mid)[:, None]; c = over(c, .5 * np.clip(-edge + .2, 0, 1), (.070, .014, .014))                                              # what was a red jacket
    rope, _ = own.rods(P, [(u, v, .021, .021) for p in body.ROPE for s in [spline(p, [1] * 4, 8)[0]] for u, v in zip(s, s[1:])], .006); c = over(c, rope, np.array([.42, .34, .16]) * (1 + .6 * np.sin((x * 2 - z) * 95) * .5 + .3 * fine)[:, None])
    strap, _ = own.rods(P, [(u, v, .040, .040) for p in body.STRAPS for s in [spline(p, [1] * 4, 6)[0]] for u, v in zip(s, s[1:])], .010); c = over(c, strap * (1 - rope), np.array([.045, .045, .050]) * (1 + .4 * fine)[:, None])
    skin = np.array([.330, .235, .175]) * (1 + .22 * fine + .25 * mid)[:, None]; skin = over(skin, .55 * np.clip(-edge, 0, 1), (.075, .040, .034))                                               # dried, not rotten
    hand = np.linalg.norm((P - HAND) / (1, 1, 1.5), axis=1) < .27; c = np.where((hand & (z > 5.415))[:, None], over(skin, .75 * S(HAND[2] + .10, HAND[2] + .31, z), (.045, .028, .032)), c); other = np.linalg.norm(P - (-.13, -.965, 4.90), axis=1) < .14; c = np.where(other[:, None], skin, c)       # fingertips black with frost
    head = np.sqrt((a / .47) ** 2 + ((b - .05) / .46) ** 2 + ((d - .05) / .52) ** 2) < 1; ringed = head & (np.hypot(a / .205, (d - .045) / .285) > 1); c = np.where(ringed[:, None], np.where((b < .06)[:, None], np.array([.34, .30, .25]) * (1 + .45 * noise(x * 15, y * 30, z * 15, 325) + .4 * edge)[:, None], c), c)       # the fur of the hood
    face = head & ~ringed & (b < .06); f = skin.copy(); f = over(f, .45 * S(.075, .035, np.hypot((np.abs(a) - .076) / 1.25, d - .052)), (.045, .026, .030)); f = over(f, .6 * S(.05, .02, np.hypot(a / 1.3, d + .142)), (.060, .026, .030))
    eye = np.min([np.linalg.norm(q - (s * .074, -.128, .050), axis=1) for s in (-1, 1)], 0); ball = S(.0385, .0370, eye) * (b < -.12); pupil = np.min([np.hypot(a - s * .074 - .006, d - .046) for s in (-1, 1)], 0); f = over(f, ball, (.62, .60, .54)); f = over(f, ball * S(.0165, .0125, pupil), (.12, .15, .17)); f = over(f, ball * S(.0070, .0045, pupil), (.01, .01, .01))
    hole = (np.hypot(a / .040, (d + .142) / .044) < 1) & (b > -.190); f = over(f, hole * 1., (.020, .010, .012)); teeth = (np.abs(a) < .036) & (d < -.096) & (d > -.126) & (b < -.155) & (b > -.182); f = over(f, .9 * teeth, (.46, .40, .29)); c = np.where(face[:, None], f, c); r = np.where(ball > .5, .15, r)
    band = head & (np.abs(d - .215 - .02 * np.clip(-b, 0, 1)) < .030) & (np.hypot(a, b - .085) > .215) & (b < .10) & (np.abs(a) < .24); c = np.where((band & ~(ringed & (np.hypot(a / .23, (d - .045) / .30) > 1)))[:, None], np.array([.030, .032, .036]), c)
    w = P - LAMP; out = TURN @ V(0, -1, -.10); s = w @ out / np.linalg.norm(out); off = np.linalg.norm(w - np.outer(s, out / np.linalg.norm(out)), axis=1); box = (off < .087) & (s > -.11) & (s < .08); c = np.where(box[:, None], np.array([.52, .27, .035]) * (1 + .2 * fine + .4 * edge)[:, None], c); lens = box & (off < .064) & (s > -.03); r = np.where(lens, .1, r)
    frost = S(.10, .62, mid + .20 * fine + .55 * np.clip(N[:, 2], 0, 1)) * (~lens) * (1 - ball); c = over(c, .50 * frost * np.where(face, .7, 1), (.50, .58, .63)); r = np.clip(r + .2 * frost, 0, 1)
    far = np.linalg.norm(w, axis=1); lit = np.clip(np.einsum("ij,ij->i", N, -w) / (far + 1e-6) * .55 + .50, .12, 1) * np.exp(-far / .85) * np.where(face | (hand & (z > 5.4)), 1.15, .85); glow = np.where(lens, 1, np.clip(.62 * lit, 0, .5)); glow = np.maximum(glow, .55 * ball * (1 - S(.0165, .0125, pupil)))
    return np.where(lens[:, None], RAMP[-1], c), r, .003 * fine + .004 * mid * (~face), glow


def run(out, sheet):
    t0 = time.time(); C = Canvas(spec, out, sheet); G = np.zeros((C.n, C.n), np.float32)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name); x, y, z = P.T; fine = fbm(x * 20, y * 20, z * 20, 201, 4); t = np.zeros(len(P))
        if name == "Climber": c, r, H, g = climber(P, N, ao, edge)
        else:
            c, r, H = ice(P, N, ao, edge, .55 if name == "Case" else 1.)
            if name == "Head":
                Q = from_head(P); q = np.min([np.linalg.norm(Q - body.B.EYE * np.array([s, 1, 1]), axis=1) for s in (-1, 1)], 0); pup = np.min([np.hypot(Q[:, 0] - s * body.B.EYE[0], Q[:, 2] - body.B.EYE[2]) for s in (-1, 1)], 0); ball = S(body.B.EYE_R + .012, body.B.EYE_R + .004, q) * (Q[:, 1] < body.B.EYE[1] + .03); t = ball * (.42 + .55 * S(.050, .010, pup)); t = np.maximum(t, .30 * S(.150, .075, q) * (Q[:, 1] < -.70))
                hole = S(.62, .30, ao) * (Q[:, 2] > 8.37) * (Q[:, 2] < 8.53) * (np.abs(Q[:, 0]) < .16) * (Q[:, 1] < -.93); c = c * (1 - .7 * hole)[:, None]
            elif name in ("Upper", "Lower"):
                Q = from_head(P); on, at = own.rods(Q, body.UPPER if name == "Upper" else body.LOWER); root = S(8.22, 7.86, Q[:, 2]) if name == "Upper" else S(8.12, 8.30, Q[:, 2]); clear = np.array([.10, .20, .25]) * (1 - root)[:, None] + np.array([.55, .68, .74]) * root[:, None]; c = over(c, on, clear * (1 + .25 * fine + .3 * edge)[:, None]); r = np.where(on > .5, .16, r); H = H * (1 - on)
            elif name == "Case":
                yy = y - bowed(x, z) - FRONT; o = far_from(x, z); within = (yy > .13) & (body.room(x, y, z, .03) < 0) | (o < .03) & (yy > .02); far = np.linalg.norm(P - LAMP - (0, .15, 0), axis=1); swirl = fbm(x * 2.2, y * 2.2, z * 2.2, 341, 3)
                t = within * np.clip(.62 * np.exp(-far / .95) + .16 + .16 * swirl, .05, .62); streak = within * S(.03, .004, np.abs(noise(x * 2.1, y * 2.1, z * 1.1, 345))); t = np.maximum(t, streak * np.clip(t + .16, 0, .62))
                t = np.maximum(t, (~within) * .33 * S(.34, .0, o) * np.clip(.7 + .6 * swirl + .5 * edge, .2, 1) * S(.4, -.1, yy)); t = np.maximum(t, (~within) * (o > .20) * .26 * S(.62, .22, o) * np.clip(edge * 1.6, 0, 1))                                             # it shines a little way into the ice round the hole
            else:
                if name == "LeftArm":                                                                         # claws like clear icicles
                    for p, r0 in body.FINGERS.values():
                        q = body.claw(p, r0)[0]; k = S(r0 * 2.2, r0 * .6, np.min([np.linalg.norm(P - np.array(v, float), axis=1) for v in q[1:]], 0)); c = over(c, .75 * k, np.array([.32, .46, .53]) * (1 + .3 * fine)[:, None]); r = r * (1 - k) + .15 * k
            g = S(.05, .55, t) * (.30 + .70 * t)
        shade = .35 + .65 * np.clip(ao, 0, 1) ** .8; shade = np.maximum(shade, .70) if name == "Climber" else shade; c = c * shade[:, None]; on = S(.04, .20, t)[:, None]
        C.col[m] = c * (1 - on) + (lamp(t) if name != "Head" else np.array([1, .72, .30]) * (.25 + .75 * t[:, None]) + np.array([0, .24, .50]) * S(.75, .95, t)[:, None]) * on; C.rough[m], C.H[m] = np.clip(r, .1, 1), H; G[m] = g; print(name, m.sum(), C.col[m].mean(0).round(3), "%.1fs" % (time.time() - t0), flush=True)
    C.save(); save_glow(out, sheet, C, G)


def fur(out, n=8):
    """No hair: splinters of black ice, frozen in the way the hair lay. Every tuft is a fan of them; four of the eight carry rime, the last one is clear icicles"""
    draw(out, [dict(root=(.02, .03, .04), tip=(.05, .08, .10))] * n, locks=9, hairs_each=4, strays=2)
    c, r, k = kit.load(out + "/Fur_color.png"), kit.load(out + "/Fur_rough.png"), kit.load(out + "/Fur_normal.png"); h, w = c.shape[:2]; cw = w // n; Y, X = np.mgrid[0:h, 0:cw].astype(np.float32)
    for tile in range(n):
        g = np.random.default_rng(40 + tile); col, al, nx, rough = np.zeros((h, cw, 3), np.float32), np.zeros((h, cw), np.float32), np.zeros((h, cw), np.float32), np.full((h, cw), .15, np.float32); clear = tile == 7; rime = (0, 0, .15, .40, .62, .80, .95, .2)[tile]
        many = 4 if clear else 6; order = [(g.uniform(.10, .90) if i >= 4 else (i + .5) / 4 + g.uniform(-.05, .05)) if not clear else (i + .5) / 4 for i in range(many)]
        for i, x0 in enumerate(order):
            long = g.uniform(.62, .99) if i < 4 else g.uniform(.40, .75); wide = g.uniform(.125, .185) if not clear else g.uniform(.05, .08); lean = g.uniform(-.10, .10) * (0 if clear else 1); t = Y / h / long; mid = (x0 + lean * t) * cw; half = np.maximum(wide * cw * np.clip((1 - t) / .72, 0, 1) ** .85, 0); u = (X - mid) / np.maximum(half, .3); on = (np.abs(u) < 1) * (t < 1)
            ridge = g.uniform(-.35, .35) + .10 * np.sin(t * 9 + i); left = u < ridge; tone = g.uniform(.7, 1.3); a, b = np.array([.012, .022, .033]) * tone, np.array([.034, .072, .098]) * tone; body_ = np.where(left[..., None], a, b)
            if clear: body_ = np.where(left[..., None], np.array([.20, .30, .36]), np.array([.40, .52, .58]))
            line = np.exp(-((u - ridge) / .10) ** 2) + .55 * S(.82, .97, np.abs(u)); q = body_ + line[..., None] * np.array([.17, .30, .37]) * (.45 + .55 * t)[..., None] + S(.55, 1, t)[..., None] * np.array([.05, .12, .15]); flaw = S(.10, .02, np.abs(noise(X / 13 + i * 7, Y / 21, 0 * X, 61 + tile))) * .35; q = q * (1 - flaw[..., None]) + np.array([.30, .42, .48]) * flaw[..., None]
            f = np.clip(S(.35, .95, t + .35 * noise(X / 9, Y / 30, 0 * X + i, 71)) * rime, 0, 1) * (.75 + .25 * left); q = q * (1 - f[..., None]) + np.array([.62, .69, .76]) * f[..., None]; q = q * (.35 + .65 * S(-.02, .30, t))[..., None]
            col = np.where(on[..., None], q, col); nx = np.where(on, np.where(left, -.55, .55), nx); rough = np.where(on, .15 + .6 * f, rough); al = np.maximum(al, on)
        s = slice(tile * cw, tile * cw + cw); c[:, s, :3], c[:, s, 3] = fill(np.clip(col, 0, 1), al > .5), al; r[:, s] = rough[..., None] if r.ndim == 3 else rough; k[:, s, :3] = np.stack([nx, 0 * nx, np.sqrt(1 - nx ** 2)], 2) * .5 + .5
    kit.save(out + "/Fur_color.png", c); kit.save(out + "/Fur_rough.png", r[..., 0] if r.ndim == 3 else r); kit.save(out + "/Fur_normal.png", k[..., :3])


PANE = (V(MID[0] - .95, 0, MID[2] - 1.10), V(MID[0] + .95, 0, MID[2] + 1.10))                                          # what the picture of the pane covers


def pane(out, n=512):
    """clear in the middle, frozen over from the edge; and where the hand was dragged down it, it has melted a little"""
    v, u = np.mgrid[0:n, 0:n] / (n - 1); x = PANE[0][0] + (PANE[1][0] - PANE[0][0]) * u; z = PANE[1][2] - (PANE[1][2] - PANE[0][2]) * v; o = far_from(x, z); X, Z = x.ravel(), z.ravel(); a = np.arctan2(Z - MID[2], X - MID[0]); rr = np.hypot(X - MID[0], Z - MID[2])
    fern = (ridged(np.cos(a) * 5 + X * 2, np.sin(a) * 5 + Z * 2, rr * 2.2, 501, 4) - .5).reshape(n, n); wide = fbm(X * 2.6, Z * 2.6, 0 * X, 503, 3).reshape(n, n); frost = S(-.30, .04, o + .26 * fern + .22 * wide)
    h = np.hypot((x - HAND[0]) / .15, (z - HAND[2] - .02) / .15); wet = S(1.25, .8, h)
    for dx, l in ((-.108, .275), (-.032, .305), (.050, .290), (.128, .245)): streak = S(.040, .022, np.abs(x - HAND[0] - dx - .012 * np.sin(z * 21))) * S(HAND[2] + .04, HAND[2] + .10, z) * S(HAND[2] + l + .40 + dx, HAND[2] + l + .10 + dx, z); wet = np.maximum(wet, streak)
    see = S(1.35, .75, np.hypot((x - FACE[0]) / .33, (z - FACE[2] - .03) / .42)); alpha = np.clip(.05 + .80 * frost + .16 * np.clip(wide, 0, 1), 0, .97); alpha = alpha * (1 - .85 * see) ; alpha = np.where(frost < .5, np.maximum(alpha, .22 * S(1.8, 1.0, h)), alpha) * (1 - .92 * wet)
    crack = np.zeros((n, n)); g = np.random.default_rng(9)
    for i in (0, 1, 2, 4, 5, 6):                                                                                  # it has begun to give, from there
        d = i / 7 * 2 * np.pi + g.uniform(-.3, .3); p = np.array([HAND[0], HAND[2]]) + .06 * np.array([np.cos(d), np.sin(d)])
        for s in range(6): d += g.uniform(-.45, .45); q = p + g.uniform(.07, .15) * np.array([np.cos(d), np.sin(d)]); e = q - p; k = np.clip(((x - p[0]) * e[0] + (z - p[1]) * e[1]) / (e @ e), 0, 1); crack = np.maximum(crack, S(.0075, .002, np.hypot(x - p[0] - k * e[0], z - p[1] - k * e[1])) * (1 - .12 * s)); p = q
    alpha = np.maximum(alpha, .9 * crack); lum = np.clip(.26 + .55 * fern + .16 * frost + .6 * crack, .08, .95)[..., None]; c = np.array([.80, .93, 1.0]) * lum
    kit.save(out + "/Pane_color.png", np.dstack([c, alpha])); gx, gz = np.gradient(fern * frost * 3 + crack * 2, axis=1), np.gradient(fern * frost * 3 + crack * 2, axis=0); N = np.dstack([-gx * 2, gz * 2, 1 + 0 * gx]); N /= np.linalg.norm(N, axis=2, keepdims=True); kit.save(out + "/Pane_normal.png", N * .5 + .5); kit.save(out + "/Pane_rough.png", np.clip(.08 + .7 * frost * (1 - wet), 0, 1))


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    (fur(a[0]), pane(a[0])) if a[1] == "Fur" else run(a[0], a[1])
