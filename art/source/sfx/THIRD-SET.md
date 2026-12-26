# Sounds, third set (26 Dec 2026): El Silbón's sack and the Skinwalker

All lines are in `Shared/Audio.luau`. **Brady listened to all 19 on 26 Dec: they are good, nothing to redo** (passed on by the coordinator).

**The mission has no mirrors any more.** `MirrorHang`, `MirrorSet`, `MirrorFall` and `MirrorTurn` are unused and stay in the file. `SheetPull` (film), `ArcLamp` and `FairOrgan` are still used.

## The sack
| Name | What | Where |
|---|---|---|
| `SackLift` (3) | Dry bones knock at once (0.02 s), then the cloth swings away. 0.56 s | instead of `Bones` in `On.Swing`, range 90, speed 1. The louder the fuller, as now |
| `SackHit` (3) | Dull cloth thud, bones knock inside. 0.68 s | when the blow lands on somebody |
| `SackDrag` (2) | Somebody pulled over earth into rough cloth. 1.15 s | in the kill at about 1.2 s, instead of the two `BodyFall` |
| `SackShut` (2) | One pull, the bones settle. 0.72 s | in the kill at 1.94 s, instead of the second `SackOpen` |

## The Skinwalker
**Its mark: knuckles crack one after another, then it breathes in.** Its scream is breathed in too. No crying (Wendigo), no fast throat clicks (Chupacabra).

| Name | What | Where |
|---|---|---|
| `DoubleIdle` (4), `DoubleRoar` (3), `DoubleAttack` (3) | Loudest moment of the attack at 0.60 s, where the blow lands | **delete the stand-in line at the end of `Shared/Audio` on branch `double`**, or it overwrites these |
| `DoubleFold` (2) | 1.6 s of joints, faster and faster | instead of the `BoneSnap` list in `Disguise.folds`, range 60 |
| `DoubleUnfold` (2) | Half a second of joints | when it turns back. `DoubleRoar` after 0.5 s stays |
| `DoubleTell` (4) | One dry knuckle, 0.07 s | in disguise, every 7 to 10 s, range 18, speed 0.95 to 1.05 |
| `DoubleKill` (1) | 3.1 s: a hand on the shoulder, the mouth opens (0.5), it folds (1.3 to 1.85), the hair falls away (1.9), one knuckle as it walks off (2.6) | instead of the three `BoneSnap` and `BreathIn`. The two `BodyFall` stay |
| `StepDouble` (6) | Bare hands and feet | `Client/Steps`, instead of `StepSilbon` |
| `SheetPull` (3), *unused:* `MirrorHang` (3) | The sheet comes off, the mirror goes into its stand | instead of `Rustle`, `Clank` |
| *Unused:* `MirrorTurn` (loop) | Wood and dry iron | only while somebody turns it |
| *Unused:* `MirrorSet` (2) | A click and a thin ring of glass | the light falls right |
| *Unused:* `MirrorFall` (2) | Slams down, the glass rings and stays whole | it pulls a mirror out, range 260 |
| `ArcLamp` (1) | Switch, sparks, a hum that grows, 5 s | the lamp on the wheel comes on |
| `FairOrgan` (loop) | An organ out of tune | from the fair, quiet, only near it |

Cranking: `Ratchet` is there already.

## Test without a picture
A sound-text model compared all eight monsters. All 15 Skinwalker sounds sat nearest their own. Only one of the Wendigo's ten sat nearer to the Skinwalker, so the two are the pair to listen to. A caution: sounds made from the same parts are alike by nature, so this says "different from the others", not "good".

## How it was made
18 prompts, 1,072 credits, in layers as in `SECOND-PASS.md`. The peaks of the cracks are rounded off, so they don't hit the limiter. Levels follow `method/sound-levels.md`.

## Open
Three new lines for the players' voices (Glass, Hand, Twins) are not recorded. The six voices came from one long take each, so the same person can't simply be called back.
