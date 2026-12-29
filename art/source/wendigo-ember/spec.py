"""Ember heart, the Wendigo's burnt look (199 Robux): what the shared tools need to know. Everything not named here is the Wendigo's own."""
import os, importlib.util
_s = importlib.util.spec_from_file_location("wendigo_spec", os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "wendigo", "spec.py"))
_m = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_m)
globals().update({k: v for k, v in vars(_m).items() if k.isupper()})
NAME = "WendigoEmber"
PARTS = PARTS + ["Core"]
SHEETS = {"Bone": ["Head", "Jaw", "Antlers"], "Skin": ["Torso", "LeftArm", "LeftLeg"], "Core": ["Core"]}
BUDGET = {**BUDGET, "Torso": 6400, "Core": 1500}
SCALE = {**SCALE, "Core": 1.0}
SIZE = {**SIZE, "Core": 512}
CLOSE = {**CLOSE, "chest": ("front", (0, -.3, 7.5), 2.7, (900, 900)), "chest2": ("three2", (0, -.2, 7.5), 2.9, (900, 900))}
