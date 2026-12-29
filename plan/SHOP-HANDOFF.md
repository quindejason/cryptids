# The shop: where it stands and how to go on (29 Dec 2026, 03:46 ET)
Goes into the game tonight, together with everything else that is new (Brady, 29 Dec, 03:45 ET). **Nothing of it has ever run in the game.** Branch `claude/project-thread-6fky0n`, no pull request yet.

## Done
- **Code:** shop with a page of small pictures and a large view you can turn (`Client/Purse`, `Client/Inspect`), odds menu at the bottom left (`Client/Odds`), group reward as a spot in the lobby, bigger signs, tickets back to 1 on a new server while paid boosts stay. Tested outside Studio: `tools/shop_test.py` 143 passed, `tools/odds_test.py` passed. `tools/pack_test.py` fails until the second monster is back in.
- **Models, all from Blender:** six monster looks, three lights, three endings. How each was made: `method/builds/shop-epics.md`. The glb files, their pictures and the finished `.blend` of the scarecrow and the drowned one are in the project's shared folder, `cryptids-looks/`.
- **Products on Roblox: all made, off sale, and right as of 03:46 ET** (`tools/products_check.py`: "all right"). The scarecrow's product (3755016000, was Moth-eaten) already has its new name, text and picture, so do the pack of six and the drowned one. Roblox may still be checking the new pictures.

## Next, in this order
1. **Build the test copy again** (`tools/test_place.py`): main has moved, the scarecrow and the drowned one are new. The copy on the PC still has `ElSilbonMoths.glb`, its `Sack.glb` and the old `DoubleDrowned.glb`: replace all three.
2. **Studio, in our own copy:** check that nobody is playing, write yourself into the slots file. Shop, large view, odds menu, group spot and signs first, on a phone, a laptop and with a gamepad.
3. **Then the items:** upload the glb files and the `_glow` pictures, write the ids into `Specs.<key>.sheets` (`CinemaBuilders/Body`), `Crow`, `LivingLamps`, `Ash`, `CaseFile`; run the builders in Edit; `NewSack` for the scarecrow with his own sack. `ReplicatedStorage/Cinema/Acts` must exist. Look at each look from 40, 60 and 100 studs next to the free one. Check in the shop's window that the scarecrow's crow turns its head there.
4. Clips for Brady. He hasn't judged the scarecrow or the new eels yet.
5. Pull request, **squash merge** (ten older commits carry a private address). Then hand over to the max quality Claude, who is the only one to change the shared place.
6. The second monster: whole in commit `45f06e1346991f212b53a79acdfc993e769cb524`. Restore it after step 5 and join it with the tickets change in `Game/Odds`; `Client/Start` there lacks `local Menu = require(Client:WaitForChild("Menu"))`. Sell it only after whole rounds with two monsters.

## Waits for Brady
- Whether the four odds boosts go on sale before the next publish. Nothing goes on sale without his yes. Steps: `plan/ROBUX-PRODUCTS.md`.
