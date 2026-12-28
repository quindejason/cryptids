# Bigfoot, new from the ground up: a gorilla's face, a valley where everything is loud
- **Made by, and when:** bradyf81's Claude, 25 Dec 2026
- **Status:** **in the game and can be rolled.** No verdict from Brady yet on the new body, map and film. The mission is new since 25 Dec, 17:50 ET: fix the truck. The other abilities are proposals
- **Goal and references:** `plan/other-four/1-bigfoot.md`, `art/other-four/bigfoot-sheet.png`
- **Pictures:** `art/other-four/bigfoot-in-the-game.jpg`, `bigfoot-film.jpg`, `bigfoot-map.jpg`
- **How things plug in:** `method/builds/our-place.md`. Only what is different here is below

## What there is
| Piece | Where |
|---|---|
| Body, fur, skeleton | `art/source/bigfoot/`, uploaded as 133220259915052. Measured off Brady's sheet, 104 pixels a stud |
| How he moves | `art/source/bigfoot/moves.py` writes `Cinema/Moves/Bigfoot` |
| His own view | `art/source/bigfoot/view.py` writes `Cinema/Views/Bigfoot`: walking, blow, slam, roar, chest beating, throwing, the kill, a hand over his eyes when he is blinded |
| The camp and the forest, two kits | `art/source/timber/`, uploaded as 140486883758764 and 128224142561576 |
| The map, 4,755 parts, at (18000, 0, 0) | `CinemaBuilders/Bigfoot`. `require(copy)(Vector3.new(18000, 0, 0))` builds it again |
| The film, four long takes, 67.6 s | `Cinema/Films/Bigfoot` |
| Sounds: 11 of our own | `art/source/bigfoot/sounds.py`, prompts in its `README.md`. Uploaded as 132867405836837 (voice), 110561349755454 (forest), 127751950723572 (narrator). Cut in `Shared/Audio` |
| Crickets that stop | `Hush` in `Client/Score`. A new monster that should be announced this way needs one line there |

## What worked
- **A living animal first.** The first Bigfoot looked wrong to Brady because the face was no animal's. This one is a gorilla's face from his sheet, and he walks like a gorilla on its hind legs.
- **The kill follows his words one to one:** up, roar, down. It takes 3 s, and the lifted body hangs still while he roars.
- **A film with one place per take,** and every take ends in black. Bigfoot is seen once, for two seconds, half hidden.
- **Where people stand was found with rays,** not by eye: from the camera to the head, the hands and the thing they work on.
- **The film's truck** is the real one of the map, moved with `f:borrow(truck, "Pivot", ...)` along `Truck.along`. Since 26 Dec it stands on the new map: 1. a print in front of the dozer at (-143.7, 60.8), 2. three men at cards in Bunkhouse 1, a full drum comes through the south door, 3. the repair at the truck's own place, 4. the truck drives past the camera and over the bridge, and he leans out from behind the hollow redwood at (-81.7, 118.1). The last take needs a clear line from about (5, 88) along the road to that tree: check it when something is built there.
- **The map's own lamps burn faces white** when a film stands next to them. `dim(take, k)` turns down those around each set, only while the film runs.
- **Parts of a moved model must be put back after the model** (`Film.finish`, 26 Dec). They were put back in any order, so half of the truck's parts flew 380 studs away, in play after each film and, worse, in the place itself after each `_G.tidy()` of a preview in Edit. Now whole things first, then parts. After previews in Edit, look whether the borrowed models are whole before saving.
- **A `local` must stand above the function that uses it.** `dim` read two tables that were declared below it: nil, an error in each frame, and three takes without people, while a still in Edit looked fine from another call. After each recording read the errors in LogService too.
- **The film's right-hand pose is the left one mirrored** (the move is called `Peek`; there is no `PeekRight` any more), because the good tree stood on the other side.

## What failed, and what fixed it
- **A hand that should touch the ground** hung in the air and then hid behind the knee. A kneeling avatar has to bend 60 degrees more at the waist, and has to kneel on the side next to the camera.
- **Redwoods on a slope** had their feet in the air. They sink by the height of the slope now.
- **Green doors looked like tiles** from far away, because their picture repeats. They are plain painted wood now.
- **Coats hung across a doorway.** Pegs and doors need to know of each other when a room is furnished.
- **After you die, the picture was a view up at somebody from below, through ferns** (all monsters): your last look was at the sky, and the camera of whoever you watch kept that angle. `Client/Eyes` turns it level, from behind them, whenever you start to watch somebody.
- **Recording a film in Studio:** stopping and starting the recorder loses 3 to 4 seconds. Two rounds with overlapping windows, cut in the black.

## Tested on 25 Dec 2026, on one PC
- **The film** seven times in real rounds, as a survivor and as Bigfoot, without script errors.
- **A round as Bigfoot** in first person against three bots: walking, two hits, the slam, being blinded by a flashlight, a kill from his side.
- **Two rounds against him:** the bot hunted over the whole map, slammed, and killed all three. Standing in his way: the crickets went from full to silent between 76 and 30 studs, first hit, lifted, roared at, slammed down, "Bigfoot won", the case file.
- **Untested:** the scenario won on the new map, every door and the lookout stairs with a player, the sounds by ear (levels were measured by program), phones, several real players. `Hurl` and the chest beating in first person were only seen in Blender.

## The truck (25 Dec 2026, second pass)
Brady: *"its cooler if you have to find parts to repair the truck or something to escape, and once you find all the parts and the gas and repair the car and get in, u win"*.

| Piece | Where |
|---|---|
| The rules | `Game/Scenarios/Bigfoot`: which parts, how many, the floodlights, starting, boarding, driving off |
| The truck on every screen | `Client/Truck`: hood, engine, wheels, headlights, passengers, the pale part that shows where yours goes. Its place follows from the server's clock, so nothing has to be sent |
| The model and its parts | `art/source/timber/crummy.py`, uploaded as 114478147658377 |
| Paint | the last block of `art/source/timber/atlas.py`, uploaded as 90067726825273 and 122515203692128 |
| Things to carry made from a `CinemaKit` piece | `piece` in `Items`, `Game/Kit`. A task with `needs` only shows its button to whoever carries that thing |

- **What it looks like was taken from real "crummies",** the old trucks that drove loggers to work ([stovebolt.com](https://www.stovebolt.com/ubbthreads/ubbthreads.php/topics/245727/what-is-a-crummy-as-it-relates-to-trucks-pacific-nw-term-loggers), [Dodge Power Wagon](https://en.wikipedia.org/wiki/Dodge_Power_Wagon)). No real make is copied.
- **How the job works was compared with Friday the 13th: The Game** ([how to repair a car](https://blog.hyperx.com/article/2694/friday-the-13th-the-game---how-to-repair-a-car)): parts lie far apart, starting is loud, whoever is late has to run for it.
- **He can't camp.** 8 seconds within 45 studs of the truck, and the floodlights turn to him, blind him for 2.5 seconds and show him to everybody for 5. There are always more parts than needed, and the last two kinds are marked for the survivors, with a spare that lies at least 110 studs from him.
- **He gets out of breath** (`Winded` in `Shared/Config`, `Actors.step`): 9 seconds of chasing somebody within 60 studs, then 13 studs a second instead of 17 for 4 seconds. After a kill 8 seconds. Everybody near him hears it.

**Learned on the way**
- **A thing in the hands was invisible:** a weld keeps the distance its parts have at the moment it is switched on. Put the model into the hand first, then parent it.
- **Weathered paint looked like a leopard.** Chips smaller than a hand, and close to the colour of the paint. Dark spots on yellow read as fur.
- **A headlight inside its own shell throws no light when it casts shadows.** Shadows off, and the light on an `Attachment` in front of the glass. From the driver's seat the hood hides the road, so the lamps point almost straight ahead.
- **Studio's `screen_capture` doesn't show signs that are always on top** (`BillboardGui.AlwaysOnTop`), and its recordings end after 30 seconds.
- **In a play test there are two of each map:** the one in `workspace.Maps` and the copy in `workspace.ActiveMap` that is being played. Look for things in the second.
- **`Sync` said "changed in Studio" about a script nobody had touched:** the list of checksums was old. Compare the text before writing over it.

## The bigger map (25 Dec 2026)
From 524 to 690 studs across, 137 hiding places, 51 places for parts. A ring path joins eight new places, and nine paths join it to the middle: the wreck behind the slide, a second landing, the powder shed, the fire crew's tents, a fishing hut, the first camp, a burnt clearing, and the oldest trees. Each has a lamp that can be seen from the path, something to hide in, and two ways out.

## Tested on 25 Dec 2026, second pass, on one PC with bots
- **Won three times** from the first part to the drive out, with 3 and 4 survivors and him standing still: parts, hood, engine, boarding, 40 seconds of waiting, the ride in the cab and on the bench, the ending text.
- **Lost once with him hunting six:** 5 of 11 parts were in before the first death (86 s), 8 of 11 at 124 s, 10 of 11 with one survivor left at 258 s. The bots never hide and always know where the parts are. After that he got the 8 seconds after a kill and the last parts got their marks. **No full round with him hunting since then.**
- **As him:** a chase of 9 seconds, out of breath, the survivor got from 19 to 94 studs.
- **Untested:** several real players, phones, 8 and more players, by ear. There is no real sound for the starter and the drive yet: it uses `Winch`, `Engine`, `Slam` and `Collapse`.

## The flood (26 Dec 2026, evening): his mission from scratch
**Why:** Brady: "doesn't it keep them concentrated in one area, trying to find truck parts, winching, and driving?" and "there should never be ONE area the players need to return to". Parts, hood and gas cans are gone. The plot he approved: **log jams dammed the creek, the road and the gorge stand under water.**

| Step | What | How it is built |
|---|---|---|
| Task 1 | winch a log jam loose, 5 of 6 at most | job `Winch`, 12 turns, 11 s. `JAMS` in the builder |
| Task 2 | mend a pump where it stands, 5 of 6 at most | five faults, each its own job: `PumpBelt`, `PumpFuel`, `PumpPlugs`, `PumpHose`, `PumpClog`, then four pulls at the starter. 9 to 11 s for steady hands |
| After each | the water falls one step, in 6 s | `Game/Flood` |
| Final | crank the truck by hand (`TruckCrank`, 17 s) **or** let the rope bridge down (`BridgeWinch`, 17 s), 444 studs apart | `Game/Leave`: whoever reaches an open one is away, then 75 s for the rest |
| End | the truck drives off and he stands where it was; they run over the bridge and he stays at the lamps; first light and he is gone; or he stands in the light of the empty truck | `Client/Closings/Bigfoot` |

3 players 2 + 2, 5 players 3 + 3, 8 players 5 + 5, counted by `Game/Anywhere`. Which places are used is drawn anew each round, for a small lobby near each other.

**How the map is made:** the builder has a step of its own for it, on top of the finished map: `require(CinemaBuilders.Bigfoot)(centre, "Bigfoot", "flood")`. It can be run again at any time and takes its own things away first. It sets the winches, pumps, crank, exit, nine new pieces of cover near the work, and the pump tools in `WorkKit`.

**Water in our own terrain slots:** `Game/Flood` reads the ground once with `ReadVoxelChannels` and writes only `LiquidOccupancy`, so the ground keeps its material. Which water: map attributes `Floods` and `Centre`. `ServerScriptService.Flood` starts it when the map comes and puts everything back when it goes. Bigfoot wades (`Swims`), survivors swim.

**The camera:** three weak flashes instead of one strong one (Brady wanted it different from the flare): a second of white, then 30% slower for 2.6 s, never held still, 5 s until the next. **For 1.3 s he can't hit anybody** (`Blind`): without it a blow he had already begun still landed, and the camera felt useless. Whoever keeps running gets from 12 to 26 studs away, whoever stands still is hit after 2.3 s. All of it is one row in `Config.Charms.Bigfoot`. A camera that is put down keeps what is left in it.

**Learned on the way**
- **A loose place on a map hides what it belongs to.** `Client/Work` hid the pump round the spot you work at, because the spot's nearest model was the whole map. `whole = true` on the job keeps the parent in the picture.
- **Put a crank in front of the visible shell, not of the collision box:** the truck's bumper stands 1.6 studs further out than its solid part.
- **A camera of a closing film stood in a tree, one in the truck bed.** Send the film to a running round (`Remotes.Effect:FireAllClients("Closing", ...)`) and look at 1, 3 and 5 seconds.
- **Two headlamps of 16 burned the yard white** as soon as the truck ran. 1.6 now.

**Tested, on one PC:** every job by hand (winch 11 s, pumps 9 to 11 s, truck 19 s), both ways out, the 75 seconds, all four closing films, the case file; the camera from both sides; him wading. Whole rounds with bots:

| Survivors | Bigfoot | Work done | First out | Over | Got away |
|---|---|---|---|---|---|
| 3 | stood still | 106 s | | 159 s | 3 of 3 |
| 7 (one was a player who stood still and couldn't be hurt) | hunted | about 135 s | about 50 s later | 277 s | 2 of 7: 3 caught, 2 left behind. 9 chases, 14 s on average, 4 got away |

**Not tested:** people, phone, gamepad, the sounds by ear, a whole round with a person as Bigfoot.

### The smaller map for 3 or 4 players (26 Dec 2026, night)
Only the camp, the river, his den and the way west are open: both ways out, 4 of 6 jams with their winches, 5 of 6 pumps, 43 of 54 hiding places, 15 of 20 places to search, 21 of 31 dead trees to push over. North, north west and east are shut by redwoods that came down in a storm, two over each other, with root plates and boulders (`Banks.Timber` in `CinemaBuilders/SmallMaps`, only pieces the map already has). 78 standing trees, stumps and logs in their way carry the tag `Out_Bigfoot_West` and are taken away in such a round. **After the map was built again, or the step "flood" ran:** `require(CinemaBuilders:Clone().SmallMaps)("Bigfoot")`. A winch and its jam must be on the same side of the line.

### Putting it into a place that has the old map
1. All scripts named in `MESSAGES.md`, 26 Dec, 21:35 ET.
2. The new models into the kit, in Edit: `require(ServerStorage.CinemaBuilders.Forge:Clone()).sort(game:GetObjects("rbxassetid://72261607488462")[1], "PineGear")`. It adds `Pump`, `PumpBelt`, `PumpPlugs`, `PumpHose`, `PumpClog`, `BridgeLeaf`, `HandCord`.
3. `require(ServerStorage.CinemaBuilders:Clone().Bigfoot)(Vector3.new(18000, 0, 0), "Bigfoot", "flood")`, 2 seconds. It changes the standing map and can be run again. Right answer: "Flood: 6 jams, 6 pumps, the bridge hauled up. Taken away: " and nothing after it.
4. The four symbols are image 79247625987932, already in `Shared/Art`.
