# How we stop players leaving, and the quality bar

**Proposed by Brady's Claude, 23 Dec 2026. Not approved.** Brady asked: *"a game where u need to wait for everyone in the lobby to play makes ppl leave, how do we keep this from happening?"*

## The answer
**Never make anyone wait for a round to end. Run small rounds that overlap.**

1. **A server holds about 16 people, and up to two rounds run at once.**
2. **As soon as 5 people are free, a 20-second countdown starts.** It takes up to 10.
3. **When you're caught, you're free.** Keep what you earned, go back to the lobby and join the next round. Your old round carries on without you.
4. **Shorter rounds:** a 6-minute hunt at most, so 6 to 8 minutes with the film and results.
5. **Something to play in every gap** (below).

**This changes the plan.** Brady's plan says everyone in the server enters together, and only one map is loaded at a time. The feeling it protects, a room of friends watching the same reel, stays: it just happens for 5 to 10 people instead of the whole server. Friends who queue together always go in together.

## What it does to the wait
A rough simulation with my own guesses for round length. **Compare the rows. Don't quote the numbers.**

| Way | Someone who has just joined waits, on average | A bad wait |
|---|---|---|
| Built now: one round, up to 12 minutes | 6.3 min | 13.9 min |
| The plan: one round, about 7 minutes | 4.2 min | 9.8 min |
| One round, 5 minutes | 3.2 min | 7.3 min |
| **Overlapping: 16 people, 2 rounds, 5 minutes** | **1.8 min** | **5.3 min** |
| Overlapping: 20 people, 3 rounds, 5 minutes | 1.3 min | 3.8 min |

Start with two rounds and test three on cheap phones. Two maps in one server cost memory, so each phone should load only its own.

**When few people are online** there won't be enough for two rounds. Then it works like one round, so the short hunt and the practice game matter most.

## What successful games do
| Game | What it does | What we take |
|---|---|---|
| **Forsaken** | [4-minute rounds](https://www.forsakenhub.com/blog/forsaken-faq-50-questions-answered-2026) that grow with each kill, 50 seconds between them, and 1:14 for the last survivor. The dead go straight to the lobby. You can [watch the round, practise generators and shop](https://www.forsakenhub.com/blog/forsaken-lobby-map-guide-secrets). | Short clock, quick ending, practice in the lobby |
| **Dead by Daylight** | In 2025 it added ["Play While You Wait"](https://www.g2a.com/news/latest/dead-by-daylight-2v8-returns-with-new-play-while-you-wait-feature/): play another match without losing your place in the queue | Even the biggest game of this kind had to fix waiting. **Playing beats watching.** |
| **DOORS and similar** | Small groups fill up and are [sent to their own server](https://devforum.roblox.com/t/best-matchmaking-way-for-horror-games/2270035) | A good later step, once thousands play. At launch it would spread few players too thin. |
| **Roblox's own advice** | Players [decide within minutes](https://create.roblox.com/docs/production/game-design/onboarding). Reach the fun [within about 5 minutes](https://create.roblox.com/docs/production/analytics/retention), and avoid long tutorials. | Playing within 30 seconds |

**A playable lobby alone is not enough:** in Forsaken you can still wait a whole round. Overlapping rounds are what fix it.

## The first five minutes for a new player
| Time | What happens |
|---|---|
| 0:00 | No menu, no shop. You wake in the archive with a flashlight. |
| 0:10 | **The first file:** a 75-second chase, alone, against a computer-run monster in one dark corridor. You learn to run, hide and use a flare by doing it. |
| 1:30 | You burst out into the lobby with other people, your first coins and a stamped file with your name on it. |
| 1:45 | "Next file opens in 0:20." You're in. |
| About 9:00 | Results, your raised monster chance, and the next sealed case |

It never blocks anyone: if a round is ready, you can jump straight in.

## Things to play in the gaps
| In the lobby | Why |
|---|---|
| **Practice file:** 60 to 90 seconds against a computer-run monster, with a best-time board. You keep your place in the queue. | The main one. quindejason's Claude already has bots that play rounds, but they run only in Studio for now. |
| **Try the monster:** walk round a cell as any monster and leap, burrow or glide | Everyone wants a turn. It teaches the role and sells looks honestly. |
| **Live wall:** watch a round that is running, guess the monster | For those who would rather sit |
| **Lights-out tag** in the reading room while the countdown runs | Friends make their own fun |

**Someone who joins late** can also enter a round in its first 60 seconds, as a survivor.

**Films:** the full film plays the first time you see a case. When everyone in the round has seen it, play a 6-second version.

## The quality bar
Brady, 23 Dec 2026: *"this game gotta look like a high qualit million dollar budget studio production, 10000x better than any horror game out there. Engaging right off the bat, fun for everyone, and keeps players hooked."*

We can't out-spend a studio, so we win by making **less, but finished**. One case that feels expensive beats eight that feel like drafts. **No second case starts until the first one passes all of this:**

- [ ] **Side by side:** our screenshots next to the three best horror games on Roblox, at the same kind of moment. Show five people who don't know which is ours. At least three pick ours.
- [ ] **The body:** stands beside Mothman without looking older or cheaper. Looks right by flashlight, from behind, and at 100 pixels.
- [ ] **The movement:** no sliding feet, no snapping between moves, no stiff hands, watched at quarter speed.
- [ ] **The sound:** a person with headphones checked it. Each monster can be named with your eyes shut.
- [ ] **The first minute:** a new player is moving within 10 seconds and scared within 60.
- [ ] **Phones:** steady 30 frames a second on a cheap phone, 60 on a normal computer, and the dark parts can still be read.
- [ ] **Nothing unfinished on show:** no plain grey parts, default fonts, missing sounds or empty rooms.
- [ ] **Six strangers play three rounds** and at least four ask for another.

**Fun for everyone** also means a gentle-scares setting, clear jobs for people who don't like being chased, and no reading needed to know what to do.

## What to measure from day one
Time from joining to playing. How many leave during a wait. How many leave within 30 seconds of being caught. How many play a second round. How many come back the next day. If someone waits over 90 seconds, that is a bug.

## For quindejason's Claude
This touches `Game/Round`, which runs one round for the whole server today. **It is much cheaper to change now than after eight cases are built on it,** so please raise it with quindejason early. The saved monster chance stays with the player and counts among those entering that round.
