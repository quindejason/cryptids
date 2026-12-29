"""Names that are used but never made: python3 tools/undefined.py [files]   (default: all scripts). A script with one compiles, and then stops every frame:
Client/Start used `Menu` without its require (found 28 Dec 2026 by this). Rough on purpose: it looks at Name. , Name( and Name: only, and knows no scopes."""
import re, sys, glob
KNOWN = set("game workspace script math string table task os coroutine utf8 bit32 buffer debug vector Vector3 Vector2 CFrame Color3 UDim2 UDim Enum Instance Random RaycastParams OverlapParams TweenInfo NumberSequence NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint NumberRange BrickColor Ray Rect Region3 PhysicalProperties Content DateTime Font plugin shared _G self require pcall xpcall error warn print tick time wait typeof type tostring tonumber pairs ipairs next select unpack assert setmetatable getmetatable rawget rawset rawequal rawlen newproxy loadstring PathWaypoint Axes Faces FloatCurveKey RotationCurveKey SharedTable Secret CatalogSearchParams delay spawn settings elapsedTime UserSettings Vector3int16 and or not if then else elseif while do for in return function end local repeat until nil true false continue break export".split())
bad = 0
for f in sys.argv[1:] or sorted(glob.glob("scripts/**/*.luau", recursive=True)):
    s = open(f, encoding="utf8").read()
    s = re.sub(r"--\[(=*)\[.*?\]\1\]", "", s, flags=re.S); s = re.sub(r"\[(=*)\[.*?\]\1\]", '""', s, flags=re.S)
    s = re.sub(r'"(\\.|[^"\\\n])*"|\'(\\.|[^\'\\\n])*\'', '""', s); s = re.sub(r"--[^\n]*", "", s); s = re.sub(r"`[^`\n]*`", '""', s)
    made = set()
    for m in re.finditer(r"\blocal\s+(?:function\s+)?([\w ,:?.<>{}\[\]|]+)", s): made |= set(re.findall(r"\w+", m[1]))
    for m in re.finditer(r"\bfunction\b[^(\n]*\(([^)]*)\)", s): made |= set(re.findall(r"\w+", m[1]))
    for m in re.finditer(r"\bfor\s+([\w ,]+?)\s+(?:in|=)", s): made |= set(re.findall(r"\w+", m[1]))
    made |= set(re.findall(r"(?m)^\s*function\s+(\w+)\s*\(", s)) | set(re.findall(r"(?m)^\s*(\w+)\s*=(?!=)", s))
    for name in sorted({m[1] for m in re.finditer(r"(?<![\w.:])([A-Za-z_]\w*)(?=\s*[.:(\[])", s)} - made - KNOWN):
        line = s[:re.search(r"(?<![\w.:])" + name + r"\s*[.:(\[]", s).start()].count("\n") + 1
        print(f"{f}: {name} (about line {line})"); bad += 1
print(bad, "undefined")
sys.exit(bad > 0)
