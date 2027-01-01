"""Proba reală, pe GitHub, a publicării atomice: funcțiile neschimbate din harti-observatii, dar pe ramura proba-pagini din depozitul de test. python proba.py semantica | scriitor NUME ORI | verifica"""
import ast, base64, hashlib, json, logging, os, random, sys, time, types, urllib.request, urllib.error
from pathlib import Path
sys.path.insert(0, "cod"); os.environ["GITHUB_ACTIONS"] = "false"; import publicare, cloud_patch
REPO, T, R = os.environ["GITHUB_REPOSITORY"], os.environ["GH_TOKEN"], "proba-pagini"; assert REPO.lower() == "ionutbordeianu/nowcast-proba"; log = logging.getLogger("p"); logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s"); C = {"repo": REPO, "token": T}; GH_API = "https://api.github.com"
def ia(f, n, env): t = Path("cod", f).read_text(encoding="utf-8").replace("gh-pages", R); e = [x for x in ast.parse(t).body if isinstance(x, ast.FunctionDef) and x.name in n]; exec(compile(ast.Module(body=e, type_ignores=[]), f, "exec"), env); return env[n[-1]]
E0 = dict(os=os, json=json, time=time, urllib=urllib, log=log, base64=base64, hashlib=hashlib, GH_API=GH_API); gh = ia("obs_harti.py", ["_gh_req", "gh"], dict(E0)); _m = publicare.muta_ramura; publicare.muta_ramura = lambda g, c, a, b: _m(g, c, a, b, R); _t = publicare.trimite_git; publicare.trimite_git = lambda *q: _t(*q, ramura=R); P = lambda *a: print("PP|", *a, flush=True)
cap = lambda: gh(C, "GET", "/git/refs/heads/" + R)["object"]["sha"]
def fisier(p): c = gh(C, "GET", "/git/commits/" + cap()); t = {e["path"]: e["sha"] for e in gh(C, "GET", "/git/trees/%s?recursive=1" % c["tree"]["sha"])["tree"]}; return base64.b64decode(gh(C, "GET", "/git/blobs/" + t[p])["content"]).decode() if p in t else None
def gol(txt): b = gh(C, "POST", "/git/blobs", {"content": txt, "encoding": "utf-8"})["sha"]; t = gh(C, "POST", "/git/trees", {"tree": [{"path": "x", "mode": "100644", "type": "blob", "sha": b}]})["sha"]; return gh(C, "POST", "/git/commits", {"message": txt, "tree": t, "parents": []})["sha"]
def semantica():
    a, b, c = gol("A"), gol("B"), gol("C"); q = gh(C, "GET", "/git/refs/heads/" + R, ok404=True)
    gh(C, "POST", "/git/refs", {"ref": "refs/heads/" + R, "sha": a}) if q.get("_status") else gh(C, "PATCH", "/git/refs/heads/" + R, {"sha": a, "force": True})
    P("mutare fără strămoș comun, beforeOid corect:", publicare.muta_ramura(gh, C, a, b), "| ramura la B:", cap() == b); P("beforeOid vechi, cu force:", publicare.muta_ramura(gh, C, a, c), "| ramura neatinsă:", cap() == b)
    t = [];
    for k in range(6): x, y = (b, c) if k % 2 == 0 else (c, b); s = time.time(); assert publicare.muta_ramura(gh, C, x, y); t.append(time.time() - s)
    P("durata mutării atomice, s: median %.2f, maxim %.2f" % (sorted(t)[3], max(t)))
FIS = {"radar": "radar/frames.js", "obs": "data/meta.js"}
def scriitor(k, n):
    d = Path("date", k)
    for p in ("index.html", "portal.html", "data/meta.js", "data/stations.js", "radar.html", "radar/frames.js", "radar/harta_ro.js", "radar_cache/x"): (d / p).parent.mkdir(parents=True, exist_ok=True); (d / p).write_text(k + p)
    if k == "radar": [(d / p).unlink() for p in ("data/meta.js", "data/stations.js")]
    c = lambda: C; e = dict(E0, HERE=str(d), DATA=str(d / "data"), CACHE=str(d / "radar_cache"), OUT=str(d / "radar"), GH_MARK=str(d / "m"), gh=gh, gh_conf=c, gh_config=c); f = ia("radar_galati.py" if k == "radar" else "obs_harti.py", ["publish"], e); rau = 0
    # activarea Pages din obs_harti nu are ce căuta în probă
    if k == "obs": g0 = gh; e["gh"] = lambda c_, m, p, *a, **o: {} if p.startswith("/pages") else g0(c_, m, p, *a, **o)
    for i in range(n):
        if i:
            v = "%s %d" % (k, i - 1); x = fisier(FIS[k]); w = 0
            while x != v and w < 6: w += 1; time.sleep(3); x = fisier(FIS[k])
            if w and x == v: P(k, "citire întârziată, corectă după", 3 * w, "s")
            if x != v: rau += 1; P(k, "PIERDUT", v, "este", x)
        time.sleep(random.uniform(2, 14)); (d / FIS[k]).write_text("%s %d" % (k, i)); [(d / "radar" / ("%d.dat" % j)).write_bytes(os.urandom(100000)) for j in range(150)] if k == "radar" else None; s = time.time(); f(*([True] if k == "obs" else [])); P(k, i, "%.1f s" % (time.time() - s))
    P(k, "GATA publicări", n, "pierdute", rau); Path("rez_%s.txt" % k).write_text("%d %d" % (n, rau)); sys.exit(int(rau > 0))
def verifica():
    for k, p in FIS.items(): P(k, "la sfârșit pe ramură:", fisier(p), "| așteptat:", "%s %d" % (k, int(sys.argv[2]) - 1))
{"semantica": semantica, "scriitor": lambda: scriitor(sys.argv[2], int(sys.argv[3])), "verifica": verifica}[sys.argv[1]]()
