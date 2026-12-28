"""The Yeti is Bigfoot's big, frozen, bent cousin: he shares the skull, the fingers and the toes. This loads Bigfoot's own scripts without mixing up names."""
import importlib.util, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
OLD = os.path.join(HERE, "..", "bigfoot")
THEN = os.path.join(HERE, "bigfoot_then")  # his moves and view as they were when the Yeti borrowed them: Bigfoot has been reworked since (28 Dec 2026), the Yeti must not change with him
sys.path[:0] = [p for p in (HERE, os.path.join(HERE, "..", "tools")) if p not in sys.path]


def load(name, **standing_in):
    """Bigfoot's script `name`. standing_in: modules it finds under those names while it loads."""
    kept = {k: sys.modules.get(k) for k in standing_in}
    sys.modules.update(standing_in)
    s = importlib.util.spec_from_file_location("bigfoot_" + name, next(p for p in (os.path.join(d, name + ".py") for d in (THEN, OLD)) if os.path.exists(p)))
    m = importlib.util.module_from_spec(s)
    s.loader.exec_module(m)
    for k, v in kept.items():
        if v is None:
            sys.modules.pop(k, None)
        else:
            sys.modules[k] = v
    return m
