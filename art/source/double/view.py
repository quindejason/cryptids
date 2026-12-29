"""What the player who is the Skinwalker sees: the same arms and moves as with ../skinwalker/view.py (one skeleton), with black hair on them. tools/hands.py explains the numbers.
For pictures run arms.py first: it cuts the arms out of the body."""
import os, importlib.util
_s = importlib.util.spec_from_file_location("skinwalker_view", os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "skinwalker", "view.py"))
_m = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_m)
VIEW = _m.VIEW | {"Keep": ("LeftArmHair", "RightArmHair")}
