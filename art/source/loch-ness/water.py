"""The wet sounds of the Loch Ness Monster: drops on planks, water that runs off something, and the groan it has instead of a breath.
Raw material: ElevenLabs sound effects v3 (25 Dec 2026), four versions of each, the best ones used. Prompts, word for word:
  drops: Slow heavy drops of water falling one by one onto old wooden planks, very close, dead quiet night, each drop a deep wet tap, no music, no voice
  rise:  Something huge rises slowly out of a calm lake right beside a wooden pier at night, heavy water running off it, old pier posts creak under its weight, no voice, no breathing, no growl, close and dark
  groan: A long hollow groan from deep under water, like the hull of a sunken ship bending, very low, distant, dark, slow, no voice, no breathing, no music
blender -b --factory-startup -P water.py -- <folder with drops1.wav drops4.wav rise3.wav groan1.wav groan2.wav> <out.wav>"""
import sys, wave
import aud, numpy as np
folder, out = sys.argv[sys.argv.index('--') + 1:]
R = 44100


def load(name):
    s = aud.Sound(folder + '/' + name + '.wav').resample(R, 2)
    return s.data().mean(axis=1)


def loudest(m, a, b):  # the moment of the hit between a and b, in seconds
    w = np.abs(m[int(a * R):int(b * R)])
    return a + w.argmax() / R


def cut(m, a, b, top, soft=(.004, .25)):
    w = m[int(a * R):int(b * R)].copy()
    n0, n1 = int(soft[0] * R), int(soft[1] * R)
    w[:n0] *= np.linspace(0, 1, n0)
    w[-n1:] *= np.linspace(1, 0, n1) ** 1.5
    return w * top / np.abs(w).max()


total = np.zeros(R * 41)
def put(at, w):
    i = int(at * R)
    total[i:i + len(w)] += w
    print('%5.2f  %.2f s' % (at, len(w) / R))


one, four = load('drops1'), load('drops4')
for at, m, a, b in ((0, one, 9.5, 10), (2, one, 12.5, 13), (4, one, 6, 6.5), (6, four, 3, 3.5)):
    hit = loudest(m, a, b)
    put(at, cut(m, hit - .05, hit + 1.1, .85))
put(8, cut(load('rise3'), 10.6, 14.2, .6, (.3, .9)))
put(13, cut(load('groan1'), 1, 13, .8, (.6, 2)))
put(27, cut(load('groan2'), 1, 13, .8, (.6, 2)))
with wave.open(out, 'wb') as f:
    f.setnchannels(1), f.setsampwidth(2), f.setframerate(R)
    f.writeframes((np.clip(total, -1, 1) * 32767).astype('<i2').tobytes())
