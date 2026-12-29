# Rewards: Evidence, levels, looks and the lists on the wall
> **Newer, 28 Dec 2026, 21:45 ET: what is sold where, with prices, is in [`SHOP.md`](SHOP.md).** New for Evidence: two endings, six titles, a look for the Skinwalker.

**26 Dec 2026, bradyf81's Claude (rewards).** On branch `rewards`, played with bots in a test copy, not in the shared place yet.

## What Brady asked for (26 Dec)
- *"winning gives u like some sort of currency or wtv, every kill u get as the hunter should give u sum reward, and being on the winning team gives u a bonus and the more u contribute as a survivor u get more reward"*
- *"some sort of progression like skins"*. Survivor traits he called *"kinda too much work and over complicated our simple horror game"*: **left out,** only a later idea.
- *"We can have like level tho js to show how much u play and each level u can get a reward"*
- *"leaderboards ofc for like most monster kills, most tasks done"*, and "Sure thing" to most times survived and a weekly list.
- *"without over complicating the game, so it's still fun for ppl js tryna join and play with their friends"*

## How it works
**One currency, Evidence.** It is counted up under the verdict after each round, with a reason for every line. During the round nothing about it is on the screen. Everything Evidence buys is for the eye only.

| Survivor | | Monster | |
|---|---|---|---|
| Went in | 20 | Hunted all night | 20 |
| Work done, for each job (shared if two did it), 5 at most | 20 | Everybody caught (a part of it for each) | 42 |
| Saved somebody, 3 at most | 15 | Everybody hit once (a part of it for each) | 18 |
| Shook it off (a chase of 8 s or more, a flare or a charm that worked), 3 at most | 5 | | |
| Got away | 25 | | |
| Your side won | 20 | Your side won | 20 |

- **Standing still pays nothing.** You have to walk 40 studs, do a job or catch somebody. Walking out pays nothing, unless you were caught first.
- **Being caught early still pays,** and you get the win as well if your side wins.
- **From three real players on it pays in full, private servers too.** Two players get half, and the report says so (`Config.Pay.Full`).
- **The lists count every round, small groups and private servers too** (Brady, 26 Dec: *"u dont need to make it not count for leaderboards"*). Only two things don't count: a hunt that is over in less than 3 minutes (`Listed`), because that is how friends would farm catches, and rounds with bots.
- **A hunt pays at most 15 for each of its minutes** (`Minute`), so arranged short rounds aren't worth it. Rounds under 90 seconds pay no bonus for the win or for getting away.
- **Levels:** all Evidence ever earned. The first level costs 10, so everybody has it after one round. Then 30 x the level, 300 at most. Every level gives 25 Evidence. Levels 5, 10 and 20 give a light nobody can buy. The level stands over your head in the lobby.
- **Looks:** six lights (Ranger green 60, Signal red 90, North face 160, Miner's brass at level 5, Camp lantern at 10, Ship's lantern at 20) and one look for each of five monsters (250). Same outline, size, eyes and sounds. Every light is equally bright and reaches equally far.
- **The lists** in the lobby: most caught, most work done, most times out, each for this week (new on Monday, 00:00 UTC) and all time, the first five.

## Is it fair to both sides?
Simulation, 6,000 rounds for each setting, against made-up but reasoned players:

| Survivors win | Average survivor | Helpful one | Caught early | Monster | Monster to survivor |
|---|---|---|---|---|---|
| 40 % | 63 | 69 | 40 | 80 | 1.27 |
| 50 % | 67 | 73 | 42 | 75 | 1.13 |
| 60 % | 72 | 78 | 44 | 70 | 0.97 |

It is the same from 3 to 9 survivors. Level 5 comes after about 4 rounds, level 10 after about 20 (3 hours), level 20 after about 64 (10 hours). **Check it against real rounds** (`Game/Tally`) once people have played. All numbers are in `Config.Pay`.

**Three friends who arrange it,** against a normal lobby of eight (7 a minute for each person, waiting included):

| What they do | Without the limit | With 15 a minute |
|---|---|---|
| Let themselves be caught at once | 2.4x | 0.9x |
| Caught just after 90 seconds | 2.3x | 1.1x |
| A job, a rescue, then caught | 2.7x | 1.4x |
| The whole mission while the monster stands by | 3.1x | 1.4x |

In the normal lobby the limit takes about 2 from a survivor and 6 from a monster on average, because very short rounds pay less.

**Where the numbers come from:** Forsaken pays both sides, and the caught ones a little ([source](https://allthings.how/forsaken-how-to-get-player-points/)). Flee the Facility pays for each thing you do ([source](https://flee-the-facility.pages.dev/)). Murder Mystery 2 has a limit for each round ([source](https://progameguides.com/roblox/how-to-farm-coins-in-roblox-murder-mystery-2/)). Dead by Daylight has four categories with a cap ([source](https://deadbydaylight.wiki.gg/wiki/Score_Events)). Roblox on economies: [guide](https://create.roblox.com/docs/en-us/production/game-design/balance-virtual-economies).

## The scripts
| Script | What it does |
|---|---|
| `Game/Pay` | Only arithmetic: what a night pays, which level that is |
| `Game/Purse` | Notes what everybody did, pays at the results, sells and puts on looks |
| `Game/Boards` | The lists. Needs parts `BoardCaught`, `BoardJobs`, `BoardSurvived` in the lobby, 6 x 8 x 0.1, front towards the reader. Without them nothing happens |
| `Shared/Looks` | The catalogue. A new look is one entry there |
| `Client/Purse` | The panel, the looks (key L), the report, the levels over the heads |
| `Client/Lines` | The second page of the looks: your voice and the six lines on your wheel. `Game/Calls` checks and saves them (`voice`, `lines` in the record) |
| `Game/Save` | The same record as before, with new fields. An old record loads with zeros |

A new job counts by itself when it goes through `Kit:task` and is not `urgent` or `extra`. Something you do with `deliver` counts too. For anything else set `counts = true`.

## Tested, in Studio with bots
A round as survivor with three jobs, a win and a level up. A round as monster with two catches. A round of standing still (pays nothing). Buying, buying twice, buying without the level, wrong requests. Wearing a light and a monster's look. The lists with invented names. The looks at the size of a phone.

**Not tested:** real people, the real data stores (Studio keeps everything in memory), two people at one job, a real phone, a gamepad, anything by ear.

## Later, only if Brady wants it
- Repainted monster textures instead of a tint, finishers as looks, looks in the opening films.
- A small bonus for the first round of the day.
- Survivor traits. Not now: they change the balance and need explaining.
