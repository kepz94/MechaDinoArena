#!/usr/bin/env python3
"""test_island_v4 v1.0 — layout checks for island_v4_generator 1.0 (MDA-673, plan ISLAND_V4_BIOME_WHEEL_v1.0 Task 1).
Run: python3 -I tools/island_v4/test_island_v4.py   (exit 0 = all pass). Pure: builds the layout, writes nothing."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import island_v4_generator as G

surf, top, aux, pl = G.build_all()
fails = []


def check(name, ok, detail=""):
    print(("PASS " if ok else "FAIL ") + name + (" - " + detail if detail else ""))
    if not ok:
        fails.append(name)


def at(x, z):
    i, j = G.cell_of(x, z)
    return int(surf[j, i]), float(top[j, i]), bool(aux["pool"][j, i])


# (a) player spawn: Sand, top -0.4, all 8 neighbours land
s, t, _ = at(*G.SPAWN)
i, j = G.cell_of(*G.SPAWN)
nb = surf[j - 1:j + 2, i - 1:i + 2]
check("a spawn (88, 904) is Sand at -0.4 with land around", s == G.SAND and abs(t + 0.4) < 1e-6 and not (nb == G.SEA).any(),
      f"{G.NAMES[s]} {t}")
# (b) islet bridge landing
s, t, _ = at(*G.BRIDGE_END)
check("b bridge end (782, 782) is Sand/Grass top >= -1", s in (G.SAND, G.FOREST, G.MEADOW) and t >= -1, f"{G.NAMES[s]} {t}")
# (c) points: land, top <= 40, no wade water within 45
for (n, px, pz) in G.LAYOUT_C:
    s, t, _ = at(px, pz)
    wet = False
    for dx in range(-45, 46, 8):
        for dz in range(-45, 46, 8):
            if dx * dx + dz * dz <= 45 * 45:
                ss, tt, pp = at(px + dx, pz + dz)
                wet |= pp or ss == G.CREEK or ss in (G.SEA, G.SHALLOWS)
    check(f"c point {n} on land, top <= 40, dry within 45", s not in (G.SEA, G.SHALLOWS) and 0 <= t <= 40 and not wet,
          f"{G.NAMES[s]} top {t}")
# (d) Hardpoint band: >= 8 of 24 x {420, 480, 540, 600} on dry land (top >= 0, not creek / pool), as HardpointRules
for (n, px, pz) in G.LAYOUT_C:
    c = 0
    for r in (420, 480, 540, 600):
        for d in range(24):
            a = d / 24 * 2 * math.pi
            x, z = px + math.cos(a) * r, pz + math.sin(a) * r
            if abs(x) > 1085 or abs(z) > 1085:
                continue
            s, t, p = at(x, z)
            if s not in (G.SEA, G.SHALLOWS, G.CREEK) and not p and t >= 0:
                c += 1
    check(f"d point {n} band spots on dry land >= 8", c >= 8, f"{c}/96")
# (e) Titan Peak: 4-neighbour steps <= 12 on the peak
pk = surf == G.ROCK
worst = 0.0
for dj, di in ((0, 1), (1, 0)):
    a = top[:G.N - dj, :G.N - di]
    b = top[dj:, di:]
    m = pk[:G.N - dj, :G.N - di] | pk[dj:, di:]
    land = (a > G.BOTTOM) & (b > G.BOTTOM)
    if (m & land).any():
        worst = max(worst, float(np.abs(a - b)[m & land].max()))
check("e Titan Peak steps <= 12", worst <= 12, f"worst {worst}")
check("e Titan Peak top 80..100", 80 <= float(top[pk].max()) <= 100, f"{float(top[pk].max())}")
# (f) bot spawns in their Territory zone, > 300 from the spawn
for (sp, x, z) in pl["spawns"]:
    check(f"f {sp} spawn ({x:.0f}, {z:.0f}) in zone", G.in_zone(sp, x, z))
check("f spawns: 3 Raptor + 1 TRex", sorted(s for s, _, _ in pl["spawns"]) == ["Raptor", "Raptor", "Raptor", "TRex"])
# (g) no land beyond +-940
x, z = G.grid_xz()
landm = (surf != G.SEA) & (surf != G.SHALLOWS)  # shallows = the sea shelf (top -2.2), as v3
check("g land inside +-940", float(max(np.abs(x[landm]).max(), np.abs(z[landm]).max())) <= 940 + G.CELL / 2)
# (h) every cell inside +-1024 is ground or sea (no holes: sea cells get the seabed, land cells a block)
check("h no ground holes", bool(((surf == G.SEA) | (top > G.BOTTOM)).all()))
# (i) model budget: trees + spires (v3: 357 trees); ground blocks
# v1.1: part estimate (installer part counts per model: jungle 26, coconut palm ~30, redwood 11, mangrove 11, pine 7,
#   ice spire 4, boulder ~1.5, log / stump 1, tall-grass patch ~64 blades) + ground + wade + sea; cap 20 000 (Island 3.4: 18 619
#   before the ambush grass)
COST = {"jungle": 26, "palm": 30, "redwood": 11, "mangrove": 11, "pine": 7}
est = sum(COST[t[0]] for t in pl["trees"]) + 4 * len(pl["spires"]) + 1.5 * len(pl["boulders"]) + len(pl["logs"])
est += 64 * len(pl["patches"]) + len(G.ground_rects(surf, top)) + len(G.wade_rects(surf, aux)) + 24
check("i estimated parts <= 20000", est <= 20000, str(int(est)))
check("i ground blocks <= 5000", len(G.ground_rects(surf, top)) <= 5000, str(len(G.ground_rects(surf, top))))
# v1.1: nothing placed on a path or in a Hardpoint pad
bad = 0
for (k, x, z, _t, _y) in pl["trees"]:
    i, j = G.cell_of(x, z)
    bad += int(surf[j, i] == G.PATH or aux["pad"][j, i])
check("l no tree on a path or a pad", bad == 0, str(bad))
check("l 3 landmarks + Frost Crown placed", sum(1 for t in pl["trees"] if t[3] >= 2.9) == 2 and any(s[2] >= 80 for s in pl["spires"]))
# (j) creek / pool tops -0.4 (dry for water tests at -0.8, no Hardpoint spawn at y < 0)
wet = (surf == G.CREEK) | aux["pool"]
check("j wading beds at -0.4", bool(np.all(np.abs(top[wet] + 0.4) < 1e-6)))
# (k) nine tall-grass fields, mesa fields inside the Raptor zone
check("k 9 fields", len(pl["fields"]) == 9, str(len(pl["fields"])))
print("FAILED:", fails if fails else "none")
sys.exit(1 if fails else 0)
