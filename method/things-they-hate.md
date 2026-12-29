# One thing each monster can't stand

Brady, 26 Dec 2026: "add more things to slow the monster down, make more items that relate to the cryptid. like for el silbon hes afraid of barking dogs and a whip, but do your own research on each one, and players can get something or find things that slow them down so they can get away."

One per monster, found in chests or lying about, carried in place of a flare, used once with the same key (Q, L2, the thumb button). Code: `Game/Charms` (rules), `Client/Charms` (what it looks like), `Config.Charms` (all numbers and words). Models: `art/source/timber/charms.py`, put in with `CinemaBuilders/CharmKit`.

| Monster | Thing | What it does | Where it comes from |
|---|---|---|---|
| **Krampus** | A hand bell | Rings out to 38 studs, also through walls. Five seconds at less than half speed. The chain lets go | **Own idea.** Saint Nicholas goes with him and keeps him in check, a bell goes before the saint |
| **El Silbón** | A whip | A crack ahead of you, 21 studs. For six seconds he can't swing or count | Old story: he was whipped, and the whip, dogs and chili keep him off |
| **Wendigo** | A pine torch (until 26 Dec evening a pot of hot fat, still in `Config`) | Thrown, 28 studs. A fire for nine seconds that it can hardly wade through | Old stories: fire and hot tallow are what works against its heart of ice |
| **Yeti** | Burning juniper | Thrown, 26 studs. A cloud 40 studs wide for nine seconds. In it and for 3 seconds after it he goes at 0.45 of his speed, sees about 8 studs, leaps a third as far and can't dig. Whoever stands in it can't be found | **Own idea.** The smoke is a real cleansing custom in the Himalaya. We found no story that it keeps a yeti away |
| **Bigfoot** | A camera with a flash | A cone of 34 studs. White for some seconds, then it comes back slowly | **Own idea.** Everybody wants his picture |
| **Mothman** | A storm lamp | Thrown, 30 studs. For nine seconds he turns to it, a dive near it goes to the lamp | **Own idea.** Witnesses saw his eyes shine in a flashlight. That he is drawn to light is a joke about moths |
| **Skinwalker** | A bag of salt | Thrown, 26 studs. A white patch for nine seconds that it can hardly wade through, and a borrowed face is gone at once. A friend feels nothing | Salt at the door against witches and haints is told in the Appalachians (popular pages, no scholar's source found). Against a skinwalker: **own idea** |

**One for every monster, never two** (the budget in [monster-styles.md](monster-styles.md)). A better one replaces the old one. El Silbón's chilies are real legend, but he has the whip: so they only hang by the doors. The Chupacabra still needs its one: a bucket of water.

**The rules for all of them**
- It never takes the monster out of the game: he starts back for 0.7 s, then he can move and think. It buys distance.
- It frees somebody he is killing, like a flare.
- After one has worked, 10 more seconds must pass before the next does anything. Whoever tries earlier keeps theirs and is told why.
- One hand: a flare or this. What you had stays lying there.
- How many: a third of the survivors, at least two. The first ones in the chests.
- It is loud. Bigfoot sees it like any other noise.
- Every one has a tip of one line when you pick it up, and one line for the monster when it hits him.
- Nothing about it needs the monster to stand somewhere. It has to be used while he hunts you, so he can't guard it.

**Not allowed: alcohol.** The first idea for the Yeti was a jug of beer. Roblox puts any alcohol, and anybody drunk, under Restricted (18+): https://create.roblox.com/docs/production/promotion/content-maturity. The same goes for bottles and mugs on the maps.

## How strong each one is (29 Dec 2026, by the numbers)
Brady, 29 Dec, 03:47 ET: "juniper doesnt work well change the counterplay for yeti, make it slow him and almost fully blind him, and make the area of effect larger". Studs he loses on somebody he is chasing, counted from `Config.Charms`: speed x (1 - Pace) x seconds, and what the flinch costs.

| Thing | Seconds it works | Pace | Studs lost | And also |
|---|---|---|---|---|
| Whip | 6 | .40 | 65 to 75 | no swing, no count |
| Bell | 5 | .45 | 50 to 55 | no throw, the chain lets go |
| Water | 6 | .50 | 55 to 60 | no leap |
| Juniper before | under 2 if he walks on, 3 at most | .60 | 20 to 28 | nothing on his screen |
| Juniper now | 5 to 6 if he walks on, 9 at most in the smoke and 3 after it | .45 | 50 to 60 | almost blind, a third of the leap, no burrow |

**Why the old one did nothing:** the cloud was 26 studs wide and he was through it in two to three seconds, at full speed one step later. His leap is added to his legs, so it ignored the slowness. A second dive went through it. On his own screen there was only thin smoke, and the tracks he had already seen went on glowing through it.
