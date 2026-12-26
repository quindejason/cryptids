# The Loch Ness Monster, put away on 26 December 2026

Brady after the first playtest: "Lowkey we decided we archive loch ness for now, and replace it with somehting else when we release, it seems like more work than its worth."

**What changed:** it is not in `Config.Order` or `Config.Ready` any more (`ReplicatedStorage/Shared/Config`), only in `Config.Archived`. So the roll can't land on it, and nothing a player sees names it. Nothing was deleted.

**Where everything is**
- Body and moves: `ReplicatedStorage.Cryptids.LochNess`, `Cinema/Moves/LochNess`, `Client/Serpent`
- Map: `workspace.Maps.LochNess` in the place, `ServerStorage/CinemaBuilders/LochNess`
- Mission: `ServerScriptService/Game/Scenarios/LochNess`, `Client/Steamer`
- Film: `Cinema/Films/LochNess`
- Research, sheets and Blender sources: `art/source`, `method/`

**To start it for a look:** in Studio, set the attribute `TestCryptid` = `LochNess` on `ServerScriptService.Game`.

**Known faults when it was put away, none of them fixed:** whoever plays it sees its own head, the narrator says old lines in the film, the lamps of the mission don't work well, survivors wade through deep water. It never tires in a chase (`Winded`).
