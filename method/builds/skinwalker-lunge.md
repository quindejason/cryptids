# The Skinwalker: Lunge, attack out of the disguise, empty skin, pose in the roll
**28 Dec 2026, quindejason's Claude.** quindejason: *"in the roll before he is animated have him do a little pose, and yea u can do the lunge, but also i want it so when he is disgused as another player or npc he can attack from the disguise but he reveals himself and when he does i want a cool animation of him jumping out the skin of the player/npc ... i was to see the empty skin carcass on the ground and its like looks like loose skin"*

**State: in the shared place since 28 Dec, 05:20 ET, not published. The empty skin is missing there:** its model has to be uploaded and Studio refuses the file until quindejason shares it with the Assistant. Until then he tears out and leaps, and nothing stays on the ground.

| | |
|---|---|
| **Lunge** (second ability, R) | down for 0.35 s, 17 studs in 0.5 s, hurts whoever it touches. A miss: slow for 3 s. Wait 30 s. Never within 8 s of the disguise (`Config.Apart`) |
| **Attack in disguise** | the borrowed body shakes for 0.5 s (that is the warning), tears open, he leaps 11 studs out of it. He is himself afterwards, with the full wait for the next face. Replaces "it can't hit anybody in disguise" |
| **Empty skin** | stays where he stood, 80 s, four at most. Colours, hair and hat of whoever it was, holes for eyes and mouth |
| **Roll** | pose `Wait`: squatting, long arms down, head on its side. Rises into `Loom` when he is revealed |

## How the skin is made
`skin.py OUT sim` (a hollow survivor as cloth in Blender, shoes held to the ground, thrown over backwards), `skin_bones.py OUT 54` (40 bones that follow the cloth, mean gap 0.04 studs, 14,407 triangles with the inside), `skin_look.py OUT NAME frames` for pictures. Numbers for the game: `Cinema/EmptySkin`. No textures: folds are vertex colours, so one skin fits everybody.
**Learned:** flattened copies of the real avatar parts look like flat dolls, and layered clothes puff up again.

## Still to do: the empty skin
1. Upload `EmptySkin.glb` (made by `skin_bones.py`) for the group, run `CinemaBuilders/EmptySkin` on it: it makes `ReplicatedStorage.EmptySkin`
2. Put `Cinema/EmptySkin` (how it falls) and `CinemaBuilders/EmptySkin` in from `scripts/`. `Client/Pounce` leaves the skin out as long as either is missing
3. Look at it with a player's and a townsperson's colours, on a slope, four at once

## How it hangs together
The Lunge is `Combat.Second.Double` in the shared slot (`method/shared-rules.md`). The attack out of the disguise: `Combat.attack` asks `Combat.burst` while he wears somebody. Both leaps: `Shared/Spring`, a player's on their own screen, a bot's on the server.

## Tried in Studio
- **Lunge**, me with the real key: down 0.35 s, from 13 studs to 3.8, she was hurt, 30 s wait. A bot as him lunged twice in one round
- **Attack in disguise**, me with the real button: 0.5 s warning, the mask is gone, from 8.6 studs to 4.1, she was hurt before and was caught
- **Roll:** he squats in the pose and rises into `Loom`. He stood in his plain stance at first: the roll takes `Hull` away and `Client/Bodies` then waited 5 s for a body it took for unfinished. It leaves `Hull` out of its count now (Loch Ness too)
- **Film:** ran through once in a real round, captions only, straight on into the hunt
- **Not tried:** the empty skin, a miss, taking the lunge back, a flare during the 0.5 s, a bot attacking in disguise, both seen from outside, phone, gamepad, real players, sound by ear
- **Known:** a real player's clothes may not be read by the game unless we own them, so their empty skin gets the right skin, hair and hat, and a guessed colour for clothes. Roblox prints "not allowed to be forked" once or more for that, harmless
