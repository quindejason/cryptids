"""The scarecrow, a look for El Silbón (199 Robux; it replaced Moth-eaten on 29 Dec 2026, because Brady couldn't tell what that was). Of the free one he keeps the
shapes of hat, shirt, sleeves, trousers and sack (el-silbon/), painted anew. Everything else is his own: a head of sacking, arms of branches, bound feet, the post."""
NAME = "Scarecrow"
PARTS = ["Head", "Chest", "LeftArm", "LeftFoot", "Post"]
SHEETS = {"Straw": PARTS}
BUDGET = {"Head": 6400, "Chest": 900, "LeftArm": 4200, "LeftFoot": 1500, "Post": 1300}
SCALE = {"Head": 1.5, "Chest": .75, "LeftArm": 1.0, "LeftFoot": .8, "Post": .8}
FINE = {"Head": [((0, -1.15, 9.80), .42, 1.35)]}
SIZE = {"Straw": 2048}
CLOTH = ["Trousers", "Shirt", "LeftSleeve", "Hat", "Sack"]
S, BASE, SHEET, WIDE = 90.2, 1000, 1024, 215
CLOSE = {"face": ("front", (0, -1.2, 9.80), 2.3, (900, 900)), "face3": ("three2", (0, -1.0, 9.9), 3.2, (900, 900)), "bust": ("three2", (0, -.4, 8.9), 5.2, (900, 900)), "sack": ("rear", (-.2, .6, 8.6), 5.6, (900, 900)),
         "hand": ("three2", (1.15, -.2, 6.1), 3.0, (900, 900)), "foot": ("three2", (.62, -.2, .9), 3.0, (900, 900)), "crow": ("three2", (.9, .3, 9.5), 2.4, (900, 900)), "crowb": ("rear", (.9, .3, 9.5), 2.4, (900, 900)), "low": ((.35, -1, -.55), (0, -.9, 9.9), 3.4, (900, 900))}
