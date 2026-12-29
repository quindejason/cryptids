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

## Hiding (Brady, 29 Dec 2026, 01:30 ET; not played yet)
- **The monster doesn't see a hider at all until it knows of them:** no body, no crack in the door, no prompt, no hint, no bump. It knows because it watched them go in (within 60 studs, in front of its eyes, nothing solid in between; being near isn't enough), because it heard them breathe, or because they stayed longer than 25 s.
- **The time adds up over all places** and runs back at half speed outside, so hopping out and in gains nothing. Holding the breath silences them but doesn't stop the time. 7 s before, only the hider reads "GET OUT SOON".
- **It drags out only then**, right at the place. A prompt, never a blow.
- **It hears breathing only, and only of hiders** (14 studs, a gasp 26). No heart, also not the last survivor's. A survivor hears their own heart from 34 studs on.
- Everything is decided in `Game/Hides` (attribute `Shown`), drawn in `Client/Unseen`, numbers in `Config.Hide`. A new way to find people must not touch somebody with `Hiding` and without `Shown`.

## Prompts and solid things (Brady, 29 Dec 2026; not played yet)
- **No prompt through a wall or a door.** `Shared/Sight` is the one rule, on the screen (`Client/Prompts`) and on the server (`Game/Kit`). A thing with a prompt needs its box where a hand would touch it.
- **What has a door or a lid is solid for the monster**, right through (`Ward.shut`).

## Movement (tried)
- Nobody jumps or swims. One steady speed for every monster: take `Winded` out of yours. Things from 1.1 to 4.1 studs high are climbed with Space and can't be walked over, unless they lead up to something.
- Water: 85 % for both sides, nothing deeper than a waist (`Game/Shore` walls deep water off by itself).

## Light (seen on the Wendigo's map)
- Every hunt is 0.22 darker (`DARKER` in `Client/Night`). With the flashlight on, survivors see 1.4 times further (`Config.Sight.Torch`).

## Rounds (tried: hidden clock not)
- `Config.Length`: minutes by the size of the lobby. Survivors see no clock, the monster wins when it runs out. No task before the monster is out.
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
