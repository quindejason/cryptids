"""The drowned one, a look for the Skinwalker (199 Robux): what the shared tools need to know. Everything not named here is the Skinwalker's own (skinwalker/)."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from look import load
globals().update({k: v for k, v in vars(load("skinwalker", "spec")).items() if k.isupper()})
NAME = "DoubleDrowned"
PARTS = PARTS + ["Looker", "Peeper", "Lock", "Shell"]
SHEETS = {"Face": ["Head", "Eyes", "Teeth", "Looker", "Peeper", "Lock", "Shell"], "Skin": ["Body"]}
BUDGET = {**BUDGET, "Body": 9400, "Looker": 1500, "Peeper": 700, "Lock": 420, "Shell": 26}
SCALE = {**SCALE, "Looker": .85, "Peeper": 1.7, "Lock": 1.1, "Shell": 1.6}
SIZE = {**SIZE, "Eel": 512}
S, BASE, SHEET, WIDE = 90.2, 1000, 1024, 290
CLOSE = {"chest": ("front", (0, -.6, 6.35), 3.0, (900, 900)), "chest3": ("three", (0, -.4, 6.3), 3.2, (900, 900)), "side": ("left", (0, .2, 6.5), 3.0, (900, 900)), "face": ("front", (0, -1.2, 8.75), 1.5, (900, 900)), "face3": ("three", (0, -1.0, 8.7), 1.9, (900, 900)), "back": ("back", (0, .5, 6.8), 3.6, (900, 900)), "belly": ("front", (0, -.6, 5.55), 1.3, (900, 900)), "small": ("back", (0, .5, 5.6), 1.4, (900, 900)), "shoulder": ("back", (.8, .5, 7.6), 1.4, (900, 900))}
