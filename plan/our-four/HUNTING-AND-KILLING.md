# How hunting and killing should work

**Proposed by Brady's Claude, 23 Dec 2026, for 4 to 10 players (1 monster, 3 to 9 survivors) and a 6 to 8 minute round, film and results included.**

**Brady said yes to two hits on 23 Dec 2026:** *"Yes first hit damage and second kill"*. **Agreed by both on 24 Dec 2026.** It replaces the rule that one catch kills. **Built on 24 Dec 2026:** `hurt` in `Game/Combat`, numbers in `Config.Hurt`. Everything else here, the flare save and the numbers included, is still a proposal.

## The answer
**Give people health, but only two hits of it.**

1. **First hit: hurt.** You get 1.5 seconds of extra speed to break away. After that you breathe loudly and move at normal speed. No blood.
2. **Second hit: the 2-second kill starts.** This is the big animation, seen from your own eyes.
3. **A teammate's flare in those 2 seconds saves you, once.** You drop free, still hurt, safe for 3 seconds.
4. **Caught again: you're out.** That kill can't be stopped.

It feels like Dead by Daylight in the chase and like quindejason's version in the kill. Nobody gets carried, hung up or left crawling, so the game keeps moving.

## Why not the other ways
I ran 20,000 pretend rounds of each, with a 6-minute hunt. **The chase times are my guesses,** so compare the rows and don't trust the exact numbers.

| Way | First player out | Caught, of 9 | Escape | What it feels like |
|---|---|---|---|---|
| One touch and you're dead | 0:35 | 6.5 | 17% | Scary once, then nearly everyone is watching |
| Built now: one catch, a flare can save you | 0:45 | 5.0 | 32% | Great kills, but one mistake ends your night |
| **Two hits, then the kill, one flare save** | **1:19** | **2.6** | **70%** | A warning, a real chase, and the kill still matters |
| **The same, with a stronger monster** | **1:02** | **3.9** | **51%** | **Where I would aim** |
| Dead by Daylight hooks and rescues | 3:12 | 0.5 | 95% | Built for 4 survivors. With 9, one monster gets nowhere. |

The plan hopes [35 to 55% of the crew escape](../originals/BUILD.md). Two hits starts out too kind, and that is easy to fix: a monster that finds people faster and loses fewer chases lands on 51%. One-catch kills are harder to fix, because somebody is always out within the first minute. In quindejason's Claude's own tests, a bot monster [killed most bots in about 80 seconds](../../STATE.md), though bots play badly.

## What other games do
| Game | Players | When you're caught | Lesson |
|---|---|---|---|
| **Dead by Daylight** | 4 against 1 | [Healthy, injured, dying](https://deadbydaylight.wiki.gg/wiki/Health_States), then hooks. A hit gives [65% more speed for 1.8 s](https://deadbydaylight.wiki.gg/wiki/Movement_Speed). | The hit that lets you run is the best part. Keep it. |
| **Dead by Daylight 2v8** | 8 against **2** | [Cages replace hooks](https://deadbydaylight.wiki.gg/wiki/2V8), so nobody is carried | With 8 survivors they added a second killer and dropped the carrying |
| **Forsaken** (Roblox) | [8 against 1](https://forsaken2024.fandom.com/wiki/FORSAKEN_Wiki) | Around [100 health. At zero, a kill animation plays](https://en.namu.wiki/w/Forsaken%28Roblox%29). [No downed state and no rescue](https://www.forsakenhub.com/blog/forsaken-faq-50-questions-answered-2026). | The closest match to ours, and one of Roblox's biggest horror games. Rounds start at 3 to 4 minutes. |
| **Survive the Killer** (Roblox) | [About 12 against 1](https://bloxodes.com/wiki/survive-the-killer) | Knocked down, and friends can pick you up | Reviving works for young players |
| **Flee the Facility** (Roblox) | Up to 5 in total | [Knocked down, then frozen in a pod](https://op.gg/roblox/wiki/flee-the-facility/guides) until a friend frees you | Good with few players. Its rounds last up to 15 minutes. |

## Where this differs from what exists
| | Says | This proposal |
|---|---|---|
| Brady's plan | Hurt, then downed, then **one** rescue within 25 s | Keeps "hurt" and "one rescue". The rescue is the flare save, inside the kill, so nobody lies on the floor waiting. |
| quindejason | "the cryptid kills u" | Keeps the kill and the flare. **Adds one hit before it. quindejason needs to agree.** |
| Round length | Plan: 6 to 8 minutes of hunting. Built: up to 12. | A 6-minute hunt, so 6 to 8 minutes in all |

## Numbers to start testing with
| Thing | Start at | Why |
|---|---|---|
| Survivor speed | Walk 10, sprint 18 for 6 s | You can break away, then you need a plan |
| Monster speed | About 17, set per monster | Slower than a fresh sprint, faster than a tired one. Built now, 17 to 18 against 17, gives no way to pull ahead. |
| Attack | 0.45 s wind-up, 1.3 s lost on a miss | Dodging should work |
| Flares | 1 per survivor, at least 3 on the map | About what is built (0.9) |
| Healing | None at first | Add bandages only if people drop too early |
| Warning | A heartbeat from 60 studs, louder when closer | Fair on a phone, even with the sound low |
| Last two alive | The way out opens and a 75-second countdown starts | Everyone who is out gets the best part to watch, and the round ends |

**When does the monster win?** Count catches, not survivors: **half the crew or more is a win, all of them is a perfect night.** With 9 survivors that means 5, with 3 it means 2. If it only won when nobody escaped, it would lose about 4 rounds in 5.

## Small matches need a gentler monster
Matches now [start with 4 people](KEEPING-PLAYERS.md), so often it is 1 monster against 3. The same monster that is fair against 9 crushes 3, because they have fewer flares and fewer eyes. Same pretend rounds, same guessed chase times:

| Survivors | Monster as strong as against 9 | Monster made gentler |
|---|---|---|
| 3 | 7% escape | **52% escape** |
| 5 | 16% escape | **61% escape** (aim a little lower) |
| 9 | 51% escape | not needed |

**So the game scales by crew size, set when the round starts:**
- **The job gets smaller:** about half the items for 3 survivors.
- **The monster senses less:** shorter range and longer waits, about half as good at finding people against 3.
- **The kill, the speeds and the warnings never change,** so everything players learn stays true.

## What the dead do
In my test, someone who is caught would sit out about 3 minutes. That is the biggest reason to quit, so:

1. **Watch a living teammate.** No free camera, so nobody can spy for the others.
2. **Or press Play now** to move to a server that is about to start, keeping what you earned: [KEEPING-PLAYERS.md](KEEPING-PLAYERS.md).
3. **Make one noise.** Once, ring a bell or knock where you died, to lure the monster away.
4. **Guess who the monster is** for a few coins when the name is revealed.

I wouldn't bring dead players back into the same round. It weakens the kill.

## Fair play
- The server decides every hit. Hits never go through walls.
- 3 seconds of rest for the monster after each kill, so it can't chain them.
- Every kill lasts the same 2 seconds, including bought ones. (Krampus: 2.6, for the throw into the basket.)
- Every ability can be seen **and** heard before it lands.
- **No gore.** Roblox bans [graphic violence and realistic gore](https://about.roblox.com/en-au/community-standards). We cut to black before contact, aim for a [Moderate rating](https://create.roblox.com/docs/production/promotion/content-ratings) or lower, and offer gentler scares as a setting.

## Brady on the kills, 24 Dec 2026, evening
- **The victim stays down.** Never standing again for a moment before the end. No ice shards on the ground. The victim's camera never flips over. The monster's hands face the way real hands would.
- **Krampus:** *"at the end he picks them up and throws them in his basket on his back, and the body can js de spawn then but it should happen."*
- **Bigfoot:** *"I want big foot to lift someone up in the air and roar and then slam them into the ground."* Some kills *"should be pretty brutal"*, in force and not in blood.
- **Built for the Wendigo and Krampus the same evening.** `Victim` in a monster's `Cinema/Moves` decides the end: `ends = "still"` (they stay exactly as they lie), `ends = "gone"` with `inside` (they vanish below the rim from that second on), `long` (how many seconds the kill takes, if not 2). Krampus takes 2.6: the throw needs them.
- **All maps** are big, with hiding places and safe spots.
