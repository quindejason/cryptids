"""The falling cloth (skin.py) as bones: Roblox can't play a simulation, but it can move a skin with bones. Finds BONES groups of points that move together, one rigid move for each
in every picture, and up to four of them for each point (smooth skinning decomposition). It rests as it lies at the end, because that is what people look at longest.
skin_bones.py -- OUT [last frame]
  OUT/skin/EmptySkin.glb     Head, Top, Arms, Legs, Shoes and Inside, each with the bones it needs. Vertex colours: folds are darker (Roblox multiplies them with the part's colour)
  OUT/skin/EmptySkin.luau    the moves, for Cinema/EmptySkin"""
import sys, os, base64
import numpy as np
from scipy.optimize import nnls
from scipy.spatial import cKDTree
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import bpy, kit
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
a = sys.argv[sys.argv.index("--") + 1:]
out, LAST = a[0], int(a[1]) if len(a) > 1 else 54
BONES, STEP, FPS = 40, 2, 60
D = np.load(out + "/skin/sim.npz"); F, tri, reg = D["F"][:LAST + 1:STEP].astype(float), D["tri"], D["reg"]
T, N = F.shape[:2]
rest = F[-1]
rng = np.random.default_rng(1)

# groups to begin with: points that are close on the body and stay together
X = np.concatenate([(F - F.mean(1, keepdims=True)).transpose(1, 0, 2).reshape(N, -1) / np.sqrt(T), F[0] * 1.2], 1)
C = [X[rng.integers(N)]]
for _ in range(BONES - 1):
    C.append(X[np.argmax(np.min([((X - c) ** 2).sum(1) for c in C], 0))])
C = np.array(C)
for _ in range(25):
    L = np.argmin(((X[:, None] - C[None]) ** 2).sum(2), 1)
    C = np.array([X[L == k].mean(0) if (L == k).any() else C[k] for k in range(BONES)])
W = np.zeros((N, BONES)); W[np.arange(N), L] = 1


def rigid(P, Q, w):
    s = w.sum(); cp, cq = (P * w[:, None]).sum(0) / s, (Q * w[:, None]).sum(0) / s
    U, _, V = np.linalg.svd(((P - cp) * w[:, None]).T @ (Q - cq))
    R = V.T @ np.diag([1, 1, np.sign(np.linalg.det(V.T @ U.T))]) @ U.T
    return R, cq - R @ cp


for turn in range(9):
    Rs, ts = np.zeros((BONES, T, 3, 3)), np.zeros((BONES, T, 3))
    moved = np.einsum("nk,ktn->tn", W, np.zeros((BONES, T, N))) if False else None
    for k in range(BONES):
        on = W[:, k] > 1e-3
        for f in range(T):
            if on.sum() < 3:
                Rs[k, f] = np.eye(3); continue
            Rs[k, f], ts[k, f] = rigid(rest[on], F[f][on], W[on, k] ** 2 if turn else W[on, k])
    A = np.einsum("ktij,nj->nkti", Rs, rest) + ts[None]                       # where each bone alone would take each point
    e = ((A - F.transpose(1, 0, 2)[:, None]) ** 2).sum((2, 3))
    W[:] = 0
    for n in range(N):
        c = np.argsort(e[n])[:7]
        M = np.concatenate([A[n, c].reshape(len(c), -1).T, 30 * np.ones((1, len(c)))]); y = np.append(F[:, n].ravel(), 30)
        w, _ = nnls(M, y)
        top = np.argsort(w)[-4:]
        w2, _ = nnls(M[:, top], y)
        W[n, c[top]] = w2 / max(w2.sum(), 1e-9)
    err = np.linalg.norm(np.einsum("nk,nkti->nti", W, A) - F.transpose(1, 0, 2), axis=2)
    print("round %d: mean %.3f, 99%% %.3f studs" % (turn, err.mean(), np.quantile(err, .99)))
np.savez_compressed(out + "/skin/bones.npz", W=W, Rs=Rs, ts=ts, rest=rest, tri=tri, reg=reg)

# folds: how much sky a point of the resting skin sees
kit.fresh()
tree = BVHTree.FromPolygons([Vector(p) for p in rest], [tuple(int(i) for i in t) for t in tri])
nr = np.zeros((N, 3)); fn = np.cross(rest[tri[:, 1]] - rest[tri[:, 0]], rest[tri[:, 2]] - rest[tri[:, 0]])
for i in range(3):
    np.add.at(nr, tri[:, i], fn)
nr /= np.linalg.norm(nr, axis=1, keepdims=True) + 1e-9
ways = rng.normal(size=(40, 3)); ways /= np.linalg.norm(ways, axis=1, keepdims=True)
sky = np.zeros(N)
for n in range(N):
    q = Vector(rest[n] + nr[n] * .03)
    good = [w for w in ways if w @ nr[n] > .1]
    sky[n] = np.mean([tree.ray_cast(q, Vector(w), 1.3)[0] is None for w in good])
E = np.concatenate([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]]); E = np.concatenate([E, E[:, ::-1]])
def soft(v, k):
    d = np.bincount(E[:, 0], minlength=N)
    for _ in range(k):
        v = .5 * v + .5 * np.bincount(E[:, 0], v[E[:, 1]], N) / np.maximum(d, 1)
    return v
curl = -np.einsum("ij,ij->i", nr, np.stack([soft(rest[:, i], 1) for i in range(3)], 1) - rest)         # ridges +, creases -
shade = np.clip(.42 + .58 * soft(sky, 2) + np.clip(soft(curl, 1) * 9, -.22, .16), .2, 1) * (1 + rng.normal(0, .02, N))
q = tri[reg[tri].min(1) != reg[tri].max(1)].ravel(); shade[np.unique(q)] *= .82                       # hems
edges = {}
for x, y in np.sort(np.concatenate([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]]), 1):
    edges[(x, y)] = edges.get((x, y), 0) + 1
rim = np.unique([v for k, c in edges.items() if c == 1 for v in k])
fr = np.array([np.bincount(reg[t]).argmax() for t in tri])

NAMES = ["Head", "Top", "Arms", "Legs", "Shoes"]
near = cKDTree(F[0][rim])
inner = fr[:, None] == np.array([0, 1])[None]
inside = tri[inner.any(1) | (near.query(F[0][tri].mean(1))[0] < 1.1)]
piv = np.array([(rest * W[:, [k]]).sum(0) / max(W[:, k].sum(), 1e-9) for k in range(BONES)])


def piece(name, faces, col, back=False):
    use, inv = np.unique(faces, return_inverse=True); f = inv.reshape(-1, 3)
    p = rest[use] - (nr[use] * .025 if back else 0)
    ob = kit.mesh_from(name, p, f[:, ::-1] if back else f)
    at = ob.data.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    ob.data.color_attributes.render_color_index = 0
    vi = np.empty(len(ob.data.loops), np.int32); ob.data.loops.foreach_get("vertex_index", vi)
    c = np.repeat(np.clip(col[use][vi], 0, 1)[:, None], 4, 1); c[:, 3] = 1
    at.data.foreach_set("color_srgb", c.astype(np.float32).ravel())
    w = W[use]; bones = np.nonzero(w.sum(0) > 1e-6)[0]
    arm = bpy.data.objects.new(name + "Rig", bpy.data.armatures.new(name + "Rig")); bpy.context.scene.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm; bpy.ops.object.mode_set(mode="EDIT")
    for k in bones:
        b = arm.data.edit_bones.new("%s%02d" % (name, k)); b.head, b.tail = Vector(piv[k]), Vector(piv[k]) + Vector((0, 0, .3))
    bpy.ops.object.mode_set(mode="OBJECT")
    for k in bones:
        g = ob.vertex_groups.new(name="%s%02d" % (name, k))
        for i in np.nonzero(w[:, k] > 1e-4)[0]:
            g.add([int(i)], float(w[i, k]), "REPLACE")
    ob.parent = arm; ob.modifiers.new("a", "ARMATURE").object = arm
    m = bpy.data.materials.get("Skin") or bpy.data.materials.new("Skin"); ob.data.materials.append(m)
    print(name, len(f), "triangles", len(bones), "bones")
    return bones


for i, n in enumerate(NAMES):
    piece(n, tri[fr == i], shade)
piece("Inside", inside, .45 + .55 * shade, True)
bpy.ops.export_scene.gltf(filepath=out + "/skin/EmptySkin.glb", export_format="GLB", export_yup=True, export_skins=True, export_animations=False, export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_materials="EXPORT", export_normals=True)

# the moves. Blender (x right as you look at him from the front.., front -y, up z) -> Roblox (x, y up, front -z) : (-x, z, y)
M = np.array([[-1, 0, 0], [0, 0, 1], [0, 1, 0]], float)
rows = []
for f in range(T):
    for k in range(BONES):
        R = M @ Rs[k, f] @ M.T
        p = M @ (Rs[k, f] @ piv[k] + ts[k, f])
        w = np.sqrt(max(0, 1 + np.trace(R))) / 2
        qx = np.array(Matrix(R.tolist()).to_quaternion())                      # w x y z
        rows += [*p / 10, *(qx * (1 if qx[0] >= 0 else -1))]
v = np.clip(np.round(np.array(rows) * 32000), -32767, 32767).astype("<i2")
P = np.clip(np.round((piv @ M.T) / 10 * 32000), -32767, 32767).astype("<i2")
open(out + "/skin/EmptySkin.luau", "w").write('''-- How an empty skin falls: %d bones, %d pictures, %d a second, from a cloth simulation. Written by art/source/skinwalker/skin_bones.py, don't change it here.
-- data: for each picture and each bone its place (tenths of a stud / 32000) and its turn (w x y z / 32000), from where he stood, on the ground, looking to -Z. rest: where each bone is at the end.
return { bones = %d, n = %d, fps = %d, data = "%s", rest = "%s" }
''' % (BONES, T, FPS // STEP, BONES, T, FPS // STEP, base64.b64encode(v.tobytes()).decode(), base64.b64encode(P.tobytes()).decode()))
print("luau", os.path.getsize(out + "/skin/EmptySkin.luau"), "glb", os.path.getsize(out + "/skin/EmptySkin.glb"))
