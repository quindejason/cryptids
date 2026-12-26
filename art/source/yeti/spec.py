"""What the shared tools need to know about the Yeti."""
NAME = "Yeti"
PICTURE = "../other-four/yeti-sheet.png"
S = 94                                                          # pixels to a stud on the sheet
BASE = 900                                                      # the ground
MID = {"front": 299, "right": 805, "back": 1383}
SPAN = {"front": (0, 605), "right": (612, 1090), "back": (1086, 1672)}
PARTS = ["Head", "Upper", "Lower", "Torso", "LeftArm", "LeftLeg"]
SHEETS = {"Face": ["Head", "Upper", "Lower"], "Hide": ["Torso", "LeftArm", "LeftLeg"]}
BUDGET = {"Head": 7000, "Upper": 1000, "Lower": 1000, "Torso": 1900, "LeftArm": 3200, "LeftLeg": 2700}
SCALE = {"Head": 2.0, "Upper": 1.5, "Lower": 1.5, "Torso": .75, "LeftArm": 1.25, "LeftLeg": 1.15}
SIZE = {"Face": 1024, "Hide": 1024}
WIDE, SHEET = 300, 941
TALL = 4.60                                                     # from the ground to the root part
CLOSE = {                                                       # close-ups: view, middle, height, picture size
         "face": ("front", (0, -2.5, 7.9), 2.7, (900, 900)), "face3": ("three", (0, -2.3, 7.9), 3.2, (900, 900)), "side": ("right", (0, -1.9, 7.9), 3.2, (900, 900)),
         "hand": ("three2", (2.3, -1.0, 2.9), 3.0, (700, 900)), "feet": ("front", (0, -.4, .9), 2.6, (1500, 700)), "chest": ("front", (0, -1, 6.6), 5.2, (1000, 900))}
