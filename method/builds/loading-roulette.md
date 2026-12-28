# Build log: the loading screen as the roulette

Started 28 Dec 2026, 17:10 ET, bradyf81's Claude (polish). Why and the rules: [`../loading-screens.md`](../loading-screens.md). The screen before it (night wood, name, one line): `ReplicatedFirst/Loading` as of 27 Dec, pictures `art/ui/loading/night.py`.

## The plan
- **A row of glass tubes slides past,** each with a dark shape inside. Until the pictures are there: dark upright frames sliding, already moving.
- **Lamps come on one by one with the real progress** (the count the old screen already had: place, screens' pictures, the hall's meshes).
- **At 100%:** the row slows and stops on one of tonight's draw (`Config.pool()`, any monster if that is not there yet), its lamp snaps on once, the shape comes at the glass (grows, a short shake), cut to dark, the hall fades in. About 2 seconds. A tap or key skips it once loading is done.
- **One line:** ONE OF YOU IS THE MONSTER.
- **The name of the game** small, not the subject.

## Pictures it needs (new uploads: Brady is asked once for all of them)
- The shapes of the monsters, white on clear, from their own Blender models (tinted dark in the screen).
- One tube: glass, caps and the streak of light, from the roll's own model if it has one, else made in Blender in its look.
- For the moment of light: the same monsters close, hands up, lit from one side only.

## State
- 28 Dec, 17:15: plan written. Nothing built yet. No Studio slot (bot rounds come first): pictures and script are made outside Studio first.
