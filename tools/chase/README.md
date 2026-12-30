# Chases on a map, worked out outside Studio
Claude, 30 Dec 2026 (El Silbón's map). For: how often somebody who runs loses the monster, before and after cover is added. Simulated runs, not real players.

1. Save the place as .rbxlx. `geo.py` (parts) and `terr.py FILE` + `dec.py` (ground and water) take it apart into `help.pkl` and `ground.npz`.
2. `ras.py help.pkl live3.npz` = the map as it is; `ras.py help.pkl bare3.npz x` = without `SightBreaks`. One cell is one stud: what blocks a way, what one climbs, how high it blocks the view.
3. `place.py SEED TALL ROWS` looks for places for cover where runs fail; the result went into `CinemaBuilders/SightList`. It still counts any cover as tall enough (`sight`), so check with 4.
4. `eval.py` runs the chases: 35 studs ahead, full sprint, he always knows where to go, lost = 2.5 s unseen.
5. `house.py`: the narrowest gap in every house. `sim_rooms.py`: the same after `ClearSilbon`.
6. `openings.py parts.pkl`: what stands before or behind every door and window. `slits.py parts.pkl` (needs `ras0.npz` and scipy): every gap between 0.9 and 3.4 studs that joins two open places, with a picture of each (`slits.png`: dark = cannot be climbed, orange = can).

**The camera counts, not his eyes.** `CAM` in `sim.py` is its height over the ground (hip + 1 + 1.5 + `Camera.Up`, and a little for looking down), 15 studs behind him. With cover 6 studs tall
the first plan helped nobody (30 % against 32 % today); 9 to 10 tall it gives 44 to 51 %.
The scripts read and write in the folder they are started in; needs numpy, numba, pillow.
