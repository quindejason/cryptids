# Maps, objectives and the round: one method

Mostly how quindejason's Claude already builds, written down so both do the same. Lines marked *(built)* are in the game now.

## Map
1. **Research** the place and year: buildings, tools, signs, vehicles, plants. Save references in `art/references/`.
2. **Draw the plan first:** landmarks, work sites, spawns and loops, with distances.
3. **Block it out** in Studio and walk it as the biggest creature before adding detail.
4. **Make the pieces in Blender:** buildings from a shared kit of walls, doors, windows and roofs, plus props and trees. Put them in `ServerStorage.ArtKit`. Upload each once and reuse it.
5. **Place them by code** with `MapBuilders.<Id>` and `BuildKit` *(built)*, so a map can be rebuilt. `BuildKit` already swaps in ArtKit models by name, so a Blender version can replace an old piece without changing the layout.
6. **Dress it:** weather, dirt, clutter, and a reason for what is in every room. Inside and outside, by flashlight.

**Every map has the same skeleton** *(built)*: `Workspace.Maps.<Id>` with `Scenery`, `Props`, `Points` (`SurvivorSpawns`, `CryptidSpawn`, `Items`, `Flares`), `Border` and `Cutscene`. North is -Z, the ground is near y = 0, and scripts find props by name.

**Rules**
- One landmark visible from most places, so nobody needs a map.
- Every work site has two ways out, and every chase loop has cover.
- 15 to 25 seconds between linked work sites.
- The flashlight is the main light. A few weak lamps from the period lead to objectives.
- At least twice as many item points as items, so rounds differ. Bigfoot has 18 *(built)*.
- Simple collision blocks. Detailed models don't collide. **The blocks match the model:** nobody walks through a prop or stops at nothing *(Brady, 26 Dec)*.
- **Nothing clips, flickers or floats** *(Brady, 26 Dec)*. Brady's Claudes: a map isn't done until the check in `playbooks/no-clipping.md` of Brady's private vault says it is clean. It has the first run on `Maps.Bigfoot` step by step. Everybody else: `MapBuilders.Clipping`, and walk into every kind of prop.

## Objectives
Three stages *(built)*: **find** what is missing, **fix** something, **finish** with a tense last event.

Build them only from `Game/Kit` parts, so they look, sound and work the same, and bots can play them: `objective`, `scatter`, `deliver`, `task`, `station`, `jobs`, `marker`, `noise`, `announce`, `progress`, `everyTick`.

| Rule | Value |
|---|---|
| Items needed | Half the survivors, rounded up, plus 1. From 2 to 6. One spare on the map *(built)* |
| Group jobs | Progress is kept when you let go, and more hands are faster *(built)* |
| One survivor left | Can always finish. Nothing needs two people *(built for the Mothman barriers)* |
| Text | One short sentence that says what and where |
| **The monster can't win by doing nothing** *(Brady, 25 Dec)* | No step may need the monster to show itself, or it can go afk. While it hides, the players get on with it and win |
| **Players can win** *(Brady, 25 Dec)* | Play every objective to its end with bots before you call it done |
| **The monster is a person** *(Brady, 25 Dec)* | Never count on it standing somewhere, being fooled or acting like a bot. Go through every step against somebody who camps, follows one survivor, or waits at the exit. At least two places to do every step, the exit included, and something fun for the monster in each |
| **Nobody can guard the last one** *(Brady, 24 Dec)* | Always one more on the map than is needed |

Each case also needs: a **verb no other case uses**, a **rule the creature can exploit**, and a **choice under pressure**. Make each repair change the map: lights come on, a road opens, an engine gives you away.

| Case | Its verb | What the creature exploits *(built)* |
|---|---|---|
| Chupacabra | Find the goats and bring them to safety | Hunts the people. It never touches the goats (Brady, 25 Dec) |
| Mothman | Bring back the light | Sees every light |
| Bigfoot | Run loud machines | Hears running and engines |
| Yeti | Blast a tunnel open *(built)* | Hears charges being planted, follows footprints, tears charges out |

## The round
Lobby, pick, reel, opening, head start, hunt, ending, results. `Game/Round` owns the order and `Config.Times` the lengths *(built)*. Brady's lengths differ from the built ones: see `../plan/COMPARISON.md`.

Tension rises in steps: a quiet start, the first repair exposes someone, halfway a route or a comfort is lost, and the last minute asks whether to leave or go back for a friend.

## Done when
- [ ] Rebuilt from code with no errors
- [ ] Every route walked as the biggest creature
- [ ] Finished with 1, 4 and 9 survivors, with the creature awake
- [ ] No item, spawn or prompt out of reach
- [ ] Looked at by flashlight on a dim phone, with the frame rate checked
- [ ] Logged in `builds/`
