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
