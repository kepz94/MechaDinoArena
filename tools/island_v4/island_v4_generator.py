#!/usr/bin/env python3
"""Island v4 generator v1.0 (Mecha Dino Arena) -> tools/island_v4/payloads/*.luau, manifest.json, preview.png

Builds the data for Workspace.DinoIsland 4.0, the Biome Wheel (MDA-673, plan docs/plans/ISLAND_V4_BIOME_WHEEL_v1.0.md
Task 1, mockup docs/mockups/island_map_v0.2.html). Kepu 2026-12-15: "Let's go with the biome wheel"; picks "Shallow
wading water", "Medium lookout" (Titan Peak), "Stages", "Add props now".

Same grid and contract as island_v3_generator 1.3 (128 x 128 cells of 16 studs over x, z in [-1024, 1024]; x east,
z south; ground blocks run from BOTTOM to their top; payloads = "local STAGE, DATA = ..." + sections of the installer,
here tools/island_v4_install.luau). island_v3 tools are not touched.

Layout (angles: atan2(z, x) in degrees, 0 = east, 90 = south):
  coast    R(a) = 915 + noise (+-34), at least 930 around the spawn beach (a 66..102); land cells also inside
           |x|, |z| <= 940 (IslandHalfSize). Islet Point: a sand spit (half width 70) from (560, 560) to (790, 790), so
           the portal islet bridge (ISLAND_HUB build: lands at (782, 782)) still meets sand.
  wedges   Frost Horns -126..-54 (SNOW), Redwood Giants -54..18 (REDWOOD, dark grass), Red Mesa 18..90 (MESA),
           Fern Jungle 90..162 (FOREST), Mangrove Swamp 162..234 (MUD).
  sand     land within 2 cells of the sea; shallows = sea within 3 cells of land (top -2.2), as v3.
  peak     Titan Peak at (0, 0): RockGround, footprint r <= PEAK_R (170), plateau r <= PEAK_TOP_R (40) at PEAK_TOP (90),
           rings PEAK_STEP (12) lower per 16 studs out (a raptor clears 12, never 14: tools/mountain_steps_v1.luau).
  creeks   5 creeks on the wedge borders from r 190 to the sea, half width CREEK_HALF (24): ground "Creek", top -0.4,
           with a WadeWater surface (installer); -0.4 is above every water test's -0.8 (dry, no swim) and below
           HardpointServer's dry y >= 0 (no Hardpoint spawn spot in a creek).
  swamp    MUD top 0; pools (MUD, top -0.4, WadeWater) where noise > POOL_CUT, 3+ cells from creeks / the sea / pads.
  mesas    MESA_TABLES: terraced tables (core top T, then rings of 8 lower every 16 studs).
  pads     LAYOUT_C points (HardpointRules 1.4): ground within PAD_R (60) flattened and pinned, no creek / pool / tree.
  hills    snow 0..6, redwood 0..20, jungle 0..16, mesa floor 0..4, mud 0; walkable relaxation (2-stud steps).
Placements: 9 tall-grass fields (jungle 3, swamp 2, redwood 2, mesa 2, z <= 560 on the mesa), redwood giants,
  jungle trees, mangroves, coconut palms (beach), ice spires (frost), boulders; bot spawns 3 Raptor (redwood 2, mesa 1,
  all in Territory's Raptor zone) + 1 TRex (jungle), each > 300 from the player spawn; player spawn (88, -0.4, 904).
"""
import math, os, json
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

VERSION = "1.0"
VERSION = "1.1"           # v1.1 natural placement (see the header)
ISLAND_VERSION = "4.1"
ROOT = os.path.dirname(os.path.abspath(__file__))
OUT_DIR = os.path.join(ROOT, "payloads")
PREVIEW = os.path.join(ROOT, "preview.png")
INSTALLER = os.path.join(os.path.dirname(ROOT), "island_v4_install.luau")

CELL, N = 16, 128
HALF = N * CELL // 2          # 1024
SEED = 11
BOTTOM = -50.0
LAND_HALF = 940               # IslandHalfSize
SPAWN = (88.0, 904.0)         # Territory.SPAWN / IslandSpawnPos
SPAWN_SAFE = 300              # Territory.SPAWN_SAFE
BRIDGE_END = (782.0, 782.0)   # PortalIslet bridge landing (ISLAND_HUB build notes)
SPIT = ((560.0, 560.0), (790.0, 790.0), 70.0)

SEA, SHALLOWS, SAND, SNOW, REDWOOD, MESA, FOREST, MUD, ROCK, CREEK, MEADOW, PATH = range(12)
NAMES = ["Sea", "Shallows", "Sand", "Snow", "Redwood", "Mesa", "Forest", "Mud", "Rock", "Creek", "Meadow", "Path"]
# installer ground kinds (island_v4_install): 1 Grass, 2 Meadow, 3 RockGround, 4 Sand, 5 Shallows, 8 Snow, 9 Mesa,
# 10 Mud, 11 Creek, 12 Grass (redwood, dark)
KIND_ID = {FOREST: 1, MEADOW: 2, ROCK: 3, SAND: 4, SHALLOWS: 5, SNOW: 8, MESA: 9, MUD: 10, CREEK: 11, REDWOOD: 12, PATH: 13}

WEDGES = [("Frost Horns", -126, -54, SNOW), ("Redwood Giants", -54, 18, REDWOOD), ("Red Mesa", 18, 90, MESA),
          ("Fern Jungle", 90, 162, FOREST), ("Mangrove Swamp", 162, 234, MUD)]
BORDERS = [-54, 18, 90, 162, 234]
CREEK_ANGLE = {90: 96}       # the south creek runs 6 degrees west of its border so it meets the sea west of the spawn beach
LAYOUT_C = [("Frost Horns", 0, -380), ("Redwood Giants", 330, -210), ("Red Mesa", 240, 320),
            ("Fern Jungle", -250, 300), ("Mangrove Swamp", -360, -120)]

PEAK_R, PEAK_TOP_R, PEAK_TOP, PEAK_STEP = 170, 40, 90, 12
CREEK_HALF, CREEK_FROM = 24, 190
POOL_CUT = 0.55
PAD_R = 60
MESA_TABLES = [(286, 165, 34, 24, 1.6, 30), (450, 560, 44, 32, 1.3, -20), (150, 520, 30, 16, 1.8, 70),
               (560, 330, 48, 48, 1.2, 10), (660, 130, 30, 24, 1.5, -50), (380, 430, 20, 16, 1.0, 0)]  # x, z, core r, top, stretch, rot
# v1.1 (natural placement; Kepu 2026-12-15 15:53 "Everything is too evenly spaced out, nothing looks natural", 15:54 "Use actual
# game design practices"). Practices and where they live:
#   cluster, don't scatter: dense/sparse areas, rocks in clusters, water first (gamedeveloper.com "Art tips for building
#     forests") -> GROVES (dense older cores, younger edges), clearings where dens < 0.38, OUTCROPS, creeks laid before trees,
#     RIPARIAN trees and bank stones along the creeks, DEADWOOD (fallen logs and stumps);
#   landmarks visible from a distance, distinct POIs (Epic, "Level design best practices in Fortnite Creative") ->
#     LANDMARK_TREES / LANDMARK_SPIRES / the 48-stud Great Butte, one per biome, plus Titan Peak;
#   flow and main thoroughfares (Epic) -> paths: spawn -> the south points, a ring road through the five points, each point
#     -> the foot of Titan Peak (ground "Path", kept clear of props);
#   clear cover, 3-5 engagement points, limit long sightlines (Epic) -> COVER_N pieces (big rock or log) around every point;
#   terrain variety / microenvironments (PUBG map design, gamedeveloper.com) -> ragged coast (COAST_WAVES), wandering biome
#     borders (BORDER_WARP), clearings / outcrops / hummocks inside biomes, two-scale hills (HILL_MAX_BY).
COAST_BASE = 868
COAST_WAVES = [(2, 30), (3, 26), (5, 18), (7, 12), (11, 7), (17, 4)]
BORDER_WARP = 16
PATH_HALF = 11
CREEK_HALF_MIN, CREEK_HALF_MAX = 14, 26
HILL_MAX_BY = {SNOW: 12, REDWOOD: 26, FOREST: 18, MESA: 6, MUD: 2, MEADOW: 8, ROCK: 10}
TREE_R = {"redwood": 13, "jungle": 9, "mangrove": 11, "palm": 5, "pine": 6}
LANDMARK_TREES = [("redwood", 560, -380, 3.0), ("mangrove", -600, -250, 3.0)]   # Elder Redwood, Grand Mangrove
LANDMARK_SPIRES = [(-150, -600, 88), (-128, -590, 70), (-166, -578, 62), (-140, -626, 55)]   # the Frost Crown
GROVES = [(REDWOOD, ["redwood", "pine", "jungle"], 150, 5, 14), (FOREST, ["jungle", "palm", "jungle"], 120, 5, 14),
          (MUD, ["mangrove", "jungle"], 140, 4, 10), (SNOW, ["pine", "pine"], 230, 3, 8)]
LONERS = [(REDWOOD, "redwood", 140, 0.35), (FOREST, "jungle", 120, 0.35), (MUD, "mangrove", 130, 0.4), (SNOW, "pine", 160, 0.3),
          (MESA, "palm", 200, 0.25)]
RIPARIAN = {FOREST: "jungle", REDWOOD: "pine", MUD: "mangrove", SNOW: "pine", MESA: "palm", MEADOW: "jungle"}
OUTCROPS = [(MESA, 10, 14), (SNOW, 6, 12), (REDWOOD, 5, 12), (FOREST, 4, 10), (MUD, 3, 10)]
DEADWOOD = [(REDWOOD, 22), (FOREST, 14), (MUD, 10), (SNOW, 5)]
COVER_N = 4
MESA_RING, MESA_TIER = 16, 8

GRASS_R, GRASS_SPACING = 15, 24
FIELD_QUOTA = [(FOREST, 3), (MUD, 2), (REDWOOD, 2), (MESA, 2)]
PATCHES_PER_FIELD = 6
SPACING = {"redwood": 78, "jungle": 52, "mangrove": 86, "palm": 90, "spire": 120}
PALM_MAX = 60

INFO = {}


def grid_xz():
    jj, ii = np.mgrid[0:N, 0:N]
    return -HALF + (ii + 0.5) * CELL, -HALF + (jj + 0.5) * CELL


def cell_center(i, j):
    return -HALF + (i + 0.5) * CELL, -HALF + (j + 0.5) * CELL


def cell_of(x, z):
    i = int(math.floor((x + HALF) / CELL))
    j = int(math.floor((z + HALF) / CELL))
    return min(N - 1, max(0, i)), min(N - 1, max(0, j))


def value_noise(seed, scale, octaves=3):
    rng = np.random.RandomState(seed)
    out = np.zeros((N, N))
    amp, total = 1.0, 0.0
    for o in range(octaves):
        s = scale / (2 ** o)
        k = int(math.ceil(N / s)) + 2
        lattice = rng.rand(k, k)
        jj, ii = np.mgrid[0:N, 0:N] / s
        j0, i0 = np.floor(jj).astype(int), np.floor(ii).astype(int)
        fj, fi = jj - j0, ii - i0
        fj, fi = fj * fj * (3 - 2 * fj), fi * fi * (3 - 2 * fi)
        a = lattice[j0, i0] * (1 - fi) + lattice[j0, i0 + 1] * fi
        b = lattice[j0 + 1, i0] * (1 - fi) + lattice[j0 + 1, i0 + 1] * fi
        out += amp * (a * (1 - fj) + b * fj)
        total += amp
        amp *= 0.5
    return out / total


def wedge_of_angle(a):
    a = (a + 126) % 360 - 126       # -126 .. 234
    for (_, a0, a1, kind) in WEDGES:
        if a0 <= a < a1:
            return kind
    return WEDGES[-1][3]


def seg_dist(x, z, a, b):
    (ax, az), (bx, bz) = a, b
    dx, dz = bx - ax, bz - az
    t = np.clip(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
    return np.hypot(x - (ax + t * dx), z - (az + t * dz))


def creek_line(a, k=0):
    """v1.1: centre line of the creek on border angle a, every 8 studs from CREEK_FROM out past the coast: two meander
    waves (8 and 4 degrees) and a width that breathes between CREEK_HALF_MIN and CREEK_HALF_MAX. Returns [(x, z, half)]."""
    rng = np.random.RandomState(SEED + 50 + k)
    p1, p2, p3 = rng.rand(3) * 2 * math.pi
    pts = []
    for t in np.arange(CREEK_FROM, 1000, 8.0):
        th = math.radians(a + 8.0 * math.sin(t / 130.0 + p1) + 4.0 * math.sin(t / 53.0 + p2))
        half = CREEK_HALF_MIN + (CREEK_HALF_MAX - CREEK_HALF_MIN) * (0.5 + 0.5 * math.sin(t / 170.0 + p3))
        cx, cz = t * math.cos(th), t * math.sin(th)
        for (_, px, pz) in LAYOUT_C:      # bend around a Hardpoint pad (never through it)
            dd = math.hypot(cx - px, cz - pz)
            need = PAD_R + half + 10
            if dd < need:
                ux, uz = ((cx - px) / dd, (cz - pz) / dd) if dd > 1e-6 else (1.0, 0.0)
                cx, cz = px + ux * need, pz + uz * need
        pts.append((cx, cz, half))
    return pts


def path_line(a, b, k):
    """v1.1: a dirt path from a to b that wanders (sideways offset = two sines that fade to 0 at both ends)."""
    rng = np.random.RandomState(SEED + 70 + k)
    p1, p2 = rng.rand(2) * 2 * math.pi
    (ax, az), (bx, bz) = a, b
    L = math.hypot(bx - ax, bz - az)
    nx, nz = -(bz - az) / L, (bx - ax) / L
    pts = []
    for s in np.arange(0, L + 8, 8.0):
        u = min(1.0, s / L)
        off = math.sin(math.pi * u) * (28 * math.sin(s / 90.0 + p1) + 12 * math.sin(s / 37.0 + p2))
        pts.append((ax + (bx - ax) * u + nx * off, az + (bz - az) * u + nz * off))
    return pts


def build_layout():
    x, z = grid_xz()
    r = np.hypot(x, z)
    ang = np.degrees(np.arctan2(z, x))
    th = np.radians(ang)
    rng = np.random.RandomState(SEED)
    # v1.1 coast: six waves of falling size (coves and headlands), capped inside +-940, the spawn beach kept out to 930
    R = np.full((N, N), COAST_BASE)
    for (k, amp) in COAST_WAVES:
        R = R + amp * np.sin(k * th + rng.rand() * 2 * math.pi)
    R = np.minimum(R, 935)
    R = np.where((ang > 66) & (ang < 102), np.maximum(R, 930), R)
    land = (r <= R) & (np.abs(x) <= LAND_HALF) & (np.abs(z) <= LAND_HALF)
    spit = seg_dist(x, z, SPIT[0], SPIT[1]) <= SPIT[2]
    land |= spit & (np.abs(x) <= LAND_HALF) & (np.abs(z) <= LAND_HALF)
    lab, n = ndi.label(land)
    if n > 1:                                        # keep the main island only
        sizes = ndi.sum(land, lab, range(1, n + 1))
        land = lab == (1 + int(np.argmax(sizes)))
    surf = np.full((N, N), SEA)
    # v1.1 ecotones: the wedge edges wander (noise + a radial wave), so biomes meet in ragged, blended borders
    warp = BORDER_WARP * (2 * value_noise(SEED + 21, 9, octaves=2) - 1) + 6.0 * np.sin(r / 70.0)
    wedge = np.vectorize(wedge_of_angle)(ang + warp)
    surf[land] = wedge[land]
    sea = ~land
    dist_sea = ndi.distance_transform_edt(~sea)
    dist_land = ndi.distance_transform_edt(sea)
    peak_rough = r * (1 + 0.14 * np.sin(3 * th + 0.7) + 0.07 * np.sin(7 * th + 2.1))
    peak = (peak_rough <= PEAK_R) & land
    # v1.1 ground variety inside each biome: clearings (meadow) in the forests, rock outcrops in snow and mesa, grass hummocks
    # in the swamp
    pv = value_noise(SEED + 23, 6, octaves=2)
    surf[land & np.isin(surf, (FOREST, REDWOOD)) & (pv > 0.70)] = MEADOW
    surf[land & (surf == SNOW) & (pv > 0.76)] = ROCK
    surf[land & (surf == MESA) & (pv > 0.80)] = ROCK
    surf[land & (surf == MUD) & (pv > 0.72)] = FOREST
    surf[land & (dist_sea <= 2) & ~peak] = SAND
    surf[spit & land] = SAND
    surf[sea & (dist_land <= 3)] = SHALLOWS
    surf[peak] = ROCK
    # creeks (laid first, the forest is grown around them)
    creek = np.zeros((N, N), bool)
    for k, a in enumerate(BORDERS):
        for (cx, cz, half) in creek_line(CREEK_ANGLE.get(a, a), k):
            creek |= np.hypot(x - cx, z - cz) <= half
    creek &= land & ~(r <= PEAK_R + 10)
    surf[creek] = CREEK
    pad = np.zeros((N, N), bool)
    for (_, px, pz) in LAYOUT_C:
        pad |= np.hypot(x - px, z - pz) <= PAD_R
    assert not (pad & creek).any(), "a creek runs through a Hardpoint pad"
    # v1.1 paths (flow): spawn beach -> the two south points; a ring road through all five points; every point -> the foot of
    # Titan Peak. Paths keep the ground height (no fixed level), creeks win where they cross (fords).
    path = np.zeros((N, N), bool)
    pc = [(px, pz) for (_, px, pz) in LAYOUT_C]
    segs = [(SPAWN, pc[2]), (SPAWN, pc[3])]
    for i in range(5):
        segs.append((pc[i], pc[(i + 1) % 5]))
        L = math.hypot(*pc[i])
        segs.append((pc[i], (pc[i][0] / L * (PEAK_R + 25), pc[i][1] / L * (PEAK_R + 25))))
    for k, (a, b) in enumerate(segs):
        for (px, pz) in path_line(a, b, k):
            path |= np.hypot(x - px, z - pz) <= PATH_HALF
    path &= land & ~creek & ~peak & ~np.isin(surf, (SAND, SEA, SHALLOWS))
    dist_creek = ndi.distance_transform_edt(~creek)
    dist_pad = ndi.distance_transform_edt(~pad)
    pn = value_noise(SEED + 3, 5, octaves=2)
    pool = (surf == MUD) & (pn > POOL_CUT) & (dist_creek > 3) & (dist_sea > 3) & (dist_pad > 2) & ~path
    # heights (v1.1: two noise scales; bigger relief per biome)
    hills = np.clip((0.65 * value_noise(SEED + 1, 26) + 0.35 * value_noise(SEED + 2, 9) - 0.28) / 0.55, 0, 1)
    target = np.zeros((N, N))
    for kind, top_h in HILL_MAX_BY.items():
        m = surf == kind
        target[m] = (hills * top_h)[m]
    target = np.floor(target / 2) * 2
    pinned = np.zeros((N, N), bool)
    # Titan Peak: rough rings (no neighbour step over PEAK_STEP, enforced below)
    ring = np.ceil(np.maximum(0, peak_rough - PEAK_TOP_R) / 16.0)
    target[peak] = np.maximum(0, PEAK_TOP - PEAK_STEP * ring)[peak]
    # mesa tables: rotated, stretched, ragged outlines; terraces of MESA_TIER every MESA_RING studs
    tables = np.zeros((N, N), bool)
    for k, (tx, tz, rc, T, stretch, rot) in enumerate(MESA_TABLES):
        trng = np.random.RandomState(SEED + 90 + k)
        q1, q2 = trng.rand(2) * 2 * math.pi
        c, s_ = math.cos(math.radians(rot)), math.sin(math.radians(rot))
        u, v = (x - tx) * c + (z - tz) * s_, -(x - tx) * s_ + (z - tz) * c
        a_ = np.arctan2(v, u)
        d = np.hypot(u / stretch, v) / (1 + 0.18 * np.sin(3 * a_ + q1) + 0.1 * np.sin(5 * a_ + q2))
        kk = np.ceil(np.maximum(0, d - rc) / MESA_RING)
        h = T - MESA_TIER * kk
        m = (h > 0) & land & np.isin(surf, (MESA, ROCK)) & ~creek & ~path & ~pad
        target[m] = np.maximum(target[m], h[m])
        tables |= m
    # pads: flat at the lowest target inside, pinned
    for (_, px, pz) in LAYOUT_C:
        m = (np.hypot(x - px, z - pz) <= PAD_R) & land
        target[m] = float(np.floor(target[m].min() / 2) * 2)
        pinned |= m
    fixed = np.isin(surf, (SEA, SHALLOWS, SAND, CREEK)) | pool
    target[fixed] = 0
    # peak cap: lower peak cells until no neighbour is more than PEAK_STEP below (any direction)
    for _ in range(60):
        p = np.pad(target, 1, constant_values=0)
        nb = np.minimum(np.minimum(p[:-2, 1:-1], p[2:, 1:-1]), np.minimum(p[1:-1, :-2], p[1:-1, 2:]))
        new = np.where(peak, np.minimum(target, nb + PEAK_STEP), target)
        if np.array_equal(new, target):
            break
        target = new
    pinned |= peak | tables
    h = target.copy()
    for _ in range(400):
        p = np.pad(h, 1, constant_values=0)
        nb = np.minimum(np.minimum(p[:-2, 1:-1], p[2:, 1:-1]), np.minimum(p[1:-1, :-2], p[1:-1, 2:]))
        new = np.where(fixed, 0, np.where(pinned, target, np.minimum(h, nb + 2.0)))
        if np.array_equal(new, h):
            break
        h = new
    top = np.full((N, N), BOTTOM)
    top[land] = h[land]
    top[surf == SAND] = -0.4
    top[surf == CREEK] = -0.4
    top[pool] = -0.4
    top[surf == SHALLOWS] = -2.2
    surf[path] = PATH
    INFO.update(creek_cells=int(creek.sum()), pool_cells=int(pool.sum()), peak_cells=int(peak.sum()),
                table_cells=int(tables.sum()), path_cells=int(path.sum()))
    return surf, top, dict(pool=pool, creek=creek, pad=pad, path=path, dist_sea=dist_sea, dist_creek=dist_creek, land=land)


def poisson(rng, ok, spacing, tries=30000, existing=(), box=None):
    pts, gs, grid = [], 16.0, {}
    maxr = spacing
    for (ex, ez, esp) in existing:
        grid.setdefault((int(ex // gs), int(ez // gs)), []).append((ex, ez, esp))
        maxr = max(maxr, esp)
    reach = int(math.ceil(maxr / gs)) + 1
    x0, x1, z0, z1 = box or (-HALF, HALF, -HALF, HALF)

    def blocked(x, z):
        gi, gj = int(x // gs), int(z // gs)
        for di in range(-reach, reach + 1):
            for dj in range(-reach, reach + 1):
                for (px, pz, pr) in grid.get((gi + di, gj + dj), ()):
                    if (px - x) ** 2 + (pz - z) ** 2 < pr * pr:
                        return True
        return False
    for _ in range(tries):
        x, z = rng.uniform(x0, x1), rng.uniform(z0, z1)
        if not ok(x, z) or blocked(x, z):
            continue
        pts.append((x, z))
        grid.setdefault((int(x // gs), int(z // gs)), []).append((x, z, spacing))
    return pts


class Spacer:
    """Keep-out registry: add(x, z, r); free(x, z, r) -> no registered circle closer than r + its own radius."""
    def __init__(self):
        self.g = {}

    def add(self, x, z, r):
        self.g.setdefault((int(x // 32), int(z // 32)), []).append((x, z, r))

    def free(self, x, z, r):
        gi, gj = int(x // 32), int(z // 32)
        for di in range(-4, 5):
            for dj in range(-4, 5):
                for (px, pz, pr) in self.g.get((gi + di, gj + dj), ()):
                    if (px - x) ** 2 + (pz - z) ** 2 < (r + pr) ** 2:
                        return False
        return True


def in_zone(species, x, z):
    """Territory 1.1 inside(): TRex x <= -40; Raptor x >= 40 and z <= 560; both not within 300 of the spawn."""
    near = (x - SPAWN[0]) ** 2 + (z - SPAWN[1]) ** 2 < SPAWN_SAFE ** 2
    if species == "TRex":
        return x <= -40 and not near
    return x >= 40 and z <= 560 and not near


def place(surf, top, aux):
    """v1.1 placement, by the practices in the header: groves with dense cores and thin edges (older, bigger trees in the
    middle), clearings left open, riparian trees along the creeks, mixed species at the biome edges, rock outcrops and creek-
    bank rocks, fallen logs and stumps, one landmark per biome, 3-5 cover pieces around every Hardpoint point, paths kept clear."""
    rng = np.random.RandomState(SEED + 10)
    pool, creek, pad, path = aux["pool"], aux["creek"], aux["pad"], aux["path"]
    dens = value_noise(SEED + 31, 7, octaves=2)

    def S(x, z):
        i, j = cell_of(x, z)
        return surf[j, i], top[j, i], pool[j, i], creek[j, i], pad[j, i], aux["dist_sea"][j, i], aux["dist_creek"][j, i], path[j, i], dens[j, i]

    def near_point(x, z, d):
        return any((x - px) ** 2 + (z - pz) ** 2 < d * d for (_, px, pz) in LAYOUT_C)

    def clear_ring(x, z, rr, kinds):
        ts = []
        for dx in (-rr, 0, rr):
            for dz in (-rr, 0, rr):
                s, t, pl_, cr, _pd, _ds, _dc, pa = S(x + dx, z + dz)[:8]
                if s not in kinds or pl_ or cr or pa:
                    return False
                ts.append(t)
        return max(ts) - min(ts) <= 4

    sp = Spacer()
    for (_, px, pz) in LAYOUT_C:
        sp.add(px, pz, PAD_R + 6)
    sp.add(SPAWN[0], SPAWN[1], 60)
    sp.add(BRIDGE_END[0], BRIDGE_END[1], 50)

    # 1. tall-grass fields: organic blobs (each patch grows off a random earlier patch of the field)
    fields = []
    for (kind, quota) in FIELD_QUOTA:
        def centre_ok(x, z, kind=kind):
            if math.hypot(x, z) < 260 or near_point(x, z, 130):
                return False
            if kind == MESA and not (x >= 40 and z <= 560):
                return False
            if (x - SPAWN[0]) ** 2 + (z - SPAWN[1]) ** 2 < 380 ** 2:
                return False
            return clear_ring(x, z, 45, (kind, MEADOW)) and S(x, z)[5] > 4
        cands = poisson(rng, centre_ok, 220, tries=20000, existing=[(fx, fz, 220) for f in fields for (fx, fz) in f[:1]])
        assert len(cands) >= quota, f"only {len(cands)} field spots in {NAMES[kind]}"
        for (cx, cz) in cands[:quota]:
            f = [(cx, cz)]
            want = int(rng.randint(5, 9))
            for _ in range(400):
                if len(f) >= want:
                    break
                bx, bz = f[rng.randint(len(f))]
                a, d = rng.uniform(0, 2 * math.pi), rng.uniform(18, 26)
                nx, nz = bx + math.cos(a) * d, bz + math.sin(a) * d
                if clear_ring(nx, nz, GRASS_R, (kind, MEADOW)) and all((nx - p[0]) ** 2 + (nz - p[1]) ** 2 >= 18 ** 2 for p in f):
                    f.append((nx, nz))
            fields.append(f)
    patches = [p for f in fields for p in f]
    for (x, z) in patches:
        rr = GRASS_R + 4
        for dx in range(-rr, rr + 1, 4):
            for dz in range(-rr, rr + 1, 4):
                if dx * dx + dz * dz <= rr * rr:
                    i, j = cell_of(x + dx, z + dz)
                    if surf[j, i] in (FOREST, REDWOOD):
                        surf[j, i] = MEADOW
        sp.add(x, z, GRASS_R + 6)

    def ground(x, z, kinds, min_sea=2.0, min_creek=1.6):
        s, t, pl_, cr, pd, ds, dc, pa, dn = S(x, z)
        return (s in kinds and not cr and not pd and not pa and ds >= min_sea and dc >= min_creek
                and math.hypot(x, z) > PEAK_R + 25 and abs(x) < 930 and abs(z) < 930)

    trees, logs, boulders, spires = [], [], [], []

    def add_tree(kind, x, z, t, yaw=None, r=None):
        rr = r or TREE_R[kind]
        if not sp.free(x, z, rr):
            return False
        sp.add(x, z, rr)
        trees.append((kind, x, z, round(float(t), 2), round(float(rng.uniform(0, 360) if yaw is None else yaw))))
        return True

    # 2. landmarks (visible from far, one per biome) first, so nothing crowds them
    for (kind, x, z, t) in LANDMARK_TREES:
        add_tree(kind, x, z, t, r=TREE_R[kind] * 2.2)
    for (x, z, h) in LANDMARK_SPIRES:
        spires.append((x, z, h, round(float(rng.uniform(0, 360)))))
        sp.add(x, z, 10)

    # 3. groves: dense, older cores; thinner, younger edges; mixed species near biome borders
    for (biome, kinds_mix, spacing, gmin, gmax) in GROVES:
        def gok(x, z, biome=biome):
            return ground(x, z, (biome,)) and S(x, z)[8] > 0.38
        for (gx, gz) in poisson(rng, gok, spacing, tries=20000):
            n = int(gmin + (gmax - gmin) * S(gx, gz)[8])
            sigma = 18 + 30 * rng.rand()
            for _ in range(n * 6):
                if n <= 0:
                    break
                dx, dz = rng.normal(0, sigma), rng.normal(0, sigma)
                x, z = gx + dx, gz + dz
                if not ground(x, z, (biome, MEADOW, FOREST, REDWOOD, MUD, SNOW)):
                    continue
                d01 = min(1.0, math.hypot(dx, dz) / (2.2 * sigma))
                kind = kinds_mix[0] if rng.rand() < (0.85 - 0.45 * d01) else kinds_mix[rng.randint(len(kinds_mix))]
                if add_tree(kind, x, z, max(0.0, min(1.0, 1.0 - d01 + rng.uniform(-0.2, 0.2)))):
                    n -= 1
    # 4. lone trees out in the open (few), riparian trees along the creeks
    for (biome, kind, spacing, prob) in LONERS:
        for (x, z) in poisson(rng, lambda x, z, b=biome: ground(x, z, (b, MEADOW)), spacing, tries=8000):
            if rng.rand() < prob:
                add_tree(kind, x, z, rng.uniform(0.2, 0.8))
    for k, a in enumerate(BORDERS):
        for (cx, cz, half) in creek_line(CREEK_ANGLE.get(a, a), k)[::4]:
            if rng.rand() > 0.45:
                continue
            side = 1 if rng.rand() < 0.5 else -1
            L = math.hypot(cx, cz) or 1
            off = (half + rng.uniform(10, 26)) * side
            x, z = cx + (-cz / L) * off, cz + (cx / L) * off
            s = S(x, z)[0]
            kind = RIPARIAN.get(s)
            if kind and ground(x, z, (s,), min_creek=0.8):
                add_tree(kind, x, z, rng.uniform(0.1, 0.7))
    # 5. beach palms in small leaning clumps
    def beach(x, z):
        s, t, pl_, cr, pd, ds = S(x, z)[:6]
        return s == SAND and not cr and ds <= 1.8 and (x - BRIDGE_END[0]) ** 2 + (z - BRIDGE_END[1]) ** 2 > 60 ** 2
    for (bx, bz) in poisson(rng, beach, 150, tries=20000):
        for _ in range(int(rng.randint(1, 4))):
            x, z = bx + rng.normal(0, 12), bz + rng.normal(0, 12)
            if beach(x, z):
                add_tree("palm", x, z, rng.uniform(0, 1), yaw=math.degrees(math.atan2(-x, -z)) + rng.uniform(-35, 35))
    # 6. rocks: outcrops (one big stone + smaller ones), creek-bank stones, ice-spire clusters, fallen logs and stumps
    def boulder(x, z, big):
        sx = rng.uniform(9, 16) if big else rng.uniform(3, 8)
        b = (x, z, (sx, sx * rng.uniform(0.45, 0.8), sx * rng.uniform(0.6, 1.0)), float(rng.uniform(0, 90)),
             int(rng.rand() < 0.5), int(big and rng.rand() < 0.6))
        boulders.append(b)
        sp.add(x, z, sx * 0.6)
    for (biome, count, spread) in OUTCROPS:
        for (ox, oz) in poisson(rng, lambda x, z, b=biome: ground(x, z, (b, ROCK)), 170, tries=8000)[:count]:
            if not sp.free(ox, oz, 10):
                continue
            boulder(ox, oz, True)
            for _ in range(int(rng.randint(2, 6))):
                x, z = ox + rng.normal(0, spread), oz + rng.normal(0, spread)
                if ground(x, z, (biome, ROCK, MEADOW)) and sp.free(x, z, 3):
                    boulder(x, z, False)
    for k, a in enumerate(BORDERS):
        for (cx, cz, half) in creek_line(CREEK_ANGLE.get(a, a), k)[2::6]:
            if rng.rand() > 0.5:
                continue
            L = math.hypot(cx, cz) or 1
            off = (half + rng.uniform(2, 8)) * (1 if rng.rand() < 0.5 else -1)
            x, z = cx + (-cz / L) * off, cz + (cx / L) * off
            if ground(x, z, (SNOW, REDWOOD, MESA, FOREST, MUD, MEADOW, ROCK), min_creek=0.3) and sp.free(x, z, 3):
                boulder(x, z, False)
    for (sx_, sz_) in poisson(rng, lambda x, z: ground(x, z, (SNOW, ROCK)), 190, tries=8000):
        for _ in range(int(rng.randint(2, 6))):
            x, z = sx_ + rng.normal(0, 16), sz_ + rng.normal(0, 16)
            if ground(x, z, (SNOW, ROCK)) and sp.free(x, z, 6):
                spires.append((x, z, round(float(rng.uniform(14, 48)), 1), round(float(rng.uniform(0, 360)))))
                sp.add(x, z, 6)
    for (biome, count) in DEADWOOD:
        for (x, z) in poisson(rng, lambda x, z, b=biome: ground(x, z, (b, MEADOW)), 60, tries=8000)[:count]:
            if not sp.free(x, z, 8):
                continue
            stump = rng.rand() < 0.35
            ln = rng.uniform(3, 6) if stump else rng.uniform(16, 34)
            logs.append((x, z, round(float(ln), 1), round(float(rng.uniform(2.6, 4.6)), 1), round(float(rng.uniform(0, 180))), int(stump),
                         int(biome == REDWOOD)))
            sp.add(x, z, 6 if stump else ln / 2)
    # 7. cover around every Hardpoint point: COVER_N pieces 58-88 studs out, spread around (never on a path)
    for (_, px, pz) in LAYOUT_C:
        base = rng.uniform(0, 2 * math.pi)
        placed = 0
        for k in range(COVER_N * 8):
            if placed >= COVER_N:
                break
            a = base + placed * 2 * math.pi / COVER_N + rng.uniform(-0.35, 0.35)
            d = rng.uniform(58, 88)
            x, z = px + math.cos(a) * d, pz + math.sin(a) * d
            s, t, pl_, cr, pd, ds, dc, pa = S(x, z)[:8]
            if pa or cr or pl_ or s in (SEA, SHALLOWS, SAND) or ds < 2:
                continue
            if rng.rand() < 0.5 and s not in (SNOW, ROCK):
                logs.append((x, z, round(float(rng.uniform(20, 30)), 1), round(float(rng.uniform(3.6, 4.8)), 1),
                             round(math.degrees(a) + 90 + float(rng.uniform(-20, 20))), 0, int(s == REDWOOD)))
            else:
                boulder(x, z, True)
            placed += 1

    # 8. bot spawns: next to a field, inside the species' Territory zone
    def field_spawn(f, species):
        cx = sum(p[0] for p in f) / len(f)
        cz = sum(p[1] for p in f) / len(f)
        for _ in range(4000):
            a = rng.uniform(0, 2 * math.pi)
            rr = rng.uniform(GRASS_R + 30, GRASS_R + 90)
            x, z = cx + math.cos(a) * rr, cz + math.sin(a) * rr
            s, t, pl_, cr, pd, ds = S(x, z)[:6]
            if s in (FOREST, REDWOOD, MESA, MUD, MEADOW, PATH) and not pl_ and not cr and t <= 24 and ds >= 3 and in_zone(species, x, z):
                if all((x - p[0]) ** 2 + (z - p[1]) ** 2 > (GRASS_R + 4) ** 2 for p in patches) and sp.free(x, z, 6):
                    return (x, z)
        raise AssertionError("no bot spawn spot")
    fk = []
    for (kind, quota) in FIELD_QUOTA:
        fk += [kind] * quota
    pick = {"Raptor": [i for i, k in enumerate(fk) if k == REDWOOD] + [i for i, k in enumerate(fk) if k == MESA][:1],
            "TRex": [i for i, k in enumerate(fk) if k == FOREST][:1]}
    spawns = [("Raptor", *field_spawn(fields[i], "Raptor")) for i in pick["Raptor"]]
    spawns += [("TRex", *field_spawn(fields[i], "TRex")) for i in pick["TRex"]]
    return dict(fields=fields, patches=patches, field_kinds=fk, trees=trees, spires=spires, boulders=boulders, logs=logs,
                spawns=spawns, player_spawn=SPAWN)


def greedy(keyfn):
    used = np.zeros((N, N), bool)
    rects = []
    for j in range(N):
        for i in range(N):
            if used[j, i]:
                continue
            k = keyfn(i, j)
            if k is None:
                used[j, i] = True
                continue
            w = 1
            while i + w < N and not used[j, i + w] and keyfn(i + w, j) == k:
                w += 1
            d, ok = 1, True
            while j + d < N and ok:
                for t in range(w):
                    if used[j + d, i + t] or keyfn(i + t, j + d) != k:
                        ok = False
                        break
                if ok:
                    d += 1
            used[j:j + d, i:i + w] = True
            rects.append((i, j, w, d, k))
    return rects


def ground_rects(surf, top):
    return greedy(lambda i, j: None if surf[j, i] == SEA else (int(surf[j, i]), float(top[j, i])))


def wade_rects(surf, aux):
    wet = (surf == CREEK) | aux["pool"]
    return greedy(lambda i, j: 1 if wet[j, i] else None)


def render_preview(surf, top, pl, aux, path):
    cols = {SEA: (40, 120, 170), SHALLOWS: (110, 190, 215), SAND: (230, 210, 154), SNOW: (236, 243, 247),
            REDWOOD: (52, 108, 62), MESA: (200, 121, 74), FOREST: (88, 160, 62), MUD: (94, 80, 52),
            ROCK: (138, 128, 112), CREEK: (62, 143, 191), MEADOW: (147, 190, 78), PATH: (196, 160, 104)}
    hz = np.where(top < 0, 0, top)
    gy, gx = np.gradient(hz)
    shade = np.clip(1.0 - 0.05 * (gx + gy), 0.6, 1.3)
    img = np.zeros((N, N, 3), np.uint8)
    for j in range(N):
        for i in range(N):
            c = np.array(cols[int(surf[j, i])], float)
            if aux["pool"][j, i]:
                c = np.array((70, 130, 120), float)
            if surf[j, i] not in (SEA, SHALLOWS):
                c = c * (0.85 + 0.25 * min(1.0, top[j, i] / 40.0)) * shade[j, i]
            img[j, i] = np.clip(c, 0, 255)
    big = Image.fromarray(img).resize((1024, 1024), Image.NEAREST)
    d = ImageDraw.Draw(big)
    sc = 1024 / (2 * HALF)

    def P(x, z):
        return (x + HALF) * sc, (z + HALF) * sc
    for (x, z) in pl["patches"]:
        cx, cz = P(x, z)
        r0 = GRASS_R * sc
        d.ellipse([cx - r0, cz - r0, cx + r0, cz + r0], fill=(196, 220, 90), outline=(120, 150, 40))
    tcol = {"redwood": (120, 60, 35), "jungle": (40, 110, 40), "mangrove": (70, 95, 50), "palm": (150, 200, 60), "pine": (24, 72, 40)}
    for (k, x, z, _a, _b) in pl["trees"]:
        cx, cz = P(x, z)
        rr = {"redwood": 7, "jungle": 6, "mangrove": 7, "palm": 4, "pine": 4}[k] * (1 + 0.5 * min(2.0, _a))
        d.ellipse([cx - rr, cz - rr, cx + rr, cz + rr], fill=tcol[k], outline=(20, 40, 20))
    for (x, z, hh, _y) in pl["spires"]:
        cx, cz = P(x, z)
        d.polygon([(cx - 5, cz + 5), (cx, cz - 9), (cx + 5, cz + 5)], fill=(225, 245, 255), outline=(120, 150, 170))
    for (lx, lz, ln, lw, ly, st, rw) in pl.get("logs", []):
        cx, cz = P(lx, lz)
        dx, dz = math.cos(math.radians(ly)) * ln * sc / 2, math.sin(math.radians(ly)) * ln * sc / 2
        d.line([(cx - dx, cz - dz), (cx + dx, cz + dz)], fill=(90, 60, 35), width=3)
    for b in pl["boulders"]:
        cx, cz = P(b[0], b[1])
        d.rectangle([cx - 3, cz - 3, cx + 3, cz + 3], fill=(110, 105, 100))
    for (_, px, pz) in LAYOUT_C:
        cx, cz = P(px, pz)
        rr = 45 * sc
        d.ellipse([cx - rr, cz - rr, cx + rr, cz + rr], outline=(255, 176, 32), width=3)
    for (sp, x, z) in pl["spawns"]:
        cx, cz = P(x, z)
        d.ellipse([cx - 7, cz - 7, cx + 7, cz + 7], fill=(220, 40, 40) if sp == "TRex" else (240, 140, 30), outline=(0, 0, 0))
    cx, cz = P(*SPAWN)
    d.rectangle([cx - 7, cz - 7, cx + 7, cz + 7], fill=(255, 255, 255), outline=(0, 0, 0))
    cx, cz = P(*BRIDGE_END)
    d.line([P(*BRIDGE_END), P(900, 900)], fill=(160, 112, 60), width=6)
    big.save(path)


def lua(v):
    if isinstance(v, str):
        return '"' + v + '"'
    if isinstance(v, (list, tuple)):
        return "{" + ",".join(lua(x) for x in v) + "}"
    if isinstance(v, dict):
        return "{" + ",".join(f"{k}={lua(x)}" for k, x in v.items()) + "}"
    if isinstance(v, (float, np.floating)):
        r = round(float(v), 1)
        return str(int(r)) if r == int(r) else str(r)
    return str(int(v))


def data_hash(obj, h=7):
    """Same as island_v3_install dataHash: every number in order (0.1 precision), x10 rounded."""
    for v in obj:
        if isinstance(v, (list, tuple)):
            h = data_hash(v, h)
        elif isinstance(v, (int, float, np.integer, np.floating)) and not isinstance(v, bool):
            r = round(float(v), 1)
            h = (h * 31 + math.floor(r * 10 + 0.5) % 1000003 + 1000003) % 2147483647
    return h


def checksum(b):
    h1, h2 = 0, 7
    for x in b:
        h1 = (h1 * 31 + x) % 2147483647
        h2 = (h2 * 131 + x) % 1000000007
    return f"{len(b)}:{h1}:{h2}"


SEABED_SPAN = 1700


def seabed_rects():
    """The sea floor (top -8): one rectangle per quadrant inside the grid (v4 has no deep lakes to leave open) plus the
    8 frame strips out to +/- SEABED_SPAN, as island_v3_generator 1.1 seabed_rects() without the lake holes."""
    M, S = HALF, SEABED_SPAN
    out = [(-M, -M, 0, 0), (0, -M, M, 0), (-M, 0, 0, M), (0, 0, M, M)]
    for s in (-1, 1):
        zr = (-S, -M) if s < 0 else (M, S)
        out += [(-S, zr[0], 0, zr[1]), (0, zr[0], S, zr[1])]
        xr = (-S, -M) if s < 0 else (M, S)
        out += [(xr[0], -M, xr[1], 0), (xr[0], 0, xr[1], M)]
    return out


def build_all():
    surf, top, aux = build_layout()
    pl = place(surf, top, aux)
    return surf, top, aux, pl


def write_payloads(surf, top, aux, pl):
    src = open(INSTALLER, encoding="utf-8").read()
    sections, cur = {}, None
    for line in src.splitlines(True):
        if line.startswith("--@section "):
            cur = line.split()[1]
            sections[cur] = ""
            continue
        if cur and not line.lstrip().startswith("--"):
            sections[cur] += line

    def installer_for(stage):
        parts = ["common"] + (["begin"] if stage == "begin" else ["guard", stage]) + ["tail"]
        return "".join(sections[p] for p in parts)
    os.makedirs(OUT_DIR, exist_ok=True)
    for f in os.listdir(OUT_DIR):
        if f.endswith(".luau"):
            os.remove(os.path.join(OUT_DIR, f))
    payloads, hashes = [], {}

    def emit(name, stage, data, key=None):
        if key:
            hashes[name] = data_hash(data[key])
        text = (f"-- payload {name} (island_v4_generator {VERSION} -> DinoIsland {ISLAND_VERSION}); generated, do not edit\n"
                f"local STAGE, DATA = {lua(stage)}, {lua(data)}\n" + installer_for(stage))
        open(os.path.join(OUT_DIR, name + ".luau"), "w", encoding="utf-8").write(text)
        payloads.append((name, checksum(text.encode("utf-8"))))

    def top_at(x, z):
        i, j = cell_of(x, z)
        return float(top[j, i])
    bots = [(sp, x, top_at(x, z), z) for (sp, x, z) in pl["spawns"]]
    seabed = seabed_rects()
    emit("00_begin", "begin", {"generator": VERSION, "spawn": (SPAWN[0], top_at(*SPAWN), SPAWN[1]), "bots": bots,
                               "half": HALF, "cell": CELL, "bottom": BOTTOM, "seabed": [v for r in seabed for v in r]},
         "seabed")
    rects = ground_rects(surf, top)
    flat = [(i, j, w, d, KIND_ID[k], int(round(t * 10))) for (i, j, w, d, (k, t)) in rects]
    CH = 1200
    nch = int(math.ceil(len(flat) / CH))
    for c in range(nch):
        part = flat[c * CH:(c + 1) * CH]
        emit(f"{1 + c:02d}_ground", "ground", {"chunk": f"{c + 1}/{nch}", "rects": [v for r in part for v in r]}, "rects")
    wade = [(i, j, w, d) for (i, j, w, d, _k) in wade_rects(surf, aux)]
    emit("10_water", "water", {"wade": [v for r in wade for v in r]}, "wade")
    boulders = [(x, z, s[0], s[1], s[2], yaw, dark, two) for (x, z, s, yaw, dark, two) in pl["boulders"]]
    emit("11_rocks", "rocks", {"boulders": boulders, "spires": [list(s) for s in pl["spires"]], "logs": [list(l) for l in pl["logs"]]}, "boulders")
    kid = {"jungle": 1, "pine": 2, "palm": 4, "redwood": 5, "mangrove": 6}
    counters = {k: 0 for k in kid}
    trees = []
    for (k, x, z, t, yaw) in pl["trees"]:
        counters[k] += 1
        trees.append((kid[k], counters[k], x, z, t, yaw))
    TCH = 140
    tn = int(math.ceil(len(trees) / TCH))
    for c in range(tn):
        emit(f"{20 + c:02d}_trees", "trees", {"chunk": f"{c + 1}/{tn}", "trees": trees[c * TCH:(c + 1) * TCH]}, "trees")
    patches, n = [], 0
    for fi, f in enumerate(pl["fields"]):
        for (x, z) in f:
            n += 1
            patches.append((n, fi + 1, x, z))
    emit("30_grass", "grass", {"radius": GRASS_R, "fields": len(pl["fields"]), "patches": patches}, "patches")
    expect = {"ground": len(flat), "wade": len(wade), "boulders": len(boulders), "spires": len(pl["spires"]), "logs": len(pl["logs"]),
              "trees": len(trees), "patches": len(patches), "spawns": len(bots), "seabed": len(seabed)}
    emit("99_finish", "finish", {"expect": expect})
    manifest = {"generator": VERSION, "island": ISLAND_VERSION, "expect": expect, "trees": counters,
                "fields": [len(f) for f in pl["fields"]], "spawn": SPAWN, "bots": bots, "layout_c": LAYOUT_C,
                "info": INFO, "payloads": dict(payloads), "hashes": hashes}
    json.dump(manifest, open(os.path.join(ROOT, "manifest.json"), "w"), indent=1)
    print("payloads:", ", ".join(f"{n} {c}" for n, c in payloads))


if __name__ == "__main__":
    surf, top, aux, pl = build_all()
    for t in range(len(NAMES)):
        print(NAMES[t], int((surf == t).sum()))
    kinds = {}
    for (k, *_r) in pl["trees"]:
        kinds[k] = kinds.get(k, 0) + 1
    print("ground rects", len(ground_rects(surf, top)), "wade rects", len(wade_rects(surf, aux)), INFO)
    print("fields", [len(f) for f in pl["fields"]], "trees", kinds, "spires", len(pl["spires"]),
          "boulders", len(pl["boulders"]), "spawns", [(s, round(x), round(z)) for (s, x, z) in pl["spawns"]])
    render_preview(surf, top, pl, aux, PREVIEW)
    if os.environ.get("NO_PAYLOADS") != "1":
        write_payloads(surf, top, aux, pl)
