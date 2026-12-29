"""Black ice, a look for the Yeti (199 Robux): what the shared tools need to know. Everything not named here is the Yeti's own."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from look import load
globals().update({k: v for k, v in vars(load("yeti", "spec")).items() if k.isupper()})
NAME = "YetiIce"
PARTS = PARTS + ["Case", "Climber"]
SHEETS = {"Face": ["Head", "Upper", "Lower", "Climber"], "Hide": ["Torso", "LeftArm", "LeftLeg", "Case"]}
BUDGET = {**BUDGET, "Head": 6600, "Torso": 1700, "Case": 2600, "Climber": 5400}
SCALE = {**SCALE, "Torso": .45, "Case": 1.15, "Climber": 1.75}
CLOSE = {**CLOSE, "case": ("front", (0, -1.2, 5.55), 3.0, (900, 900)), "case3": ("three", (0, -1.1, 5.6), 3.6, (900, 900))}
CALM = {"Head": 4, "Torso": 4, "LeftArm": 3, "LeftLeg": 4, "Case": 4, "Climber": 2}
FINE = {"Climber": [((-.17, -1.05, 5.90), .36, 1.9)]}                            # their face
