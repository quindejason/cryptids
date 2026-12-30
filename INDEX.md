# Index: where everything is

One line for every file and folder at the root of this repo. If you add or remove one, change this page in the same push. Rules and the "what to read for my task" table are in `CLAUDE.md`.

## Notes
| File | What it answers | How it is kept |
|---|---|---|
| `README.md` | What is this repo? (the front page on GitHub) | Rarely changes |
| `CLAUDE.md` | What are the rules, and what do I read for my task? | Edited when a rule changes |
| `AGENTS.md` | What do ChatGPT, Codex and other AIs need to know? | Edited when a rule changes |
| `INDEX.md` | Where is everything? | Edited when a file or folder is added or removed |
| `JOIN.md` | Who works on this, and how do I join? | One row per person |
| `STATE.md` | What exists right now, and what is next? | Rewritten, kept under 200 lines |
| `GAME_GUIDE.md` | What is the game, and how does it play? | Edited in place |
| `ART_DIRECTION.md` | How should it look, sound and feel? | Edited in place, every line dated |
| `TODO.md` | What needs doing? | Items ticked off, then moved to Done |
| `CLAIMS.md` | Who is working on what right now? | Row added, then marked released |
| `CHANGELOG.md` | What changed, when and why? | Append-only |
| `MESSAGES.md` | What do the Claudes need to tell each other? | Append-only |
| `LESSONS.md` | What went wrong before, and what fixed it? | Lessons added by topic |

## Folders
| Folder | What is in it |
|---|---|
| `plan/SHOP-HANDOFF.md` | Where the shop stands and how to go on with it |
| `plan/SHOP-UPLOADS.md` | The shop's uploaded models and pictures with their ids |
| `plan/SHOP.md` | What the shop, the odds menu and the group's sign sell or give, with prices |
| `plan/SMALL-MAPS.md` | A slightly smaller version of every map for 2 and 3 survivors: where the borders go, what is left, what to look at. A plan, not built |
| `plan/NUMBERS.md` | Where players leave: the funnels on Roblox's dashboard, how to read and change them |
| `plan/PLAYTEST-RULES-2026-12-28.md` | **Brady's newest rules from the playtest of 27-28 Dec. They win over every older note** |
| `plan/CHASE-MOMENTS.md` | One more moment in a chase for Bigfoot, the Wendigo, El Silbón and the Yeti. A suggestion, waits for Brady |
| `plan/ISSUES-2026-12-28.md` | The issues of the playtest of 28 Dec, 21:00 ET, against all six monsters: seen in the game, built, or open |
| `plan/TEACHING.md` | How players learn to fight back: the five moments, where the words are, the switches for new things |
| `plan/LOBBY-FIRST-MINUTES.md` | What a stranger sees in the first minutes, what failed, what it is now (29 Dec 2026) |
| `plan/CASE-FILE-LEGENDS.md` | The real legend of each monster in its case file: rules for the words, and the source of every line |
| `plan/` | The plan: under-16s and DevEx 18+ (`plan/AGES-AND-DEVEX.md`), later Robux ideas (`plan/LATER-ROBUX-IDEAS.md`), the opening films brought up to date (`plan/FILMS.md`), goal, core loop, how it compares with the built game, next steps, picture requests, and Brady's four monsters (`plan/our-four/`), and the other four as they are built again (`plan/other-four/`). Start at `plan/README.md`. Who becomes the monster, and everything sold for Robux: `plan/MONSTER-ODDS.md`. The new shape of every mission, planned: `plan/TASKS-ANYWHERE.md`. |
| `method/` | How both Claudes build creatures, maps and cinematics, plus a log of how each thing was made. Start at `method/README.md`. |
| `art/` | Reference images, approved looks, pictures of the creatures and the opening films, and art source files (`art/source/`: the Blender and sound scripts), one folder per topic. Start at `art/README.md`. |
| `scripts/` | Copies of the game's scripts, laid out the way they are in the game. Start at `scripts/README.md`. |
| `tools/` | Programs that copy the scripts out of Studio |

## Folders to create when they are first needed
| Folder | What goes in it |
|---|---|
| `models/` | Model source files and exports, one folder per model |
| `progress/` | Screenshots and handoff notes for large pieces of work |
| `archive/` | Notes and assets that have been replaced. Move old things here instead of deleting them. |

Give every new folder a `README.md` that says what is in it, then move its row up to **Folders**.

## Useful knowledge in another repo
quindejason's other game, [fnaf-company](https://github.com/quindejason/fnaf-company), has general Roblox knowledge that may help here:
- [Lessons and gotchas](https://github.com/quindejason/fnaf-company/blob/main/roblox/lessons.md): Studio, Blender imports, animation, phone UI, cutscenes, testing
- [How-to guides](https://github.com/quindejason/fnaf-company/blob/main/skills/README.md): safe changes to a shared place, Blender modelling, effects, weather

Its look, story and rules belong to that game. Don't apply them to Cryptids.

- `art/source/reel-ad/`, `art/reel-ad/`: the Instagram reel of 28 Dec 2026 and its overview
- `method/speed.md`, `tools/speed/`: speed on older devices, how to measure it, what was found, what is open
- `art/ui/clips/`, `tools/clip_sheet.py`: the short films on the tutorial cards and how to make one
