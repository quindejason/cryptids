# scriptpack.py : ModuleScripts from files, packed into one .rbxm, so that long scripts get into Studio without being typed again.
#   python scriptpack.py out.rbxm Name=path.luau Name2=path2.luau
# Upload it as a Model (method/MAPS-REMAKE.md), then in the command bar: game:GetObjects("rbxassetid://<id>")[1] is a Folder with the scripts.
import struct, sys


def text(s):
    b = s.encode("utf8") if isinstance(s, str) else s
    return struct.pack("<I", len(b)) + b


def refs(v):
    """Numbers of the instances: differences, folded, their bytes laid side by side."""
    out, last = [], 0
    for x in v:
        d = x - last
        last = x
        out.append(struct.pack(">I", ((d << 1) ^ (d >> 31)) & 0xffffffff))
    return b"".join(bytes(q[i] for q in out) for i in range(4))


def chunk(name, data):
    return name.ljust(4, b"\0") + struct.pack("<III", 0, len(data), 0) + data


def pack(path, scripts, top="Pack"):
    n = len(scripts)
    kids = list(range(1, n + 1))
    out = b"<roblox!\x89\xff\r\n\x1a\n" + struct.pack("<Hii", 0, 2, n + 1) + b"\0" * 8
    out += chunk(b"INST", struct.pack("<i", 0) + text("Folder") + b"\0" + struct.pack("<i", 1) + refs([0]))
    out += chunk(b"INST", struct.pack("<i", 1) + text("ModuleScript") + b"\0" + struct.pack("<i", n) + refs(kids))
    out += chunk(b"PROP", struct.pack("<i", 0) + text("Name") + b"\x01" + text(top))
    out += chunk(b"PROP", struct.pack("<i", 1) + text("Name") + b"\x01" + b"".join(text(a) for a, _ in scripts))
    out += chunk(b"PROP", struct.pack("<i", 1) + text("Source") + b"\x01" + b"".join(text(s) for _, s in scripts))
    out += chunk(b"PRNT", b"\0" + struct.pack("<i", n + 1) + refs([0] + kids) + refs([-1] + [0] * n))
    out += chunk(b"END\0", b"</roblox>")
    open(path, "wb").write(out)


if __name__ == "__main__":
    rows = []
    for a in sys.argv[2:]:
        name, p = a.split("=", 1)
        rows.append((name, open(p, encoding="utf8").read().replace("\r\n", "\n")))
    pack(sys.argv[1], rows)
    print(len(rows), "scripts packed")
