"""What the shared tools need to know about the Loch Ness Monster. Its sheet has one straight side view, from its left, and that is the one we measure."""
NAME = "LochNess"
PICTURE = "loch-ness-monster-sheet.png"
S = 50                                                          # pixels to a stud on the sheet: nose to tail is 29.8 studs
BASE = 312                                                      # the belly lies on the ground
MID = {"left": 800}                                             # the middle of its back, where the game puts its root
SPAN = {"left": (16, 1522)}
PARTS = ["Body", "Head", "Jaw"]
SHEETS = {"Skin": ["Body"], "Face": ["Head", "Jaw"]}
BUDGET = {"Body": 11500, "Head": 4200, "Jaw": 2200}
SCALE = {"Body": 1.0, "Head": 1.0, "Jaw": .9}
SIZE = {"Skin": 2048, "Face": 1024}
TALL = 4.0                                                      # from the ground to the root part
