"""Runs a Luau module without Studio: turns it into Python. Enough of the language for code that calculates (no metatables, no coroutines).
   mod = load(path, G)   G: the globals as a dict. Returns what the module returns."""
import re, math, sys, traceback
TOK = re.compile(r'''(?P<ws>[ \t\r]+)|(?P<nl>\n)|(?P<lc>--\[(?P<e1>=*)\[.*?\](?P=e1)\])|(?P<c>--[^\n]*)|(?P<ls>\[(?P<e2>=*)\[.*?\](?P=e2)\])
|(?P<num>0[xX][0-9a-fA-F_]+|(?:\d[\d_]*\.?[\d_]*|\.\d[\d_]*)(?:[eE][+-]?\d+)?)|(?P<name>[A-Za-z_]\w*)|(?P<str>"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')
|(?P<op>\.\.\.|\.\.=|//=|\.\.|//|==|~=|<=|>=|\+=|-=|\*=|/=|%=|\^=|->|::|[-+*/%^\#<>=(){}\[\];:,.?|&])''', re.S | re.X)
KW = set('and break do else elseif end false for function if in local nil not or repeat return then true until while'.split())
class Multi(tuple): pass
class Tab(dict):
    __slots__ = ()
    __hash__ = object.__hash__
    def __eq__(a, b): return a is b
    def __ne__(a, b): return a is not b
def ln(x):
    if type(x) is not Tab: return len(x)
    n = len(x)
    if n == 0 or (n in x and n + 1 not in x): return n
    n = 0
    while n + 1 in x: n += 1
    return n
def o1(x): return (x[0] if x else None) if type(x) is Multi else x
def mu(x): return x if type(x) is Multi else (x,)
def adj(vals, n):
    v = list(vals)[:n]
    return v + [None] * (n - len(v))
def idx(o, k):
    if type(o) is Tab: return o.get(k)
    if type(k) is str and type(o) is not str:
        if o is None: raise TypeError(f'index nil with {k!r}')
        return getattr(o, k)
    if type(o) is str: return STR.get(k)
    raise TypeError(f'index {o!r} with {k!r}')
def st(o, k, v):
    if type(o) is Tab:
        if k is None or k != k: raise TypeError('table index is nil or NaN')
        if v is None: o.pop(k, None)
        else: o[k] = v
    else: setattr(o, k, v)
def mc(o, name, *a):
    if type(o) is Tab: return o[name](o, *a)
    if type(o) is str: return STR[name](o, *a)
    if o is None: raise TypeError(f'call method {name} of nil')
    return getattr(o, name)(*a)
def dv(a, b):
    try: return a / b
    except ZeroDivisionError: return math.nan if a == 0 or a != a else math.inf * (1 if a > 0 else -1)
def pw(a, b):
    r = a ** b
    return math.nan if type(r) is complex else r
def cat(a, b): return fmt(a) + fmt(b)
def fmt(v): return ('%.14g' % v) if type(v) in (int, float) else 'nil' if v is None else str(v).lower() if type(v) is bool else str(v)
def rng(a, b, c=1):
    i = a; n = 0
    while (i <= b if c > 0 else i >= b):
        yield i
        n += 1; i = a + n * c
def it(*v):
    f = v[0]
    if type(f) is Tab:
        n = ln(f)
        for i in range(1, n + 1):
            if i in f: yield (i, f[i])
        for k in list(f):
            if not (type(k) in (int, float) and 1 <= k <= n and k == int(k)) and k in f: yield (k, f[k])
    elif callable(f):
        s, c = (list(v) + [None, None])[1:3]
        while True:
            r = mu(f(s, c))
            if not r or r[0] is None: return
            c = r[0]
            yield tuple(r)
    else: yield from f
def tab(*parts, **_):
    t = Tab(); n = 1
    for kind, *a in parts:
        if kind == 0: 
            if a[0] is not None: t[n] = a[0]
            n += 1
        elif kind == 1: st(t, a[0], a[1])
        else:
            for x in a[0]:
                if x is not None: t[n] = x
                n += 1
    return t
def sfmt(f, *a):
    a = list(a); out = []
    for m in re.finditer(r'%%|%[-+ #0]*\d*(?:\.\d+)?[a-zA-Z]|[^%]+', f):
        s = m.group(0)
        if s == '%%': out.append('%')
        elif s[0] == '%': 
            v = a.pop(0); out.append(s % (int(v) if s[-1] in 'dxX' else fmt(v) if s[-1] == 's' else v))
        else: out.append(s)
    return ''.join(out)
STR = Tab(format=sfmt, upper=lambda s: s.upper(), lower=lambda s: s.lower(), rep=lambda s, n: s * int(n), len=len,
          sub=lambda s, i, j=-1: s[(i - 1 if i > 0 else max(len(s) + i, 0)):(j if j >= 0 else len(s) + j + 1)],
          find=lambda s, p, *_: (lambda i: None if i < 0 else Multi((i + 1, i + len(p))))(s.find(p)))
PREC = {'or': (1, 1), 'and': (2, 2), '<': (3, 3), '>': (3, 3), '<=': (3, 3), '>=': (3, 3), '~=': (3, 3), '==': (3, 3), '..': (9, 8), '+': (10, 10), '-': (10, 10), '*': (11, 11), '/': (11, 11), '//': (11, 11), '%': (11, 11), '^': (14, 13)}
class Compiler:
    def __init__(s, src):
        s.t = []; line = 1; p = 0
        while p < len(src):
            m = TOK.match(src, p)
            if not m: raise SyntaxError(f'line {line}: {src[p:p+30]!r}')
            k = m.lastgroup; v = m.group(0)
            k = 'lc' if m.group('lc') else 'ls' if m.group('ls') is not None else k
            if k in ('num', 'name', 'str', 'op', 'ls'):
                if k == 'name' and v in KW: k = 'kw'
                s.t.append((k, v, line))
            line += v.count('\n'); p = m.end()
        s.t.append(('eof', '', line)); s.i = 0; s.u = 0
        s.scopes = []; s.fn = []  # fn: {'own': set, 'non': set}
    def pk(s): return s.t[s.i][1] if s.t[s.i][0] != 'str' else None
    def nx(s): s.i += 1; return s.t[s.i - 1]
    def acc(s, v):
        if s.pk() == v: s.i += 1; return True
        return False
    def exp(s, v):
        if not s.acc(v): raise SyntaxError(f'line {s.t[s.i][2]}: {v!r} expected, got {s.t[s.i][1]!r}')
    def name(s):
        k, v, l = s.nx()
        if k != 'name': raise SyntaxError(f'line {l}: name expected, got {v!r}')
        return v
    def uid(s, n='t'): s.u += 1; return f'{n}_{s.u}'
    def declare(s, n):
        u = s.uid(n); s.scopes[-1][n] = (u, len(s.fn) - 1); return u
    def find(s, n):
        for sc in reversed(s.scopes):
            if n in sc: return sc[n]
    def typ(s):  # skip a type annotation
        d = 0
        while True:
            v = s.pk()
            if v in ('(', '{', '<', '['): d += 1; s.i += 1; continue
            if v in (')', '}', '>', ']'):
                if d == 0: return
                d -= 1; s.i += 1
            elif d == 0 and v in ('=', ',', 'in', ';'): return
            else: s.i += 1
            if d == 0 and s.pk() not in ('.', '|', '&', '?', '->', '<') and s.t[s.i - 1][1] not in ('.', '|', '&', '->'): return
    # ---- expressions: (code, is it a call or ... that can give several values)
    def e1(s, lim=0):
        c, m = s.ex(lim)
        return f'o1({c})' if m == 1 else '(va[0] if va else None)' if m == 2 else c
    def T(s, c):
        if re.fullmatch(r'\w+', c): return f'({c} is not None and {c} is not False)'
        v = s.uid(); return f'(({v}:={c}) is not None and {v} is not False)'
    def ex(s, lim=0):
        k, v, l = s.t[s.i]
        if v in ('not', '-', '#') and k != 'str':
            s.i += 1; a = s.e1(12)
            c, m = (f'(not {s.T(a)})' if v == 'not' else f'(-{a})' if v == '-' else f'ln({a})'), 0
        else: c, m = s.simple()
        while True:
            op = s.pk()
            if op not in PREC or PREC[op][0] <= lim: return c, m
            s.i += 1
            if m: c = f'o1({c})' if m == 1 else '(va[0] if va else None)'
            b = s.e1(PREC[op][1]); m = 0
            if op in ('and', 'or'):
                t = s.uid(); cond = f'(({t}:={c}) is not None and {t} is not False)'
                c = f'({b} if {cond} else {t})' if op == 'and' else f'({t} if {cond} else {b})'
            elif op == '..': c = f'cat({c},{b})'
            elif op == '/': c = f'dv({c},{b})'
            elif op == '^': c = f'pw({c},{b})'
            else: c = f'({c}{"!=" if op == "~=" else op}{b})'
    def args(s):
        if s.t[s.i][0] in ('str', 'ls'): return s.simple()[0]
        if s.pk() == '{': return s.table()
        s.exp('('); out = s.elist(')'); s.exp(')'); return out
    def elist(s, end=None):
        out = []
        if end and s.pk() == end: return ''
        while True:
            c, m = s.ex()
            more = s.pk() == ','
            out.append((f'*mu({c})' if m == 1 else '*va') if m and not more else f'o1({c})' if m == 1 else '(va[0] if va else None)' if m else c)
            if not s.acc(','): return ','.join(out)
    def table(s):
        s.exp('{'); out = []
        while s.pk() != '}':
            if s.acc('['): k = s.e1(); s.exp(']'); s.exp('='); out.append(f'(1,{k},{s.e1()})')
            elif s.t[s.i][0] == 'name' and s.t[s.i + 1][1] == '=': k = s.name(); s.i += 1; out.append(f'(1,{k!r},{s.e1()})')
            else:
                c, m = s.ex(); last = s.pk() == '}'
                out.append(f'(2,mu({c}))' if m == 1 and last else '(2,va)' if m == 2 and last else f'(0,o1({c}))' if m == 1 else '(0,(va[0] if va else None))' if m else f'(0,{c})')
            if not (s.acc(',') or s.acc(';')): break
        s.exp('}'); return f'tab({",".join(out)})'
    def simple(s):
        k, v, l = s.nx()
        if k == 'num': return (str(int(v.replace('_', ''), 16)) if v[:2] in ('0x', '0X') else v.replace('_', '')), 0
        if k == 'str': return repr(eval(v)), 0
        if k == 'ls': return repr(re.sub(r'^\[=*\[\n?|\]=*\]$', '', v)), 0
        if v in ('nil', 'true', 'false'): return {'nil': 'None', 'true': 'True', 'false': 'False'}[v], 0
        if v == '...': return 'va', 2
        if v == '{': s.i -= 1; return s.table(), 0
        if v == 'function': return s.func(None, l), 0
        if v == 'if':
            a = s.e1(); s.exp('then'); b = s.e1()
            if s.pk() == 'elseif': s.t[s.i] = ('kw', 'if', l); c = s.e1()
            else: s.exp('else'); c = s.e1()
            return f'({b} if {s.T(a)} else {c})', 0
        if v == '(': c = s.e1(); s.exp(')'); c, m = f'({c})', 0
        elif k == 'name':
            f = s.find(v)
            c, m = (f[0] if f else f'G[{v!r}]'), 0
        else: raise SyntaxError(f'line {l}: unexpected {v!r}')
        s.last = ('name', v) if k == 'name' else None
        while True:
            v = s.pk()
            if v in ('.', '['):
                if m: c = f'o1({c})'
                s.i += 1
                if v == '.': key = repr(s.name())
                else: key = s.e1(); s.exp(']')
                s.last = ('idx', c, key); c, m = f'idx({c},{key})', 0
            elif v == ':':
                if m: c = f'o1({c})'
                s.i += 1; n = s.name(); a = s.args(); s.last = None
                c, m = f'mc({c},{n!r}{"," + a if a else ""})', 1
            elif v in ('(', '{') or s.t[s.i][0] in ('str', 'ls'):
                if m: c = f'o1({c})'
                c, m = f'{c}({s.args()})', 1; s.last = None
            elif v == '::': s.i += 1; s.typ()
            else: return c, m
    # ---- functions become a def in front of the statement they are in
    def func(s, name, l, selfarg=False):
        n = s.uid('f' if not name else 'f_' + re.sub(r'\W', '_', name))
        s.fn.append({'non': set()}); s.scopes.append({}); s.out.append([])
        ps = []
        if selfarg: ps.append(s.declare('self') + '=None')
        s.exp('('); va = '*_'
        while s.pk() != ')':
            if s.acc('...'): va = '*va'
            else: ps.append(s.declare(s.name()) + '=None')
            if s.acc(':'): s.typ()
            if not s.acc(','): break
        s.exp(')')
        if s.acc(':'): s.typ()
        s.block(('end',)); s.exp('end')
        body = s.out.pop(); s.scopes.pop(); f = s.fn.pop()
        for u, lv in f['non']:
            if lv < len(s.fn) - 1: s.fn[-1]['non'].add((u, lv))
        s.emit(f'def {n}({",".join(ps + [va])}):  #L{l}')
        if f['non']: s.emit('    nonlocal ' + ','.join(sorted(u for u, _ in f['non'])))
        for b in body or ['pass']: s.emit('    ' + b)
        return n
    def emit(s, x): s.out[-1].append(x)
    def nest(s, ends, pre=()):
        s.out.append(list(pre)); s.scopes.append({}); s.block(ends); s.scopes.pop(); b = s.out.pop()
        for x in b or ['pass']: s.emit('    ' + x)
    def store(s, target, val, l):
        if target[0] == 'name':
            f = s.find(target[1])
            if not f: s.emit(f'G[{target[1]!r}] = {val}  #L{l}')
            else:
                if f[1] != len(s.fn) - 1: s.fn[-1]['non'].add(f)
                s.emit(f'{f[0]} = {val}  #L{l}')
        else: s.emit(f'st({target[1]},{target[2]},{val})  #L{l}')
    def cond(s, l):
        c = s.e1(); return s.T(c)
    def block(s, ends):
        while True:
            k, v, l = s.t[s.i]
            if k == 'eof' or (k == 'kw' and v in ends): return
            s.i += 1
            if v == ';': continue
            if k == 'kw' and v == 'local':
                if s.acc('function'):
                    n = s.name(); u = s.declare(n); f = s.func(n, l); s.emit(f'{u} = {f}  #L{l}'); continue
                ns = []
                while True:
                    ns.append(s.name())
                    if s.acc(':'): s.typ()
                    if not s.acc(','): break
                if s.acc('='):
                    if len(ns) == 1:
                        c = s.e1()
                        if s.acc(','): s.elist()
                        s.emit(f'{s.declare(ns[0])} = {c}  #L{l}')
                    else:
                        c = s.elist(); us = [s.declare(n) for n in ns]; s.emit(f'{",".join(us)} = adj(({c},),{len(us)})  #L{l}')
                else: 
                    for n in ns: s.emit(f'{s.declare(n)} = None')
            elif k == 'kw' and v == 'if':
                c = s.cond(l); s.exp('then'); s.emit(f'if {c}:  #L{l}'); s.nest(('else', 'elseif', 'end')); depth = 0
                while True:
                    _, v2, l2 = s.nx()
                    if v2 == 'elseif': # its condition may need lines of its own
                        s.emit('else:'); s.out.append([]); depth += 1
                        c = s.cond(l2); s.exp('then'); s.emit(f'if {c}:  #L{l2}'); s.nest(('else', 'elseif', 'end'))
                    elif v2 == 'else': s.emit('else:'); s.nest(('end',))
                    else: break
                for _ in range(depth):
                    b = s.out.pop()
                    for x in b: s.emit('    ' + x)
            elif k == 'kw' and v == 'while':
                s.emit('while True:'); s.out.append([]); c = s.cond(l); s.exp('do'); s.emit(f'if not {c}: break  #L{l}'); b = s.out.pop()
                s.nest(('end',), b); s.exp('end')
            elif k == 'kw' and v == 'repeat':
                s.emit('while True:'); s.out.append([]); s.scopes.append({}); s.block(('until',)); s.exp('until'); c = s.cond(l); s.emit(f'if {c}: break  #L{l}'); s.scopes.pop(); b = s.out.pop()
                for x in b: s.emit('    ' + x)
            elif k == 'kw' and v == 'for':
                ns = [s.name()]
                if s.acc('='):
                    c = s.elist(); s.exp('do'); s.scopes.append({}); s.emit(f'for {s.declare(ns[0])} in rng({c}):  #L{l}')
                else:
                    while s.acc(','): ns.append(s.name())
                    s.exp('in'); c = s.elist(); s.exp('do'); s.scopes.append({}); us = [s.declare(n) for n in ns]
                    r = s.uid('r'); s.emit(f'for {r} in it({c}):  #L{l}'); s.emit(f'    {",".join(us)}{"," if len(us) == 1 else ""} = adj({r},{len(us)})')
                s.nest(('end',)); s.scopes.pop(); s.exp('end')
            elif k == 'kw' and v == 'do': s.emit('if True:'); s.nest(('end',)); s.exp('end')
            elif k == 'kw' and v == 'break': s.emit('break')
            elif k == 'name' and v == 'continue' and s.t[s.i][1] not in ('=', '(', '.', ','): s.emit('continue')
            elif k == 'kw' and v == 'return':
                if s.pk() in ('end', 'else', 'elseif', 'until', ';') or s.t[s.i][0] == 'eof': s.emit('return None'); continue
                a = s.i; c, m = s.ex()
                if s.pk() == ',': s.i += 1; r = s.elist(); s.emit(f'return Multi(({"o1(" + c + ")" if m == 1 else c},{r},))  #L{l}')
                else: s.emit(f'return {"Multi(va)" if m == 2 else c}  #L{l}')
            elif k == 'kw' and v == 'function':
                n = s.name(); f = s.find(n); c = f[0] if f else f'G[{n!r}]'; tgt = ('name', n); full = n; me = False
                while s.pk() in ('.', ':'):
                    me = s.nx()[1] == ':'; key = s.name(); full += '_' + key
                    if tgt[0] == 'idx': c = f'idx({tgt[1]},{tgt[2]})'
                    tgt = ('idx', c, repr(key))
                s.store(tgt, s.func(full, l, me), l)
            else:
                s.i -= 1; c, m = s.simple(); tg = [s.last]
                while s.acc(','): s.simple(); tg.append(s.last)
                op = s.pk()
                if op == '=':
                    s.i += 1
                    if len(tg) == 1: s.store(tg[0], s.e1(), l)
                    else:
                        c = s.elist(); us = [s.uid() for _ in tg]; s.emit(f'{",".join(us)} = adj(({c},),{len(us)})  #L{l}')
                        for t, u in zip(tg, us): s.store(t, u, l)
                elif op in ('+=', '-=', '*=', '/=', '//=', '%=', '^=', '..='):
                    s.i += 1; t = tg[0]
                    if t[0] == 'idx':
                        a, b = s.uid(), s.uid(); s.emit(f'{a} = {t[1]}  #L{l}'); s.emit(f'{b} = {t[2]}'); t = ('idx', a, b); c = f'idx({a},{b})'
                    x = s.e1(); o = op[:-1]
                    s.store(t, f'dv({c},{x})' if o == '/' else f'pw({c},{x})' if o == '^' else f'cat({c},{x})' if o == '..' else f'({c}{o}{x})', l)
                elif m == 1: s.emit(f'{c}  #L{l}')
                else: raise SyntaxError(f'line {l}: statement expected')
    def run(s):
        s.out = [[]]; s.fn = [{'non': set()}]; s.scopes = [{}]
        s.block(()); return 'def main(G):\n' + '\n'.join('    ' + x for x in s.out[0]) + '\n'
SRC = {}
def load(path, G, text=None):
    code = Compiler((text or open(path, encoding='utf8').read()).replace('\r\n', '\n')).run()
    SRC[path] = code.split('\n')
    env = dict(globals()); exec(compile(code, path, 'exec'), env)
    return o1(env['main'](G))
def where(e):  # the Luau lines of an error
    out = []
    for f in traceback.extract_tb(e.__traceback__):
        if f.filename in SRC:
            ls = SRC[f.filename]; n = f.lineno - 1
            while n > 0 and '#L' not in ls[n]: n -= 1
            m = re.search(r'#L(\d+)', ls[n]); out.append(f'{f.filename.split("/")[-1]}:{m.group(1) if m else "?"}')
    return f'{type(e).__name__}: {e}  at ' + ' < '.join(reversed(out))
