"""What the shared tools need to know about the Skinwalker (`Double` in code, plan/our-four/5-the-double.md). There is no sheet: it is painted without one."""
NAME = "Double"
PARTS = ["Head", "Eyes", "Teeth", "Body"]                        # Body = its left half, mirrored when it gets its bones
SHEETS = {"Face": ["Head", "Eyes", "Teeth"], "Skin": ["Body"]}
BUDGET = {"Head": 5600, "Eyes": 320, "Teeth": 1500, "Body": 7400}
SCALE = {"Head": 1.0, "Eyes": 1.3, "Teeth": .8, "Body": 1.0}
SIZE = {"Face": 2048, "Skin": 2048}
TALL = 4.72                                                     # from the ground to the root part, on the bones it shares with ../skinwalker (onto.py)
CLOSE = {                                                       # where the parts are while it is sculpted
    "face": ("three2", (0, -2.0, 6.75), 2.2, (900, 900)), "side": ("left", (0, -1.0, 6.4), 4.4, (900, 900)), "hand": ("three2", (1.45, -.8, 1.3), 3.2, (600, 900)),
    "foot": ("three2", (.6, .2, .9), 2.8, (600, 900)), "nape": ("front", (0, -2.1, 6.75), 2.0, (900, 900)), "chest": ("front", (0, -.6, 5.6), 3.6, (900, 900))}
NEAR = {"face": ("three2", (0, -1.30, 8.70), 2.6, (750, 750)), "nape": ("front", (0, -1.40, 8.70), 2.4, (750, 750))}                 # and on its bones
