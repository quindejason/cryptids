# Collisions, barriers, vaulting, scanner: where it stands (29 Dec 2026, 04:10 ET)

**Tested, for the next version:** `barriers` 76f057fd (with the edit step ShoreMarks), `burrow` bbc43779.
**Not tested at all:** everything else on `collisions` (30f2f732). Keep it out of a version until it has run.

One window, all of it in this order (a copy of Bigfoot's map with the scripts of `collisions`):
1. The friend's cage. `Reach.one("Bigfoot", "Full" / "West", { shore = <Game/Shore of f276e316, limit 2.9> })` against the same without `shore`, water high and gone (`sunk = 1`). Read START, LOST, exits. In 683 every survivor begins in one ring at (72, 121), so the guess is: false walls along the banks shut that side off. Not proven.
2. The monster shut in. In the first test he did not come free in 20 seconds, but that was a peace round, where he is frozen and Game/Stuck leaves him alone. Again without TestPeace, once as a bot and once with a player's body that pushes (TestRole Cryptid).
3. The X: `through` in PlayAudit has to find it on the map as it is. Then Limbs dry, Limbs, `through` again.
4. PropMends, Low, ZScan, Reach ON and HELD, Walker with both bodies.
5. Play: vault at a sprint and from standing, frame by frame, the same thing four times (it closes), out of a vault beside a wall, slip past him after a hit, bots in both roles.
Then Wendigo (TrainGaps, WayCheck, the train), Yeti (the plane), Krampus, El Silbón, Double, the lobby. After that `method/scan.md`, the list of what stays unvaultable and why, second ways out, Bigfoot's bot rounds.
