# The Skinwalker: Lunge, attack out of the disguise, empty skin, pose in the roll
**28 Dec 2026, quindejason's Claude.** quindejason: *"in the roll before he is animated have him do a little pose, and yea u can do the lunge, but also i want it so when he is disgused as another player or npc he can attack from the disguise but he reveals himself and when he does i want a cool animation of him jumping out the skin of the player/npc ... i was to see the empty skin carcass on the ground and its like looks like loose skin"*

**State: written, compiled, looked at in Blender. NOT run in Studio.** Branch `skinwalker-lunge`, not on `main`, because it touches scripts every monster uses.

| | |
|---|---|
| **Lunge** (second ability, F) | down for 0.35 s, 17 studs in 0.5 s, hurts whoever it touches. A miss: slow for 3 s. Wait 30 s. Never within 6 s of the disguise |
| **Attack in disguise** | the borrowed body shakes for 0.5 s (that is the warning), tears open, he leaps 11 studs out of it. He is himself afterwards, with the full wait for the next face. Replaces "it can't hit anybody in disguise" |
| **Empty skin** | stays where he stood, 80 s, four at most. Colours, hair and hat of whoever it was, holes for eyes and mouth |
| **Roll** | pose `Wait`: squatting, long arms down, head on its side. Rises into `Loom` when he is revealed |

## How the skin is made
`skin.py OUT sim` (a hollow survivor as cloth in Blender, shoes held to the ground, thrown over backwards), `skin_bones.py OUT 54` (40 bones that follow the cloth, mean gap 0.04 studs, 14,407 triangles with the inside), `skin_look.py OUT NAME frames` for pictures. Numbers for the game: `Cinema/EmptySkin`. No textures: folds are vertex colours, so one skin fits everybody.
**Learned:** flattened copies of the real avatar parts look like flat dolls, and layered clothes puff up again.

## To put it into the place
1. Upload `EmptySkin.glb`, run `CinemaBuilders/EmptySkin` on it. Set `Top`, `Bottom`, `Shoes` on the twelve in `ServerStorage.Townsfolk` (or run `Townsfolk` again)
2. `ReplicatedStorage.Inputs.Cryptid`: a new InputAction `Second` with bindings `Keyboard` (F), `Gamepad` (ButtonL1), `Touch`. **Without it `Client/Controls` and `Client/Hud` wait forever**
3. The scripts of this branch, line by line: the place has older versions of `Combat`, `Round`, `Hud`, `Effects`, `Config`, `Bots` than `main`

## The slot for second abilities, for every monster
`Combat.seconds.<Id> = function(c)`, `Config.Cryptids.<Id>.Second = { Name, Icon, .. }`, ready when `SecondReadyAt` on the body has passed. The button and the key are there for whoever has `Second`. For Bigfoot: `Combat.seconds.Bigfoot = Scent.use`.
