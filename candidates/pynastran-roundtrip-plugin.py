import io, numpy as np, pytest, traceback, os
from pyNastran.bdf.cards.test import utils
from pyNastran.bdf.bdf import BDF
orig = utils._save_load_deck
OUT = open(os.environ['RT_OUT'] + os.environ.get('PYTEST_XDIST_WORKER',''), 'a', encoding='utf8')
def same(a, b, tol):
    if a is None or b is None: return a is b
    if isinstance(a, str) or isinstance(b, str): return str(a).strip().upper() == str(b).strip().upper()
    if isinstance(a, dict) and isinstance(b, dict):
        return len(a)==len(b) and all(same(x,y,tol) for x,y in zip(a.values(), b.values()))
    if hasattr(a,'__len__') and hasattr(b,'__len__'):
        a=list(a); b=list(b)
        return len(a)==len(b) and all(same(x,y,tol) for x,y in zip(a,b))
    try:
        a=complex(a); b=complex(b)
        if np.isnan(a) and np.isnan(b): return True
        return abs(a-b) <= tol*max(abs(a),abs(b)) + 1e-12
    except Exception: return True
def cmp(a, b, tag, path, tol, seen):
    for k, v in a.__dict__.items():
        if k.endswith('_ref') or k in ('comment','_comment','model') or k not in b.__dict__: continue
        w = b.__dict__[k]
        if callable(v) or hasattr(v,'__dict__') and not isinstance(v, np.ndarray): continue
        try: ok = same(v, w, tol)
        except Exception: continue
        if not ok: OUT.write(f'{a.type}.{k} [{tag}] {str(v)[:90]!r} -> {str(w)[:90]!r}  {os.environ.get("PYTEST_CURRENT_TEST","")[-60:]}\n'); OUT.flush()
def objs(x):
    return x if isinstance(x, list) else [x]
def check(model, kw):
    for tag, k, tol in (('8',dict(size=8),2e-3),('16',dict(size=16),1e-6),('D',dict(size=16,is_double=True),1e-9)):
        try:
            f = io.StringIO(); model.write_bdf(f, close=False, **k); f.seek(0)
            m2 = BDF(debug=None)
            m2.read_bdf(f, punch=True, xref=False)
        except BaseException as e:
            OUT.write(f'ERR [{tag}] {type(e).__name__} {str(e)[:300]!r} {os.environ.get("PYTEST_CURRENT_TEST","")[-60:]}\n'); OUT.flush(); continue
        for name, d in list(model.__dict__.items()):
            if not isinstance(d, dict) or name.startswith('_') or name in ('card_count','params'): continue
            d2 = getattr(m2, name, None)
            if not isinstance(d2, dict): continue
            for key, o in d.items():
                if key not in d2:
                    OUT.write(f'LOST {name}[{key}] {getattr(o,"type","")} [{tag}] {os.environ.get("PYTEST_CURRENT_TEST","")[-60:]}\n'); continue
                for a, b in zip(objs(o), objs(d2[key])):
                    if hasattr(a,'type') and hasattr(b,'type') and a.type==b.type: cmp(a,b,tag,name,tol,None)
def wrapped(model, dirname, **kw):
    if kw.get('punch', True):
        try: check(model, kw)
        except BaseException: OUT.write('PLUG '+traceback.format_exc()[-400:]+'\n')
    return None if os.environ.get('RT_ONLY') and False else orig(model, dirname, **kw)
utils._save_load_deck = wrapped
