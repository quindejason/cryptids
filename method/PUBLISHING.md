# Publishing: the list for every version

For whoever publishes. A publish needs the owner's clear yes for that release (`CLAUDE.md`).

## Before
1. Rounds from both sides, small and full lobby, phone size, test switches off. Write down what was not tested.
2. A backup in the place, and the version number in `STATE.md`.

3. **The owner can click it alone** (Brady, 27 Dec 2026: "make it so i can click publish myself Incase u run out of usage"). Every tested state is saved with a name that starts with "Good to publish".
   Newest entry in Window > Version History starts with that = safe. Anything newer without it = somebody was in the middle of a change: restore the newest "Good to publish" one (Creator Dashboard >
   the game > Configurations > Places > the place > Version History > Restore, with Studio closed), open the place, publish. Restoring alone publishes nothing.

## How a Claude publishes it (done once, 29 Dec 2026)
There is no tool and no permission for it over the cloud, so it is clicked in Studio's window with computer use. **The owner has to be at the computer and press Allow twice:** once for Studio, once for the whole screen.
1. Stop every other playtest, a running one grabs the pointer. The tested version is saved and nothing was changed after it.
2. Ask for access to Studio by the full path of its exe in the `Versions` folder, then for the whole screen, and go to the screen with the game's window.
3. File > **Publish to Roblox**. Never Publish As. Give the screen back at once.
4. Ask Roblox: `GET /assets/v1/assets/<place>/versions?maxPageSize=4`. The newest tested version must say `published: true`.

## After every new monster or real content: tell the players
Brady, 30 Dec 2026, 12:04 ET: "I wanna give them a notification whenever we update with a new monster or content". Not for small fixes.
1. Only once the version is live and was looked at.
2. Creator Hub > Engagement > Events & Updates > Create Event or Update > the link to the old updates page > text of at most 60 characters > Preview > Send. It goes to everybody who has notifications on, and only one goes out every 3 days.
3. Brady says yes to the wording first. The bot hunt is meant to be the first one.

## After, the same day: the text on the game's page
**Brady, 27 Dec 2026, about the description: "Yes keep updating it as we update the game".** Part of every publish, not an extra.
1. Open a new server and see that the new version really runs.
2. Compare the description with what is **live now**, not with what is in the Studio place:
   - the list of monsters (a new one goes in, one that was switched off comes out);
   - the number of players;
   - anything new that a player notices, in one short line. Fixes and balance stay out.
3. **Never mention something that isn't live.** "New monsters are coming" is fine, a name or a date is not.
4. Change only those lines and keep the rest, under 1,000 characters.
5. Creator Dashboard > the game > Game details > Description > Save. Load the page again and read it: if Roblox filtered a word, change only that word and tell Brady.
6. Put the new text below, with the date, and add a line to `CHANGELOG.md`.
7. **Home pictures:** Roblox picks from the active set by itself. Add a picture only for something big, and leave at least 7 days between changes. Name, price and age questionnaire are not part of this step.

## The text that is on the page (30 Dec 2026, 13:18 ET)
Put there by Claude together with the gameplay video, after Brady: *"If u think a new description helps make it and put it on the page with the video"* and *"Video looks good!"*. Read back on the public page: nothing filtered. Why a new one: only about 1 in 5 of the people who clicked the ad pressed Play.
**Title, icon and pictures are Brady's: leave them alone.** The title and icon were changed around 13:16 ET on 30 Dec; the page then read "Who's Hunting You? [HORROR]" (before: "[EL SILBÓN] Who's Hunting You").
Brady, 28 Dec: *"make sure the descirption is up to date and good and makes it clear YOU PLAY AS THE MONSTER"*, and *"it's very important in our advertising it's clear that U CAN BE THE MONSTER"*. So the first line always says that. Short text under the game's name (its own field): "You can be the monster".
> One of you is the monster. It could be YOU. Everyone else has to get out alive.
>
> 🔦 Hide, hold your breath and don't make a sound
> 🔧 Finish the tasks and escape before time runs out
> 🩸 Or get picked as the monster and hunt everyone down
>
> 👁️ WHO'S HUNTING YOU TONIGHT?
> 🦴 EL SILBÓN - if his whistle sounds far away, he's right behind you
> 🔔 KRAMPUS - he knows who's been naughty
> ❄️ WENDIGO - that voice isn't your friend
> 🎭 SKINWALKER - it can look like any of you
> 🌨️ YETI - it hunts inside the blizzard
> 🌲 BIGFOOT - the woods are his
>
> 👥 3 to 8 players. Bring friends, and don't trust them.
> 🎧 Headphones recommended
> 👍 Like and favorite for more monsters!

**The way back** (word for word what was there until 13:18 ET):
> YOU CAN BE THE MONSTER.
>
> If his whistle sounds far away... he's right behind you.
>
> Every round, one monster is chosen and one of YOU becomes it. Everyone else has to hide, finish the tasks and escape before they're caught or the time runs out.
>
> 👁️ WHO'S HUNTING YOU TONIGHT?
> 🦴 EL SILBÓN - the fainter the whistle, the closer he is
> 🔔 KRAMPUS - he knows who's been naughty
> ❄️ WENDIGO - that voice isn't your friend
> 🎭 SKINWALKER - it can look like any of you
> 🌨️ YETI - it hunts inside the blizzard
> 🌲 BIGFOOT - the woods are his
>
> 🔦 Hide, hold your breath and don't make a sound
> 🔧 Finish the tasks and get out alive
> 🩸 Or be the monster and catch them all
>
> 👥 3 to 8 players. Bring friends, and don't trust them.
> 🎧 Headphones recommended
>
> 👍 Like and favorite for more monsters!

**The video:** uploaded 30 Dec, 13:17 ET, asset 120566313557293, "under review, up to 48 hours", slower than usual. It shows once Roblox approves it. 2 of 3 uploads left until 29 Jan 2027; a rejected one counts. Place > Videos on the Creator Dashboard. The browser tool takes at most 10 MB for a file and the page 100 MB: make a two-pass copy under 10 MB, and keep the page's tab open until it says "Video uploaded successfully" (about two minutes).

**Private servers cost 99 Robux a month** since 28 Dec 2026 (Brady). Roblox lets the price change only every 60 days.

**Next change:** read on 30 Dec, 00:30 ET, right after version 753; 759 (about 01:30 ET) changes nothing the page speaks of. Every line fits what is live, and the page has the time limit now ("before they're caught or the time runs out"). Not changed by the Claude who puts the versions together. The game's name read "[EL SILBÓN] Who's Hunting You" then, without "Tonight?"; passed on, not touched. The text is Brady's: leave it alone. Change it when a monster comes or goes, when the number of players changes, or when one of its lines stops being true. Brady likes it short: ask before adding to it.

**30 Dec 2026, publishing by computer use:** after a Studio update two Studio folders exist, and access to "Roblox Studio" is for the new one, not for the window that is open. Ask for the path of the running process instead, and never open "Roblox Studio" by name (it starts a second one with an error). If a click is refused because of "Shellhost", a Windows panel is in front: ask for `shellhost.exe` too. The entry in the menu is called "Publish" (Alt+P); `published: true` came about 30 seconds after the click.
