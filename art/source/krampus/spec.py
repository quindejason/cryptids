"""What the shared tools need to know about Krampus."""
NAME = "Krampus"
PICTURE = "krampus-sheet.png"
S = 82                                                          # pixels to a stud on the sheet
BASE = 865                                                      # the ground
MID = {"front": 314, "right": 850, "back": 1481}
SPAN = {"front": (0, 560), "right": (640, 1235), "back": (1240, 1774)}
PARTS = ["Head", "Jaw", "Tongue", "Horns", "Torso", "LeftArm", "ClawLeg", "HoofLeg"]
SHEETS = {"Face": ["Head", "Jaw", "Tongue", "Horns"], "Hide": ["Torso", "LeftArm", "ClawLeg", "HoofLeg"]}
BUDGET = {"Head": 4200, "Jaw": 900, "Tongue": 500, "Horns": 3200, "Torso": 1500, "LeftArm": 2600, "ClawLeg": 2100, "HoofLeg": 1500}
SCALE = {"Head": 2.0, "Jaw": 1.6, "Tongue": 1.3, "Horns": 1.0, "Torso": .8, "LeftArm": 1.3, "ClawLeg": 1.15, "HoofLeg": 1.15}
SIZE = {"Face": 1024, "Hide": 1024}
WIDE, SHEET = 280, 887
TALL = 5.6                                                      # from the ground to the root part
CLOSE = {                                                       # close-ups: view, middle, height, picture size
         "face": ("front", (0, -2.9, 8.55), 2.4, (900, 900)), "face3": ("three", (0, -2.7, 8.5), 2.9, (900, 900)), "side": ("right", (0, -1.9, 8.8), 3.6, (900, 900)),
         "hand": ("three2", (2.1, -.4, 4.4), 2.6, (600, 900)), "feet": ("front", (0, -.4, .9), 2.6, (1500, 900)), "gear": ("front", (0, -1, 6.2), 4.4, (900, 900)),
         "basket": ("rear", (0, 1.2, 7.4), 4.4, (900, 900)), "birch": ("three", (-2.3, -.8, 5.4), 4.6, (700, 900))}
