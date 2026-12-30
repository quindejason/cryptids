"""python tools/flare_test.py PATH/TO/luau [rows.json] : the real Client/FlareThrow without Studio, in a second. Prints ok or WRONG for each scene.
rows.json gets the first throw picture by picture, for art/source/survivor/flare_view.py. It knows nothing of the look, of real maps or of a real connection."""
import os, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__)); read = lambda p: open(os.path.join(here, p), encoding='utf-8').read()
code = read('playact/math.luau') + '\n' + read('flare_test_body.luau').replace('--SOURCE--', read('../scripts/ReplicatedStorage/Client/FlareThrow.luau'))
with tempfile.TemporaryDirectory() as d:
    p = os.path.join(d, 'flare.luau'); open(p, 'w', encoding='utf-8').write(code)
    r = subprocess.run([sys.argv[1], p], capture_output=True, text=True, timeout=60)
wrong = r.returncode != 0
for line in (r.stdout + r.stderr).splitlines():
    if line.startswith('ROWS '):
        if len(sys.argv) > 2: open(sys.argv[2], 'w').write(line[5:])
    else: print(line); wrong |= line.startswith('WRONG')
sys.exit(wrong)
