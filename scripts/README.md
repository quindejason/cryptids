# Scripts

Copies of every script in the game, laid out the way they are in Studio: `scripts/ServerScriptService/Game/Round.luau` is `ServerScriptService.Game.Round`. What each one does is in `GAME_GUIDE.md`, under "Where everything is in the place", and in the comment at the top of the file.

| Ending | Kind in Studio |
|---|---|
| `.luau` | ModuleScript |
| `.server.luau` | Script |
| `.client.luau` | LocalScript |

`Client/Start` is a Script whose `RunContext` is `Client`, so it runs on each player's device even though its name ends in `.server.luau`.

## Keeping the copies and the game the same
- **From Studio to here:** run `tools/export.luau` in Studio, save each piece to a file outside this repo, then `python3 tools/split_export.py <every piece>`. Do it with every push that changes a script.
- **From here to Studio:** paste the file into the script with the same path. Nothing does this for you.
- The Studio place is the original for now. If the two differ, check `CHANGELOG.md` to see which is newer.

`ServerStorage/MapBuilders`, `CreatureBuilders` and `DevTools` only run while editing. Players never load them.

**`ReplicatedStorage/Cinema` and `ServerStorage/CinemaBuilders`** are bradyf81's side, and in the place since 24 Dec 2026: see `method/builds/our-place.md`. `Cinema/Moves` is written by the Blender scripts, not by hand. Only in the repo: `Cinema/Roll` (the switch) and `CinemaBuilders/VillageKit`.

## Not in these files
The scripts need things that exist only in the place: `ReplicatedStorage.State`, `Remotes` and `Inputs`, the props in `ServerStorage.ArtKit`, and the built lobby and maps in `Workspace`.
