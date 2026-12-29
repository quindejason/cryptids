"""DevTools/Unseen without Studio: solid blocks with nothing drawn where they stand, read out of a saved .rbxlx copy.
    python unseen.py <copy>.rbxlx <map> [plant]      map as in workspace.Maps: Bigfoot, Yeti, Wendigo, Krampus, ElSilbon, Double
"plant" adds a block it has to find (PLANTED). About 20 s a map, needs numpy.
It has no ground under it, so it also names floors and roofs nobody can bump into: look at the height. Walls the scripts put up during a round aren't in the file. """
import sys, math, collections
import xml.etree.ElementTree as ET
import numpy as np
f, want = sys.argv[1], sys.argv[2]; plant = len(sys.argv) > 3
PART = {'Part','MeshPart','WedgePart','CornerWedgePart','TrussPart','UnionOperation','Seat','SpawnLocation','NegateOperation','VehicleSeat','PartOperation'}
PURPOSE = {'Border','Ward','Barrier','Wall'}
root = ET.parse(f).getroot()
def kids(i): return [c for c in i if c.tag == 'Item']
def props(i):
    p = i.find('Properties'); return {} if p is None else {c.get('name'): c for c in p}
def name(i):
    n = props(i).get('Name'); return n.text if n is not None else ''
def find(i, n):
    for k in kids(i):
        if name(k) == n: return k
ws = next(i for i in kids(root) if i.get('class') == 'Workspace')
m = find(find(ws, 'Maps'), want)
drawn, solid = [], []
def walk(i, path):
    for k in kids(i):
        p = props(k); n = p['Name'].text if 'Name' in p else ''
        if k.get('class') in PART:
            g = lambda a, d: p[a].text if a in p else d
            tr = float(g('Transparency', '0'))
            cc = g('CanCollide', 'true') == 'true'
            c = p['CFrame']; v = {e.tag: float(e.text) for e in c}
            s = p.get('size') if 'size' in p else p.get('Size')
            s = np.array([float(s.find(a).text) for a in 'XYZ'])
            pos = np.array([v['X'], v['Y'], v['Z']]); R = np.array([[v['R%d%d' % (r, q)] for q in range(3)] for r in range(3)])
            row = (path + '/' + n, pos, R, s)
            if tr < 0.95: drawn.append(row)
            elif cc and n not in PURPOSE and path.split('/')[-1] not in PURPOSE: solid.append(row)
        walk(k, path + '/' + n)
walk(m, want)
CELL, NEAR = 12, 0.7
grid = collections.defaultdict(list)
for j, (_, pos, R, s) in enumerate(drawn):
    h = np.abs(R) @ (s / 2) + NEAR
    for x in range(math.floor((pos[0]-h[0])/CELL), math.floor((pos[0]+h[0])/CELL)+1):
        for z in range(math.floor((pos[2]-h[2])/CELL), math.floor((pos[2]+h[2])/CELL)+1): grid[x, z].append(j)
P = np.array([d[1] for d in drawn]); Rs = np.array([d[2] for d in drawn]); S = np.array([d[3] for d in drawn]) / 2 + NEAR
def share(pos, R, s):
    near = 0
    for x in (-1,0,1):
        for y in (-1,0,1):
            for z in (-1,0,1):
                at = pos + R @ (s / 2 * np.array([x,y,z]))
                js = grid.get((math.floor(at[0]/CELL), math.floor(at[2]/CELL)))
                if js:
                    l = np.einsum('nij,ni->nj', Rs[js], at - P[js])
                    if (np.abs(l) < S[js]).all(1).any(): near += 1
    return near / 27
if plant:
    # a block in free air over a random spot far from anything drawn
    c = P.mean(0)
    rng = np.random.default_rng(1)
    for _ in range(9999):
        at = c + rng.uniform(-150, 150, 3) * [1, 0, 1]
        if share(at, np.eye(3), np.array([6., 6., 1.])) == 0:
            solid.append(('PLANTED', at, np.eye(3), np.array([6., 6., 1.]))); break
print(want, 'drawn', len(drawn), 'unseen solid', len(solid))
c = P.mean(0); out = []
for n, pos, R, s in solid:
    q = share(pos, R, s)
    if q < 0.2: out.append((n, pos, R, s, q))
g = collections.Counter(o[0] for o in out)
print('  named', len(out))
for n, pos, R, s, q in out[:40]:
    print('  ', n[-60:], [round(float(a)) for a in pos], [round(float(a), 1) for a in s], round(q, 2))
