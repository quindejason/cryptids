"""What the shared tools need to know about Bigfoot."""
NAME = "Bigfoot"
PICTURE = "../other-four/bigfoot-sheet.png"
S = 104                                                         # pixels to a stud on the sheet
BASE = 1000                                                     # the ground
MID = {"front": 282, "right": 745, "back": 1258}
SPAN = {"front": (0, 560), "right": (575, 925), "back": (980, 1536)}
PARTS = ["Head", "Upper", "Lower", "Torso", "LeftArm", "LeftLeg"]
SHEETS = {"Face": ["Head", "Upper", "Lower"], "Hide": ["Torso", "LeftArm", "LeftLeg"]}
BUDGET = {"Head": 7200, "Upper": 900, "Lower": 900, "Torso": 1900, "LeftArm": 3000, "LeftLeg": 2500}
SCALE = {"Head": 2.0, "Upper": 1.5, "Lower": 1.5, "Torso": .75, "LeftArm": 1.25, "LeftLeg": 1.15}
SIZE = {"Face": 1024, "Hide": 1024}
WIDE, SHEET = 280, 1024
TALL = 4.55                                                     # from the ground to the root part
CLOSE = {                                                       # close-ups: view, middle, height, picture size
         "face": ("front", (0, -1, 8.55), 1.9, (900, 900)), "face3": ("three", (0, -.8, 8.6), 2.3, (900, 900)), "side": ("right", (0, -.4, 8.6), 2.3, (900, 900)),
         "hand": ("three2", (1.9, -.5, 3.4), 2.2, (700, 900)), "feet": ("front", (0, -.4, .7), 2.0, (1500, 700)), "chest": ("front", (0, -1, 6.6), 4.2, (1000, 900))}
