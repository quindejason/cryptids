# The ivory HUD (every monster, every survivor)

From Brady's design note, 26 Dec 2026 ([el-silbon-design.md](el-silbon-design.md)). In the shared place since version 395. One rule: **the world stays visible, and there is one instruction at a time.**

| Piece | Where | What to use |
|---|---|---|
| Words | `Client/View` | `View.say` (serif), `View.tag` (bold serif label). Both have a soft dark edge that fades with the text. `View.text` and `View.small` stay for the lobby, papers and films |
| A key | `Client/View` | `View.key`: a thin bone outline on dark, shows the real key, "Tap" on a phone |
| One line for the moment | `Client/Cues` | At 79 % of the height, 63 % while he counts (his hands are down there). The hint for an ability goes away after four uses. A prompt from the world always wins (`Cues.busy`) |
| A title | `Cues.title(text)` | Widely spaced, 1.5 s, upper quarter. "THE HUNT BEGINS" for survivors, "IT IS AWAKE" for the monster |
| A noise | `Cues.heard(position, words, range)`, `Cues.sound(name, position, range)` | A sign that **stays where the noise was**, 3.6 s, distance in steps of 5 m, four at most. Only sounds survivors make (table `Known`), and only inside the range he could hear them |

**Phones:** `View.group(..., least)` sets the smallest scale, or text is unreadable at 390 pixels of height. To try the thumb buttons in Studio: `game.Players.LocalPlayer:SetAttribute("AsTouch", true)`. While somebody is chained, only the flare and the big button stay.

**Touch** (Brady, 29 Dec 2026: "easy to click things ... rather than everything needing its own button"). Mouse, keyboard and gamepad stay as they are.
- **Run** is a toggle, amber with "Running" while it is on (`Client/Controls`). Being out of breath doesn't switch it off.
- **Touch the thing itself** (`Client/Taps`): survivors tap the hiding place, task, chest, item or pull-down that has the light edge, 34 pixels beside it still counts, and what has to be held holds itself. **The monster's tap anywhere is a blow.** On something it can use, the tap uses it, but never while somebody stands in reach in front of it. No tap attack in a borrowed skin (it would give it away), none from the thumb that just let go of the stick.
- A tap is under 0.32 s and under 16 pixels, on no button. In a skill check any tap is the press (`Client/Beat`).
- **An ability is canceled with its own button**, which is amber and says "Cancel" while that is possible. Two taps within 0.45 s are one. No text in the middle for it.
- **Only a touch that BEGINS on a button counts** (Brady, 30 Dec 2026: "when moving your finger to look around or walk that the buttons don't light up as ur finger crosses them"). Roblox tells every button a finger slides over: `MouseEnter`, `AutoButtonColor`, and `InputBegan` with another state than Begin. All of it is caught in one place, `Client/View`. So never `button.MouseEnter:Connect`, but `View.over(button):Connect` (or `View.sign(button, name)` in a list of signals); in `InputBegan` of a button ask `View.began(input)` first; to switch the lighting up later `View.auto(button, on)`, not `AutoButtonColor`.
- **A finger may mean the thing beside it** (30 Dec 2026): the prompt belongs to the nearest thing only, so `Client/Taps` looks through all prompts in reach for the one under the finger. Too far away, but in sight: "Step closer to use it". In the lobby a tap on a chair sits down on that chair (`Taps.hall`, set by `Client/Hall`).
- **The lobby on a phone since 30 Dec 2026, 17:38 ET** (Brady): odds menu and hunt button smaller, the right side stays ONE column ("keep the right side icons stacked one by one"). The round's buttons keep their size ("I didn't want the gameplay ui shrunk").
- **In a round every phone button looks the same:** dark, see-through, a thin ivory edge, ivory words, also the one that pops up at the bottom (Brady, 30 Dec 2026, 16:05 ET: "in a game keep it in the same style as the rest of the mobile buttons"). Paper is for the lobby only: there the pop-up is a torn slip with a red stamp "Tap" (`View.slip`, used by `Client/Hall`) and the hunt's button is red. The lobby's menus keep `View.plate`.
- What would only name a button ("Throw the chain") doesn't stand in the middle on a phone: that button's ring pulses (`View.hint`).
- **A skill check is small and lies at the bottom edge,** so that you see who comes (Brady, 29 Dec 2026, 16:01 ET: "the skill checks take up too much screen rn reduce their size pls"). The circle is 88 pixels on a phone of 375 to 440 (it was 150), 106 on a tablet, about an eighth of the height on a computer. `SMALL` and `dialScale` in `Client/Beat`; the words shrink less than the circle.
- **The zones of a skill check are solid and lie in each other** (Brady, 29 Dec 2026, 16:18 ET: "one fat ring or highlighted area, make the fine area kinda transparent yellow, the good area green, and the perfect area light blue"). Yellow 255 218 48, 18 % clear; green 52 186 76; blue 128 218 255. **In the closing ring yellow is the largest, green second, blue quite small** (`Config.Tasks.Ring`; 17:46 ET, approved: "for the closing circle skill check it's good now just slow it down slightly and shrink the area slightly, making yellow the largest area, green the second largest, and blue quite small in the middle"). The other two: **five equally wide bands**, on the bouncing mark with a narrower blue (17:17 ET: "it seems like the bars aren't proportioned well, also shrink the entire zone a bit"): perfect, good and fine reach 1 to 3 to 5, and what is drawn is what counts. In the tube a band is only 2 or 3 points high, so each gets whole points (`pop`), or one comes out thicker than the next. What moves is a thin white line, half as thick as at first (17:31 ET: "make the white line for them thinner"), with a dark edge, but the closing ring has no edge while it lies on the zones: there it looked like a black gap. The word after a press has the color of its zone, red is only a miss. All at the top of `Client/Beat`.
- **The pop-up button is two thirds of that since 30 Dec 2026** (Brady: "Make the button pop ups smaller"): 55 pixels high on a phone, as wide as its words, in the lobby 38. The thing itself can be tapped, so it may be small. The next point is the older rule.
- **Big enough for a panic** (players, 29 Dec 2026: "when you're trying to hide like it was really small"): on a phone the prompt is a button with a border, 84 pixels high at the least; the main round buttons are 80, none is under 54 (`LEAST` in `Client/View`).
- **The view stays calm while walking** (a player got sick as the Yeti, 29 Dec 2026): never more than `STEADY` in `Cinema/Hands`, and nothing at all with Reduced Motion or with "Screen shake" off. Weight goes into hands, sound and the body.
- **Two round buttons never overlap:** all sizes and places are in one table, `View.Spot`; `tools/thumbs.py` works them out for every phone.

**During a kill** every hint, sign and the dot are hidden.

**A label that wraps** gets its height from `TextService:GetTextBoundsAsync`. `AutomaticSize` cut off the second line of the objective (26 Dec).

**Looking at it:** Studio's screenshot tool leaves out every BillboardGui with `AlwaysOnTop`, so markers over doors and exits are missing in its pictures although players see them. Photograph the real window for those.

Untested: a real phone, a gamepad.

## How small on a phone (29 Dec 2026)
- `View.group(parent, anchor, position, size, least, thumb)`: `thumb` is the smallest scale on a phone or tablet. On every phone the screen is so low that this number is the size people see.
- Nothing to read under about 11 points, nothing to tap under 43. Look at it on an iPhone 7 (667 x 375, `iphone_7` in the device simulator): what fits there fits everywhere.
- The wheel of call-outs is taller on a phone (`Client/Calls`, `start`): eight buttons of 54 on a ring of 265 x 196 just fit into 375 points.
- `tools/thumbs.py` checks the round buttons only. Groups have to be looked at.

## How large on a computer (29 Dec 2026)
- `View.grow(wide, high, tall)` is the only place that turns a screen into a size. Never write the lines / 720 again: at 1080p that is 1.5 times, and players said it covers the whole screen.
- What a script outside Studio's own requires is a separate copy of the module. To switch something during a test, use an attribute of the player.
