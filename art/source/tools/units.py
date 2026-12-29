# units.py: reads which part belongs to which thing (attribute "Unit") out of test copies copies/t-<Map>.rbxlx and packs it as text for the shared place, whose parts had none. Run it in the folder that holds copies/. How it was matched: method/builds/step-two.md
import sys, base64, struct, os
import xml.parsers.expat as E
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from scriptpack import pack
rows = []
for m in ["Bigfoot", "ElSilbon", "Krampus", "Yeti", "Double", "Wendigo"]:
    st = []; out = []; n = [0, 0]
    cur = {"k": None, "sub": None, "cf": False}
    def start(t, a):
        if t == "Item":
            st.append({"c": a.get("class"), "n": "", "p": [0.0, 0.0, 0.0], "u": None})
        elif st:
            nm = a.get("name")
            if t in ("CoordinateFrame",) and nm == "CFrame": cur["cf"] = True
            elif cur["cf"] and t in ("X", "Y", "Z"): cur["k"] = t; cur["b"] = []
            elif t == "string" and nm == "Name": cur["k"] = "Name"; cur["b"] = []
            elif t == "BinaryString" and nm == "AttributesSerialize": cur["k"] = "At"; cur["b"] = []
    def data(d):
        if cur["k"]: cur["b"].append(d)
    def end(t):
        k = cur["k"]
        if t == "CoordinateFrame": cur["cf"] = False
        if k and t in ("X", "Y", "Z", "string", "BinaryString"):
            v = "".join(cur["b"]); cur["k"] = None; it = st[-1]
            if k == "Name": it["n"] = v
            elif k == "At":
                b = base64.b64decode(v); i = b.find(b"\x04\x00\x00\x00Unit")
                if i >= 0:
                    ty = b[i + 8]
                    it["u"] = struct.unpack("<d", b[i + 9:i + 17])[0] if ty == 6 else ("t%d" % ty)
            else: it["p"]["XYZ".index(k)] = float(v)
        if t == "Item":
            it = st.pop()
            path = [x["n"] for x in st]
            if it["c"] in ("Part", "MeshPart", "WedgePart", "UnionOperation", "TrussPart", "CornerWedgePart") and "Maps" in path[:2] and m in path and "Scenery" in path:
                n[0] += 1
                if it["u"] is not None:
                    n[1] += 1; s = path.index("Scenery"); top = path[s + 1] if len(path) > s + 1 else ""
                    out.append("%s\t%s\t%.2f\t%.2f\t%.2f\t%s" % (top, it["n"], *it["p"], int(it["u"]) if not isinstance(it["u"], str) else it["u"]))
    p = E.ParserCreate(); p.buffer_text = True; p.StartElementHandler = start; p.EndElementHandler = end; p.CharacterDataHandler = data
    with open("copies/t-%s.rbxlx" % m, "rb") as f: p.ParseFile(f)
    print(m, "parts", n[0], "with unit", n[1], out[:1], flush=True)
    buf = ""; k = 0
    for l in out:
        if len(buf) + len(l) > 180000: k += 1; rows.append(("%s_%d" % (m, k), buf)); buf = ""
        buf += l + "\n"
    k += 1; rows.append(("%s_%d" % (m, k), buf))
rows = [(a + "|0 ModuleScript", b) for a, b in rows]
pack("units.rbxm", rows); print(len(rows), os.path.getsize("units.rbxm"))
