# Lamps stay dark after the camera jumps

**Measured in Studio, 26 Dec 2026** (film of the screen at 30 frames a second, brightness of every frame):

| What happened | Until the lamps were on |
|---|---|
| A new lamp is switched on, camera already there | at once (0.1 s) |
| Camera jumps 20, 45, 80, 120 or 180 studs, lamp was on all along | at once |
| Cut of 235 studs in El Silbon's film | 0.35 s |
| Camera jumps 300 studs (straight up) | 2.3 s |
| Camera jumps 5000 studs | 2.3 s |

Glowing (Neon) parts are not affected, so it looks as if the bulbs burn and the lamps don't work. It hits **every** lamp of the place: film lamps, street lamps, the flashlight. Warming the lamps up beforehand doesn't help, only the camera being there does.

It was the reason why the dance floor of El Silbon's film jumped from black to bright after 2.5 seconds, and it can turn people in a film into black figures.

**So:**
1. The camera goes ahead while the picture is black anyway, at least 2.3 seconds before anything has to be seen. The end of the roll sends it to the film (`Film.ahead`), the title after the film sends it to the player.
2. A film opens in the dark: place and year are heard first, the picture comes up from 2.1 to 3.4 seconds.
3. Cuts inside a film stay within 180 studs, or have 2.3 seconds of black.
4. A hall or stage that needs light at once stands close to where the camera was before (the roll's hall hangs right under the lobby).

## A flashlight is weak right in front of itself
Seen 26 Dec 2026: with the torch on him, Bigfoot was well lit at 16 studs and a black wall at 9, so nobody could see his arms go up. Shadows had nothing to do with it (the same with `Shadows = false`), and a brighter or wider `SpotLight` hardly helped. A small `PointLight` (range 16, brightness 1.3 times the map's torch) a few studs ahead of the eye does it. `Client/Night`, `shine`: only while a monster is in the beam and closer than 20 studs. Place it away from the lamp in your own hand, or that turns pale.
