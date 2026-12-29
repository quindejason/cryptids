# The shared rules of a hunt, and how a monster uses them

Built 28 Dec 2026 after Brady's playtest (`plan/PLAYTEST-RULES-2026-12-28.md`). One set for all monsters: change it here, never per map. "Tried" = seen in Studio with real keys, bots as the others. Nobody has tried any of it with real players or on a phone.

## Second ability (tried: the Wendigo's and El Silbón's)
- **Key:** R, L1 on a gamepad, a button on a phone. `Inputs.Cryptid.Second`, made in `Client/Keys`. F stays free: in a disguise it is the flashlight.
- **To give a monster one:** `Config.Cryptids.<Id>.Second = { Name, Short, Icon, Cooldown, Tip, .. }` and in `Game/Combat`, at the block `Combat.Second = {}`: `Combat.Second.<Id> = { start, stop, can, bot }`, or `{ use = fn }` if it does its waits by itself (`Game/Scent`). What each one has to return is written there.
- The button, its wait, "Cancel", the line at the bottom, the remote (`Actions.Second`) and the bots are there already. `Client/Effects` gets `On.Second(monster, id)` when it begins. The line that teaches it: `Do2` in `Client/Cues`.
- On its body: `SecondReadyAt`, `CastSecond`. Ready when the hunt begins. The two abilities are always `Config.Apart` (8 s) apart, in both directions.
- **Renamed:** the second chance of a caught survivor was `Combat.second`. It is `Combat.chance` now.

## Breath (tried: the bar, the wait after a gasp, bots)
- Whoever hides breathes, and hears it. Within 10 studs and with nothing solid between, the monster hears it too and sees where. Space (A) holds it for 7 s (`Config.Breath`). Out of air: a gasp that carries further.
- `Breath.open(untilTime, range)` in `Game/Breath` makes everybody's breath count for a while, also outside a hiding place (the Wendigo's Hunger). Whoever holds it then walks at 40 % and can't run.
- Attributes: `Breathes`, `Holding`, `Air`, `AirAt`, `AirRest`. Screen and sound: `Client/Breath`.
- Space also climbs. While breath counts it climbs only for somebody who walks toward the thing.

## Noises (seen: running and breathing)
- **`Cues.heard(position, words, range, o)` is the only way to show a monster a noise.** It makes ring and word together. The sound has to reach as far as the sign. `o.key` = who made it: their next sign replaces the old one.
- Words and ranges that every map shares: `Config.Noise`. Running (48 studs) and machines (`kit:noise(part, on, says)`): `Client/Noises`, for every monster.

## Hiding (tried: a closet, from the monster's side)
- The monster can drag somebody out only once it knows: it saw them go in (8 s), heard them (6 s), or stood right there looking for 3 s. It is a prompt, never a blow. `Config.Hide`, `Game/Hides`.
- Still to come: looking out through a gap, the move for it.

## Movement (tried)
- Nobody jumps or swims. One steady speed for every monster: take `Winded` out of yours. Things from 1.1 to 4.1 studs high are climbed with Space and can't be walked over, unless they lead up to something.
- Water: 85 % for both sides, nothing deeper than a waist (`Game/Shore` walls deep water off by itself).

## Light (seen on the Wendigo's map)
- Every hunt is 0.22 darker (`DARKER` in `Client/Night`). With the flashlight on, survivors see 1.4 times further (`Config.Sight.Torch`).
- **Seeing is fair at night** (Brady, 29 Dec, `Config.Sight`): on a monster's screen people sink into the dark from 60 studs on and are gone at 105, with a lit lamp at 168 (`Client/Far`). People whose lamp is off get used to the dark, and see the monster's shape as far as it sees them. A new monster gets this by itself.

## Rounds (tried: hidden clock not)
- **How strong a monster is against how many** (Brady, 29 Dec): `Config.Group`, by survivors at the start, the same for all monsters: the wait after an ability (`Rest`), the pause after a hit or a miss (`After`), the speed (`Pace`). 1 with five. Use `Config.rest(id, seconds, survivors)` for a new ability; no list of its own for a monster any more.
- `Config.Length`: minutes by the size of the lobby, 8 with two survivors to 12 with seven, worked out from the number and length of the tasks. Change the tasks, and this has to be worked out again. Survivors see no clock, the monster wins when it runs out. No task before the monster is out.
- **The end of the clock** (`Game/Clock`, `Config.Clock`, 29 Dec): the last part of a mission always has at least 150 s. Whoever is at a way out at zero may finish, 60 s at the most. Everybody is told at one minute and at ten seconds. Written, not run yet.
- **Monsters hear 40 % less far** (Brady, 29 Dec: "it seems like onsters hearing is a lil TOO good", then "the sound hearing has crazy range on it icl"): `Config.Noise.Ear` 0.6 on every noise of the survivors, sound and sign alike, through `View.ear(range)`. Not on a missed check (90 studs), the last jobs (whole map) and the breath of a hider (14). A sign is a direction: up to 22 % of the way beside the spot, no metres, gone after 2.4 s; a runner makes one every 1.8 s. `exact = true` in `Cues.heard` for what may stand on the spot. F2 slider "Monster hears".
- **Nobody is told that a trick worked** (Brady, 29 Dec, on the Wendigo's voices: "it shouldnt have a indicator for like someone beleived u"). The monster has to see it in what people do.
- **Speeds follow the kit** (Brady, 29 Dec: the Yeti and the Skinwalker were too fast for what they can do): El Silbón 17, Wendigo 16.6, Bigfoot and Krampus 16.2, Yeti 15.6, Skinwalker 15.4. A survivor sprints 19.5 and jogs 13.5 without breath. First values, not measured yet. Reasons: above Bigfoot's `Speed` in `Config`.
- **Krampus aims his chain himself** (Brady, 29 Dec): a point in the middle, nothing that says who is in reach, a small help within 4 degrees (`Chain.near` in `Shared/Chain`). It helps only against somebody he sees from head to foot with nothing in the way of the pull, never against anybody hiding (`Chain.open`). Too far is a miss and costs the cooldown.
- **Every task is press once, then skill checks** (Brady, 28 Dec, evening): `n`, `game` and `tap` in `Shared/Jobs`, all times in `Config.Tasks`. A mistake is heard and costs about a second. `method/hands-on-tasks.md`.
- **Big lobbies:** more tasks, never longer ones (`long = true` in `Anywhere.new` is gone since 28 Dec: Brady wants every task at 15 to 25 s). Up to `Config.Stun.Gift` survivors each begin with a flare.
- **How many jobs of each kind:** `COUNT` in `Game/Anywhere`, by survivors 1 to 7: 2, 3, 4, 5, 5, 5, 5. A map with `each` or `most` counts for itself. The map needs one place more than that of each kind.
- **Tests:** `R.dev:FireServer("Hide", i)` puts the nearest bot into hiding place i, `"Busy"` puts it to work at the nearest job (`Game/Dev`).

## Signs (not tried yet)
- `kit:marker(part, label, carrying, icon, him, { seen = true })`: no sign until a player has had it in view, and then only for them. `seen = "never"`: none for anybody.

## Skipping a film (28 Dec 2026, not tried yet)
Whoever presses Skip is out of the film at once and walks about in the Archive until the others are ready. `Game/Skip` moves the body there and back, `View.phase()` says "Waiting" to that player instead of "Cutscene", `View.skipped()` tells you which it is. When 90 % of the survivors have skipped, the film is over for everybody. The monster keeps watching. Alone in Studio: `TestStays = true` on `ServerScriptService.Game` acts as one more person who keeps watching.

## Weather
No map has an open sky: "Clear" only means that nothing falls (`Shared/Weather`).
