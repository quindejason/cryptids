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
- 28 Dec, 17:15: plan written.
- 28 Dec, 19:00: **pictures, a preview and the script are there; nothing is uploaded and nothing has run in Studio.**
  - `art/ui/loading/shapes.py`: every monster from its own rigged model, standing (256 x 512, all at one scale: 13.4 studs from edge to edge, so they stand in the case at their real size) and at the glass (512 x 512, close, from below, arms up; El Silbón stands straight, leaning his hat hid him). One hard warm lamp from the side and above, a little back off the glass from below. The picture's colours are the lit monster, its alpha is the shape: the screen tints it black and lets the colours through for the one moment of light.
  - `art/ui/loading/case.py`: the hall's own `TallCase` (from the kit `ArchiveThings`) from the front, walnut with grain, brass, and three window streaks on a pane. Cycles with "transparent glass": clear where you look through.
  - `art/ui/loading/sheet.py`: the six standing pictures on one 1024 sheet. Order = `SLOT` in the script.
  - `art/ui/loading/preview.py`: the screen drawn frame by frame outside the game, with the script's sizes and times (which case it stops on is picked more simply there). Brady got the PC preview as a video and was asked once for the 8 uploads (the sheet, the case, six close pictures).
  - `scripts/ReplicatedFirst/Loading.client.luau`: written new. **On branch `polish` only until it has run.** With its picture ids empty it shows frames and lamps only.
- **How it works:** 8 cases in a row that goes round; a case that leaves on the left comes back on the right with the next monster from a bag (each once, and one case empty). Each case's lamp has a number between 0 and 1 and comes on when the shown progress passes it, one lamp at a time, with one stutter; a case that comes in later is on already if progress is past its number. One lamp is on from the start. A shape caught by its lamp steps back from the glass. When loading is done (and 1.6 s have passed): the first case still out of sight on the right becomes one of tonight's draw (`Config.pool()`), the row is pulled so that it stops in the middle after 1.1 s, all lamps go out, 0.18 s dark, its lamp snaps on and the monster is seen in colour for 0.42 s, then its close picture fills the glass and the row shakes (0.26 s), black, and the hall fades in over 0.45 s. From the moment loading is done a tap, click or key ends it at once.
- **Sound:** two cuts of the recording `Switch` and `Slam` already come from (lamp clicks, the row's ticks, the hit on the glass), low. `Client/Prefs` is read as soon as it is there; the player's saved level only arrives with their record, so before that the clicks play at their low level.
- **Open:** uploads (Brady's yes), then the ids into the script; a run in Studio at PC and phone size, slow and fast; a real clip for Brady; the hand-over. The screen between hall and round has not been looked at yet.
- 28 Dec, 17:55: **Brady's yes to the 8 uploads** (17:51 ET, to "Want me to upload these 8 pictures to the Roblox group?"). Uploaded as images of the group: the sheet 134343750872065, the case 73736453657378, at the glass: Wendigo 111556383729034, El Silbón 76507732907671, Bigfoot 125807421704034, Krampus 76059745255124, Yeti 87865866536924, Skinwalker (`Double`) 99074835020882. All approved by moderation at once. The ids are in the script. Still not run in Studio.
- 28 Dec, 18:35: **run in Studio and on `main`.** In my own test copy (not the shared place), looked at frame by frame from recordings:
  - **PC size, slow load** (each thing held back a little, about 20 s): the plain frames for a moment, then cases and shapes, lamps one by one with the line, the row slowing, dark, the light on one of tonight's draw, the lunge with the close picture, black, the game. **Fast load** (game already loaded): 6.7 s on the screen in all, skip offered at 4.1 s.
  - **Phone size** (666 x 374, touch): it fits, the line and "TAP TO SKIP" read, three to four cases across.
  - **A first load of a play session:** the ending as above, then the hall.
  - **No error and no `Loading:` warning** in any run. The clicks and the hit played (the player was playing in 64 frames of one run); how loud they are I have only from the recording.
  - **Found and mended:**
    1. The close picture was only asked for when the row began to stop, 1.7 s before it is needed, and was often not there: the standing shape came at the glass instead. Now the monster is picked and its close picture fetched as soon as tonight's draw is known.
    2. `ImageLabel.IsLoaded` stays false for a picture that is hidden or fully clear, and such a picture is not made ready: on a first load the lit case stood **empty** at the lunge. `ContentProvider:PreloadAsync` with a bare picture id reports a failure although the picture is fine; with a label it reports success. So: the label in the case holds the picture from the moment the row begins to stop, two pixels large and 98 % clear, and at the lunge the script asks that label. Seen right on a first load after that.
    3. Lit cases a little softer (the glow 0.52 to 0.92 clear instead of 0.44 to 0.9), six lit ones in a row were bright against the dark.
  - **Not seen:** a live client, a real phone, a gamepad (the button picture and "SKIP"), a `Sound` setting of 0 from before the record arrives, a load so fast that no picture is there yet, the screen between hall and round.
  - **Seen beside it, not from this screen:** in a solo Studio session the hall is all but black for about two seconds after joining (lamps as dots, the HUD and the title lit), then its light comes on at once. Twice, both times about four seconds after the recording began, whatever the screen did. Not looked into yet.
