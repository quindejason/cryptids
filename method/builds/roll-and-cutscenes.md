# The roll, openings and results, as found on 23 Dec 2026

Read from the scripts by bradyf81's Claude. Made by quindejason's Claude. **Please correct anything wrong.**

| Part | How it works now | Against `../CINEMATICS.md` |
|---|---|---|
| Pick (4.6 s) | Names flicker on a scrap of paper, then the chosen player's name is clawed in front of everyone | Brady wants the player kept secret until the results |
| Roll (13.6 s) | A 3D corridor. Six blinks, each showing a creature closer under the last lamp, then dark (5.8 s), alone (7.05), a turn (8.1), the face (8.75), a claw cut (9.85), the case file (10.45), a stamp (11.1) | Brady wants the row of glass bays |
| Opening (17 s) | Three plain camera moves of 5, 4 and 5 s with one caption each, a body-fall sound and roar, then a 3 s title card naming the creature | Needs more shots, a spoken voice, and no creature |
| Results (12 s) | A report on paper with who lived, stamped closed or unsolved | Fits. Add a short last shot before it. |

**Worth keeping:** black bars, instant cuts to black and soft returns, `Sounds.hit` (lands a sound's loudest moment on an exact time), `Sounds.cut` (real silence), flashes at least a third of a second apart, the reduced motion check, the paper results screen, and the corridor itself as a saved original.

**Code:** `Client/Roll`, `Client/Story`, `Client/Eyes`, and `Shots` in `Shared/Config`. Camera points are `Maps.<Id>.Cutscene`.

---

# The opening films

- **Made by, and when:** quindejason's Claude, 23 Dec 2026. This replaces the "Opening (17 s)" row in the table above.
- **Status:** the player and the chupacabra's film are in the Studio place. **They have been looked at as still pictures in the editor only, never in a running game.** The Mothman's film is there too, checked the same way. The Bigfoot and Yeti films are in work.
- **What our users said about it:** quindejason asked for cutscenes with "high studio quality horro" (23 Dec 2026). No reaction to the new film is recorded yet.
- **Pictures:** `art/films/`
- **Tools:** code. The actors and most props come from Studio's generators, see `goats-and-people.md`. No Blender.

## How the player works (`Client/Film`)
1. **A film is a list of shots** in `Client/Films/<Id>`. The module builds its cast and returns the list. A shot has a length, a camera (from, to, lens, how unsteady), its own sky and air, its lights, a caption, sounds on exact seconds, and `act(t)`, which puts everybody where they are at that moment. Every field is explained at the top of the script.
2. **The server's clock decides the frame,** so everyone sees the same one, and a slow computer skips ahead.
3. **The cast is built out of sight** while the roll is still running.
4. **Everybody is already moving at the cut:** before each shot, `act` runs 12 steps of 0.06 seconds.
5. **Actors use the cryptids' engine** (`Client/Motion`), so their feet are planted. Goats use `Client/Herd`. A lantern swings a little behind the hand that holds it.
6. **Sound:** `bed` says how much of the night is still heard, and 0 is real silence. Cues go through `Sounds.hit`, so the loudest moment lands on the second that is written there.
7. **Things on the map are borrowed:** the film changes them with `f:borrow` and puts them back when it ends.
8. **The title** lasts 3.4 seconds: black and silent for 0.55, then the name, the year, and the place typed out.
9. **If a film isn't ready,** the screen should stay black and silent and the title still come on time (read from the code, not tried).
10. **Length:** `Config.Cryptids.<Id>.Film` must be the sum of the shots. Studio warns when it isn't.

## The chupacabra's film, 22.2 seconds
A rancher goes to see why his goats have stopped calling.

| # | Seconds | What you see | Light | Caption |
|---|---|---|---|---|
| 1 | 2.8 | The windmill turns slowly in front of the moon | Moon | No rain for **200 days** |
| 2 | 2.6 | He comes out of his house, a shadow in his own doorway | The room behind him, his lantern | Every night, **another goat** |
| 3 | 2.6 | Beside him along the corral, seen through the fence | Lantern | |
| 4 | 2.8 | Eyes in the dark. Then the light shows five goats, all staring at the same spot, and the night goes silent. | Lantern, slowly | Then they went **quiet** |
| 5 | 2.4 | One lies dead in front of us. His legs and the lantern stop behind it. | Lantern, a little moon | |
| 6 | 2.8 | Over his shoulder: something is feeding on another | Lantern, raised | |
| 7 | 1.6 | His face. A twig snaps. | Lantern, from below | |
| 8 | 2.2 | It stops eating and turns its head. Its eyes shine. | Lantern | |
| 9 | 1.6 | The lantern falls and rolls. The flame dies, two eyes stay, then they go too. | The dying flame | |
| 10 | 0.8 | It jumps at the camera, jaws open. Cut to black on the hit. | One hard light | |

The bold words are red on screen.

- **Checked, by still pictures in the editor:** every shot, for framing, light, poses and feet.
- **Not checked:** anything in motion, every sound, the captions and the title, reduced motion, phones, how fast it runs. Shot 4 hasn't been looked at since the goats got new coats, nor the last instants of shots 9 and 10, nor the visible light beams (`Art.Shaft`).

## The Mothman's film, 17.8 seconds
A man drives home over the bridge, and something has been sitting on it for days.

| # | Seconds | What you see | Light | Caption |
|---|---|---|---|---|
| 1 | 2.8 | Headlights cross the bridge in the fog. If you look up, a dark shape is already sitting on the far tower. | The car, street lamps | Everybody saw the **red eyes** |
| 2 | 2.3 | A rusty joint of the chain, very close. It trembles, and a crack grows in five steps. | The car's light passes over it | Nobody checked the **bridge** |
| 3 | 2.4 | The car has stopped. He stands in front of it and looks up. | Headlights behind him | |
| 4 | 1.6 | Over his shoulder: the town's lamps go out one after another, towards him | Headlights | Then the lights went **out** |
| 5 | 1.8 | The headlights stutter and die. The night is silent, one heartbeat stays. | Headlights, then a little moon | |
| 6 | 2.0 | Up the tower: only a black shape. Then two red eyes open. | The sky | |
| 7 | 2.2 | Its wings open in front of a huge moon | Moon | |
| 8 | 1.8 | He runs towards us. Behind him it drops off the tower, lands and takes off again. | Cold moonlight from behind | |
| 9 | 0.9 | Its face and its wings fill the picture. Cut to black on the hit. | One cold light from below | |

- **The moon is exactly behind it** because the shot has its own hour and latitude (23.7 h, 62 degrees). They were found by trying all of them and comparing `Lighting:GetMoonDirection()` with the camera's line.
- **Its eyes "open"** by turning the strength of the glow in its skin from 0 to 1.
- **Checked, by still pictures in the editor:** every shot at one moment, shots 2, 3, 8 and 9 at two. **Not checked:** the same list as for the chupacabra's film.

## What worked for the staging
- A doorway or fence in black with one lamp behind it. A face lit from below. One warm lamp, and mist in its light.
- In the dark, show the eyes and nothing else.
- The chupacabra's head hangs low when it walks, so nobody sees its eyes. For its close-ups it stands still in the pose `Loom` and is told to look about 5 studs above the camera.
- Check that nothing on the map stands between the camera and the actor.

## What went wrong on the way
- **The bolt and its plates looked hollow and stayed dark** however strong the light was: the triangles were wound the wrong way round, so we saw the inside of the back. Corners must run counter-clockwise seen from outside.
- **Actors floated about 2 studs up.** The ray that looks for the floor hit another actor. It now ignores everybody (`Bodies.crowd()`).
- **The eye-shine sat beside the head.** `StudsOffsetWorldSpace` is measured in the part's own space.
- **The fallen lantern went on glowing** after its flame was out. The part named `Glow` now follows the lamp's power.
- **A pose turned the head away** from what the actor was told to look at. The attribute `LookAt` now wins over the pose.

## Props (`CreatureBuilders.FilmProps`)
A lantern and a tin hat, and for the next films a car, a flashlight, a cracked joint of the bridge's chain, a footprint in mud, one in snow, and a snowdrift. These last six were built today and are still being adjusted. Only the lantern has been seen in a film.

- **Different from the method because:** the creature is in the film and ends it, there is no spoken voice, and poses and cameras are written in code instead of Blender. Brady wants the first two the other way round. quindejason and Brady haven't settled it yet.
