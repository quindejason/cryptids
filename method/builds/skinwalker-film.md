# The Skinwalker's second opening film: twenty-two arrived
- **Made by, and when:** quindejason's Claude (a helper for the film), 28 Dec 2026
- **Status:** built and played in a real round in Studio. **Not switched on:** the game still plays `Cinema/Films/Double`. Its ten lines were recorded on 28 Dec by our own narrator. quindejason hasn't seen it
- **Script:** `Cinema/Films/DoubleCrowd`, 57.8 s, six takes. Story and words: `plan/our-four/5b-the-skinwalker-in-the-crowd.md`

## What the other films do well, and what this one took from them
1. **One idea in each take, and few takes.** El Silbón and the Wendigo have six takes of 5 to 23 seconds. Ours are 8 to 11
2. **The camera travels on one soft rail and comes to rest on the thing that counts** (`Cinema/Rail`, `rest = true`). Lens 32 to 52 degrees, narrower at the end
3. **Black only where the place changes,** under a second. In the first take black stays until 2.4 s, because lamps need that long after the roll
4. **Three seconds for a line, then a pause.** One red word. The picture shows the thing in the moment it is said
5. **Two kinds of light:** a warm flame somebody carries, and cold moonlight from behind. The map's own lamps are turned down round every take (`f:borrow`), or faces burn white
6. **Everybody breathes, looks and does a small job.** Nobody waits for the camera
7. **Quiet before the fright.** The crickets stop, then one small sound
8. **The monster is hardly there.** Here it is never seen at all

## The takes
| Take | From | Seconds | Picture |
|---|---|---|---|
| 1 | 0 | 10.4 | Two trucks come up the road, pass us, and drive through the gate behind the sign SALLOW FORK, KENTUCKY |
| 2 | 10.4 | 8.8 | On the first truck: blankets, suitcases, tired faces, a lantern on the floor |
| 3 | 19.2 | 11.2 | At the ticket gate the lamps go on one by one. The last one down is the man in the pale hat |
| 4 | 30.4 | 8 | A woman goes in, the door shuts, two of us nail boards over it. One of them hears something |
| 5 | 38.4 | 8.6 | A spade, a shallow grave, and the pale hat |
| 6 | 47 | 10.8 | Along the backs at supper. All lamps on the right. One on the left, and he turns his head |

**The man in the pale hat** is a townsman (`People.Looks.PaleHat`, added by the film itself), never a player. He is the only one who doesn't breathe or blink, he lights his lamp alone, and always holds it in the left hand.

## The ten voice lines
| Sound | In its take | In the film | Words |
|---|---|---|---|
| `ToldDoublePlaceTwo` | 0.7 | 0.7 | Sallow Fork, Kentucky. October, nineteen sixty-two. |
| `ToldDoubleTaking` | 0.8 | 11.2 | One town over, something was taking people. |
| `ToldDoubleRan` | 4.7 | 15.1 | So the rest packed their trucks, and ran. |
| `ToldDoubleLeft` | 1.0 | 20.2 | Twenty-one people left. |
| `ToldDoubleArrived` | 4.4 | 23.6 | Twenty-two arrived. |
| `ToldDoubleCounted` | 8.2 | 27.4 | Nobody counted. |
| `ToldDoubleBoard` | 0.7 | 31.1 | Board up the doors. It can't get through. |
| `ToldDoubleGraves` | 0.8 | 39.2 | Find the ones it buried. It can't wear their faces again. |
| `ToldDoubleAnyone` | 0.9 | 47.9 | It can look like anyone you came with. |
| `ToldDoubleHandTwo` | 5.4 | 52.4 | But it holds its light... in the wrong hand. |

`ToldDoubleHand` without "Two" is the old film's line, "in the left hand". This film no longer plays it.
In `Board` the second sentence begins 1.38 s after the start of the line, in `Graves` 1.88 s: that is when the captions change. `PlaceTwo` takes 4.5 s, longer than a slot of 4, so it stands whole at 40 s in the recording.

## How it is made
- **The truck** is Bigfoot's crew truck. During a round no other map is on a player's device, so the film fetches its meshes by id (`AssetService:CreateMeshPartAsync`) and gives them the surfaces of `MaterialService`. If that fails, a plain truck of parts takes its place
- **From `WorkKit`:** the spade, and the heap (coal, painted as earth). **Made of parts in the film:** suitcases, blankets, boards, hammer, the sign, the hole
- **Borrowed from the map and put back:** gate 1 and its lamp and chain, `Slide1`, the school's door, the lamps round each take

## Switching it on
1. `Client/Films/Double` must load `DoubleCrowd` instead of the film with its own name
2. `Config.Cryptids.Double.Film = 57.8`
3. The ten lines in `Shared/Audio`

## Tested
- Two whole rounds in Studio with the game's own roll, film player, captions and sounds, and a third one up to take 6. One player with an avatar, bots. No script errors. One slow frame (over 0.05 s) in the first round
- Stills of every take, about 45 in all. Looked for: feet, floating things, faces, captions, the lamp on the left
- A program looked for jumps from one thirtieth of a second to the next. It found two (at the second board, and the spade). Both are gone
- After the film gate, gate lamp and door were as before, and nothing of the film was left

**Not tested:** sound by ear, the film watched as a moving picture, a phone, reduced motion, skipping halfway, a slow connection, real avatars of other sizes, more than one player, the plain truck, a round that leaves `Slide1` on the road.

## Learned
- **Test pictures are brighter than the game.** The game adds grain, dark corners and paler colours. Judge the light in a real round
- **White clothes and white hair burn before skin does,** above all in front of headlights. The first woman in blue was a white glow and is now somebody else
- **The heap in `WorkKit` is coal.** Take its picture off (`SurfaceAppearance`) and it can be earth
- **Blankets of parts look like boxes** from near. A real one from Blender would help take 2 most
- **A film set has things in it that only bother the camera.** Take 2 looked through the truck's own hoops and rolled canvas. `f:borrow(part, "Transparency", 1)` takes them away for one take and puts them back by itself. Colour each mesh of a prop differently once to see which one is in the way

## Second pass, 28 Dec (quindejason: "the background of the first scene is a void, fix that")
- **Take 1:** the map ends at z 360 and the camera looked past it. `land()` mirrors the last 64 studs of ground twice beyond the edge, on the player's device only, with a bend in the road and cloned trees. All of it goes away with the film's folder (checked: 0 blocks left in the round after)
- **Take 2:** the camera sits lower and further left, `Old` moved one row nearer so the man in the pale hat is free, the painted iron (hoops and cab) and the rolled canvas are hidden for this take
- **Take 5:** is now at the map's real open grave, `(-117.2, 97.4)`. The flat one is gone. The box blankets in take 2 are gone too
- Seen as stills in four more rounds, one player. Not seen as a moving picture, not heard
