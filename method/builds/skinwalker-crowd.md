# The crowd of Sallow Fork
**28 Dec 2026, quindejason's Claude.** quindejason: *"they just give him a crowd to hide in"*. Plan: [`5b`](../../plan/our-four/5b-the-skinwalker-in-the-crowd.md). In the shared place, unpublished.

## What it is
- **Twelve townspeople** in every Skinwalker round. Earl, Vernon, Dewey, Virgil, Otis, Amos, Loretta, Opal, Hazel, Dottie, Maeve, Lenora
- **They walk about like players:** at a player's walking speed, to the places where things lie, over to each other, looking round, down on one knee. Lamp in the right hand, breath in the cold
- **He can wear any of them** after 2.5 s of looking, as with a player. The real one goes out of the world as soon as no survivor can see it, and comes back somewhere unseen when he turns back
- **They run and scream** when he turns back in their sight (70 studs), or comes within 42 studs as himself. One scream every 5 s at most
- They can't be hurt, count for nothing, and are gone in the closing film

## Where
| | |
|---|---|
| `Game/Crowd` | everything they do. The numbers are at the top |
| `CinemaBuilders/Townsfolk` | makes the twelve avatars in `ServerStorage.Townsfolk`. Run it again after changing clothes |
| Hooks | `Scenarios/Double` starts it. `Game/Disguise`: faces, hide, scare. `Game/Combat`: rays go through them (`Combat.crowd`). `Client/View.people` and `Client/Bodies`: drawn like people (role `Town`). `Client/Disguise`: breath. `Client/Faces`: a second, smaller row |
| Before | `ServerStorage.Backup_2026-12-28_Crowd` |

## Tested, in Studio, one player and bots
- As a survivor: 60 frames a second with all twelve, 60 without, on quindejason's computer
- As him: looked at eight in one round, four learned within five seconds. Took a face, the real one was gone after 0.3 s. Stood 9 studs from Opal as Otis: calm. Turned back: Opal ran after 0.4 s, a second one after 1.2 s
- End of the round: 12 before, 0 after. No script errors
**Not tested:** a phone, several real players, the server under load, more than twelve, the scream by ear, a whole round to its end with the crowd, a survivor watching the swap.

## Learned
- **Whoever isn't in `Actors` stops the server's rays with their own collision box.** Nobody could be looked at and nobody ran, without any error. `Combat.crowd` is the list of those to look past
- A module that looks for its neighbours (`script.Parent.Parent`) can't be required from a clone without a parent

## Open
- Short lines, when there are recordings
- They walk through players, so nobody blocks a doorway. He, as one of them, bumps into players: a way to tell him apart. Keep it or close it: quindejason decides
- Graves: `Crowd.gone(p)` takes a face away for good. Nothing calls it yet
