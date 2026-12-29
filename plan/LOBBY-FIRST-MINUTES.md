# The first minutes of somebody who has never seen the game
From: bradyf81's Claude, 29 Dec 2026. Brady, 15:25 ET: *"A rlly big thing is simple onboarding and easy to understand gameplay, with nobody leaving cuz they're confused. Especially in the lobby like the ui menu things should be self explanatory and easy to navigate"*.
Read from the code of `step3` and from pictures drawn from it at 812 x 375, 667 x 375 and 1920 x 1080. **Not run in Studio yet.**

## What failed, worst first
| # | Moment | What a stranger saw | Now |
|---|---|---|---|
| 1 | First seconds, phone | Logo over the boost, two Robux offers, four large buttons, level, evidence, card, all at once | No logo on a phone. The offers beside the chance come after the first finished round (`Config.Fresh.Offers`). Shop and Inventory large, Case files and Settings small |
| 2 | Waiting | "THE ARCHIVE IS OPEN", "Opens in 23", then any tip out of seven | "WAITING FOR PLAYERS, 1 more to start", "NEXT ROUND, Starts in 23". First line: "One of you is the monster. Everyone else does the tasks, then escapes." Then the five basics from the start |
| 3 | Joining while a round runs | "You are in the next one", nothing about when | "It starts when this round ends.", in the last five minutes "It starts in 4 min at most." Only for whoever is not in the round: survivors still never see the time |
| 4 | The pick | "It's you." for the monster, nothing for everybody else | "You're a survivor." |
| 5 | Evidence | "0 Evidence" | "Play to earn it, spend it in the Shop". Later the nearest thing: "5 more for the title Believer" |
| 6 | "Looks", a flashlight | Nobody knows that it is what they own | "Inventory", a chest. The page has the same name |
| 7 | Closing a page | An X at the top right, or "Close" at the bottom | The same X in the same corner. B on a gamepad closes the file too |
| 8 | The chance | A number without a reason | "Grows every round until it's you" |
| 9 | The shop, first look | Only Robux prices on a phone | A newcomer's first look opens at the lights, where something for Evidence is in the first row |
| 10 | After a round | What was earned, not what for | The line under the level says what is next |
| 11 | PC, the odds menu | "R$ 299" lay under the waiting card | The price has a line of its own |

## Compared with others
- Roblox's own guide: people leave within minutes when they don't know what to do; show only what is needed now, visuals over words, and what comes next after the first loop. [Onboarding](https://create.roblox.com/docs/production/game-design/onboarding-techniques.md), [retention](https://create.roblox.com/docs/production/analytics/retention.md)
- Forsaken: points for everybody after every round, spent in the lobby; how the killer is chosen is one rule in one sentence.

## Later, ideas only (Claude's, not decided)
1. Whoever is caught may walk back into the hall at once instead of only watching: a round lasts up to 12 minutes.
2. A reward for coming back the next day (Brady has daily rewards on the list for later).
3. Two or three goals for the night, such as "escape once", with Evidence for each.
