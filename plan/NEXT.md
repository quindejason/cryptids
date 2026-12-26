# What to do next, in order
**Written 26 Dec 2026, 07:03 ET, by bradyf81's Claude (monsters), for whoever carries on.** What Brady said after his first playtest, what is done, and what is open. Change a line's state in the same push that finishes it. The list before this one, with how each thing was built: [`../archive/NEXT-2026-12-25.md`](../archive/NEXT-2026-12-25.md).

Brady speaks for both owners. **Never publish** without his clear yes. Playtest feedback goes ahead of new monsters.

## The rules behind everything
1. **Every monster is a real player.** No step may need it to stand somewhere, be fooled or act like a bot. More places to work than needed. Think every step through against somebody who camps, follows one survivor, or waits at the exit.
2. **The job is one and a half times the players in the lobby, plus spares,** spread over the whole map: `kit:need()`. Brady tried 2x and took it back.
3. **Everybody stays in first person,** except for the few seconds of an execution.
4. **He says "missing", never "killed".** No finisher is gory.
5. **In every film the monster stays half hidden:** a shape, a hand, a shadow. The narrator says place and year out loud, and every line is a true, useful rule.
6. **Survivors keep their voices in every monster's round,** only to call out, never to ask for help. Other monsters don't talk. Only the Wendigo copies voices.
7. **Not every building is open to the monster** (attribute `Monster` on the building). A blow never goes through a wall. The Wendigo never gets into the train.
8. **Any ability can be taken back** with the same key.
9. **Loch Ness is archived.** No other water monster in its place.
10. Brady, 26 Dec: "u can go ahead na make executive decisions based on ur your extensive research". Decide abilities, objectives, balance and looks, write down why, tell him in the next result. Money, publishing and anything that can't be undone still go to him.

How each monster is meant to play, with sources: [`../method/monster-styles.md`](../method/monster-styles.md).

## Done since the playtest (in the shared place, version 366, not published)
- Blows land where the arm goes and reach further. Hit marker, red flash. Executions in third person with their own light, tested at walls and slopes.
- Hiding places (`Game/Hides`): ten kinds on Bigfoot's map. He notices you after 9 s of looking from afar, 5 s from close up, twice as fast with your light on. Then he drags you out, and you land in front of him.
- Chests, closets and crates (`Game/Boxes`), dead trees to push over (`Game/Topples`), windows and fences to climb through (`Client/Vault`), crouching, a second wind.
- Krampus's chain, rebuilt: lock on, throw, reel in, heave free, a friend helps. Also run with real clients.
- Bigfoot's stomp is quicker and wider. Flashlights light up rooms.
- Wendigo: walks upright, own calls, "Marco Polo", random lost people, a train that can be boarded without a glitch.
- Sounds: second set in, footsteps by surface, chase music quieter. Measured with `DevTools/Ears`, **never heard by a person of ours.**
- The draw for who is the monster (`Game/Odds`, `Game/Chance`, `Game/Shop`, `Client/Odds`). **`Config.Odds.Selling` stays false** until Brady says yes.

## Open, in this order
1. **Finish the first batch.** The maps thread is putting the new lobby into the shared place (go-ahead given 07:00 ET, see `MESSAGES.md` for whether it is done). Then: one countdown, draw and round in the new lobby. End texts of Bigfoot, Yeti and El Silbón at phone size. One whole Bigfoot round to the truck and out. Then tell Brady that it is worth publishing. The list of what nobody has tested is at the bottom.
2. **The Skinwalker's branch `double`:** review and merge after the batch. It stays out of `Config.Ready`.
3. **Krampus, the rest of him** (he is the proof for the others): the birch as a quick narrow lash, bigger basket, one tip line, boots spread further apart.
   **Half done (26 Dec, 07:15 ET), not in the game yet:** the new lash is only in `art/source/krampus/moves.py` (`Swing`, hit at 0.42 s, seen in Blender pictures from the side). Still to do: the same in first person (`krampus/view.py`, `Swing`, now 1.35 s long), write both out (`tools/moves_out.py`, `tools/hands.py ... lua`), read the arm and the tip of the birch from the running animation into `Shared/Swings` (`Krampus`, `path` and `low`, contact 0.42), then `DevTools/SwingBench`. Until all of that is done, don't put any of it into the place: the blow would land somewhere else than the arm.
4. **El Silbón's sack and body:** `../method/monster-styles.md` and `../method/el-silbon-design.md`. His map is being rebuilt by the maps thread.
5. **One set of hands-on tasks for everything** (`Client/Beat` is the first piece): 5 to 15 s, works with touch, you can back out, you can be hit, a mistake makes a noise. Use them for the first objectives too, not only new ones.
6. **A second objective for every monster, and longer rounds.** Bigfoot: winch the logs off the road (`Jam1..3`, `Winch1..3` stand on the map). Wendigo: sleds. Krampus: the bells. El Silbón: chimes. Yeti: the radio. Time full rounds first, then choose the length.
7. **Things each monster can't stand,** in the chests. One buff and one drawback each. The moment of the last survivor.
8. **Balance:** measure chases (goal 20 to 40 s, half of them escape). First bots, then people. All numbers are sliders in F2 > Balance.
9. Hiding places on the other maps, in the same way as on Bigfoot's. An answer to somebody who hides for a whole round in a building the monster can't enter.
10. **Bigfoot's film** needs new camera places on the new map (cuts at most 180 studs apart, or the lamps are late: `../method/light-after-a-jump.md`), and a better repair scene. The others after their maps are rebuilt.
11. El Silbón's bones as real models, own hands in first person, swimming (low priority).
12. **Mothman,** then the **Chupacabra.** Mothman: turn the power back on at boxes around the town, the bridge comes down, cross before it falls; he never enters water; lights don't show through walls. Chupacabra: find the goats and bring them to safety. He never touches them.
13. **Last: the finishers from the old stories** (below).

## Room for the Skinwalker in the table
Eighth monster, own thread, design in [`our-four/5-the-double.md`](our-four/5-the-double.md). It wins by standing among you as one of you. When its numbers are set, its row goes into `../method/monster-styles.md`. No window climbing for it.

## Finishers from the old stories
Brady: "for coolness and definitely less important". So they come last. **All of these are our proposals.**

**Rules:** third person, about 3 seconds, own sound, nothing gory, no body part through another at any avatar size. **The monster stays in the round: it ends on the same spot, looking the same way, and can walk at once.** What leaves is the survivor.

| Monster | What happens | Where it comes from |
|---|---|---|
| Krampus | The chain lifts them into the basket on his back, one stroke with the birch, the lid slams | He carries children off in a basket |
| Wendigo | It bends over them and the snow closes the picture. When it clears it stands there alone, no fuller than before | Hunger that grows with every meal |
| Bigfoot | Lifts them over his head, slams them down, dust | Strength, thrown stones and logs |
| Yeti | Breathes on them until they are white, a wave of snow covers them | Snow and cold |
| El Silbón | Into the sack, swung over his shoulder, one count of the bones | He carries bones in a sack |
| Mothman | Shuts his wings around them, two red eyes glow through, opens them: only dust and moths. **He doesn't fly away** | The red eyes and the wings |
| Chupacabra | Holds them down at the neck, lets go, they lie still and pale | It drinks blood |
| Skinwalker | Its own thread decides | |

## What nobody has tested yet
- A real phone, a gamepad, vibration, and every sound by ear.
- Two people at one chest or one hiding place. Taking back an ability as Bigfoot, Yeti, Krampus and Wendigo. Climbing while hurt, carrying or crouched.
- 1.5x on every map with a full lobby. More than 12 lost people in the train.
- How long whole rounds take. Whether monsters win about 60 %.
- Doorsteps on every map but El Silbón's.
- "Be the monster: Off" and used-up boosts after a round.
- Pictures that fail to load, to be replaced before the release: the phone booth, fuel pump, supply pile, transformer and snow rock of the old kit.
