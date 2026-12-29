"""How the Skinwalker with the long hair carries itself. It has the bones of ../skinwalker, so it has all of its moves too; what is its own is what hangs from it.
Change a move there, not here. (Until 29 Dec 2026 this file held the moves of the first body: `git log` has them.)"""
import copy, importlib.util, os, sys
_d = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "skinwalker")
sys.path.append(_d)                                                             # its moves ask for pulls.py
_s = importlib.util.spec_from_file_location("second_moves", os.path.join(_d, "moves.py"))
_m = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_m)
WHO, ROAR, SPEC = _m.WHO, _m.ROAR, copy.deepcopy(_m.SPEC)
SPEC["hang"] = {"ManeBack": ("UpperTorso", .70, 1.5, 3), "LeftMane": ("UpperTorso", .70, 1.7, 4), "RightMane": ("UpperTorso", .70, 1.7, 4), "HeadMane": ("Head", .85, 1.6, 4)}
for _a in ("Lunge", "Burst"):                                                   # its face sits level on the neck: with the second body's angles it sprang at people looking at the sky
    for _k in SPEC["Acts"][_a]["keys"]:
        if "Head" in _k[1] and _k[1]["Head"][0] > 40:
            _k[1]["Head"] = (_k[1]["Head"][0] - 34, *_k[1]["Head"][1:])
