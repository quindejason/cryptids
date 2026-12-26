"""What the shared tools need to know about Mothman."""
NAME = "Mothman"
PICTURE = "../other-four/mothman-sheet.png"
S = 52.3                                                        # pixels to a stud, for the big figure with its wings open
BASE = 1001                                                     # the ground
MID = {"front": 765, "right": 1700}                              # sheet.py puts his right side beside the big figure. His wings hide the rest
SPAN = {"front": (560, 970), "right": (1540, 1810)}
PARTS = ["Head", "Eyes", "Torso", "LeftArm", "LeftLeg"]
SHEETS = {"Face": ["Head", "Eyes"], "Skin": ["Torso", "LeftArm", "LeftLeg"]}
BUDGET = {"Head": 4200, "Eyes": 900, "Torso": 2600, "LeftArm": 3000, "LeftLeg": 3000}
SCALE = {"Head": 1.3, "Eyes": 1.6, "Torso": .8, "LeftArm": 1.2, "LeftLeg": 1.1}
SIZE = {"Face": 1024, "Skin": 2048}
WIDE, SHEET = 205, 1024
TALL = 6.05                                                     # from the ground to the root part
CLOSE = {                                                       # close-ups: view, middle, height, picture size
         "face": ("front", (0, -1, 8.85), 2.6, (900, 900)), "face3": ("three", (0, -.8, 8.9), 2.8, (900, 900)), "side": ("right", (0, -.5, 8.8), 3.4, (900, 900)),
         "hand": ("three2", (1.85, -.95, 3.8), 2.6, (650, 900)), "foot": ("three2", (.95, -.3, .7), 2.6, (900, 700)), "chest": ("front", (0, -.6, 7.6), 4.4, (1000, 900)),
         "tall": ("right", (0, 0, 4.9), 10.4, (560, 900)), "nape": ("rear", (0, 0, 7.6), 5.0, (900, 900)), "wide": ("front", (0, 0, 5.2), 10.6, (2400, 900)), "wideback": ("back", (0, 0, 5.2), 10.6, (2400, 900))}
