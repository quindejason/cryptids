# Tools

| File | What it does |
|---|---|
| `export.luau` | Run in Studio: returns every script as JSON, in pieces |
| `split_export.py` | Turns those pieces into the files in `scripts/` |
| `odds_test.py` | Tests the monster odds, saving and purchases outside Studio, with the real scripts. Needs the `luau` program |
| `voices_test.py` | Tests the voice lines, their saving and the page in the lobby outside Studio, with the real scripts. Needs `luau` |
| `odds_sim.luau` | Plays thousands of lobbies: how long people wait for a turn |
| `filepage/run.py` | Draws a page of the case files as a picture, PC or phone size, outside Studio, with the real scripts. Needs `luau`, node with playwright, internet for two fonts |
| `tally_test.py` | Tests the funnels (`Game/Tally`, `plan/NUMBERS.md`) outside Studio: people who come, play, buy and leave. Needs `luau` |
| `hearing_test.py` | Counts the signs of noises the monster gets per minute, before and now, and checks that the arrow points to the right side. Outside Studio, needs `luau` |
| `idle_test.py` | Plays the clock that takes out whoever is away from the screen (`Game/Idle`) outside Studio. Needs `luau` |
| `task_ends_test.py` | Works through every task of every map and makes sure that no check, met or missed, ends it, and that walking away, `E` and a hit do. Needs `luau` |
| `balance_test.py` | Saves numbers for the whole game (`Game/Everywhere`, F2 > Balance) on make-believe servers with one data store: lost messages, a store that is down, rubbish in it, a new publish. Needs `luau` |
| `flare_test.py` | Throws the flare (`Client/FlareThrow`) outside Studio: late answer, none, a miss, two in a row, a slow phone. Writes the rows for `art/source/survivor/flare_view.py`. Needs `luau` |
| `staff_test.py` | Plays the admins' free private server (`Game/Staff`) outside Studio: who gets in, invitations, refusals. Needs `luau` |
