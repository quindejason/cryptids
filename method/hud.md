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

**During a kill** every hint, sign and the dot are hidden.

**A label that wraps** gets its height from `TextService:GetTextBoundsAsync`. `AutomaticSize` cut off the second line of the objective (26 Dec).

**Looking at it:** Studio's screenshot tool leaves out every BillboardGui with `AlwaysOnTop`, so markers over doors and exits are missing in its pictures although players see them. Photograph the real window for those.

Untested: a real phone, a gamepad.
