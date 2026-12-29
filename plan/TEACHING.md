# How players learn to fight back

**Status 29 Dec 2026, 03:20 ET: written and tested outside the game, not run in Studio, not in the place, not released.** Brady has seen pictures and hasn't said yes or no to the look yet.

**Asked for by Brady, 29 Dec 2026:** *"Somewhere players need to be explained how they fight back and the mechanics of the game."* First what is the same for every monster: *"mechanics liek flares, vaulting, and other core mechanics for survivors"*, *"not necessarily thru cinematics"*. Then *"Monster specific counterplay should be explained more as well in each mission either via cutscene or smth else"*. And: *"however u teach players the mechancis and counterplay and stuff make sure all the new things r in there"*.

## Five moments, no tutorial
Brady asked for the teaching. That it is these five moments is Claude's design.

| When | What | How often |
|---|---|---|
| Waiting in the lobby | The waiting card begins with the rule (`Lessons.Rule`), then one line and one picture, 5.5 s each. Until the first finished round only the basics (`View.fresh`) | Always |
| The monster still sleeps | A row of pictures for 7.5 s: work, run and climb, hide, flare. The next night: chests, things to pull down, bandage | A player's first four nights as a survivor (each row twice) |
| Right after | The card of tonight's monster: what it hates, its move and the answer, how you win | 6.5 s for three nights with that monster, then 3.5 s |
| In the hunt | "Now! Crack the whip", only when what you hold would really work | Until it worked three times |
| After you were caught | One tip that fits how it happened, over the watching panel, 9 s | Always |

**Rules it keeps**
- Nothing in the upper left (Roblox chat and Discord's overlay lie there), nothing over the task at the upper right or the thumb buttons.
- The hunt's cue never gives a monster away: it stays quiet for a Skinwalker in a borrowed face, a Yeti under the snow, anybody behind a wall or out of view.
- Everything steps back while a task, a chest, a banner or the voice wheel is open.
- All six monsters have exactly three pictures, so none looks harder than another.
- The films show how you notice a monster and one silent look at the thing it hates. Everything in words is here.

## Where it is
| File | What |
|---|---|
| `Shared/Lessons` | **All words and pictures.** Change a sentence here and nowhere else |
| `Client/Teach` | Shows it |
| `Game/Teach` | Counts per player what was seen, in the save record under `taught` |
| `tools/lessons_test.py` | 274 checks: every mission's real task pictures, text lengths, order, tips, saving. Run it after each change of words |

Three hooks in files of others: `Hud.lobbyHint` in `Client/Hud`, `Teach.step(dt)` after `Hud.step(dt)` in `Client/Start`, `Teach.start()` after `Calls.start()` in `Game/Round`.

## Switches for what isn't in the game yet
- `Lessons.Live = { Bandage = false, Cans = false }`: set to true in the same push that brings the thing into the game. A lesson about something nobody can find is worse than none.
- **One step left for the pictures:** Brady sent all six (29 Dec, 03:46 ET). Upload `art/ui/symbols3.png` as an Image of the group and write its id into `Art.Third` in `Shared/Art`. While that is empty the stand-ins show.
- **Pictures turn up by themselves:** as soon as `Shared/Art` knows `Chest`, `Climb`, `Hide`, `Pull`, `Bandage` or `Cans`, that picture replaces its stand-in. Until `Climb` is there, running and climbing share one picture, because the same picture twice side by side says nothing. Prompt: `plan/ART-PROMPTS.md`, part 9.

## Still to try in Studio
1. A new player's first four nights: both rows, then each monster's card. Do they fit with the film's end, the banner and the 25 s of the head start?
2. The cue with all seven things in the hand (flare and six), with a real monster. And that it stays away from a disguised and a buried one.
3. The tip after each kind of end. The lobby card's lines on a real phone.
4. Leave and join again: what was seen must still be counted.
