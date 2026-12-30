"""Speeds, pauses and cooldowns of the six monsters by survivors, from Shared/Config as it is in scripts/ and as it was in another commit, without Studio:
python3 tools/rest_test.py [old commit, 556b662a = version 744]   (needs `luau` in the PATH). a9e8270e is version 722, whose pauses after a hit have to be the ones of today.
Speeds (Brady, 29 Dec 2026, 23:43 ET): Wendigo, El Silbon and Krampus slower than they were, the other three faster, Bigfoot never slower than the Yeti, and what the Wendigo gets on top."""
import subprocess, sys, tempfile, pathlib, json
R = pathlib.Path(__file__).resolve().parent.parent
P = "scripts/ReplicatedStorage/Shared/Config.luau"
STUB = """
local any any = setmetatable({}, { __index = function() return any end, __call = function() return any end, __newindex = function() end })
local game = { GetService = function() return { IsStudio = function() return false end } end }
local Color3, Vector3, Vector2, CFrame, Enum, UDim2, script, workspace, Instance = any, any, any, any, any, any, any, any, any
local require = function() return any end
"""
def read(commit):
    text = subprocess.run(["git", "show", f"{commit}:{P}"], cwd=R, capture_output=True, text=True, check=True).stdout if commit else (R / P).read_text()
    src = STUB + "local Config = (function()\n" + text + "\nend)()\n" + """
local parts = {}
for _, id in { "Bigfoot", "Yeti", "ElSilbon", "Wendigo", "Krampus", "Double" } do
	local info = Config.Cryptids[id]
	for n = 1, 7 do
		local raw = RAW and { Naughty = true, Disguise = true } or {}
		local function rest(a) return (raw.Naughty and a.Name == "Naughty list" or raw.Disguise and a.Name == "Borrowed face") and a.Cooldown or Config.rest(id, a.Cooldown, n) end
		local k = Config.group("After", n, id)
		table.insert(parts, string.format('["%s",%d,%.3f,%.3f,%.3f,%.3f,%.3f,"%s","%s",%.2f,%.2f]', id, n, info.Speed * Config.group("Pace", n, id), Config.Hurt.Slow * k, Config.Hurt.Rest * k, rest(info.Ability), rest(info.Second), info.Ability.Name, info.Second.Name, info.Gust or 0, info.Second.Add or 0))
	end
end
print("[" .. table.concat(parts, ",") .. "]")
""".replace("RAW", "true" if commit else "false")
    with tempfile.NamedTemporaryFile("w", suffix=".luau") as f:
        f.write(src); f.flush()
        out = subprocess.run(["luau", f.name], capture_output=True, text=True)
    assert out.returncode == 0, out.stderr + out.stdout
    return {(r[0], r[1]): r[2:] for r in json.loads(out.stdout)}
new, old, v722 = read(None), read(sys.argv[1] if len(sys.argv) > 1 else "556b662a"), read("a9e8270e")
print("speed, slow after a hit, next hit after, first ability, second ability: old > new")
for (id, n), r in new.items():
    o, was = old[id, n], v722[id, n]
    print(f"{id:9}{n}  " + "   ".join(f"{a:5.2f} > {b:5.2f}" for a, b in zip(o[:5], r[:5])) + f"   {r[5]}, {r[6]}")
    assert r[1:3] == was[1:3], (id, n, "not the pauses of 722", was)
    assert (r[0] < was[0]) == (id in ("Wendigo", "ElSilbon", "Krampus")), (id, n, "speed", was[0], r[0])
    assert r[3] <= o[3] + 1e-6 and r[4] <= o[4] + 1e-6, (id, n, "a cooldown got longer")
    assert n < 3 or r[3] < new[id, n - 1][3] and r[4] < new[id, n - 1][4], (id, n, "not shorter with one more")
print("the Wendigo, by itself, in the worst gust, and with Hunger on top (fastest 18.5):")
for n in range(1, 8):
    was, now = old["Wendigo", n], new["Wendigo", n]
    top = lambda r, k: min(r[0] + r[7] + k * r[8], 18.5)
    print(f"  {n}   {was[0]:.1f} {top(was, 0):.1f} {top(was, 1):.1f}  >  {now[0]:.1f} {top(now, 0):.1f} {top(now, 1):.1f}")
    assert top(now, 1) < top(was, 1) and new["Bigfoot", n][0] > new["Yeti", n][0]
    share = lambda r: r[0] + r[7] / 2 + (8 * r[8] - 3 * 4) / (8 + 1.3 + r[4]) # on average, if he uses it whenever he can, 4 slower for 3 s after it
    print(f"      on average with every Hunger used: {share(was):.2f} > {share(now):.2f}"); assert share(now) < share(was)
print("the pauses are those of 722, no cooldown is longer than before, every further survivor makes them shorter")
