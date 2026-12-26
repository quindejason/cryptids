"""What the shared tools need to know about the Skinwalker (`Double` in code, plan/our-four/5-the-double.md). There is no sheet: it is painted without one."""
NAME = "Double"
PARTS = ["Head", "Jaw", "Torso", "LeftArm", "LeftLeg"]
SHEETS = {"Face": ["Head", "Jaw"], "Skin": ["Torso", "LeftArm", "LeftLeg"]}
BUDGET = {"Head": 5200, "Jaw": 2000, "Torso": 4200, "LeftArm": 3000, "LeftLeg": 2400}
SCALE = {"Head": 1.0, "Jaw": .9, "Torso": 1.0, "LeftArm": 1.1, "LeftLeg": .95}
SIZE = {"Face": 1024, "Skin": 2048}
TALL = 4.15                                                     # from the ground to the root part, as it stands stooped
CLOSE = {
    "face": ("three2", (0, -2.0, 6.75), 2.2, (900, 900)), "side": ("left", (0, -1.0, 6.4), 4.4, (900, 900)), "hand": ("three2", (1.45, -.8, 1.3), 3.2, (600, 900)),
    "foot": ("three2", (.6, .2, .9), 2.8, (600, 900)), "nape": ("front", (0, -2.1, 6.75), 2.0, (900, 900)), "chest": ("front", (0, -.6, 5.6), 3.6, (900, 900))}
