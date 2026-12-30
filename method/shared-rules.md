# The shared rules of a hunt, and how a monster uses them

Built 28 Dec 2026 after Brady's playtest (`plan/PLAYTEST-RULES-2026-12-28.md`). One set for all monsters: change it here, never per map. "Tried" = seen in Studio with real keys, bots as the others. Nobody has tried any of it with real players or on a phone.

## Second ability (tried: the Wendigo's and El Silbón's)
- **Key:** R, L1 on a gamepad, a button on a phone. `Inputs.Cryptid.Second`, made in `Client/Keys`. F stays free: in a disguise it is the flashlight.
- **To give a monster one:** `Config.Cryptids.<Id>.Second = { Name, Short, Icon, Cooldown, Tip, .. }` and in `Game/Combat`, at the block `Combat.Second = {}`: `Combat.Second.<Id> = { start, stop, can, bot }`, or `{ use = fn }` if it does its waits by itself (`Game/Scent`). What each one has to return is written there.
- The button, its wait, "Cancel" (only for what is a real choice: `Stops` on its body, set by `Game/Combat`; chain, count, burrow and disguise, Brady 29 Dec 2026), the line at the bottom, the remote (`Actions.Second`) and the bots are there already. `Client/Effects` gets `On.Second(monster, id)` when it begins. The line that teaches it: `Do2` in `Client/Cues`.
- On its body: `SecondReadyAt`, `CastSecond`. Ready when the hunt begins. The two abilities are always `Config.Apart` (8 s) apart, in both directions.
- **Renamed:** the second chance of a caught survivor was `Combat.second`. It is `Combat.chance` now.

## Breath (tried: the bar, the wait after a gasp, bots)
- Whoever hides breathes, and hears it. Near enough, the monster hears it too and sees where. Space (A) holds it for 7 s (`Config.Breath`).
- **Three kinds, quiet to loud** (Brady, 29 Dec 2026, 17:25 ET: *"normal breathing while hiding is the quietest ... the longer u hold ur breath before releasing it the louder it is when u release, but never too loud"*): breathing 14 studs, letting go 17 to 24 the longer it was held, out of air: a gasp, 30. Large things in between take their share (Noises, below). Ranges: `Config.Noise` Breath, Go, Gasp. Loudness: `LOUD` and `HIS` in `Client/Breath`.
- `Breath.open(untilTime, range)` in `Game/Breath` makes everybody's breath count for a while, also outside a hiding place (the Wendigo's Hunger). Whoever holds it then walks at 40 % and can't run.
- Attributes: `Breathes`, `Holding`, `Air`, `AirAt`, `AirRest`. Screen and sound: `Client/Breath`.
- Space also climbs. While breath counts it climbs only for somebody who walks toward the thing.

## Noises (seen: running and breathing)
- **Sound and sign are one call:** `Cues.noise(name, where, words, range, o)` on the screen, `kit:sound(name, part, volume, range, speed, says, done)` from the server. No sound, no sign. `Kit:noise`, `On.Ripple` and `Cues.sound` are gone. `Cues.heard` only for what makes its sound by itself (steps, breath). (Brady, 29 Dec 2026, 13:23 ET: *"it's very important any noise indicator u get is smth u can ACTUALLY hear in game"*)
- **Who listens decides how loud** (13:31 ET: *"if im the monster and im jsut barely in range ... i hear it faintly, but if im right next it it i just hear it at like a medium volume ... they dont rlly need to hear it unless they are the one doing the task"*). Monster: `Sounds.told`. Survivors: `Sounds.work`, no signs. Numbers: `Config.Noise.Level`, table in `method/sound-levels.md`. A new sound needs its measured loudness in `LEVEL` (`Client/Sounds`), and has to be heard within 0.3 s of its start.
- **The last jobs of a map are an alarm** (14:31 ET: *"extraction tasks should alert the monster from anywhere on the map"*): after 1.5 s of real work he hears them from everywhere and a sign says which place it is, until 5 s after the last hand let go. A quick tap fools nobody, and stopping doesn't begin it anew. `Config.Noise.Alarm`, `Kit.hands`, `Cues.stepAlarm`. Bots go there too (`kit.alarm`).
- Words and ranges that every map shares: `Config.Noise`. Running: `Client/Noises`.

## Hiding (Brady, 29 Dec 2026, 01:30 ET; not played yet)
- **The monster doesn't see a hider at all until it knows of them:** no body, no crack in the door, no prompt, no hint, no bump. It knows because it watched them go in (within 30 studs, in front of its eyes, nothing solid in between; being near isn't enough. Brady, 02:10 ET: "it counts as seeing someone go into a hiding spot from sooo far away"), or because it heard them breathe.
- **The time adds up over all places** and runs back outside as fast as it ran, so hopping out and in gains nothing. Holding the breath silences them but doesn't stop the time. After 18 s only the hider reads "GET OUT SOON", **after 25 s they are out**, at the front of the place, and can't hide anywhere until all of it has run back, another 25 s ("No hiding for 12 s" over their stamina, attribute `HideAt`). They are never simply visible in there (Brady, 29 Dec, 17:25 ET: *"instead of js being visible u should get forced out of the spot"*).
- **It drags out only then**, right at the place. A prompt, never a blow.
- **It hears breathing only, and only of hiders** (ranges: Breath, above). Nobody hears a heartbeat at all, for no reason (01:38 ET: "completley scrap heartbeat").
- Everything is decided in `Game/Hides` (attribute `Shown`), drawn in `Client/Unseen`, numbers in `Config.Hide`. A new way to find people must not touch somebody with `Hiding` and without `Shown`.

## Prompts and solid things (Brady, 29 Dec 2026; not played yet)
- **No prompt through a wall or a door.** `Shared/Sight` is the one rule, on the screen (`Client/Prompts`) and on the server (`Game/Kit`). A thing with a prompt needs its box where a hand would touch it.
- **What has a door or a lid is solid for the monster**, right through (`Ward.shut`).

## Movement (tried)
- Nobody jumps or swims. One steady speed for every monster: take `Winded` out of yours. Things from 1.1 to 4.1 studs high are climbed with Space and can't be walked over, unless they lead up to something.
- Water: 85 % for both sides, nothing deeper than a waist (`Game/Shore` walls deep water off by itself).

## Light (seen on the Wendigo's map)
- Every hunt is 0.22 darker (`DARKER` in `Client/Night`). With the flashlight on, survivors see 1.4 times further (`Config.Sight.Torch`).
- **Seeing is fair at night** (Brady, 29 Dec, `Config.Sight`): on a monster's screen people sink into the dark from 60 studs on and are gone at 105, with a lit lamp at 168 (`Client/Far`). People whose lamp is off get used to the dark, and see the monster's shape as far as it sees them. A new monster gets this by itself.

## Rounds (tried: hidden clock not)
- **How strong a monster is against how many** (Brady, 29 Dec): `Config.Group`, by survivors at the start, the same for all monsters: the wait after an ability (`Rest`), the pause after a hit or a miss (`After`), the speed (`Pace`). 1 with five. Use `Config.rest(id, seconds, survivors)` for a new ability; no list of its own for a monster any more.
- `Config.Length`: minutes by the size of the lobby, 8 with two survivors to 12 with seven, worked out from the number and length of the tasks. Change the tasks, and this has to be worked out again. Survivors see no clock, the monster wins when it runs out. No task before the monster is out.
- **The end of the clock** (`Game/Clock`, `Config.Clock`, 29 Dec): the last part of a mission always has at least 150 s. Whoever is at a way out at zero may finish, 75 s at the most (the longest escape task). Everybody is told at one minute and at ten seconds. Written, not run yet.
- **How far a monster hears** (Brady, 29 Dec 2026, 17:25 ET: *"it's easier to hear running, breathing, any noise when it's out in the open ... when there's a big object like a house between a monster and a person outside, the range that the monster gets alerted abt noises is shorter ... multiple large objects in between makes it even fainter"*). In the open 80 % of a survivor's range (`Config.Noise.Ear`, it was 60 %), one large thing in between leaves 60 % of that, two or more 40 % (`Config.Noise.Past`), and what would be left of less than 10 studs is nothing. Running: 38, 23, 15 studs. Work: 50, 30, 20 (60 until 29 Dec, 20:52 ET, Brady: "drop doing a task in the open down to 50"). A missed check: 110, 66, 44. Whoever is in the same building hears everything as if it had no walls. The last jobs still reach the whole map.
  - **What is large stands in one list per map, `Shared/Large`**, in plain words, for Brady to correct. Look at it with `DevTools/LargeCheck`. A new map needs its list there.
  - **For a new noise of a survivor: `View.ear(range, where)`**, with the place it comes from. It gives 0 when nothing arrives: no sound and no sign. Sound and sign always use the same number.
  - A sign is a direction: up to 22 % of the way beside the spot, no metres, gone after 2.4 s; a runner makes one every 1.8 s. `exact = true` in `Cues.heard` for what may stand on the spot. F2 slider "Monster hears".
- **Nobody is told that a trick worked** (Brady, 29 Dec, on the Wendigo's voices: "it shouldnt have a indicator for like someone beleived u"). The monster has to see it in what people do.
- **Speeds follow the kit** (Brady, 29 Dec: the Yeti and the Skinwalker were too fast for what they can do): El Silbón 17, Wendigo 16.6, Bigfoot and Krampus 16.2, Yeti 15.6, Skinwalker 15.4. A survivor sprints 19.5 and jogs 13.5 without breath. First values, not measured yet. Reasons: above Bigfoot's `Speed` in `Config`.
- **Krampus aims his chain himself** (Brady, 29 Dec): a point in the middle, nothing that says who is in reach, a small help within 4 degrees (`Chain.near` in `Shared/Chain`). It helps only against somebody he sees from head to foot with nothing in the way of the pull, never against anybody hiding (`Chain.open`). Too far is a miss and costs the cooldown.
- **Every task is press once, then skill checks** (Brady, 28 Dec, evening): `n`, `game` and `tap` in `Shared/Jobs`, all times in `Config.Tasks`. The bar fills by itself all the time, three checks in a task and five in an escape task speed it up (29 Dec, 17:32 ET). An escape task takes 45 s with one survivor alive, 5 s more for each of the others (`Config.Tasks.Escape`). A miss, or one that is let go by, is heard and puts them on Krampus's list, and takes nothing away (29 Dec, 13:13 ET). `method/hands-on-tasks.md`.
- **Big lobbies:** more tasks, and only a little longer: 23 s for up to 4 survivors, 25 s with 5, 27 with 6, 30 with 7 (`LONGER` in `Game/Anywhere`; Brady, 29 Dec 2026: "maybe MAYBE increase the length of tasks with more players so u dont need to make it a ridiculous amount"). Up to `Config.Stun.Gift` survivors each begin with a flare.
- **How many jobs:** `MANY` in `Game/Anywhere`, the same on every map: one and a half for each survivor, without the monster, rounded up (Brady, 29 Dec 2026). Survivors 2 to 7: 2+1, 3+2, 4+2, 5+3, 6+3, 7+4. **The first number is the kind that matters most there** ("like in wendigo there should be more ppl to find than fires to light"): the lost, Bigfoot's log jams, the boots, the bones, the Yeti's slides, and at the Skinwalker the graves (`main = true` in the second kind). One spare of each kind stays. A place for each has to be on the map.
- **Which places, and one spare of each** (Brady, 29 Dec 2026: "make it so every task has the amount needed +1 so there's only one redundancy"): `Anywhere.choose` picks them for five maps, 60 tries of which about the best one counts. Two of a kind at least 220 studs apart is the wish, then 140 from the start, then the two kinds 110 from each other; with few players nothing far out (`AREA`). The Wendigo has his own (fires by distance, people through `Game/Spots`). In Studio `State.Places` says live how many are open, how close the closest two are and how near the start. **A new map needs places of a kind that lie 120 studs apart:** with 6 and 7 survivors nearly all of them are in use, and then neighbours can't be avoided (El Silbón's doorsteps 21 studs, the Yeti's slides 49).
- **Tests:** `R.dev:FireServer("Hide", i)` puts the nearest bot into hiding place i, `"Busy"` puts it to work at the nearest job (`Game/Dev`).

## Signs (Brady, 29 Dec 2026, 01:53 ET; not tried in the game yet)
- **Tasks:** `kit:marker(part, label, carrying, icon, him, { kind = "Task" })`. Survivors see the nearest 3 open ones, the monster (him = true) the nearest 5, through walls, never found first. Both kinds of task count together; what fits the thing in your hands always has one of the three. One that is shown stays until another is clearly nearer (15 % and 8 studs), so they don't flicker.
- **The last places and the ways out:** `{ kind = "Final" }`, yellow, larger, with their name, all of them, for everybody. `Anywhere.final` and `Leave` do it by themselves.
- **Not marked:** what a mission wants you to search for. That is one thing on the six maps: **the people in the snow** (Wendigo), for him as well. Marked are his signal fires; Krampus: presents with empty hands, boots with a present, shrines; El Silbon: bones with empty hands, graves with a bone, chimes; Yeti: slides, wires; Bigfoot: jams, pumps; Skinwalker: houses, graves.
- No sign over what you are working on, none across the skill check, fainter in the middle of the picture (`Client/Marks`).
- `{ seen = true }` is still there for something that should only be marked once somebody has seen it.

## Skipping a film (28 Dec 2026, not tried yet)
Whoever presses Skip is out of the film at once and walks about in the Archive until the others are ready. `Game/Skip` moves the body there and back, `View.phase()` says "Waiting" to that player instead of "Cutscene", `View.skipped()` tells you which it is. When 90 % of the survivors have skipped, the film is over for everybody. The monster keeps watching. Alone in Studio: `TestStays = true` on `ServerScriptService.Game` acts as one more person who keeps watching.

## Weather
No map has an open sky: "Clear" only means that nothing falls (`Shared/Weather`).
