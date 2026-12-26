"""What the shared tools need to know about the double (Skinwalker or The Fetch, plan/our-four/5-the-double.md). There is no sheet: it is painted without one."""
NAME = "Double"
PARTS = ["Head", "Torso", "Shroud", "LeftArm", "LeftLeg"]
SHEETS = {"Face": ["Head"], "Skin": ["Torso", "Shroud", "LeftArm", "LeftLeg"]}
BUDGET = {"Head": 3600, "Torso": 3800, "Shroud": 5200, "LeftArm": 3000, "LeftLeg": 2000}
SCALE = {"Head": 1.0, "Torso": 1.0, "Shroud": .9, "LeftArm": 1.1, "LeftLeg": .9}
SIZE = {"Face": 1024, "Skin": 2048}
TALL = 4.15                                                     # from the ground to the root part, as it stands stooped
CLOSE = {
    "face": ("three2", (0, -2.0, 6.75), 2.6, (900, 900)), "side": ("left", (0, -1.0, 6.4), 4.4, (900, 900)), "hand": ("three2", (1.45, -.8, 1.3), 3.2, (600, 900)),
    "foot": ("three2", (.6, -.1, .8), 2.6, (600, 900)), "nape": ("rear", (0, .3, 6.2), 4.4, (900, 900)), "chest": ("front", (0, -.6, 5.6), 3.6, (900, 900))}
