"""The touch buttons under the right thumb: does one lie on another, in any situation? No Studio needed.
   python tools/thumbs.py        reads View.Spot in Client/View.luau, checks every situation below on five screens. Ends with 1 if something is wrong.
Measured as squares, because that is what a finger hits, also in the corners of a round button. A new button: give it a place in View.Spot and add it to the situations it can appear in."""
import re, sys, pathlib
src = (pathlib.Path(__file__).parent.parent / "scripts/ReplicatedStorage/Client/View.luau").read_text(encoding="utf8")
table = re.search(r"^View\.Spot = \{(.*?)^\}", src, re.S | re.M).group(1)
table = re.sub(r"--.*", "", table)
SPOT = {n: (float(x), float(y), float(w)) for n, x, y, w in re.findall(r"(\w+) = \{ *(-?[\d.]+), *(-?[\d.]+), *([\d.]+) *\}", table)}
LEAST = float(re.search(r"^local LEAST = ([\d.]+)", src, re.M).group(1))
APART, FINGER = 6, 44  # units between two; pixels a finger needs
WALK = ["Sprint", "Stun", "Flashlight", "Drop", "Call", "Help"]
TOGETHER = {
    "a survivor walks": ["Main", "Crouch"] + WALK,                    # Main = Climb or Pull
    "a survivor holds the breath": ["Main", "Side"] + WALK,           # Main = Breath, Side = Climb
    "a survivor at a task": ["Work", "Leave", "Stun", "Call"],
    "at a task while the Wendigo hungers": ["Hush", "Work", "Leave", "Stun", "Call"],
    "in the chain": ["Work", "Leave", "Stun"],
    "a monster": ["Attack", "Ability", "Second"],
    "the Skinwalker as somebody else": ["Tear", "Back", "Sprint", "Crouch", "Flashlight", "Call"],
    "watching": ["Next"],
}
# the safe area of each, not the whole screen
SCREENS = {"667x375": (667, 375), "844x390, notch": (750, 369), "780x360": (685, 338), "tablet 1024x768": (1024, 748), "tablet 1366x1024": (1366, 1004)}
bad, used = [], set()
for when, names in TOGETHER.items():
    used |= set(names)
    for i, a in enumerate(names):
        for b in names[i + 1:]:
            (x, y, w), (u, v, z) = SPOT[a], SPOT[b]
            free = max(abs(x - u), abs(y - v)) - (w + z) / 2
            if free < APART:
                bad.append(f"{when}: {a} and {b} are {free:.0f} apart, {APART} is the least")
for name, (w, h) in SCREENS.items():
    s = max(LEAST, min(max(min(h / 720, w / 1000), 0.5), 1.8))
    left = max(-x + d / 2 for x, y, d in SPOT.values()) * s
    top = max(-y + d / 2 for x, y, d in SPOT.values()) * s
    small = min(d for x, y, d in SPOT.values()) * s
    print(f"{name}: scale {s:.2f}, the buttons take {left:.0f} x {top:.0f} pixels, the smallest is {small:.0f}")
    if left > w * 0.5: bad.append(f"{name}: they reach over the middle, into the half of the stick")
    if top > h - 58: bad.append(f"{name}: they reach into the top bar")
    if small < FINGER: bad.append(f"{name}: the smallest button is {small:.0f} pixels")
    for n, (x, y, d) in SPOT.items():
        if -x < d / 2 or -y < d / 2: bad.append(f"{n} sticks out of the screen")
bad += [f"{n} is in no situation here: when can it be seen?" for n in SPOT if n not in used]
print("\n".join(dict.fromkeys(bad)) or f"{len(SPOT)} buttons, {len(TOGETHER)} situations: nothing touches")
sys.exit(bool(bad))
