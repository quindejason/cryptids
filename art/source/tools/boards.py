"""Every board of every model, for clash.py: which things of a map stick into each other.
blender -b -P tools/boards.py -- <out folder>      (from art/source)   writes <out>/boards.pkl:
{ model: [ (points (n, 3) in Roblox axes, leaf or not) ] }"""
import sys, os, pickle
sys.path.insert(0, os.path.join(os.getcwd(), "tools"))
sys.path.insert(0, os.path.join(os.getcwd(), "fork"))
import numpy as np
import kit, calm, forge, importlib

out = sys.argv[sys.argv.index("--") + 1]
kit.fresh()
every = {}
for file in ("houses", "wood", "gear"):
    props = importlib.import_module(file).PROPS
    sys.modules.pop(file)                                    # the old workshop has files of the same names
    for name, make in list(props.items()):
        try:
            shapes = make()
        except Exception as e:
            print("NOT MADE", name, e)
            continue
        rows = []
        for s in shapes:
            if not s.p:
                continue
            ids = s.ids if len(s.ids) == len(s.p) else range(len(s.p))
            green, at = {}, 0
            box = {}
            for i, p in zip(ids, s.p):
                box.setdefault(i, []).append(p)
            owner = np.repeat(np.array(list(ids)), [len(p) for p in s.p])
            for f, uv in zip(s.f, s.uv):
                if not s.leaf and owner[f[0]] not in green:
                    green[owner[f[0]]] = forge.find(sum(t[1] for t in uv) / len(uv))[0] == "Green"
            for i, ps in box.items():
                p = np.unique(np.round(np.concatenate(ps), 3), axis=0)
                rows.append((np.stack([-p[:, 0], p[:, 2], p[:, 1]], 1).astype(np.float32), bool(s.leaf or green.get(i, False))))
        every[name] = rows
pickle.dump(every, open(os.path.join(out, "boards.pkl"), "wb"))
print("BOARDS", len(every), "models", sum(len(v) for v in every.values()), "boards")
