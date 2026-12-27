"""What the shared tools need to know about the Chupacabra. His body is one skin from nose to toe: sculpt.py makes it whole, low.py cuts it into parts."""
NAME = "Chupacabra"
PICTURE = "../other-four/chupacabra-sheet.png"
S = 114                                                         # pixels to a stud on the sheet
BASE = 836                                                      # the ground
MID = {"front": 262, "right": 800, "back": 1526}
SPAN = {"front": (0, 520), "right": (560, 1270), "back": (1280, 1774)}
PARTS = ["Head", "Eyes", "Mouth", "Torso", "LeftArm", "LeftLeg"]
SHEETS = {"Face": ["Head", "Eyes", "Mouth"], "Skin": ["Torso", "LeftArm", "LeftLeg"]}
BUDGET = {"Head": 3000, "Eyes": 500, "Mouth": 2600, "Torso": 2300, "LeftArm": 2700, "LeftLeg": 2300}      # Head and Torso: one half
SCALE = {"Head": 1.2, "Eyes": .9, "Mouth": .8, "Torso": 1.0, "LeftArm": 1.15, "LeftLeg": 1.0}
SIZE = {"Face": 1024, "Skin": 2048}
TALL = 3.95                                                     # from the ground to the root part
CLOSE = {                                                       # close-ups: view, middle, height, picture size
         "face": ("front", (0, -3.4, 5.5), 2.5, (900, 900)), "face3": ("three", (0, -3.2, 5.5), 2.7, (900, 900)), "side": ("right", (0, -3.0, 5.5), 2.6, (1000, 900)),
         "hand": ("three2", (1.75, -1.75, 2.35), 2.2, (650, 900)), "foot": ("three2", (1.2, -.1, .8), 2.2, (900, 800)), "chest": ("front", (0, -1.5, 4.9), 3.4, (900, 900)),
         "back": ("back", (0, 0, 3.6), 7.4, (900, 1000)), "rump": ("rear", (0, .3, 4.6), 4.2, (900, 900))}
