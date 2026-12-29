"""graft_map.py BASE.rbxlx DONOR.rbxlx MapId OUT.rbxlx [keep] : a test copy with BASE's scripts and hall and DONOR's map (with its terrain).
BASE's own maps go unless the fifth word is keep. Closed files only, never the shared place."""
import re, sys
base, donor = (open(p, encoding="utf8", newline="").read() for p in sys.argv[1:3])
name, out = sys.argv[3], sys.argv[4]
TOK = re.compile(r'<Item class="([^"]+)" referent="([^"]+)">|</Item>|<string name="Name">([^<]*)</string>')

def spans(t, wanted):
    """path -> (start, end) of whole items"""
    stack, found = [], {}
    for m in TOK.finditer(t):
        if m.group(1):
            stack.append([m.start(), None])
        elif m.group(3) is None:
            path = "/".join(x[1] or "?" for x in stack)
            at = stack.pop()[0]
            if any(re.fullmatch(w, path) for w in wanted):
                found[path] = (at, m.end())
        elif stack and stack[-1][1] is None:
            stack[-1][1] = m.group(3)
    return found

b = spans(base, ["Workspace/Maps/[^/]+", "Workspace/Terrain"])
d = spans(donor, ["Workspace/Maps/" + re.escape(name), "Workspace/Terrain"])
new = donor[slice(*d["Workspace/Maps/" + name])]
ground = donor[slice(*d["Workspace/Terrain"])]
both = set(re.findall(r'referent="([^"]+)"', new + ground)) & set(re.findall(r'referent="([^"]+)"', base))
print("same ids in both:", len(both))
for r in both:
    new = new.replace(r, r + "G")
cuts = []
maps = sorted(v for k, v in b.items() if k != "Workspace/Terrain")
keep = len(sys.argv) > 5
for i, (a, z) in enumerate(maps):
    cuts.append((a, z, (base[a:z] if keep else "") + (new if i == 0 else "")))
g = b["Workspace/Terrain"]
print("terrain: base", g[1] - g[0], "donor", len(ground))
if not keep:
    old = re.search(r'referent="([^"]+)"', base[g[0]:g[1]]).group(1)
    ground = re.sub(r'referent="[^"]+"', f'referent="{old}"', ground, count=1)
    cuts.append((g[0], g[1], ground))
for a, z, s in sorted(cuts, reverse=True):
    base = base[:a] + s + base[z:]
# the shared data (meshes, unions) at the end of the file, by its key
have = set(re.findall(r'<SharedString md5="([^"]+)">', base))
add = [m.group(0) for m in re.finditer(r'<SharedString md5="([^"]+)">.*?</SharedString>', donor, re.S) if m.group(1) not in have and m.group(1) in new + ground]
i = base.rindex("</SharedStrings>")
base = base[:i] + "\n".join(add) + "\n" + base[i:]
print("shared data added:", len(add), "| removed maps:", 0 if keep else len(maps))
open(out, "w", encoding="utf8", newline="").write(base)
