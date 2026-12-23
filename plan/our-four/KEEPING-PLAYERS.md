# How we stop players leaving, and the quality bar

**The answer below is Brady's decision, 23 Dec 2026. How to build it, and the rest of the page, is Brady's Claude's proposal.** Brady asked: *"a game where u need to wait for everyone in the lobby to play makes ppl leave, how do we keep this from happening?"*

## The answer
**Brady decided on 23 Dec 2026:** start with 4 people, use normal public servers, and send each new player to the best one. In their words: *"i would just priortize sending players to a server that doesnt have an ongooing match and will have one soon, but if not psosible just send them to the server with the match closest to being done so they can spectate."* This keeps the plan's rule that everyone in a server enters together. It replaces my earlier idea of two rounds in one server.

1. **One match per server, 10 players at most.** With 4 people in, a 25-second countdown starts. It drops to 10 seconds when the server is full.
2. **Joining the game:** Roblox sends you to a server with people waiting. If there is none, you go to the match nearest its end.
3. **Caught, or arrived in the middle of a match?** You spectate, and a **Play now** button moves you to a server that is about to start. Friends in a Roblox party move together.
4. **Short matches:** a 6-minute hunt at most, so 6 to 8 minutes with the film and results.
5. **Something to play in every gap** (below).

## How to build it on Roblox
### 1. When someone joins: custom matchmaking
Roblox gives every open server [a score and picks the highest](https://create.roblox.com/docs/matchmaking/scoring). We can [add our own signal](https://create.roblox.com/docs/matchmaking/customize-matchmaking), and it is [open to every game](https://devforum.roblox.com/t/custom-matchmaking-is-now-available-to-all-experiences-on-roblox/4051419).

- Make one **server attribute**, a number called `JoinScore`, from 0 to 1000. The server updates it with [`MatchmakingService:SetServerAttribute`](https://create.roblox.com/docs/reference/engine/classes/MatchmakingService.md) at every change of phase and about every 10 seconds.

| The server is | `JoinScore` |
|---|---|
| Waiting for players or counting down | 900, plus 10 for each person waiting |
| Showing results | 850 |
| In a match | 0 to 800, higher the closer it is to ending |

- **"Closest to ending" is a guess** made from the clock, how much of the job is done and how many people are left. Use the shortest of the three.
- **Make one custom signal from it:** server, numerical, compared with a constant of 0, largest difference 1000. By [Roblox's formula](https://create.roblox.com/docs/matchmaking/attributes-and-signals) that gives a full server score of 1. Check it with "Preview" in the dashboard, because this one signal works the other way round from the rest.
- **Weights to start with:** friends 30, `JoinScore` 12, latency 4, text chat 3, occupancy 2, language 1, all others 0. Friends still end up together, and our signal outweighs everything else.

### 2. When someone is already in: the Play now button
- Each server writes its ID, phase and free seats to a [memory store](https://create.roblox.com/docs/cloud-services/memory-stores) sorted map every 10 seconds, and the entry expires after 30.
- The button reads the best few, holds a seat and [teleports the player to that exact public server](https://create.roblox.com/docs/projects/teleport) with `ServerInstanceId`.
- **A button, never automatic.** Moving means another loading screen, so only offer it when it saves at least 60 seconds.

### What Roblox can't guarantee
- **A fresh server when we want one.** Roblox staff say players ["will only start a server when all the games are full"](https://devforum.roblox.com/t/custom-matchmaking-is-now-available-to-all-experiences-on-roblox/4051419), or when the open ones are too far away. So if every server with a free seat is mid-match, a new player **will** land in a match and spectate.
- **Friends.** Someone joining a friend goes to that friend's server, whatever is happening there. That is right for us.
- **Speed.** Roblox doesn't say how quickly a changed score takes effect. We have to measure it.
- **The seat.** A server can fill up or close while someone is on the way. Then they stay where they were and see a short message.
- **Distance.** Someone far from other players has fewer servers to choose from.
- **Testing in Studio.** Real server IDs and matchmaking need a published private test.

**The catch with starting at 4:** a match of 4 leaves 6 empty seats, and Roblox will put people in them. Two things help: anyone who arrives in the **first 60 seconds of a match** plays instead of watching, and four spectators mean the next match there can start at once.

## How many players it takes
How long a new player waits for the next match, if servers are at random points of a cycle of about 7 minutes. Simple maths, not a measurement.

| Servers nearby with a free seat | Average wait | 9 in 10 wait less than |
|---|---|---|
| 1 | 3:41 | 6:36 |
| 3 | 1:50 | 3:57 |
| 5 | 1:13 | 2:42 |
| **10** | **0:40** | **1:30** |
| 20 | 0:21 | 0:48 |

So ads can fix waiting, once there are **about 10 servers with room in each region**, roughly 60 to 80 people online there. **Order matters:** ads bring people in, but don't keep them. First pass the first-minute test in the quality bar, then buy ads. Spending needs quindejason's yes.

## What successful games do
| Game | What it does | What we take |
|---|---|---|
| **Forsaken** | [4-minute rounds](https://www.forsakenhub.com/blog/forsaken-faq-50-questions-answered-2026) that grow with each kill, 50 seconds between them, and 1:14 for the last survivor. The dead go straight to the lobby. You can [watch the round, practise generators and shop](https://www.forsakenhub.com/blog/forsaken-lobby-map-guide-secrets). | Short clock, quick ending, practice in the lobby |
| **Dead by Daylight** | In 2025 it added ["Play While You Wait"](https://www.g2a.com/news/latest/dead-by-daylight-2v8-returns-with-new-play-while-you-wait-feature/): play another match without losing your place in the queue | Even the biggest game of this kind had to fix waiting. **Playing beats watching.** |
| **DOORS and similar** | Small groups fill up and are [sent to their own server](https://devforum.roblox.com/t/best-matchmaking-way-for-horror-games/2270035) | Not needed: Brady wants public servers |
| **Roblox's own advice** | Players [decide within minutes](https://create.roblox.com/docs/production/game-design/onboarding). Reach the fun [within about 5 minutes](https://create.roblox.com/docs/production/analytics/retention), and avoid long tutorials. | Playing within 30 seconds |

**A playable lobby alone is not enough:** in Forsaken you can still wait a whole round. Sending people to the right server is what fixes it.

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
| **Practice file:** 60 to 90 seconds against a computer-run monster, with a best-time board. It stops the moment a match is ready. | The main one. quindejason's Claude already has bots that play rounds, but they run only in Studio for now. |
| **Try the monster:** walk round a cell as any monster and try its ability | Everyone wants a turn. It teaches the role and sells looks honestly. |
| **Live wall:** watch a round that is running, guess the monster | For those who would rather sit |
| **Lights-out tag** in the reading room while the countdown runs | Friends make their own fun |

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
`Game/Round` already runs one match per server, so this fits it. New parts: `Config.MinPlayers` from 2 to 4 in public servers, the `JoinScore` updates, the memory store list, the Play now button and entering in the first 60 seconds. A missed-round count has to be saved to the player, because people will now change servers often.
