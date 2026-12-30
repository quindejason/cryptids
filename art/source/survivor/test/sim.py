"""sim.py scene... : the real Client/Gait on made-up ground, 60 pictures a second. Prints what is wrong and writes <scene>.json for the pictures.
   What it looks for: feet that slide while they are down, feet in or above the ground, joints that snap, legs that don't reach, numbers that are no numbers."""
import sys, os, json, math, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from luau import *
from roblox import *
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../../scripts')).replace('\\', '/') + '/ReplicatedStorage'
S = 5.4 / 5.1; FPS = float(os.environ.get('FPS', 60))  # FPS=15: a weak phone
class Mod:  # script.Parent.Parent.Shared.Acts
    def __init__(s, path): s.__dict__['path'] = path
    def __getattr__(s, k):
        if k == 'Parent': return Mod(s.path.rsplit('/', 1)[0])
        return Mod(s.path + '/' + k)
    def GetChildren(s): return Tab(enumerate((Mod(s.path + '/' + f[:-5]) for f in sorted(os.listdir(s.path)) if f.endswith('.luau')), 1))
class Game:
    def __init__(s):
        s.world = World(); s.cam = Inst('Camera', 'CurrentCamera', None, CFrame=CF(V3(0, 5, 0))); s.world.CurrentCamera = s.cam
        s.state = Inst('Folder', 'State'); rs = Inst('RS', 'ReplicatedStorage'); s.state.Parent = rs; rs.kids.append(s.state)
        s.G = base(s.world, {'ReplicatedStorage': rs, 'RunService': NS(IsStudio=lambda *_: False, IsServer=lambda *_: False, IsClient=lambda *_: True)}); s.mods = {}
    def require(s, m, *_):
        if m.path not in s.mods:
            G = dict(s.G); G['script'] = m; G['require'] = s.require; s.mods[m.path] = load(m.path + '.luau', G)
        return s.mods[m.path]
v = lambda *a: V3(*a) * S
KINDS = {'': (1, 1, 1, 1, 1), 'slim': (1.22, 1.15, 1.05, .68, .8), 'small': (.74, .82, .85, .85, 1.35), 'wide': (.95, 1, 1, 1.25, 1)}  # legs, arms, torso, width, head
def body():
    lg, ar, to, wi, he = KINDS[os.environ.get('BODY', '')]; k0 = 5.1 / (2 * lg + 2 * to + 1.2 * he - .1) if os.environ.get('BODY') else 1; lg, ar, to, wi, he = (x * k0 for x in (lg, ar, to, wi, he))
    def scale(n, p):  # a length on this kind of body
        if n == 'HumanoidRootPart': return p
        y = lg if any(x in n for x in ('Leg', 'Foot')) else ar if any(x in n for x in ('Arm', 'Hand')) else he if n == 'Head' else to
        return (p[0] * (he if n == 'Head' else wi), p[1] * y, p[2] * (he if n == 'Head' else wi))
    c = Inst('Model', 'Survivor'); sizes = dict(HumanoidRootPart=(2, 2, 1), LowerTorso=(2, .4, 1), UpperTorso=(2, 1.6, 1), Head=(1.2, 1.2, 1.2))
    for q in ('Left', 'Right'): sizes.update({q + 'UpperArm': (1, 1.169, 1), q + 'LowerArm': (1, 1.052, 1), q + 'Hand': (1, .3, 1), q + 'UpperLeg': (1, 1.217, 1), q + 'LowerLeg': (1, 1.193, 1), q + 'Foot': (1, .3, 1)})
    P = {k: Inst('Part', k, c, Size=v(*scale(k, z)), CFrame=CF(), AssemblyLinearVelocity=V3(), Anchored=False, Position=V3()) for k, z in sizes.items()}
    c.PrimaryPart = P['HumanoidRootPart']; c.hips = 2.0 * S * lg; c.hum = Inst('Humanoid', 'Humanoid', c, HipHeight=c.hips)
    J = {}; L = []
    def j(n, a, pa, b, pb): J[n] = Inst('Motor6D', n, P[b], C0=CF(v(*((0, -1 * 1 + .4 - .4 * to, 0) if n == 'Root' else scale(a, pa)))), C1=CF(v(*((0, .2 - .4 * to + 0 * 1 - 0, 0) if n == 'Root' else scale(b, pb)))), Transform=CF()); L.append((n, a, b))
    j('Root', 'HumanoidRootPart', (0, -1, 0), 'LowerTorso', (0, -.2, 0)); j('Waist', 'LowerTorso', (0, .2, 0), 'UpperTorso', (0, -.8, 0)); j('Neck', 'UpperTorso', (0, .8, 0), 'Head', (0, -.6, 0))
    for q, g in (('Left', -1), ('Right', 1)):
        j(q + 'Shoulder', 'UpperTorso', (g, .563, 0), q + 'UpperArm', (-.5 * g, .394, 0)); j(q + 'Elbow', q + 'UpperArm', (0, -.334, 0), q + 'LowerArm', (0, .259, 0)); j(q + 'Wrist', q + 'LowerArm', (0, -.501, 0), q + 'Hand', (0, .125, 0))
        j(q + 'Hip', 'LowerTorso', (.5 * g, -.2, 0), q + 'UpperLeg', (0, .421, 0)); j(q + 'Knee', q + 'UpperLeg', (0, -.401, 0), q + 'LowerLeg', (0, .379, 0)); j(q + 'Ankle', q + 'LowerLeg', (0, -.547, 0), q + 'Foot', (0, .102, 0))
    return c, P, J, L
SILL = (-12.0, .8, 2.9)
def scenes():
    a = dict
    return {
    'gears': [(1.2, 0), (1.8, 4.6), (2, 10.5), (2.2, 19.5, 0, 0, a(Sprinting=True)), (1.5, 10.5), (2, 0)],
    'corners': [(.6, 0), (1.2, 10.5), (1.2, 10.5, 90, 90), (1.2, 10.5), (1.4, 10.5, 180, 180), (1.2, 19.5), (1.2, 0)],
    'strafe': [(.6, 0), (1.6, 10.5), (1.6, 10.5, 90, 0), (1.6, 10.5, -90, 0), (1.6, 10.5, 180, 0), (1.6, 10.5, 135, 0), (1.2, 0)],
    'turning': [(1, 0), (1.4, 0, 0, 50), (1.4, 0, 0, 140), (1.4, 0, 0, 0), (1.6, 0, 0, -20)],
    'taps': [(.5, 0), (.15, 10.5), (.4, 0), (.12, 10.5, 90, 0), (.4, 0), (.2, 10.5, 180, 0), (.6, 0), (.1, 10.5), (.1, 0), (.1, 10.5), (.8, 0)],
    'creep': [(.8, 0), (1.4, 0, 0, 0, a(Crouch=True)), (2.4, 6.5, 0, 0, a(Crouch=True)), (1.2, 0, 0, 0, a(Crouch=True)), (1.4, 0)],
    'hurt': [(1.6, 0, 0, 0, a(Hurt=True)), (2.6, 10.5, 0, 0, a(Hurt=True)), (2, 19.5, 0, 0, a(Hurt=True)), (1.8, 0, 0, 0, a(Hurt=True))],
    'lamp': [(1, 0, 0, 0, a(LightOn=True)), (2.2, 10.5, 0, 0, a(LightOn=True)), (2, 19.5, 0, 0, a(LightOn=True)), (1, 0, 0, 0, a(LightOn=True, Pitch=.5)), (1, 0, 0, 0, a(LightOn=True, Pitch=-.5))],
    'carry': [(1, 0), (1.4, 0, 0, 0, a(Carrying='Bone', LightOn=True)), (2.4, 9.7, 0, 0, a(Carrying='Bone', LightOn=True)), (1.4, 0, 0, 0, a(Carrying='Bone', LightOn=True))],
    'tired': [(1.6, 19.5, 0, 0, a(Stamina=.3)), (1.6, 13.5, 0, 0, a(Stamina=0)), (4, 0, 0, 0, a(Stamina=.1)), (3, 0, 0, 0, a(Stamina=.9))],
    'throw': [(1, 0, 0, 0, a(LightOn=True)), (1.5, 0, 0, 0, a(LightOn=True, Using=True)), (.8, 10.5, 0, 0, a(LightOn=True)), (1.5, 10.5, 0, 0, a(LightOn=True, Using=True)), (1, 0, 0, 0, a(LightOn=True))],
    'flare': [(.8, 0, 0, 0, a(LightOn=True)), (1.2, 0, 0, 0, a(LightOn=True, Flare=1)), (.9, 10.5, 0, 0, a(LightOn=True)), (1.2, 10.5, 0, 0, a(LightOn=True, Flare=1)), (.9, 19.5, 0, 0, a(LightOn=True)), (1.2, 19.5, 0, 0, a(LightOn=True, Flare=1)), (.6, 0)],
    'flare2': [(.6, 0), (1.2, 0, 0, 0, a(Flare=1)), (.6, 0, 0, 0, a(Carrying='Bone', LightOn=True)), (1.2, 0, 0, 0, a(Carrying='Bone', LightOn=True, Flare=2)), (1.2, 10.5, 180, 0, a(LightOn=True, Flare=3)), (1.2, 6.5, 0, 0, a(Crouch=True, Flare=1)), (.8, 0)],
    'idle': [(20, 0)],
    'work1': [(.6, 0)] + [x for w in ('Dig', 'Turn', 'Pull', 'Hands') for x in ((3, 0, 0, 0, a(Working=w)), (.8, 0))],
    'work2': [(.6, 0)] + [x for w in ('Push', 'Paint', 'Strike', 'Shovel') for x in ((3, 0, 0, 0, a(Working=w)), (.8, 0))],
    'hide': [(.6, 0), (2.4, 0, 0, 0, a(Hiding='Closet', At=(3, 0, -2))), (.8, 0, 0, 0, a(At=(-3, 0, 2))), (2.4, 0, 0, 0, a(Hiding='Tent', Crouch=True, At=(2, 0, -3))), (.8, 0), (2.4, 0, 0, 0, a(Hiding='Log', Lies=True)), (1, 0)],
    'slope': [(.8, 0), (5.5, 10.5), (1.2, 0)], 'stairs': [(.8, 0), (3.6, 10.5), (1.2, 0)], 'drop': [(.5, 0), (3, 10.5), (1.2, 0)],
    'slow': [(.8, 0), (.7, 4), (1.5, 0, 0, 0, a(Vault='Slow')), (1.4, 0)], 'medium': [(.5, 0), (.6, 13), (.9, 0, 0, 0, a(Vault='Medium')), (1, 10.5), (.8, 0)],
    'fast': [(.4, 0), (.75, 19.5, 0, 0, a(Sprinting=True)), (.5, 0, 0, 0, a(Vault='Fast')), (1, 19.5, 0, 0, a(Sprinting=True)), (.6, 0)]}
smooth = lambda k: (lambda k: k * k * (3 - 2 * k))(min(max(k, 0), 1))
def run(name, G=None, dt=1 / FPS):
    way = scenes()[name]; g = Game(); w = g.world; f = V3
    if name == 'slope': w.boxes += [Box(V3(16, 4, 20), V3(0, -2, 5)), Box(V3(16, 2, 90), CF(V3(0, 0, -5)) * angles(math.radians(18)) * CF(V3(0, -1, -45)))]
    elif name == 'stairs': w.boxes += [Box(V3(16, 4, 60), V3(0, -2, 0))] + [Box(V3(16, .7 * (i + 1), 1.4), V3(0, .35 * (i + 1), -8 - 1.4 * i)) for i in range(20)] + [Box(V3(16, 14, 60), V3(0, 7, -65.3))]
    elif name == 'drop': w.boxes += [Box(V3(16, 6, 24), V3(0, 3, 4)), Box(V3(60, 4, 200), V3(0, -2, 0))]
    else: w.boxes += [Box(V3(400, 4, 400), V3(0, -2, 0))]
    vault = name in ('slow', 'medium', 'fast')
    if vault: w.boxes.append(Box(V3(16, SILL[2], SILL[1]), V3(0, SILL[2] / 2, SILL[0] - SILL[1] / 2)))
    c, P, J, L = body(); root = c.PrimaryPart
    Gait = g.require(Mod(REPO + '/Client/Gait')); VC = g.require(Mod(REPO + '/Shared/Config'))['Survivor']['Vault']
    steps = []; Gait['onFoot'] = lambda ch, side, at, how, *_: steps.append((round(Clock.now - 100, 3), side, how))
    Clock.now = 100.0; gait = Gait['new'](c, Tab(J)); assert gait, 'no gait'
    pos = f(0, 6 if name == 'drop' else 0, 0); vel = f(); vy = 0; yaw = 0; low = 0; pitch = 0; tall = c.hips + S
    if vault: pos = f(0, 0, SILL[0] + {'slow': 1.6, 'medium': 2.4, 'fast': 3.2}[name] + {'slow': 2.8, 'medium': 7.8, 'fast': 14.6}[name])
    frames = []; bad = dict(slide=[], ground=[], snap=[], reach=[], nan=0); last = lastv = None; lastfoot = [None, None]; t = 0
    for li, leg in enumerate(way):
        sec, sp, mv, face, ex = (list(leg) + [0, 0, {}][len(leg) - 2:])[:5]
        ex = dict(ex); at = ex.pop('At', None); va = ex.pop('Vault', None); lies = ex.pop('Lies', None); wantp = ex.pop('Pitch', 0)
        if at: pos = pos + f(*at)
        for k in ('Sprinting', 'Crouch', 'Hurt', 'LightOn', 'Carrying', 'Working', 'Using', 'Hiding', 'VaultFor'): c.SetAttribute(k, ex.get(k))
        fl = ex.get('Flare'); f0 = Clock.now  # 1 thrown, 2 with the right hand, 3 the arm waits 0.25 s for the server. Client/FlareThrow
        def flare(*_, f0=f0, fl=fl):
            t = Clock.now - f0; t = (min(t, .09) if t < .34 else t - .25) if fl == 3 else t
            return Multi((t, fl == 2)) if fl and t < .8 else Multi((None,))
        Gait['flare'] = flare
        c.SetAttribute('Stamina', ex.get('Stamina', 1)); frm = pos + f(0, tall, 0)
        if va: c.SetAttribute('VaultAt', Clock.now); c.SetAttribute('VaultFor', sec)
        for n in range(round(sec / dt)):
            Clock.now += dt; t += dt
            pitch += (wantp - pitch) * (1 - math.exp(-8 * dt)); c.SetAttribute('Pitch', pitch)
            d = f(-math.sin(math.radians(mv)), 0, -math.cos(math.radians(mv))); vel = vel + (d * sp - vel) * (1 - math.exp(-22 * dt))
            if sp == 0 and vel.Magnitude < .3: vel = f()
            c.hum.MoveDirection = d if sp and not os.environ.get('REMOTE') else f()
            q = math.radians(face) - yaw; q = math.atan2(math.sin(q), math.cos(q)); yaw += min(max(q, -9 * dt), 9 * dt)
            if va:
                k = min(1, (n + 1) * dt / sec); u = k if va == 'Fast' else k + (.06 if va == 'Medium' else .11) * math.sin(k * 2 * math.pi)
                end = SILL[0] - SILL[1] - VC['Beyond']; z = frm.Z + (end - frm.Z) * u; gone, begin, las = SILL[0] - z, SILL[0] - frm.Z, SILL[0] - end; over = SILL[2] + VC['Over']
                y = frm.Y + (over - frm.Y) * smooth((gone - begin) / max(.05, -.2 - begin)) if gone < -.2 else over if gone < SILL[1] + .2 else over + (tall - over) * ((gone - SILL[1] - .2) / max(.05, las - SILL[1] - .2)) ** 1.6
                pos = f(0, y - tall, z); cf = CF(f(0, y, z)); vel = f(0, 0, -(VC['Out'] if va == 'Fast' else 9 if va == 'Medium' else 3))
            else:
                pos = pos + vel * dt; r = w.Raycast(pos + f(0, 2.2, 0), f(0, -14, 0)); y = r['Position'].Y if r else 0
                if vy or pos.Y > y + .9:
                    vy -= 100 * dt; pos = pos + f(0, vy * dt, 0)
                    if pos.Y <= y: pos = f(pos.X, y, pos.Z); vy = 0
                else: pos = f(pos.X, pos.Y + (y - pos.Y) * (1 - math.exp(-18 * dt)), pos.Z)
                low += ((1.16 if ex.get('Crouch') else 0) - low) * (1 - math.exp(-16 * dt)); c.hum.HipHeight = c.hips - (1.16 if ex.get('Crouch') else 0)
                cf = CF(pos + f(0, tall - low, 0)) * angles(0, yaw, 0)
                if lies: cf = CF(pos + f(0, .75, 0)) * angles(0, yaw, 0) * angles(-math.pi / 2, 0, 0)
            root.CFrame = cf; root.Position = cf.p; root.AssemblyLinearVelocity = vel + f(0, vy, 0); g.cam.CFrame = CF(cf.p + f(0, 4, 12))
            T = Gait['step'](gait, dt, None)
            W = {'HumanoidRootPart': cf}
            for jn, a, b in L: W[b] = W[a] * J[jn].C0 * (T.get(jn) or CF()) * J[jn].C1.Inverse()
            if any(x != x for p in W.values() for x in p.m + (p.X, p.Y, p.Z)): bad['nan'] += 1; last = lastv = None; continue
            # joints: how fast each part turns in the world, and how much that changes from one picture to the next
            W0 = {k: p for k, p in W.items()}
            if last:
                vv = {k: (lambda a: a[0] * a[1])((last[k].Rotation.Inverse() * p.Rotation).axis()) for k, p in W0.items()}
                vp = {k: p.p - last[k].p for k, p in W0.items()}
                if lastv:
                    for k in vv:
                        jerk = math.degrees((vv[k] - lastv[0][k]).Magnitude); hop = (vp[k] - lastv[1][k]).Magnitude
                        if k != 'HumanoidRootPart' and (jerk > 9 or hop > .16): bad['snap'].append((round(jerk, 1), round(hop, 2), k, round(t, 2), li))
                lastv = (vv, vp)
            last = W0; lastroot = cf
            for i, q in enumerate(('Left', 'Right')):
                ft = gait['feet'][i + 1]; fw = W[q + 'Foot']; an0 = J[q + 'Ankle'].C1.p; hf = P[q + 'Foot'].Size; sole = fw * V3(0, -hf.Y / 2, 0); wantf = ft['ankle']
                miss = (fw * an0 - wantf).Magnitude
                if miss > .06: bad['reach'].append((round(miss, 2), q, round(t, 2), li))
                heel, toe = fw * V3(0, -hf.Y / 2, hf.Z / 2), fw * V3(0, -hf.Y / 2, -hf.Z / 2)
                for pt in (heel, toe):
                    r = w.Raycast(pt + f(0, 1.2, 0), f(0, -6, 0)); depth = (r['Position'].Y - pt.Y) if r else -9
                    if depth > .1: bad['ground'].append((round(depth, 2), q, round(t, 2), li))
                if os.environ.get('DBG') and float(os.environ['DBG'].split(',')[0]) <= t <= float(os.environ['DBG'].split(',')[1]) and q[0] in os.environ['DBG'].split(',')[2]:
                    bs = lambda p: p - V3(cf.X, 0, cf.Z)
                    hp = W['LowerTorso'] * v(.5 * (-1 if i == 0 else 1), -.2, 0); an = fw * an0
                    print(f"{t:.3f} {q[0]} {gait['key']:9} ph {gait['phase']:.2f} hip {bs(hp)} ankle {bs(an)} want {bs(ft['want'])} off {ft['off']} lift {ft.get('lift') or 0:.2f} over {ft.get('over') or 0:.2f} h {ft['h']:.2f} down {ft['down']} step {bool(ft.get('step'))} hop {bool(ft.get('hop'))} sunk {gait['sunk']:.2f} low {gait['low']:.2f} dist {(an - hp).Magnitude:.2f}")
                state = bool(ft['down']) and not ft.get('step') and not ft.get('hop')
                if state and lastfoot[i] is not None:
                    up = fw.LookVector.Y; j = 3 if up < -.12 or lastfoot[i][0].LookVector.Y < -.12 else 2 if up > .12 or lastfoot[i][0].LookVector.Y > .12 else 1  # it rolls over the toes: what has to stay is the part on the ground
                    m = (((None, sole, heel, toe)[j] - lastfoot[i][j]) * f(1, 0, 1)).Magnitude
                    if m > .03: bad['slide'].append((round(m, 3), q, round(t, 2), li))
                lastfoot[i] = (fw, sole, heel, toe) if state else None
            if len(frames) % 1 == 0: frames.append({'t': round(t, 3), 'leg': li, 'key': gait['key'], 'parts': {k: [round(x, 4) for x in (p.X, p.Y, p.Z) + p.m] for k, p in W.items() if k != 'HumanoidRootPart'}})
    boxes = [[b.size.X, b.size.Y, b.size.Z, b.cf.X, b.cf.Y, b.cf.Z, *b.cf.m] for b in w.boxes]
    os.makedirs(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'out'), exist_ok=True); json.dump({'boxes': boxes, 'sizes': {k: [p.Size.X, p.Size.Y, p.Size.Z] for k, p in P.items()}, 'frames': frames}, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), f"out/{name}{os.environ.get('BODY', '')}{'' if FPS == 60 else int(FPS)}.json"), 'w'))
    n = len(frames); print(f'== {name}: {n} pictures, not a number {bad["nan"]}, steps heard {len(steps)}, rays a picture {w.rays / max(n, 1):.1f}')
    for k in ('slide', 'ground', 'reach', 'snap'):
        b = sorted(bad[k], key=lambda x: -(x[0] / 9 + x[1] / .16) if k == 'snap' else -x[0]); print(f'   {k:7} {len(b):4}  worst: ' + '  '.join(map(str, b[:5])))
if __name__ == '__main__':
    for n in sys.argv[1:]:
        t0 = time.time()
        try: run(n)
        except Exception as e: print(f'== {n}: BROKEN {where(e)}')
        print(f'   {time.time() - t0:.1f} s', flush=True)
