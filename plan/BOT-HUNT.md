# Hunt while you wait: a short hunt against a bot
Brady, 30 Dec 2026, 11:47 ET: *"Good to go build that up. Try to make sure the player AI is refined, and lowk can we make it so u can pick to be survivor or monster? But make sure any AI u build is good and feels realistic"*. Why: `NUMBERS.md`, half of all who join never see a first round. Branch `hunt`, from `next33`. **State of the work: last section.**

## How it is built (Claude's decision)
**Worlds.** `Game/Actors`, `Combat`, `Kit`, `Hides` .. each know exactly one round. Instead of teaching all of them about several, a hunt gets its own copy of these modules, so every rule of a real round holds without being written twice.
- `Game/World` says which state and which remotes a module talks to. In the real round: `ReplicatedStorage.State` and everybody who is not in a hunt. In a hunt: a folder of its own under `ReplicatedStorage.Hunts` and only its player.
- `Game/Hunt` keeps a few such copies ready (never thrown away: their connections would stay), puts player and bot in, steps them and clears up. `Purse`, `Tally`, `Odds`, `Dev` are replaced by `Game/Quiet` in a copy: nothing in a hunt can touch money, statistics, odds or badges. Evidence comes from `Game/Hunt` alone, with a cap.
- **On the screen** `Client/Worlds` copies the state that counts for this player into `View.State`. Bodies of the other world lose their `Role` on this screen, so nothing draws, marks or sounds them.
- **Where:** every map stands at its own place with its own ground, thousands of studs apart. A hunt takes a part of a map that is neither the round's nor another hunt's. Only what stands in that part is copied, in small slices, so the running round doesn't stutter.
- **The round first:** a hunt ends 10 s before the countdown does, or at the draw at the latest.

## The bots (`Game/Minds`)
Perception, not knowledge. Eyes: distance, angle, light, walls, crouching, and a time until something is noticed. Ears: the noises of the game with the ranges a player has. Memory: last place seen, growing doubt. Then a choice between a few plans with some noise in it, and legs that turn and brake like a person.
Old `Game/Bots` stay as they are for the test rounds.

## A sandbox, not a match
Brady, 30 Dec 2026, 11:53 ET: *"make sure they don't make it too hard, it should feel like a fun sandbox type area to test out monsters and not frustrating or too difficult for new players"*. So: no clock but the next round's, no losing screen. Caught somebody: another one is out there a moment later. Got caught: straight back in. Another monster or the other side at any time. The bots feel real and make generous mistakes. Difficulty rises gently with what one has done in this visit, and if in doubt not at all.

## State of the work (30 Dec 2026, about 12:30 ET), for whoever carries on
Branch `hunt`, based on `next33`. Not in the shared place, not live. **First release (coordinator, usage is short): the player is El Silbón against a survivor bot.** Playing the survivor and the other four monsters are written but untested: `Config.HuntWait.Sides` and `.Monsters` switch them on.

**Tried in Studio, in a test copy, one player:** a first visit starts by itself after loading (scene in the corn, whistle, black, powers and name on screen, mark on the survivor); the button and its card; a hunt next to a running bot round (bodies and map of the other world lose role and name on this screen, and get them back after); the pull-out 3 s before a round; the tutorial cards after the hunt; about three minutes of bot against bot without one stuck moment or script error.
**Not tried:** two real players in two hunts at once, a controller, a real phone, streaming on a weak phone.

**Brady's rules for it:** a sandbox, never too hard. The first hunt teaches; the cards come after it, in the lobby. A real round always comes first, and says so. The opening scene is short and makes you want to play.

| File | What |
|---|---|
| `Game/Hunt` | One hunt a player: begin, lessons, catch, next survivor, pull-out |
| `Game/World`, `Game/Quiet`, `Game/Arena` | A clone of the Game modules for each hunt with its own State; what those may not reach; the piece of map |
| `Game/Minds` | The bots: `Legs` walks, `Senses` sees and hears, `Prey` the survivor, `Stalker` the monster |
| `Client/Worlds`, `Client/HuntUi`, `Client/Opening` | Which world this screen shows, buttons and lines, the scene |

**Tests:** attributes on `ServerScriptService.Game` in a copy: `TestHold` keeps the lobby waiting, `HuntSelf` lets the other mind play the player's body, so two bots play each other. `Mood` and `Dbg` on the bodies say what they think (Studio only). A copy made from somebody else's test place may still carry `TestWatch` or others: look first.

**Next, asked for by Brady (30 Dec 2026):** the survivor bot fills real rounds up to 5 when too few people are there. `Prey.run` only needs an actor, a kit and the monster, and takes `hides = false` (never hide in a real round).
