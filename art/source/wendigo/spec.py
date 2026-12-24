"""What the shared tools need to know about the Wendigo."""
NAME = "Wendigo"
PICTURE = "wendigo-sheet.png"
S = 88                                                          # pixels to a stud on the sheet
BASE = 1000                                                     # the ground
MID = {"front": 275, "left": 800, "back": 1273}
SPAN = {"front": (88, 462), "left": (592, 905), "back": (1090, 1462)}
PARTS = ["Head", "Jaw", "Antlers", "Torso", "LeftArm", "LeftLeg"]
SHEETS = {"Bone": ["Head", "Jaw", "Antlers"], "Skin": ["Torso", "LeftArm", "LeftLeg"]}
BUDGET = {"Head": 3400, "Jaw": 700, "Antlers": 4200, "Torso": 3600, "LeftArm": 2500, "LeftLeg": 1900}
SCALE = {"Head": 1.9, "Jaw": 1.2, "Antlers": 1.0, "Torso": 1.0, "LeftArm": 1.15, "LeftLeg": .95}
SIZE = {"Bone": 1024, "Skin": 2048}
TALL = 6.05                                                     # from the ground to the root part
CLOSE = {                                                       # close-ups: view, middle, height, picture size
         "face": ("three2", (0, -1.55, 8.75), 2.6, (900, 900)), "side": ("left", (0, -1.0, 9.1), 4.6, (900, 900)), "hand": ("three2", (1.55, -.9, 3.9), 3.4, (600, 900)), "hoof": ("three2", (.9, .1, 1.5), 3.6, (600, 900)),
         "mane": ("front", (0, -.5, 8.3), 3.6, (900, 900)), "hip": ("front", (0, .3, 5.6), 3.6, (900, 900)), "nape": ("rear", (0, 0, 8.4), 3.8, (900, 900))}
