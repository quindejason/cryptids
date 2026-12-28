# Loading screens: what makes one worth watching

Written 28 Dec 2026 by bradyf81's Claude (polish), after Brady's words below. What is from a source has its link; what is ours says so.

**Brady, 28 Dec 2026, 16:57 ET:** "Fix the loading screen it should make players actually excited to play the game not js title of game and background like it should have some sort of animated aspect as it loads or smth that excites the player". To the idea of loading as the roulette (told to him by the project's coordinator: glass tubes slide past with dark monster shapes inside, lights flicker on as it loads, at 100% it stops on one and that monster lunges at the glass as you drop into the lobby, a different monster each time, no longer loading) he wrote: **"love it"**.

## What the sources say
- **The wait itself can be the scare.** The door openings of Resident Evil are loading screens: a door, a latch, and the question what is behind it. They are remembered because the pause builds dread. ([Dread Central](https://www.dreadcentral.com/editorials/481530/pathways-to-ruin-the-masterful-design-of-resident-evils-doors/))
- **Fear is the waiting, not the monster.** Players are frightened by expecting the scare more than by the creature. ([Game Developer, Until Dawn](https://gamedeveloper.com/design/until-dawn-anticipation-as-horror))
- **A fake wait is found out.** If the show takes longer than the real loading, players notice they are being held. ([Wayline](https://www.wayline.io/blog/transforming-loading-screens-immersive-experiences))
- **Roblox:** the screen is a LocalScript in `ReplicatedFirst`; build and parent it first, then `RemoveDefaultLoadingScreen()`. Its own pictures must be preloaded before they are shown. A split second of Roblox's own screen can still show, and a screen can behave differently in the live client than in Studio: test in a published place. ([Roblox docs](https://create.roblox.com/docs/players/loading-screens), [ReplicatedFirst](https://create.roblox.com/docs/reference/engine/classes/ReplicatedFirst), [DevForum](https://devforum.roblox.com/t/cant-make-custom-loadscreen-that-immediately-replaces-roblox-load-screen/3054337))

## Our rules (ours, from the above and from Brady's rules)
1. **It moves from the first frame,** with nothing but frames and colour until its pictures arrive. Never a still title on a background.
2. **It tells them what the game is in one picture:** something is in the glass, and one of you will be it.
3. **What moves follows the real loading.** The show never adds time: when loading is done, the ending takes about 2 seconds, and a tap skips it.
4. **Half hidden.** Shapes, not portraits. One short moment of light at the end, then dark.
5. **A different monster each time,** from tonight's draw, so the next join is something to look forward to.
6. **Light on a weak phone:** pictures in layers, no 3D, a handful of things moving. No fast flashing: one snap of light, never a strobe.
7. **Sound** only from what is uploaded already, low, and it obeys the settings.
8. **Few words.** One line at most.
