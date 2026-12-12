# Troodon new parts mount fit v0.1 (Mecha Dino Arena): Orbit Pods (Back drum) + Swap Pod (Crest beacon), Kepu 2026-12-11 19:36
# picks (Orbit look B Back drum / animation B Flare / effect C Spore bulbs; Swap look C Crest beacon / animation B Overhand /
# effect B Warp streak) -> "mockup the actual mecha part itself and how it will mount compared to whats already available".
# Builds each part as TrooKitLooksV2 rows (same row format, same space: the x2 Troodon, HumanoidRootPart = origin, front = -Z,
# +X = the "...L" side) at 3 mount spots each, and measures the fit at rest against the body (TroodonModelData via
# tools/troodon_generator.py --look B) and against the 10 live kit looks (src/shared/TrooKitLooksV2.luau rows):
#   inBody % = share of the part's volume inside body blocks; clash % per live look = share of the part's volume inside that
#   look's pieces; gap = the closest distance (studs) between the part and that look (sampled, 0.04-stud grid).
# Output: mounts.json next to this file (rows for the page + the fit table). Run: python3 -I tools/troodon_orbit_swap_mockup/mounts.py
import json, math, os, subprocess, sys, tempfile
import numpy as np
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
D = os.path.dirname(os.path.abspath(__file__))
ENG = os.path.join(ROOT, "tools", "troodon_parts_anim_mockup")

def eng():
    src = open(os.path.join(ENG, "build.py"), encoding="utf-8").read()
    src = src[:src.index("kver, kit = rows()")]
    ns = {"__file__": os.path.join(ENG, "build.py"), "__name__": "eng"}
    argv = sys.argv; sys.argv = [argv[0]]
    exec(compile(src, "eng_build", "exec"), ns)
    sys.argv = argv
    return ns

NS = eng()
KVER, KIT = NS["rows"]()
TROO = json.loads(NS["troo"]())

def rotm(cf):
    if len(cf) == 3: return np.eye(3)
    return np.array(cf[3:12], dtype=float).reshape(3, 3)
def rot_y(deg):
    a = math.radians(deg); c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
def rot_z(deg):
    a = math.radians(deg); c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])
def rot_x(deg):
    a = math.radians(deg); c, s = math.cos(a), math.sin(a)
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])

# ---------- shapes (x2 space) ----------
# The kit builder's axis convention (TrooKitLooksV2 builder, mirrored by the mockup's buildKit): a cylinder ("C") runs along
# local X when ax = 0, local Z when ax = 1, local Y when ax = 2, length = size[ax], diameter = d1 + d2; a ring ("T") turns about
# the same mapped axis of its thinnest size index.
AXMAP = {0: 0, 1: 2, 2: 1}
class Shape:
    def __init__(self, t, c, R, s, ax=None, d1=None, d2=None, name="", owner=""):
        self.t, self.c, self.R, self.s = t, np.array(c, float), R, np.array(s, float)
        self.ax, self.d1, self.d2, self.name, self.owner = ax, d1, d2, name, owner
    def local(self, P): return (P - self.c) @ self.R  # rows: local coords (R columns = local axes)
    def inside(self, P):
        L = self.local(P); s = self.s
        if self.t == "B": return np.all(np.abs(L) <= s / 2 + 1e-9, axis=1)
        if self.t == "S": return np.linalg.norm(P - self.c, axis=1) <= s.max() / 2
        if self.t == "C":
            a = AXMAP[self.ax]; o = [i for i in range(3) if i != a]; r = (self.d1 + self.d2) / 2
            return (np.abs(L[:, a]) <= s[self.ax] / 2) & (np.hypot(L[:, o[0]], L[:, o[1]]) <= r)
        if self.t == "T":
            ai = int(np.argmin(s)); a = AXMAP[ai]; o = [i for i in range(3) if i != a]; tube = s[ai] / 2; rr = s.max() / 2 - tube
            return (np.hypot(L[:, o[0]], L[:, o[1]]) - rr) ** 2 + L[:, a] ** 2 <= tube ** 2
        return np.zeros(len(P), bool)
    def bbox_local(self):
        s = self.s.copy()
        if self.t == "S": return np.array([s.max()] * 3)
        if self.t == "C":
            r2 = self.d1 + self.d2; out = np.array([r2] * 3, float); out[AXMAP[self.ax]] = s[self.ax]; return out
        if self.t == "T":
            ai = int(np.argmin(s)); out = np.array([s.max()] * 3, float); out[AXMAP[ai]] = s[ai]; return out
        return s
    def samples(self, h=0.04):
        s = self.bbox_local(); n = np.maximum(2, np.ceil(s / h).astype(int))
        g = [np.linspace(-s[i] / 2, s[i] / 2, n[i]) for i in range(3)]
        L = np.stack(np.meshgrid(*g, indexing="ij"), -1).reshape(-1, 3)
        P = L @ self.R.T + self.c
        P = P[self.inside(P)]
        return P

def kit_shape(r, owner):
    key, name, t, seg, rig, cf = r[:6]
    if t == "E": return None
    s = r[8]
    return Shape(t, cf[:3], rotm(cf), s, r[9] if len(r) > 9 else None, r[10] if len(r) > 10 else None, r[11] if len(r) > 11 else None, name, owner)

BODY = []
for sg in TROO["segs"]:
    for p in sg["parts"]:
        cf = p["cf"]
        BODY.append(Shape("B", [2 * v for v in cf[:3]], rotm(cf), [2 * v for v in p["s"]], name=p["n"], owner="body"))
LIVE = {}
for r in KIT:
    sh = kit_shape(r, r[0])
    if sh: LIVE.setdefault(r[0], []).append(sh)
NAMES = {"omender": "Mender Drone", "olantern": "Arc Lantern", "osapwall": "Sap Wall", "oshed": "Feather Shed", "oportal": "Portal Rift",
         "obloom": "Bloom Tank", "oburst": "Bloom Burst", "odome": "Shield Dome", "osleep": "Sleep Dart", "osentry": "Sentry Pod"}

def in_body(P):
    m = np.zeros(len(P), bool)
    for b in BODY: m |= b.inside(P)
    return m
def surface(x, z, top=6.0, bot=-3.0, step=0.01):  # highest body point on the vertical line (x, z)
    ys = np.arange(top, bot, -step); P = np.stack([np.full_like(ys, x), ys, np.full_like(ys, z)], 1)
    m = in_body(P); return float(ys[np.argmax(m)]) if m.any() else None
def surface_x(y, z, lo=-3.0, hi=0.0, step=0.01):  # the right side (-X): lowest x of the body on the line (y, z)
    xs = np.arange(lo, hi, step); P = np.stack([xs, np.full_like(xs, y), np.full_like(xs, z)], 1)
    m = in_body(P); return float(xs[np.argmax(m)]) if m.any() else None

# ---------- the two parts, in their own frame (x2 studs; +Y = away from the mount surface, -Z = forward) ----------
LIME, LIME_D, STEEL, GUN, DARK, PALE, BORE = 0xa8ff3c, 0x7be0a0, 0x7b8590, 0x2b2f35, 0x3a4350, 0xc9d2dc, 0x0d1118
TEAL, VIOLET, HOTV = 0x5fe8ff, 0xa66bff, 0xd9c2ff
def P_(name, t, pos, rgb, mat, size, rig=None, rot=None, ax=None, d=None):
    return {"name": name, "t": t, "pos": pos, "rot": rot if rot is not None else np.eye(3), "rgb": rgb, "mat": mat, "size": size, "rig": rig, "ax": ax, "d": d}
IDX = {"x": 0, "z": 1, "y": 2}  # natural axis -> the builder's ax / size index
def CYL(name, pos, rgb, mat, axis, length, diam, rig=None):
    s = [diam, diam, diam]; s[IDX[axis]] = length
    return P_(name, "C", pos, rgb, mat, s, rig=rig, ax=IDX[axis], d=(diam / 2, diam / 2))
def RING(name, pos, rgb, mat, axis, diam, thick, rig=None):
    s = [diam, diam, diam]; s[IDX[axis]] = thick
    return P_(name, "T", pos, rgb, mat, s, rig=rig)
def E_(name, pos, parent=None): return {"name": name, "t": "E", "pos": pos, "rot": np.eye(3), "rig": parent}

ORBIT = [P_("OR_Saddle", "B", [0, .06, 0], DARK, "M", [1.1, .12, 1.0]),
         P_("OR_StrapL", "B", [.5, .06, 0], GUN, "M", [.1, .16, 1.04]), P_("OR_StrapR", "B", [-.5, .06, 0], GUN, "M", [.1, .16, 1.04]),
         P_("OR_VentL", "B", [.36, .13, .4], LIME, "N", [.18, .04, .1]), P_("OR_VentR", "B", [-.36, .13, .4], LIME, "N", [.18, .04, .1]),
         CYL("OR_Post", [0, .22, 0], GUN, "M", "y", .2, .3),
         E_("OR_Drum", [0, .55, 0]),
         CYL("OR_Barrel", [0, .55, 0], STEEL, "M", "y", .5, 1.2, rig="OR_Drum"),
         RING("OR_BandLo", [0, .33, 0], LIME, "N", "y", 1.26, .05, rig="OR_Drum"),
         RING("OR_BandHi", [0, .78, 0], LIME, "N", "y", 1.26, .05, rig="OR_Drum"),
         CYL("OR_Cap", [0, .84, 0], PALE, "M", "y", .08, .3, rig="OR_Drum")]
for i in range(6):
    a = i / 6 * 360 + 30; ar = math.radians(a)
    ORBIT.append(P_(f"OR_Flute{i}", "B", [math.cos(ar) * .6, .55, -math.sin(ar) * .6], DARK, "M", [.06, .4, .12], rig="OR_Drum", rot=rot_y(a)))
PODS = 4  # v0.2: Kepu 2026-12-11 red-team "★ set" = 4 pods (was 3 bays)
for k in range(PODS):
    a = math.radians(45 + 360 / PODS * k); x, z = math.cos(a) * .34, -math.sin(a) * .34
    ORBIT += [CYL(f"OR_Bay{k}", [x, .82, z], BORE, "M", "y", .06, .4, rig="OR_Drum"),
              E_(f"OR_Pod{k}", [x, .97, z], "OR_Drum"),
              P_(f"OR_Bulb{k}", "S", [x, .97, z], LIME, "N", [.32, .32, .32], rig=f"OR_Pod{k}"),
              CYL(f"OR_BulbTip{k}", [x, 1.14, z], PALE, "M", "y", .06, .12, rig=f"OR_Pod{k}")]
SWAP = [P_("OW_Plate", "B", [0, .04, 0], DARK, "M", [.62, .08, .66]),
        P_("OW_ClampL", "B", [.32, .02, 0], GUN, "M", [.06, .12, .5]), P_("OW_ClampR", "B", [-.32, .02, 0], GUN, "M", [.06, .12, .5]),
        P_("OW_Housing", "B", [0, .19, .04], STEEL, "M", [.5, .22, .44]),
        CYL("OW_LensT", [.13, .2, -.2], TEAL, "N", "z", .06, .2), RING("OW_RimT", [.13, .2, -.21], PALE, "M", "z", .26, .04),
        CYL("OW_LensV", [-.13, .2, -.2], VIOLET, "N", "z", .06, .2), RING("OW_RimV", [-.13, .2, -.21], PALE, "M", "z", .26, .04),
        P_("OW_Cradle", "B", [0, .32, .02], GUN, "M", [.24, .04, .36]),
        E_("OW_Pod", [0, .41, .02]),
        CYL("OW_PodBody", [0, .41, .02], HOTV, "N", "z", .3, .16, rig="OW_Pod"),
        RING("OW_PodBand", [0, .41, .02], VIOLET, "N", "z", .2, .03, rig="OW_Pod"),
        CYL("OW_Mast", [0, .46, .2], PALE, "M", "y", .34, .05),
        P_("OW_Tip", "S", [0, .66, .2], HOTV, "N", [.1, .1, .1])]

# ---------- mount spots ----------
def mounts():
    M = {}
    y = surface(0, -0.75); M["orbitA"] = {"part": "orbit", "label": "A · On the back (the picked spot)", "seg": "Torso", "o": [0, y + 0.02, -0.75], "R": np.eye(3), "k": 1.0,
        "why": "Where the Back drum sat in the look mockup: on the back between the shoulders."}
    y = surface(0, 7.2); M["orbitB"] = {"part": "orbit", "label": "B · On the tail (past the Portal rings)", "seg": "Tail3", "o": [0, y + 0.02, 7.2], "R": np.eye(3), "k": 0.8,
        "why": "On top of the tail, behind the Portal Rift rings and the Bloom Tank, at 0.8 size (the tail is thinner there)."}
    x = surface_x(-0.55, 0.62); M["orbitC"] = {"part": "orbit", "label": "C · On the right hip", "seg": "LegR", "o": [x - 0.02, -0.55, 0.62], "R": rot_z(90), "k": 0.85,
        "why": "On the outside of the right thigh, the mirror of the Arc Lantern on the left hip, lying on its side (pods face out), at 0.85 size."}
    y = surface(-0.2, -5.4); M["swapA"] = {"part": "swap", "label": "A · On top of the head (the picked spot)", "seg": "Head", "o": [-0.2, y + 0.01, -5.4], "R": np.eye(3), "k": 1.0,
        "why": "Where the Crest beacon sat in the look mockup: on the head, in front of the crest; v0.2 nudged 0.2 studs right and 0.1 back to clear the Sleep Dart tube (Kepu: \"Nudge to clear\")."}
    y = surface(-0.4, -5.85); M["swapB"] = {"part": "swap", "label": "B · Head, right side", "seg": "Head", "o": [-0.4, y + 0.01, -5.85], "R": rot_z(14), "k": 0.85,
        "why": "On the right side of the head top, the mirror of the Sleep Dart tube on the left, tilted out a little, at 0.85 size."}
    y = surface(0, -3.75); M["swapC"] = {"part": "swap", "label": "C · On the neck, behind the head", "seg": "Neck", "o": [0, y + 0.01, -3.75], "R": rot_x(-20), "k": 1.0,
        "why": "On top of the neck just behind the head, tilted forward to follow the neck."}
    return M

def rows_for(key, design, m):
    o, R, k = np.array(m["o"], float), m["R"], m["k"]
    out = []
    for p in design:
        pos = o + R @ (k * np.array(p["pos"], float)); rot = R @ p["rot"]
        cf = [round(float(v), 4) for v in list(pos) + list(rot.reshape(-1))]
        if p["t"] == "E": out.append([key, p["name"], "E", m["seg"], p["rig"], cf]); continue
        size = [round(k * v, 4) for v in p["size"]]
        r = [key, p["name"], p["t"], m["seg"], p["rig"], cf, p["rgb"], p["mat"], size]
        if p["t"] == "C": r += [p["ax"], round(k * p["d"][0], 4), round(k * p["d"][1], 4)]
        out.append(r)
    return out

def fit(rows):
    shapes = [kit_shape(r, "new") for r in rows]; shapes = [s for s in shapes if s]
    pts = np.concatenate([s.samples() for s in shapes]); n = len(pts)
    res = {"inBody": round(100 * in_body(pts).mean(), 1), "live": {}}
    rng = np.random.default_rng(7); sub = pts[rng.choice(n, min(n, 2500), replace=False)]
    for key, L in LIVE.items():
        m = np.zeros(n, bool); hit = set()
        for s in L:
            mm = s.inside(pts)
            if mm.any(): hit.add(s.name)
            m |= mm
        lp = np.concatenate([s.samples(0.06) for s in L]); lp = lp[rng.choice(len(lp), min(len(lp), 2500), replace=False)]
        gap = float(np.sqrt(((sub[:, None, :] - lp[None, :, :]) ** 2).sum(-1)).min())
        res["live"][key] = {"name": NAMES[key], "clash": round(100 * m.mean(), 1), "pieces": sorted(hit), "gap": round(gap, 2)}
    return res

# ---------- export (plan Task 5): the picked mounts as src/shared/TrooNewPartLooks.luau rows ----------
PICKED = {"oorbit": "orbitC", "oswap": "swapA"}  # Kepu 2026-12-11 19:57 mounts; swapA nudged (red-team call 4)
def luau_num(v):
    s = ("%.4f" % float(v)).rstrip("0").rstrip(".")
    if s in ("-0", ""): s = "0"
    return s
def export(out_rows):
    lines = []
    for key, mid in PICKED.items():
        for r in out_rows:
            if r[0] != "o" + mid: continue
            name, t, seg, rig, cf = r[1], r[2], r[3], r[4], r[5]
            cells = ['"%s"' % key, '"%s"' % name, '"%s"' % t, '"%s"' % seg, ('"%s"' % rig) if rig else "false",
                     "{" + ",".join(luau_num(v) for v in cf) + "}"]
            if t != "E":
                cells += ["0x%06x" % r[6], '"%s"' % r[7], "{" + ",".join(luau_num(v) for v in r[8]) + "}"]
                if t == "C": cells += [str(r[9]), luau_num(r[10]), luau_num(r[11])]
            lines.append("{" + ",".join(cells) + "},")
    head = """-- TrooNewPartLooks v1.0 (Mecha Dino Arena) — GENERATED by tools/troodon_orbit_swap_mockup/mounts.py --export from the mount
-- mockup docs/mockups/troodon_part_mounts_v0.1.html (artifact FLsY8avznVBLUEMDB6axZh, version 2). Do not edit the rows by hand:
-- change mounts.py and re-export. Plan docs/plans/TROODON_NEW_PARTS_v1.0.md Task 5 (MDA-668); Kepu 2026-12-11 19:36 looks
-- (Orbit Pods look B Back drum, Swap Pod look C Crest beacon), 19:57 mounts (Orbit C right hip, Swap A top of the head),
-- red-team "★ set" (4 bulbs) and "Nudge to clear" (the beacon 0.2 studs right and 0.1 back).
-- ServerStorage.DinoArcade.TrooNewPartLooks (ModuleScript, server only). Rows in TrooKitLooksV2 1.0's row format and space (the
-- x2 Troodon, HumanoidRootPart = origin, front = -Z, +X = the "...L" side); TrooKitLooksV2 1.1 appends them to its own rows.
--   oorbit: the Back drum on the right thigh (LegR) at 0.85 size; rigs OR_Drum (turns about its own axis) > OR_Pod0-3 (the bulbs).
--   oswap: the Crest beacon on the head; rig OW_Pod (the loaded swap pod).
local M = {}
M.Version = "1.0"
M.ROWS = {
"""
    src = head + "\n".join(lines) + "\n}\nreturn M\n"
    path = os.path.join(ROOT, "src", "shared", "TrooNewPartLooks.luau")
    open(path, "w", encoding="utf-8").write(src)
    print("exported", path, len(lines), "rows")

if __name__ == "__main__":
    MS = mounts(); out = {"kitVersion": KVER, "rows": [], "mounts": {}}
    for mid, m in MS.items():
        key = "o" + mid  # oorbitA ... oswapC
        design = ORBIT if m["part"] == "orbit" else SWAP
        up = m["R"] @ np.array([0, 1, 0.0]); lift = 0.0
        for _ in range(40):  # seat it: lift along its own up until at most 1% of it is inside the body
            rws = rows_for(key, design, m); shp = [kit_shape(r, "new") for r in rws]; shp = [q for q in shp if q]
            pts = np.concatenate([q.samples(0.06) for q in shp])
            if in_body(pts).mean() <= 0.01: break
            m["o"] = list(np.array(m["o"], float) + up * 0.02); lift += 0.02
        m["lift"] = round(lift, 2)
        out["rows"] += rws
        f = fit(rws)
        out["mounts"][mid] = {"key": key, "part": m["part"], "label": m["label"], "why": m["why"], "seg": m["seg"], "origin": [round(float(v), 3) for v in m["o"]], "scale": m["k"], "lift": m["lift"], "fit": f}
        bad = {k: v for k, v in f["live"].items() if v["clash"] > 0}
        print(mid, m["seg"], [round(float(v), 2) for v in m["o"]], "lift", m["lift"], "inBody", f["inBody"], "clash", {k: (v["clash"], v["pieces"][:4]) for k, v in bad.items()},
              "closest", min(((v["gap"], k) for k, v in f["live"].items())))
    json.dump(out, open(os.path.join(D, "mounts.json"), "w"), separators=(",", ":"))
    if "--export" in sys.argv: export(out["rows"])

