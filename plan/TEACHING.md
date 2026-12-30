# How players learn to fight back

**Status 29 Dec 2026, 17:35 ET: merged into `main` with step 3 (PR 51).** What was tried in Studio and what wasn't: `CHANGELOG.md`, 15:55 ET.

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

## The cards of the first visit (29 Dec 2026)
Brady, 18:15 ET: *"little cards that u can click thru when u join for the first time that have little video clips repeating in them and a description below of each mechanic when ur in the lobby as a sort of mini tutorial"*, a Help button "that lets u look thru the tutorial cards again whenever u want", "little vids so they aren't too wordy", and 18:24 ET: "u dont need to explain every mechanic js the basics necessary to evade the monster and hunt ppl, but do it visually and in an engaging way that isnt hard and confusing".

- **Six cards:** how you win, skill checks (three films side by side), sprint and vault (fast, then slow, in turn), hide and hold your breath, flares and bandages, when you are the monster. One or two short sentences each, and the key or thumb button of the device in front of you.
- **When:** by themselves 2.5 s into the lobby, only until somebody has closed them once or reached the last card (`Game/Teach` counts `Cards`, saved like every lesson). In a countdown only with more than 15 s left, never behind the loading screen (`Loaded`), never in the Archive of a late joiner. A round that begins closes them and they offer themselves again in the next lobby. **Help** in the lobby's right column (and the key H) opens them at any time.
- **Films are flip-books, not videos.** A video upload costs 2,000 Robux each (Roblox, Dec 2026), a picture is free. `tools/clip_sheet.py` cuts a piece of a recording into sheets of at most 1024 x 1024 (8 pictures a second), they are uploaded as Images of the group, and `Client/Cards` moves `ImageRectOffset`. The line the tool prints goes into `Art.Clips` in `Shared/Art`.
- **A card without all its films stays away** (`Lessons.cards`), so a missing film never shows an empty window.
- **Words:** `Lessons.Clips` in `Shared/Lessons`. **Look:** a sheet of the case file (Brady, 20:13 ET: "Put the tutorial cards in our style like the evidence paper style"): `Art.Paper`, the clip, typewriter letters in `View.Ink`, the red stamp, films as photographs. **Two abilities** on the monster's card (Brady, 20:44 ET), all six have them. **Screen:** `Client/Cards` (two shapes: film over words, and on a flat phone film beside words; clear of Roblox's buttons at the upper left; the lobby dims and the stick and jump button step aside while they are up). Keys: E or R1 next, Q or L1 back, B closes.
- **Two films are missing:** a bandage being used and people being heard; the words cover both. None could be recorded in the test copy.
- Left out on purpose: a Help button for a caught spectator (not cheap, the cards belong to the lobby). The `?` of the Help entry is drawn by code as a stand-in until a picture of Brady's exists in `Art.Cells.Help`.

## Where it is
| File | What |
|---|---|
| `Shared/Lessons` | **All words and pictures.** Change a sentence here and nowhere else |
| `Client/Teach` | Shows it |
| `Game/Teach` | Counts per player what was seen, in the save record under `taught` |
| `tools/lessons_test.py` | 274 checks: every mission's real task pictures, text lengths, order, tips, saving. Run it after each change of words |

Three hooks in files of others: `Hud.lobbyHint` in `Client/Hud`, `Teach.step(dt)` after `Hud.step(dt)` in `Client/Start`, `Teach.start()` after `Calls.start()` in `Game/Round`.

## Switches for what isn't in the game yet
- **Things that come and go:** `Lessons.Live` follows `Config.Topples.On`, `Config.Helpers.On` and `.Strings`. A lesson about something nobody can find is worse than none.
- **Pictures:** Brady's six symbols are uploaded (`Art.Third` in `Shared/Art`).
- **Pictures turn up by themselves:** as soon as `Shared/Art` knows `Chest`, `Climb`, `Hide`, `Pull`, `Bandage` or `Cans`, that picture replaces its stand-in. Until `Climb` is there, running and climbing share one picture, because the same picture twice side by side says nothing. Prompt: `plan/ART-PROMPTS.md`, part 9.

## Still to try in Studio
1. A new player's first four nights: both rows, then each monster's card. Do they fit with the film's end, the banner and the 25 s of the head start?
2. The cue with all seven things in the hand (flare and six), with a real monster. And that it stays away from a disguised and a buried one.
3. The tip after each kind of end. The lobby card's lines on a real phone.
4. Leave and join again: what was seen must still be counted.
