# Seven monsters, seven ways to hunt

Brady, 26 Dec 2026: the monsters "all slap you, and their ability just makes them slap you better". So every monster gets **its own way to win**, and survivors get **at least three answers** to it: one that keeps them from being found, one that wins or shortens a chase, one that beats the ability. At least one takes timing, at least one takes a friend.

**Rules for all of them**
- **An attack hits exactly where the arm goes** (`Shared/Swings`), never through a wall. Reaching through a window at somebody who stands right behind it is fair.
- **An ability makes a new problem, not a better slap.** It has a clear sign, long enough to react to on a phone (0.6 s or more). It can be canceled only where that is a real choice (Brady, 29 Dec 2026): Krampus's chain, El Silbón's count, the Yeti's burrow, the Skinwalker's disguise. `begins(c, true)` in `Game/Combat`.
- **Every answer costs something:** breath, noise, a limited number, a cooldown. Stuns can't be chained (`immuneUntil` in `Game/Combat`).
- **Teach it in one line,** at the start of the round and on the death screen.
- **Aim: a good player gets away in about half of all chases,** and a chase lasts 20 to 40 seconds. Bots can't prove that. Measure it with people.

> **Replaced 28 Dec 2026 (Brady): every monster gets a SECOND ability.** One of the two is strategic (find, track, lure), the other an attack (catch), and neither may need explaining: section 11 of [the playtest rules](../plan/PLAYTEST-RULES-2026-12-28.md). Also new there: no monster sprint, nobody jumps, monsters may wade. The rest of the budget stands.

**The budget: the same for every monster.** (Brady, 26 Dec 2026: how complicated they are has to be consistent across the monsters. El Silbón shouldn't have a bunch of features while the rest don't, and it should never get too complicated.)

| One attack | ~~One active ability~~ Two since 28 Dec | One passive that balances | One thing it can't stand |
|---|---|---|---|
| One button. What follows by itself (the Wendigo's second claw) is still one | One button, one sign, one answer that takes timing | One sentence with a buff and its price. Not two of them | One object, picked up and used like a flare. See [things-they-hate.md](things-they-hate.md) |

**Anything new replaces something. It is never added on top.** What a legend offers beyond that becomes scenery (dried chilies by the doors in Caño Callado), a sound, or a line of the narrator. The same for every monster and so not counted: breath, chases, windows, hiding, flares, things to pull down, the mission.

**Checked on 26 Dec 2026, nothing cut yet:**

| | Attack | Ability | Passive | Can't stand | Result |
|---|---|---|---|---|---|
| Bigfoot | 1 | 1 | hears who runs / everybody hears him | camera | **One over:** knocking on a tree is a second tool against him |
| Yeti | 1 | 1 | footprints / blind downhill | juniper | Fits |
| Wendigo | 1 | 1 | hard to see in a gust / fire | hot fat | Fits. Its item and its drawback are the same idea, fire, and that is good |
| El Silbón | 1 | 1 | quiet steps / his whistle | whip | **Half over:** the sack gets slower and wider with everybody in it. Nobody is told |
| Krampus | 1 | 1, but the longest: lock on, throw, reel in, heave, a friend helps, trees break it | looks like a costume / his bells | hand bell | **Since 28 Dec two abilities:** the chain, and The Naughty List (6 s he sees whoever slipped at a task last, his bells ring loud). The bowls of sweets are gone |
| Mothman | 1 | 1 | sees lights / light draws him | storm lamp | **Half over:** he also never touches water (replaced 28 Dec) |
| Chupacabra | 1 | the old one | the old one | **none** | **Under:** the hop, smells the hurt / afraid of water, a bucket of water. Water twice, like the Wendigo's fire |
| Skinwalker | 1 | 1 | as thin as a person / blue doors | bag of salt (on branch `double`) | **Fits.** It was one under until the salt |

## The table

Built = in the game. Everything else is the plan, in the order it is built: Krampus first, as the proof (done).

| Monster | How he wins | His blow | His ability | Not being found | Winning the chase | Beating the ability | Buff / drawback |
|---|---|---|---|---|---|---|---|
| **Krampus** | Catches you from far away and reels you in | **The birch (built):** a quick narrow lash from above, 11 studs, 0.28 s | **The chain (built).** He locks on, whirls it, throws it. It pulls you in | Bells ring with every step. Silent bells: count the costumes, there is one too many | Windows and market stalls. Step sideways from the lash | Behind something before he throws. On it: heave in time, get a tree in the line. **A friend beside you pulls too (built)** | Stands still and looks like a costume / his bells |
| **El Silbón** | Decides when you may move | **His sack (built):** slow and very wide, 11.5 studs, 0.95 s. With every body in it slower and longer. The bones clack as it leaves his shoulder | **He counts his bones.** Whoever moves is marked (built) | His whistle: quiet means near (built) | **Sprint out of reach while he winds up (built).** Ducking doesn't help, out of breath you get hit. He can't follow through a window | Stand still. A friend far away moves on purpose and draws him off. A flare stops the count | Quiet steps, heard from about 20 studs (built) / the whistle gives him away |
| **Wendigo** | Lies to you | **Two claws (built):** a short one, 8 studs, 0.28 s, then by itself a long one, 11 studs, if the first missed | **Your friends' voices (built)** | Follow lights, not voices: he has none | Step back from the first claw, then sideways from the second. The train is safe (built) | Ask back. Blink your light twice, a friend blinks back, he can't. Seen face to face his voice breaks (built) | Hard to see in a gust / fire makes him slow |
| **Bigfoot** | Takes the ground and your cover away | **Both fists from above (built):** slow, heavy, narrow, 11.5 studs, 0.5 s. The ground jumps | **The stomp.** Whoever stands on the ground is slowed (built) | The crickets stop when he is near (built). Crawl under porches | He breaks what you pull down, but it costs him time. Low gaps stop him | **Jump as the dust of the stomp reaches you (built).** A friend knocks on a tree and he turns | Breaks through obstacles / everybody hears him coming |
| **Yeti** | Follows your track and waits in the white | **A lunge with both paws (built):** 16 studs, 0.4 s, he can't turn any more, and slides on if he misses | **Whiteout.** You see nothing, he sees fresh footprints (built) | Rock, ice and planks keep no prints. Step into old ones | Let him lunge and turn away late. Run downhill: his hair falls over his eyes and he is 15 % slower (built) | Stand on rock until it clears. Split up: two tracks, one Yeti | Strong in deep snow / nearly blind downhill |
| **Mothman** | Watches from above and dives | **One claw from under the wing (built),** short reach, 8.5 studs | **The dive (built).** He rises, picks somebody under the open sky and comes down on a circle | Light off under the open sky | Under any roof he has to land. He never enters water | The circle follows you, then stops: run out of it and he hits the ground (built). A storm lamp draws him away (built) | Sees far from above / light draws him, wanted or not |
| **Chupacabra** | Picks the hurt and the lonely | Quick bites, the shortest reach of all | **The hop.** Three leaps in a row, no bite in the air. (No pounce any more: that is Mothman's dive over again, and the 1995 witnesses saw it hop.) | It smells blood: bandage up | Climb: it is small and can't reach what is high. Shut the gate | Sidestep between two hops, or put a fence between you | Fast on hurt people / afraid of water |

**For every monster:** windows and fences to jump (built), hiding on your knees (built), flares (built, limited), calling out (built). Still to come: things to pull down behind you, a sidestep that costs breath, a stone or bottle whose noise leads him somewhere else, and bandaging a friend. One thing per map that this monster can't stand: [things-they-hate.md](things-they-hate.md).

**Things they can't stand** (*own idea* = we found no old story that says so): El Silbón a whip. Wendigo a pot of hot fat. Yeti the smoke of burning juniper (*own idea*). Krampus Saint Nicholas's hand bell (*own idea*). Bigfoot a camera flash (*own idea*). Planned: Chupacabra a bucket of water, Mothman a bright lamp (*own idea*).

## El Silbon's sack, as built

Wanted by Brady (26 Dec). His body, hat and HUD: [el-silbon-design.md](el-silbon-design.md). How blows work: [attacks.md](attacks.md).

- **The swing:** the sack comes off his shoulder, back, and once around from his right to his left at head height. The hit follows the sack. Afterwards it drags on the ground and he has to haul it up again.
- **Dodging:** no ducking since 26 Dec 2026 (Brady: "it is slow enough if u sprint away fast enough he misses, and as it gets slower since its range also increases the difficulty to dodge stays kinda the same"). A fresh sprint started 0.4 to 0.5 s after the clack gets away. Jogging out of breath, hesitating or standing in a corner doesn't.
- **It fills up:** with each of his victims the sides bulge further out, the hit area gets 0.13 studs thicker (0.5 at most) and **the sweep 10 degrees wider, at the same speed**, up to five bodies (Brady, 29 Dec 2026; until then each one also made it slower and longer). `Sack` on his body counts them.
- **The kill (2.9 s):** knocked flat, he kneels, claps the open sack over the feet, takes an ankle, pulls twice, shuts it, over the shoulder. Whatever is past the rim is hidden, so no avatar pokes through. The one inside sees him from below, then the rim, then black. He ends where he began.
- **With a wall close behind them** he takes a step back first, if he can.
- **Skeleton:** `Sack0` carries the whole sack (on his shoulder or in his fist), `Sack1..3` hang and lag, four `SackFat` bones push the sides out, the open sack is a second mesh on `Open`. In `Client/Motion` it is `Motion:sack`, in Blender the same sums in `tools/motion.py`.
- A friend can still save them with a flare until it is over, as with everybody.
- **Still open:** own sounds for the lift, the hit, the drag and the closing (stand-ins now), and whether a full sack is fair against real people.
- **No dodge button** (recommended to Brady, he is thinking about it): one dodge for everything would make all monsters play the same. Each monster gets its own answer instead.

## Krampus's chain, as built

`Game/Combat` (link), `Client/Chain`, `Client/Beat`, numbers in `Shared/Config` and as sliders in F2 > Balance.

| | Ours | Deathslinger, for comparison |
|---|---|---|
| Aim and throw | 0.75 s with a sign for the one he aims at, then 105 studs/s | 0.5 s, 40 m/s |
| Reach | 48 studs, and 12 more for whoever runs | 18 m |
| Held completely | 0.6 s | 0.75 s |
| Reeling | 8 studs/s | 2.76 m/s |
| His walk meanwhile | half | half |
| What wears it down | 3 % a second by itself, 20 % a second with something in between, 16 % for each good heave | 2.5 %, 20 %, 15 % a second of struggling |
| When it breaks | he staggers for 2.6 s, they get a burst | 2.7 s |

Measured with bots on open ground: from 34 studs they are in front of him 5 seconds after the throw, five to six good heaves free them. A flare ends it. Also run once with two real clients, one as Krampus, one on the chain.

## Jumping through windows

`Client/Vault`, numbers in `Config.Survivor.Vault`. **Nothing has to be marked on a map:** it measures whatever stands in front of a survivor.
- **An opening works when** the sill is 1.4 to 4.1 studs high, the wall at most 2.6 thick, the opening at least 1.7 wide and 3.1 high above the sill, with free floor behind it (1.6 x 1 studs, 4.4 high), not more than 9 studs lower.
- **To keep monsters out,** stay under 7 studs of height above the ground, or under 3.4 wide. The leanest hull is 1.8 wide and 11.5 high, the lowest (Chupacabra) 2.6 wide and 6 high: for that one the sill does it.
- **Three ways:** 0.5 s at full speed and straight (heard 90 studs away), 0.9 s at an angle or jogging (60), 1.5 s walking (14). The same opening three times within 40 seconds and it is closed to that survivor for a while.
- Dead by Daylight for comparison: 0.5, 0.9 and 1.5 s, a killer needs 1.7 s, and a window closes for 30 s after the third time in one chase.

## What we read

**Dead by Daylight** (community wiki, read 26 Dec 2026)
- Deathslinger: [Caleb Quinn](https://deadbydaylight.wiki.gg/wiki/Caleb_Quinn), [The Redeemer](https://deadbydaylight.wiki.gg/wiki/The_Redeemer). The numbers are in the table above.
- [Vaults](https://deadbydaylight.wiki.gg/wiki/Vault). [Speeds](https://deadbydaylight.wiki.gg/wiki/Movement_speeds): survivors run 4.0 m/s, most killers 4.4 or 4.6, so a chase is always lost in the open and always about the next obstacle. After a hit 6.6 m/s for 1.8 s.
- [Chases](https://deadbydaylight.wiki.gg/wiki/Chases) begin within 12 m and end beyond 18. [Pallets](https://deadbydaylight.wiki.gg/wiki/Pallet) stun for 2 s. [Terror radius](https://deadbydaylight.wiki.gg/wiki/Terror_Radius) 24 to 32 m, [scratch marks](https://deadbydaylight.wiki.gg/wiki/Scratch_Marks) 10 s.
- [Generators](https://deadbydaylight.wiki.gg/wiki/Generators): 90 s alone, 53, 43 and 41 s with two, three and four people. Seven stand there, five are needed. [Skill checks](https://deadbydaylight.wiki.gg/wiki/Skill_Check): the zone is 13 % of the ring, a miss costs 10 % and a loud noise.
- The makers aim at about 60 % kills, in February 2024 it was 58.5 % ([forum](https://forums.bhvr.com/dead-by-daylight/discussion/comment/3650079)).

**Forsaken** (Roblox; two guides by others, not checked in the game: [survivors and killers](https://games.gg/roblox/guides/forsaken-roblox-how-to-play-survivor-and-killer/), [killer abilities](https://games.gg/roblox/guides/roblox-forsaken-all-killer-abilities/))
- Rounds of 3 to 4 minutes, and every finished puzzle takes time off the clock. Walking away or being hit closes a puzzle. Killers differ by how they play. The last survivor gets special music, and both sides are shown to each other now and then. **We take the round pressure, the moment of the last survivor and the clear answer to every ability, not its look, names or characters.**

**Flee the Facility** (Roblox; [guide](https://op.gg/roblox/wiki/flee-the-facility/guides))
- 15 minutes at most, 15 s head start, one computer more than needed, two exits that take 12 s to open, vents the beast can't use. Whoever is caught loses life only while the beast is away, so guarding them is worth nothing.

**The old stories**
- El Silbón: dog, whip, chili ([Cultura Genial](https://www.culturagenial.com/es/el-silbon/)). Yeti: hair over the eyes when it runs downhill ([ThingsAsian](https://thingsasian.com/node/1071.html), and [a doubter](https://cryptomundo.com/?p=3114)). Windigo: fire, hot fat ([HowStuffWorks](https://science.howstuffworks.com/science-vs-myth/strange-creatures/wendigoes3.htm), [Canadian Encyclopedia](https://thecanadianencyclopedia.ca/en/article/windigo)). Chupacabra: water ([USC Folklore Archives](https://folklore.usc.edu/chupacabra-7/)).
- We found nothing of the kind for Krampus and Bigfoot, and haven't looked for Mothman yet.
