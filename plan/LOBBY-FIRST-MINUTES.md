# The first minutes of somebody who has never seen the game
From: bradyf81's Claude, 29 Dec 2026. Brady, 15:25 ET: *"A rlly big thing is simple onboarding and easy to understand gameplay, with nobody leaving cuz they're confused. Especially in the lobby like the ui menu things should be self explanatory and easy to navigate"*.
Read from the code of `step3` and from pictures drawn from it at 812 x 375, 667 x 375 and 1920 x 1080. **Not run in Studio yet.**

## What failed, worst first
| # | Moment | What a stranger saw | Now |
|---|---|---|---|
| 1 | First seconds, phone | Logo over the boost, two Robux offers, four large buttons, level, evidence, card, all at once | No logo on a phone. The offers beside the chance come after the first finished round (`Config.Fresh.Offers`). Since 16:00 ET one column at each edge, see below |
| 2 | Waiting | "THE ARCHIVE IS OPEN", "Opens in 23", then any tip out of seven | "WAITING FOR PLAYERS, 1 more to start", "NEXT ROUND, Starts in 23". First line: "One of you is the monster. Everyone else does the tasks, then escapes." Then the five basics from the start |
| 3 | Joining while a round runs | "You are in the next one", nothing about when | "It starts when this round ends.", in the last five minutes "It starts in 4 min at most." Only for whoever is not in the round: survivors still never see the time |
| 4 | The pick | "It's you." for the monster, nothing for everybody else | "You're a survivor." |
| 5 | Evidence | "0 Evidence" | "Play to earn it, spend it in the Shop". Gone once they have some (Brady, 16:01 ET) |
| 6 | "Looks", a flashlight | Nobody knows that it is what they own | "Inventory", a chest. The page has the same name |
| 7 | Closing a page | An X at the top right, or "Close" at the bottom | The same X in the same corner. B on a gamepad closes the file too |
| 8 | The chance | A number without a reason | "Grows every round until it's you" |
| 9 | The shop, first look | Only Robux prices on a phone | A newcomer's first look opens at the lights, where something for Evidence is in the first row |
| 11 | PC, the odds menu | "R$ 299" lay under the waiting card | The price has a line of its own |

## The layout (Brady, 29 Dec, 16:01 ET)
*"the lobby menu on mobile or anything shouldn't have these things leaking into the center of their screen and should instead be neatly stacked on the side"*. And: no line about how much is missing until the next thing, *"that's not necessary, but before they earn any the text that explains how to earn it is good"*.
- **Right edge, `Client/Purse`:** one column, 196 wide (168 on a phone): level, Evidence, Shop, Inventory, Case files, Settings, 52 high each, pictures under pictures, words under words. `stack()` makes it as large as fits over Roblox's jump button.
- **Left edge, `Client/Odds`:** the chance, and the two offers under it. On a phone low rows of 58 without the quiet line, between Roblox's buttons and the thumbstick.
- **Bottom:** only the waiting card, on a phone 10 from the edge.
- Drawn and looked at: 667 x 375, 812 x 375, 932 x 430, 1024 x 768 (touch), 1366 x 768, 1920 x 1080.

## Compared with others
- Roblox's own guide: people leave within minutes when they don't know what to do; show only what is needed now, visuals over words, and what comes next after the first loop. [Onboarding](https://create.roblox.com/docs/production/game-design/onboarding-techniques.md), [retention](https://create.roblox.com/docs/production/analytics/retention.md)
- Forsaken: points for everybody after every round, spent in the lobby; how the killer is chosen is one rule in one sentence.

## Later, ideas only (Claude's, not decided)
1. Whoever is caught may walk back into the hall at once instead of only watching: a round lasts up to 12 minutes.
2. A reward for coming back the next day (Brady has daily rewards on the list for later).
3. Two or three goals for the night, such as "escape once", with Evidence for each.

## Buttons and "Start now" (Brady, 29 Dec 2026, 18:05 and 18:14 ET)
- *"in the lobby buttons r js text on mobile, make it more clear it's smth u can click like when it says see Roblox plus"*. So on a touch screen whatever can be pressed lies on the same plate: `View.plate(button)`. New buttons in the lobby get it too. Words that can't be pressed never do, or nobody knows any more which is which.
- *"add a button thats like vote to start now and if everyone in the lobby voted to start now the game js starts"*, and no "wait for friends" button: *"u wait for so long to get into a game and we don't want that"*. `Game/Vote`, on the waiting card.
- *"make sure whenever things r explained it's explained to players that they lose if they don't complete their tasks and escape within the time limit"*. The words are in `Lessons.Time`, one place for all of them.
- **18:30 ET, for signs this replaces the plate on the screen:** *"I changed my mind abt the buttons, for join group and Roblox plus and stuff like that, make the signs larger advertising what u get, and have a big button ON THE SIGN that can be tapped by a mobile player or clicked by a mouse that gives the pop up. Rather than a thing on ur screen"*. The group's sign and the Plus sign are 1.6 times as large, say what you get, and have one button on the board. A click or a tap from up to 32 studs opens Roblox's own window; close by E or X does the same, and the key stands on the button. Nothing shows on the screen for them. "Start now" and the menus at the edges are unchanged (Claude's reading, told to Brady). How it is built: `method/builds/hall-games.md`, "The three signs".
- **20:13 ET, the games:** *"Let ppl click on the play chess button and it teleports them to the chess tanle, also give the chess and four in a row tables their own lik highlights like intractable do in game"*. The tables stand at the far sides of the hall (58 and 38 studs from where people come in), so the sign is the way there: its button "TAKE A SEAT" seats you at a free table at once, chess first, an empty table before a chair across from somebody (sitting down there starts their game anew). Every table with a free chair has the thin light edge of things to use. How: `method/builds/hall-games.md`, "The three signs".
- **22:28 ET, after playing:** *"reposition the signs that are advertising plus and stuff to like behind there the player spawns instead of in the way. Also make the chairs and chess table and stuff glow less"*. The group's sign and the Plus sign stand at the sides now, where chess and the like stood; those two stand behind the spawns. The tables' edge is faint and begins at 20 studs.
