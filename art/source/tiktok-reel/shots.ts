// One row per shot. t = when it starts in the reel, src/at = file and second it starts from, rate = speed, zoom = [from, to], y = shift in px, lift = brightness, white = when it fades to white
export type Shot = {t: number; src?: string; at?: number; rate?: number; zoom?: [number, number]; y?: number; lift?: number; white?: [number, number]; black?: boolean};
export const END = 33.6, BLACK = 30.35, LOOP = 32.6;
export const HITS: [number, number][] = [[1.2, 1], [12, 1], [17.6, .35], [19.6, .5], [22.9, .45], [28.8, 1], [29.45, .5]];      // screen shake: when, how strong
const n = (i: string) => `new/shot${i}.mp4`;
export const SHOTS: Shot[] = [
  {t: 0, src: n('01'), at: 1, lift: 1.12},
  {t: 1.2, src: n('02'), at: 1.4, zoom: [1.22, 1.08], y: 30},
  {t: 3.6, src: n('03'), at: 1},
  {t: 7.2, src: n('04'), at: 1, zoom: [1.16, 1.24], lift: 1.1},                                                   // spin and lock (5.80 in the file = 12.0)
  {t: 12.3, src: n('04'), at: 6.73, zoom: [1, 1.03], y: -110},                                                   // the light and the name, the dark second between is cut
  {t: 14.4, src: n('05'), at: 2.6, lift: 1.08},
  {t: 16.8, src: n('06'), at: 1},
  {t: 19.05, src: n('07'), at: 1},
  {t: 19.6, src: n('07'), at: 1.67, zoom: [1.05, 1.08]},                                                          // 0.1 s of empty yard cut out
  {t: 20.9, src: n('08'), at: 1, white: [23.45, 23.95]},
  {t: 24, src: n('09'), at: 2.6, rate: 1.115, zoom: [1.05, 1.1]},
  {t: 26.1527, src: n('10'), at: 1, rate: 1.115, zoom: [1.1, 1.16]},
  {t: 28.8, src: n('10'), at: 3.95, rate: 1.2, zoom: [1.05, 1.08]},
  {t: 29.4, src: n('10'), at: 4.7, rate: .22, zoom: [1.08, 1.42]},                                                // hangs in front of the face while he says "So..."
  {t: BLACK, black: true},
  {t: LOOP, src: n('01'), at: 0, lift: 1.12},                                                                    // its last frame is the one before the first
];
