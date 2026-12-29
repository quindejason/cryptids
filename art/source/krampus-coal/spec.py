"""Coal sack, a look for Krampus (199 Robux): what the shared tools need to know. Everything not named here is Krampus's own."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from look import load
globals().update({k: v for k, v in vars(load("krampus", "spec")).items() if k.isupper()})
NAME = "KrampusCoal"
PARTS = PARTS + ["Stove", "Grip"]
SHEETS = {"Face": ["Head", "Jaw", "Tongue", "Horns"], "Hide": ["Torso", "LeftArm", "ClawLeg", "HoofLeg", "Stove", "Grip"]}
BUDGET = {**BUDGET, "Head": 4400, "Horns": 3000, "Torso": 1300, "Stove": 4600, "Grip": 1300}
SCALE = {**SCALE, "Torso": .40, "Stove": 1.7, "Grip": 1.5}
CLOSE = {**CLOSE, "stove": ("front", (0, -1.2, 6.2), 3.0, (900, 900)), "stove3": ("three", (0, -1.2, 6.3), 3.4, (900, 900))}
