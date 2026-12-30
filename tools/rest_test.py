"""Speeds, pauses and cooldowns of the six monsters by survivors, from Shared/Config as it is in scripts/ and as it was in another commit, without Studio:
python3 tools/rest_test.py [old commit, 556b662a = version 744]   (needs `luau` in the PATH). a9e8270e is version 722, whose pauses have to be the ones of today."""
import subprocess, sys, tempfile, pathlib, json, re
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
		table.insert(parts, string.format('["%s",%d,%.3f,%.3f,%.3f,%.3f,%.3f,"%s","%s"]', id, n, info.Speed * Config.group("Pace", n, id), Config.Hurt.Slow * k, Config.Hurt.Rest * k, rest(info.Ability), rest(info.Second), info.Ability.Name, info.Second.Name))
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
    assert r[3] <= o[3] + 1e-6 and r[4] <= o[4] + 1e-6, (id, n, "a cooldown got longer")
    assert n < 3 or r[3] < new[id, n - 1][3] and r[4] < new[id, n - 1][4], (id, n, "not shorter with one more")
# Brady, 30 Dec 2026: everybody's average is El Silbon's speed, 80 % on foot and 20 % with what makes them faster
text = (R / P).read_text()
def of(id, pattern):
    at = [m.start() for m in re.finditer(rf"\n(\t|Config\.Cryptids\.){id} = {{", text)][-1]
    return float(re.search(pattern, text[at:], re.S)[1])
SPEED = r"\n\t+Speed = ([\d.]+)"
foot = {id: of(id, SPEED) for id in ("Bigfoot", "Yeti", "ElSilbon", "Wendigo", "Krampus", "Double")}
mean = {id: v for id, v in foot.items()}
mean["Wendigo"] += 0.2 * of("Wendigo", r'Name = "Hunger".*?Add = ([\d.]+)')
mean["Yeti"] = 0.8 * foot["Yeti"] + 0.2 * of("Yeti", r'Name = "Snow Burrow".*?Speed = ([\d.]+)')
lunge = [of("Double", rf'Name = "Lunge".*?\b{k} = ([\d.]+)') for k in ("Far", "Air", "Windup", "Cooldown")]
mean["Double"] += (lunge[0] - foot["Double"] * (lunge[1] + lunge[2] / 2)) / lunge[3] # half of the wind-up counts as lost
print("on foot:", foot, " average:", {id: round(v, 2) for id, v in mean.items()})
assert foot["Yeti"] == 15.75, "Brady's own number: burrowing doesn't work everywhere"
assert all(abs(v - foot["ElSilbon"]) < 0.06 for id, v in mean.items() if id != "Yeti"), mean
print("everybody's average but the Yeti's is El Silbon's speed, pauses are those of 722, no cooldown is longer than before, every further survivor makes them shorter")
