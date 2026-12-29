"""The white one, a look for Bigfoot (199 Robux): what the shared tools need to know. Everything not named here is Bigfoot's own."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from look import load
globals().update({k: v for k, v in vars(load("bigfoot", "spec")).items() if k.isupper()})
NAME = "BigfootWhite"
BUDGET = {**BUDGET, "Head": 6200, "Upper": 1500, "Lower": 700, "Torso": 5200}
SCALE = {**SCALE, "Torso": 1.0}
CLOSE = {**CLOSE, "slit": ("front", (0, -1, 6.2), 3.6, (900, 900)), "slit2": ("three", (0, -.9, 6.6), 3.6, (900, 900))}
