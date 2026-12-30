"""El Silbón's Chilling Whistle: the strip from Shared/Config (Config.chill), and how well it has to be aimed, without Studio:
python3 tools/chill_test.py"""
import math, pathlib, random, re
R = pathlib.Path(__file__).resolve().parent.parent
text = (R / "scripts/ReplicatedStorage/Shared/Config.luau").read_text()
line = re.search(r'Name = "Chilling Whistle".*', text)[0]
num = lambda k: float(re.search(rf"\b{k} = ([\d.]+)", line)[1])
RANGE, WAVE, SLOW = num("Range"), num("Wave"), num("Slow")
W1, W2 = map(float, re.search(r"Wide = \{ ([\d.]+), ([\d.]+) \}", line).groups())
el = text[text.index("Config.Cryptids.ElSilbon = {"):]
REACH = float(re.search(r"\n\tReach = ([\d.]+)", el)[1])
SPRINT = 19.5
def meets(far, across, away, aim):  # they stand `far` ahead of him and run; he aims `aim` degrees beside straight at them
    a = math.radians(aim); t = 0
    while t < RANGE / WAVE:
        t += 1 / 60
        x, z = across * t, far + away * t
        along, side = z * math.cos(a) + x * math.sin(a), abs(x * math.cos(a) - z * math.sin(a))
        if along <= t * WAVE:
            return 0 < along <= RANGE and side <= W1 + (W2 - W1) * along / RANGE
    return False
assert RANGE > 4 * REACH and 2 * W2 < 2 * REACH, "longer than the blow, narrower than it"
assert meets(60, 0, 0, 0) and not meets(72, 0, 0, 0)
assert meets(46, 0, SPRINT, 0) and not meets(49, 0, SPRINT, 0)          # straight away from him
assert not meets(30, SPRINT, 0, 0), "straight at somebody who runs across misses"
assert meets(30, SPRINT, 0, math.degrees(math.atan2(10, 30))), "ahead of them hits"
random.seed(1)
print(f"{RANGE:.0f} studs long, {2 * W1:.0f} to {2 * W2:.0f} wide, the blow reaches {REACH}")
for off in (3, 6, 10):
    print(f"aim off by about {off} degrees:", ", ".join(f"{far} studs {sum(meets(far, 0, SPRINT, random.gauss(0, off)) for _ in range(2000)) / 20:.0f} %" for far in (15, 25, 35, 45)))
print("chill ok")
