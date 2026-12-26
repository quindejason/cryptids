# The voices of the Wendigo's night
Made with **ElevenLabs Voice Design v4** (guidance 50%) on 25 Dec 2026, on Brady's plan. The voices are invented: no real person was copied, and nothing comes from the public voice library.

**How:** one description per kind of person. Voice Design answers with three different voices, so four descriptions gave twelve people. A whole list of lines goes in as one script and comes back as one recording. `people.py` cuts it into lines and lays each into a slot of 3 seconds, so one sound file holds one person (`Shared/Audio`, `Library.Lost`, `Call`, `Crew`).

**Every description ends with:** natural North American accent, sounds like an ordinary person and not like an actor, raw and believable, clean studio recording, no wind, no music, no echo. The storm, the snow and the distance are added in the game (`Sounds.voice` in `Client/Sounds`).

| Who | Description, in short |
|---|---|
| Clara, Nora, Maggie | Woman, about 28, a passenger lost in a blizzard. Slightly husky, freezing, frightened, out of breath, close to tears |
| George, Frank, Henry | Man, about 45, from the north of Canada. Rough, slightly hoarse, trying not to show his fear |
| Edith, Agnes, Mabel | Woman, about 68, a grandmother. Thin, trembling, warm |
| Ben, Leo, Arthur | Man, about 19, a student. Light voice that cracks a little, panicking |
| WomanA to C, ManA to C | About 27, searching for people with their friends. Clear and urgent, but in control |
| Conductor | Man, about 62. Warm, weathered, low, calm and dependable, worried underneath |

**The script:** the lines of `Shared/Voices` in their order, with `[long pause]` between them and a mood in front: `[shouting]`, `[scared]`, `[shivering]`, `[out of breath]`, `[relieved]`, `[quietly, uneasy]`, `[worried]`.

## What we learned
- **Ask for a person, not for a scene.** "Lost in a blizzard" alone brings wind into the recording. "Clean studio recording, no wind" takes it out again.
- **One recording for all lines of a person** keeps the voice the same and costs a fraction of single lines: about 470 credits for three people.
- **People pause inside a line** ("Hello? ... Is somebody there?"). Cutting at every pause goes wrong, so `people.py` finds the cuts that fit the expected lengths best.
- **Speech recognition doesn't understand shouting.** Listen instead.
- **Names:** nobody is called like one of the bots (Ruth, Walter, Elena, Tomas, June, Harold, Ines, Clyde, Pearl).

## The players' voices, second version (26 Dec 2026)
Brady wants lines to say for fun on every map, so WomanA to C and ManA to C are recorded again with all 51 lines of `Voices.Lines`. Voice Design v4, guidance 50 %, two descriptions, 974 credits each. Ids: `art/source/sfx/SWAP.md`.
- **Description:** "A real woman of about 26, playing outside at night with her friends while something hunts them. Ordinary, clear, slightly low voice, natural American accent, not an actor. She says one short line at a time, with a full second of silence after each: shouted callouts, and dry, nervous jokes. Raw, believable. Clean studio recording, no wind, no music, no echo." For the men: "relaxed" instead of "slightly low".
- **The script may have 1,000 characters.** One line per paragraph instead of `[long pause]` saves enough for 51 lines, and the pauses are still long enough to cut.
- **Checked:** speech recognition understood 50 of 51 lines ("Got a goat!" comes out as "Gotta go"). Nobody has listened yet.
