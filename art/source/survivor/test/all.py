"""all.py [body ...] : every scene, up to six runs side by side, about 20 seconds. Bodies: normal slim small wide. Without one: normal.
   all.py normal gears stairs : only these scenes."""
import sys, os, subprocess
here = os.path.dirname(os.path.abspath(__file__)); KINDS = ('normal', 'slim', 'small', 'wide'); a = sys.argv[1:]
bodies = [x for x in a if x in KINDS] or ['normal']; only = [x for x in a if x not in KINDS]
SETS = [[x] for x in only] or [s.split() for s in ('gears corners strafe', 'turning taps creep hurt', 'lamp carry tired', 'throw work1', 'work2 hide slope', 'stairs drop slow medium fast')]
for b in bodies:
    env = dict(os.environ, BODY='' if b == 'normal' else b); left = list(SETS)
    while left:
        now, left = left[:6], left[6:]
        runs = [subprocess.Popen([sys.executable, os.path.join(here, 'sim.py'), *s], env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True) for s in now]
        for r in runs:
            for line in r.communicate(timeout=100)[0].splitlines():
                if '   0  worst' not in line and not line.strip().endswith(' s'): print(b if line.startswith('==') else '', line[:200])
