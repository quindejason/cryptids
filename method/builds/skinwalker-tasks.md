# The Skinwalker: boards, graves, trucks, lanterns
**28 Dec 2026, quindejason's Claude.** quindejason: *"continue working on implementing the new tasks and getting rid of the old ones"*. The townspeople do no tasks and carry lanterns, never flashlights (his words: "I MEANT SHOULDNT"). Plan: `plan/our-four/5b-the-skinwalker-in-the-crowd.md`.

**State: in the shared place since 06:07 ET, not published.** Backup of the scripts and of the old props: `ServerStorage.Backup_2026-12-28_Tasks`.

| | |
|---|---|
| **Board up a door** | 9 s, two skill checks: a plank and two blows, three times. A person walks in under the planks, he can't. He can tear them off, twice a round, 6 s |
| **Dig up a grave** | 9 s, two skill checks, several at once. Hat or hair and boots of a townsperson lie in it. Everybody reads the name, that one disappears from the crowd, he can't wear that face any more, and loses it if he wears it |
| **Start a truck** | at two of the three gates, `TruckStart` as on Bigfoot's map, heard 900 studs away. The gate opens, whoever gets to the back is out, 75 s for the rest |
| **Lanterns** | attribute `Lamp = "Town"`: `Looks.Lights.Town`, not for sale. Light all round, no beam. A disguise copies it, in the left hand |
| **Closing films** | out: the truck drives past, he stands in the road. Lost: everybody behind the truck, lamps in the left hand |

## Where
`CinemaBuilders/SallowTasks` (everything on the map, may run again), `Scenarios/Double`, `Client/Getaway` (engine, lamps, driving), `Closings/Double`, `Shared/Jobs` (`Boards`, `Unearth`), `Game/Crowd`, `Client/Night`. Icons: `Gate`, `Grave`, `Wheel`. Signs only after a player has seen the thing.

## Learned
- `kit:sound` needs a part. A gate is a model: the round stopped just when the first truck started
- The open door leaf (`PlankDoor`, `Solid`) went through the planks: it is taken away at tonight's doors. The meshes don't show up in overlap queries
- `Client/Work` shows a plank on its way, the scenario shows it nailed on. `HIGH` and `TILT` in the builder and `board(..)` in `Jobs` must stay the same

## Tried in Studio
- A whole round to the end with bots, me as a survivor (he didn't attack): work 2 minutes, out after 3. I dug, boarded, walked in under the planks, got on the truck, saw the closing film and "This time, somebody counted."
- As him: he doesn't get through a boarded door, boards torn off with the real key, opening film with the parked trucks put away, closing film Lost (started by hand)
- **Not tried:** losing a face while he wears it, a house boarded while he is inside, a whole round in which he hunts, 2 and 7 survivors, townsperson's lantern in his own hand, phone, gamepad, real players, sound by ear
