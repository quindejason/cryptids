"""A small Luau in Python: enough to run our building scripts (CinemaBuilders) without Studio. stage.py uses it.
run(source, globals) -> what the script returns. Tables are T, functions are Python callables that return a list for more than one value.
Host objects: any Python object. a.b reads getattr(a, 'b'), a:b(x) calls a.b(x). Left out: string patterns beyond find/match of plain words, coroutines, metamethods except __index."""
import re, math

TOK = re.compile(r"""(?P<ws>\s+|--\[(?P<e1>=*)\[.*?\](?P=e1)\]|--[^\n]*)|(?P<long>\[(?P<e2>=*)\[.*?\](?P=e2)\])|(?P<num>0[xX][0-9a-fA-F_]+|(?:\d[\d_]*\.?\d*|\.\d+)(?:[eE][+-]?\d+)?)|(?P<name>[A-Za-z_]\w*)
|(?P<str>"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')|(?P<op>\.\.\.|\.\.=|//=|\.\.|==|~=|<=|>=|\+=|-=|\*=|/=|//|%=|\^=|::|->|[-+*/%^#<>=(){}\[\];:,.])""", re.S | re.X)
KEY = set("and break do else elseif end false for function if in local nil not or repeat return then true until while".split())


def lex(s):
    if s.startswith("--!"):
        s = s[s.index("\n"):]
    out, i, line = [], 0, 1
    while i < len(s):
        m = TOK.match(s, i)
        if not m:
            raise SyntaxError("line %d: %r" % (line, s[i:i + 20]))
        t = m.group()
        if m.group("ws") is None:
            if m.group("long"):
                n = len(m.group("e2")) + 2
                out.append(("str", t[n:-n].lstrip("\n"), line))
            elif m.group("num"):
                q = t.replace("_", "")
                out.append(("num", int(q, 16) if q[:2].lower() == "0x" else int(q) if q.isdigit() else float(q), line))
            elif m.group("name"):
                out.append(("key" if t in KEY else "name", t, line))
            elif m.group("str"):
                q = re.sub(r"\\(.)", lambda k: {"n": "\n", "t": "\t"}.get(k.group(1), k.group(1)), t[1:-1])
                out.append(("str", q, line))
            else:
                out.append(("op", t, line))
        line += t.count("\n")
        i = m.end()
    return out + [("end", None, line)]


class T:
    """A Luau table."""
    __slots__ = ("h", "meta")

    def __init__(self, items=(), **kw):
        self.h, self.meta = {i + 1: v for i, v in enumerate(items)}, None
        self.h.update(kw)

    def n(self):
        k = 0
        while (k + 1) in self.h:
            k += 1
        return k

    def list(self):
        return [self.h[i + 1] for i in range(self.n())]


class Break(Exception):
    pass


class Continue(Exception):
    pass


class Return(Exception):
    def __init__(self, v):
        self.v = v


class LuaError(Exception):
    pass


def norm(k):
    return int(k) if isinstance(k, float) and k.is_integer() else k


def index(o, k):
    if isinstance(o, T):
        k = norm(k)
        if k in o.h:
            return o.h[k]
        if o.meta is not None:
            up = o.meta.h.get("__index")
            if up is not None:
                return index(up, k) if isinstance(up, T) else one(up(o, k))
        return None
    if isinstance(o, str):
        return STRING.h.get(k)
    if o is None:
        raise LuaError("attempt to index nil with %r" % (k,))
    if isinstance(o, dict):
        return o.get(k)
    return getattr(o, k)


def setindex(o, k, v):
    if isinstance(o, T):
        k = norm(k)
        if v is None:
            o.h.pop(k, None)
        else:
            o.h[k] = v
    elif o is None:
        raise LuaError("attempt to index nil with %r" % (k,))
    else:
        setattr(o, k, v)


def one(v):
    return (v[0] if v else None) if isinstance(v, list) else v


def many(v):
    return v if isinstance(v, list) else [v]


def true(v):
    return v is not None and v is not False


class Env:
    __slots__ = ("v", "up")

    def __init__(self, up=None):
        self.v, self.up = {}, up

    def find(self, n):
        e = self
        while e is not None:
            if n in e.v:
                return e
            e = e.up
        return None


PREC = {"or": 1, "and": 2, "<": 3, ">": 3, "<=": 3, ">=": 3, "~=": 3, "==": 3, "..": 5, "+": 6, "-": 6, "*": 7, "/": 7, "//": 7, "%": 7, "^": 10}


def text(v):
    if v is None:
        return "nil"
    if v is True or v is False:
        return "true" if v else "false"
    if isinstance(v, float):
        return str(int(v)) if v.is_integer() and abs(v) < 1e15 else "%.14g" % v
    return str(v)


def arith(op, a, b):
    v = _arith(op, a, b)
    return bool(v) if type(v).__name__ in ("bool_", "bool") else v        # numpy's own False would count as true (found by the Skinwalker's Claude)


def _arith(op, a, b):
    if op == "+": return a + b
    if op == "-": return a - b
    if op == "*": return a * b
    if op == "/": return a / b if not isinstance(b, (int, float)) or b != 0 else math.copysign(math.inf, a) if a else math.nan
    if op == "//": return a // b
    if op == "%": return a % b
    if op == "^": return a ** b
    if op == "..":
        for q in (a, b):
            if not isinstance(q, (str, int, float)) or isinstance(q, bool):
                raise LuaError("attempt to concatenate %s" % type(q).__name__)
        return text(a) + text(b)
    if op == "==": return a == b if type(a) in (int, float, str, bool, type(None)) or not isinstance(a, T) else a is b
    if op == "~=": return not _arith("==", a, b)
    if op == "<": return a < b
    if op == ">": return a > b
    if op == "<=": return a <= b
    return a >= b


class Parser:
    """Turns the text into Python closures: every expression is f(env), every statement too."""

    def __init__(self, src, name):
        self.t, self.i, self.name = lex(src), 0, name

    def at(self, *v):
        k = self.t[self.i]
        return k[0] in ("op", "key") and k[1] in v

    def next(self):
        self.i += 1
        return self.t[self.i - 1]

    def eat(self, v):
        if self.at(v):
            self.i += 1
            return True
        return False

    def need(self, v):
        if not self.eat(v):
            k = self.t[self.i]
            raise SyntaxError("%s:%d: expected %r, found %r" % (self.name, k[2], v, k[1]))

    def ident(self):
        k = self.next()
        if k[0] != "name":
            raise SyntaxError("%s:%d: expected a name, found %r" % (self.name, k[2], k[1]))
        return k[1]

    def skiptype(self):                                      # : type after a name. Only simple ones
        if self.eat(":"):
            self.ident()
            while self.eat("."):
                self.ident()

    def block(self, *stop):
        out = []
        while not self.at(*stop) and self.t[self.i][0] != "end":
            line = self.t[self.i][2]
            f = self.statement()
            if f:
                out.append((f, line))
            self.eat(";")
        name = self.name

        def go(env):
            for f, line in out:
                try:
                    f(env)
                except (Break, Continue, Return):
                    raise
                except Exception as e:
                    if not getattr(e, "told", False):
                        e.told = True
                        e.args = ("%s:%d: %s: %s" % (name, line, type(e).__name__, " ".join(str(q) for q in e.args)),)
                    raise
        return go

    def body(self):
        self.need("(")
        args, dots = [], False
        while not self.eat(")"):
            if self.eat("..."):
                dots = True
            else:
                args.append(self.ident()); self.skiptype()
            self.eat(",")
        self.skiptype()
        code = self.block("end"); self.need("end")

        def make(env):
            def call(*a):
                e = Env(env)
                for i, n in enumerate(args):
                    e.v[n] = a[i] if i < len(a) else None
                if dots:
                    e.v["..."] = list(a[len(args):])
                try:
                    code(e)
                except Return as r:
                    return r.v
                return []
            return call
        return make

    def statement(self):
        k = self.t[self.i]
        if self.eat("local"):
            if self.eat("function"):
                n = self.ident(); f = self.body()

                def run(env):
                    env.v[n] = None; env.v[n] = f(env)
                return run
            names = [self.ident()]; self.skiptype()
            while self.eat(","):
                names.append(self.ident()); self.skiptype()
            vals = self.exprs() if self.eat("=") else None

            def run(env):
                v = vals(env) if vals else []
                for i, n in enumerate(names):
                    env.v[n] = v[i] if i < len(v) else None
            return run
        if self.eat("if"):
            arms = []
            c = self.expr(); self.need("then"); arms.append((c, self.block("else", "elseif", "end")))
            last = None
            while True:
                if self.eat("elseif"):
                    c = self.expr(); self.need("then"); arms.append((c, self.block("else", "elseif", "end")))
                elif self.eat("else"):
                    last = self.block("end")
                else:
                    self.need("end"); break

            def run(env):
                for c, b in arms:
                    if true(one(c(env))):
                        return b(Env(env))
                if last:
                    last(Env(env))
            return run
        if self.eat("for"):
            names = [self.ident()]; self.skiptype()
            if self.eat("="):
                a = self.expr(); self.need(","); b = self.expr(); c = self.expr() if self.eat(",") else None
                self.need("do"); code = self.block("end"); self.need("end")

                def run(env):
                    i, z, s = one(a(env)), one(b(env)), one(c(env)) if c else 1
                    while (i <= z + 1e-12) if s > 0 else (i >= z - 1e-12):
                        e = Env(env); e.v[names[0]] = i
                        try:
                            code(e)
                        except Break:
                            break
                        except Continue:
                            pass
                        i += s
                return run
            while self.eat(","):
                names.append(self.ident()); self.skiptype()
            self.need("in"); what = self.exprs(); self.need("do"); code = self.block("end"); self.need("end")

            def run(env):
                w = what(env)[0]
                if isinstance(w, T):
                    n = w.n()
                    rows = [(i, w.h[i]) for i in range(1, n + 1)] + [(k, v) for k, v in list(w.h.items()) if not (isinstance(k, int) and 1 <= k <= n)]
                elif isinstance(w, (list, tuple)):
                    rows = list(w)
                else:
                    raise LuaError("cannot go through %r" % (w,))
                for r in rows:
                    e = Env(env)
                    for i, n in enumerate(names):
                        e.v[n] = r[i] if i < len(r) else None
                    try:
                        code(e)
                    except Break:
                        break
                    except Continue:
                        pass
            return run
        if self.eat("while"):
            c = self.expr(); self.need("do"); code = self.block("end"); self.need("end")

            def run(env):
                while true(one(c(env))):
                    try:
                        code(Env(env))
                    except Break:
                        break
                    except Continue:
                        pass
            return run
        if self.eat("repeat"):
            code = self.block("until"); self.need("until"); c = self.expr()

            def run(env):
                while True:
                    e = Env(env)
                    try:
                        code(e)
                    except Break:
                        break
                    except Continue:
                        pass
                    if true(one(c(e))):
                        break
            return run
        if self.eat("do"):
            code = self.block("end"); self.need("end")
            return lambda env: code(Env(env))
        if self.eat("return"):
            vals = None if self.at("end", "else", "elseif", "until", ";") or self.t[self.i][0] == "end" else self.exprs()

            def run(env):
                raise Return(vals(env) if vals else [])
            return run
        if self.eat("break"):
            def run(env):
                raise Break()
            return run
        if k[0] == "name" and k[1] == "continue" and self.t[self.i + 1][1] not in ("=", ".", "(", ",", ":"):
            self.next()

            def run(env):
                raise Continue()
            return run
        if self.eat("function"):
            n = self.ident(); path, meth = [], False
            while self.at(".", ":"):
                meth = self.next()[1] == ":"; path.append(self.ident())
            f = self.body() if not meth else self.withself()

            def run(env):
                v = f(env)
                if not path:
                    e = env.find(n) or env
                    e.v[n] = v; return
                o = env.find(n).v[n]
                for p in path[:-1]:
                    o = index(o, p)
                setindex(o, path[-1], v)
            return run
        # a call or an assignment
        e, kind = self.suffixed()
        if self.at("=", ","):
            left = [kind]
            while self.eat(","):
                left.append(self.suffixed()[1])
            self.need("="); vals = self.exprs()

            def run(env):
                v = vals(env)
                for i, s in enumerate(left):
                    s(env, v[i] if i < len(v) else None)
            return run
        for op in ("+=", "-=", "*=", "/=", "//=", "..=", "%=", "^="):
            if self.eat(op):
                v = self.expr()
                return lambda env: kind(env, arith(op[:-1], one(e(env)), one(v(env))))
        return lambda env: e(env)

    def withself(self):
        self.t.insert(self.i + 1, ("name", "self", self.t[self.i][2]))
        if self.t[self.i + 2][1] != ")":
            self.t.insert(self.i + 2, ("op", ",", self.t[self.i][2]))
        return self.body()

    def exprs(self):
        l = [self.expr()]
        while self.eat(","):
            l.append(self.expr())

        def run(env):
            out = [one(f(env)) for f in l[:-1]]
            return out + many(l[-1](env))
        return run

    def expr(self, least=0):
        if self.at("not", "-", "#"):
            op = self.next()[1]; f = self.expr(8)
            if op == "not":
                left = lambda env, f=f: not true(one(f(env)))
            elif op == "-":
                left = lambda env, f=f: -one(f(env))
            else:
                def left(env, f=f):
                    v = one(f(env))
                    return v.n() if isinstance(v, T) else len(v)
        else:
            left = self.simple()
        while True:
            k = self.t[self.i]
            p = PREC.get(k[1]) if k[0] in ("op", "key") else None
            if p is None or p <= least:
                return left
            op = self.next()[1]
            right = self.expr(p - 1 if op in ("..", "^") else p)
            if op == "and":
                def left(env, a=left, b=right):
                    v = one(a(env)); return one(b(env)) if true(v) else v
            elif op == "or":
                def left(env, a=left, b=right):
                    v = one(a(env)); return v if true(v) else one(b(env))
            else:
                left = lambda env, a=left, b=right, op=op: arith(op, one(a(env)), one(b(env)))

    def simple(self):
        k = self.t[self.i]
        if k[0] in ("num", "str"):
            if k[0] == "str" and self.t[self.i + 1][1] in (":",) :
                return self.suffixed()[0]
            self.next(); return lambda env: k[1]
        if self.eat("nil"): return lambda env: None
        if self.eat("true"): return lambda env: True
        if self.eat("false"): return lambda env: False
        if self.eat("..."): return lambda env: env.find("...").v["..."]
        if self.eat("function"): return self.body()
        if self.at("{"): return self.table()
        if self.eat("if"):
            arms = []
            c = self.expr(); self.need("then"); arms.append((c, self.expr()))
            while self.eat("elseif"):
                c = self.expr(); self.need("then"); arms.append((c, self.expr()))
            self.need("else"); last = self.expr()

            def run(env):
                for c, v in arms:
                    if true(one(c(env))):
                        return one(v(env))
                return one(last(env))
            return run
        return self.suffixed()[0]

    def table(self):
        self.need("{")
        rows = []
        while not self.eat("}"):
            if self.eat("["):
                k = self.expr(); self.need("]"); self.need("="); rows.append((k, self.expr()))
            elif self.t[self.i][0] == "name" and self.t[self.i + 1][:2] == ("op", "="):
                n = self.next()[1]; self.next(); rows.append((lambda env, n=n: n, self.expr()))
            else:
                rows.append((None, self.expr()))
            self.eat(","); self.eat(";")

        def run(env):
            t, n = T(), 0
            for i, (k, v) in enumerate(rows):
                if k is None:
                    v = v(env)
                    for q in (many(v) if i == len(rows) - 1 else [one(v)]):
                        n += 1
                        if q is not None:
                            t.h[n] = q
                else:
                    setindex(t, one(k(env)), one(v(env)))
            return t
        return run

    def args(self):
        k = self.t[self.i]
        if k[0] == "str":
            self.next(); return lambda env: [k[1]]
        if self.at("{"):
            f = self.table(); return lambda env: [f(env)]
        self.need("(")
        if self.eat(")"):
            return lambda env: []
        f = self.exprs(); self.need(")")
        return f

    def suffixed(self):
        k = self.t[self.i]; put = None
        if self.eat("("):
            f = self.expr(); self.need(")"); e = lambda env, f=f: one(f(env))
        elif k[0] == "str":
            self.next(); e = lambda env: k[1]
        else:
            n = self.ident()

            def e(env, line=k[2]):
                q = env.find(n)
                if q is None:
                    raise LuaError("unknown name %s" % n)
                return q.v[n]

            def put(env, v):
                q = env.find(n)
                if q is None:
                    raise LuaError("unknown name %s" % n)
                q.v[n] = v
        while True:
            if self.eat("."):
                n2 = self.ident()
                put = lambda env, v, a=e, n2=n2: setindex(one(a(env)), n2, v)
                e = lambda env, a=e, n2=n2: index(one(a(env)), n2)
            elif self.eat("["):
                q = self.expr(); self.need("]")
                put = lambda env, v, a=e, q=q: setindex(one(a(env)), one(q(env)), v)
                e = lambda env, a=e, q=q: index(one(a(env)), one(q(env)))
            elif self.at(":") and self.t[self.i + 1][0] == "name":
                self.next(); n2 = self.ident(); a2 = self.args(); put = None

                def e(env, a=e, n2=n2, a2=a2):
                    o = one(a(env)); f = index(o, n2)
                    if f is None:
                        raise LuaError("no method %s" % n2)
                    return f(o, *a2(env)) if isinstance(o, (T, str)) else f(*a2(env))
            elif self.at("(", "{") or self.t[self.i][0] == "str":
                a2 = self.args(); put = None

                def e(env, a=e, a2=a2):
                    f = one(a(env))
                    if f is None:
                        raise LuaError("attempt to call nil")
                    return f(*a2(env))
            else:
                return e, put


def fmt(s, *a):
    a, out, i = list(a), "", 0
    for m in re.finditer(r"%[-+ #0]*\d*(?:\.\d+)?([a-zA-Z%*])", s):
        out += s[i:m.start()]; i = m.end()
        if m.group(1) == "%":
            out += "%"
        else:
            v = a.pop(0)
            out += text(v) if m.group(1) == "*" else m.group() % (int(v) if m.group(1) in "di" else text(v) if m.group(1) == "s" else v)
    return out + s[i:]


STRING = T(upper=lambda s: s.upper(), lower=lambda s: s.lower(), format=fmt, rep=lambda s, n: s * int(n), len=len,
           sub=lambda s, a, b=None: s[(int(a) - 1 if a > 0 else len(s) + int(a)):(len(s) if b is None else int(b) if b >= 0 else len(s) + int(b) + 1)],
           find=lambda s, q, *a: [s.index(q) + 1, s.index(q) + len(q)] if q in s else None, split=lambda s, q=",": T(s.split(q)))


def sort(t, less=None):
    import functools
    v = t.list()
    v.sort(key=functools.cmp_to_key((lambda a, b: -1 if true(one(less(a, b))) else 1 if true(one(less(b, a))) else 0) if less else lambda a, b: -1 if a < b else 1 if a > b else 0))
    for i, q in enumerate(v):
        t.h[i + 1] = q


def insert(t, a, b=None):
    if b is None:
        t.h[t.n() + 1] = a
    else:
        n = t.n()
        for i in range(n, int(a) - 1, -1):
            t.h[i + 1] = t.h[i]
        t.h[int(a)] = b


def clone(t):
    q = T(); q.h.update(t.h); q.meta = t.meta
    return q


def number(v, base=10):
    try:
        return v if isinstance(v, (int, float)) else int(v, int(base)) if re.fullmatch(r"-?\d+", v.strip()) else float(v)
    except (ValueError, AttributeError):
        return None


def setmeta(t, m):
    t.meta = m
    return t


def noise(x, y=0, z=0):
    return math.sin(x * 12.9898 + y * 78.233 + z * 37.719) * .5


def library():
    m = {k: getattr(math, k) for k in "sin cos tan asin acos atan sqrt exp fmod".split()}
    m.update(pi=math.pi, huge=math.inf, abs=abs, floor=lambda v: math.floor(v), ceil=lambda v: math.ceil(v), min=min, max=max, rad=math.radians, deg=math.degrees, atan2=math.atan2, noise=noise,
             sign=lambda v: (v > 0) - (v < 0), clamp=lambda v, a, b: max(a, min(b, v)), round=lambda v: math.floor(abs(v) + .5) * (1 if v >= 0 else -1), pow=pow, log=math.log)
    table = T(insert=insert, sort=sort, clone=clone, concat=lambda t, s="", *a: s.join(text(q) for q in t.list()),
              find=lambda t, v, *a: next((i + 1 for i, q in enumerate(t.list()) if q == v), None),
              remove=lambda t, i=None: t.h.pop(t.n(), None), unpack=lambda t, *a: t.list(), create=lambda n, v=None: T([v] * int(n)))
    pairs = lambda t: [[(k, v) for k, v in list(t.h.items())]]
    return dict(math=T(**m), table=table, string=STRING, tostring=text, tonumber=number, setmetatable=setmeta, unpack=lambda t: t.list(),
                type=lambda v: "nil" if v is None else "boolean" if isinstance(v, bool) else "number" if isinstance(v, (int, float)) else "string" if isinstance(v, str) else "table" if isinstance(v, T) else "function" if callable(v) else "userdata",
                print=lambda *a: print("LUA", *[text(q) for q in a]), warn=lambda *a: print("LUA warning", *[text(q) for q in a]), pairs=pairs, ipairs=lambda t: [[(i + 1, v) for i, v in enumerate(t.list())]],
                next=lambda t, k=None: next(([a, b] for a, b in t.h.items()), None), select=lambda i, *a: len(a) if i == "#" else list(a[int(i) - 1:]),
                error=lambda *a: (_ for _ in ()).throw(LuaError(text(a[0]))), pcall=lambda f, *a: [True] + many(f(*a)), **{"assert": lambda v, *a: v})


def run(src, names, name="script"):
    env = Env()
    env.v.update(library()); env.v.update(names)
    p = Parser(src, name)
    code = p.block()
    if p.t[p.i][0] != "end":
        raise SyntaxError("%s:%d: %r stands alone" % (name, p.t[p.i][2], p.t[p.i][1]))
    try:
        code(Env(env))
    except Return as r:
        return one(r.v)
    return None


if __name__ == "__main__":
    print(run("""local t = { 3, 1, 2, k = "x" } table.sort(t) local s = 0 for i, v in t do if i == "k" then continue end s += v * i end
    local function f(a, ...) local q = { ... } return a + #q, "two" end local a, b = f(1, 2, 3) for i = 3, 1, -1 do s = s + i end
    return ("%s %d %s %.2f"):format(table.concat(t, ","), s, b, a / 2) .. (if a > 2 then " yes" else " no") .. -2 ^ 2""", {}))
