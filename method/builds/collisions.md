# Collisions, barriers, vaulting, scanner: where it stands (29 Dec 2026, 09:30 ET)

**Tested in copies of all six maps, each with every step of step two:** branch `collisions`, on top of `next18`. How to scan is in `method/scan.md`.

**What was wrong, proven**
- **The friend in a cage, Bigfoot shut in (version 683):** the unseen walls against deep water closed off two pieces of dry bank. 3,944 square studs in the creek pocket for the monster at (-33, 255), 1,420 across the creek for survivors at (-80, 287). With the new `Game/Shore` both are gone. How somebody came to *start* there isn't shown: all starts are fine in both versions.
- **The big X:** two upright boxes where no trunk is, none on the third trunk. Now 40 of 40 runs into it stop.
- **The train:** gaps that looked closed are closed.

**What came out**
- Stuck: a monster shut in by a cage is out after 5 to 9 seconds, a survivor after 3.
- Vault at a sprint: 17 to 19 studs a second all the way over, 0.38 to 0.62 s. From standing 1.5 s. The fourth time at the same place is refused for 40 s.
- After a hit a survivor can slip past the monster for about 4 seconds. Without a hit it blocks.

**Open**
- **In the shared place since version 713** (10:49 ET). The real maps needed their `Unit` marks first: `step-two.md`. The tests above were done in copies, not on the real maps.
- Taken over by the max quality Claude: two whole bot rounds on Bigfoot's map with 2 and with 4, one with 7, one with 4 without hearing. Then the feet from the side, truck and bridge once with times, a hit in the middle of a task.
- **Unseen blocks, all six maps, 29 Dec, 12:55 ET: none a body can bump into.** Done with `art/source/tools/unseen.py` on max quality's copies of 12:05 to 12:35 ET (step 3 in work), 9,736 unseen solid parts, and on each map it found the block planted for it. Two harmless names: the floor of the Yeti's den, which is ground there, and the tank house roof of the Wendigo, solid ten studs above the drawn one. `DevTools/Unseen` itself ran on the Skinwalker's map only. Not covered: walls that scripts put up during a round.
- Reach HELD: dead ends with one way out. Slipping past after a hit covers them, nobody has gone through the list.
- Props: costume dolls open at the back, the basket in the air, a wood stack on Krampus' map at (18, -29), Stump1 on Bigfoot's at (-43, -279) shows no prompt at a sprint.
- Two real players on a real connection.

**30 Dec, 03:50 ET: solid pipes and emptier houses**
- Order on a map: cover (`SightBreaks`), `ClearHouses`, then `Pipes`. `Pipes` measures what stands, so anything moved after it needs `Pipes` again.
- `Pipes` takes 2 to 7 minutes: start it with `task.spawn`, write the result into an attribute of the map and read that, a waiting call loses its connection.
- Whoever moves a stove or a table also moves what is drawn separately: pipe under the roof, smoke, candle flame. `ClearHouses` does it, a picture from the same spot before and after shows it.
- Open: a round in Play on the changed maps, bots in the emptier houses; old stovepipe ends under the roof of Bigfoot's Office, Cookhouse and Bunkhouse 1; roots at (237, -42) on the Wendigo's; the bunk in front of a window in his TrapCabin.
