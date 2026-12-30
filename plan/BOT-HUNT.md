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
