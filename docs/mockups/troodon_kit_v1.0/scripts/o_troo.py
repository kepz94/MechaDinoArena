# Troodon kit v1.0 - the 10 live Troodon parts redesigned in the Raptor / Pachy / Herrera / Teno / Therizino / Dilo Kit v1.0
# language (slate / silver / grey / dark / hole / steel + one signature glow per part, the same kmat() materials), keeping the
# looks Kepu picked for the Troodon (2026-11-06 "I like all the recommended": Shoulder Dock, Hip Lantern, Shoulder Pod, Flank
# Plates, Tail Rings; 2026-11-10 slot parts: Bloom Tank, Bloom Burst, Shield Dome, Sleep Dart, Sentry Pod) on the same mounts.
# Blender model space: the Troodon faces +Y, +Z up, +X = its "...L" side. Positions are in the in-game (x2) build,
# relative to TROO_Root at rest (= the Torso joint = the HumanoidRootPart). rb(x, y, z) turns a Roblox
# HumanoidRootPart-space point into it. 1 Blender unit = 1 stud.
import bpy, math
from mathutils import Matrix, Vector, Quaternion

OROOT = O["TROO_Root"]
OCOL = bpy.data.collections["TROO"]
B = Builder(OCOL, OROOT.matrix_world.copy())
K = kit()
OS_ = lambda n: O[f"TROO_{n}"]
def rb(x, y, z): return Vector((x, -z, y))
RX = lambda d: Matrix.Rotation(math.radians(d), 3, 'X')
RY = lambda d: Matrix.Rotation(math.radians(d), 3, 'Y')
RZ = lambda d: Matrix.Rotation(math.radians(d), 3, 'Z')
def rod(name, a, b, r, m, parent, r2=None):
    """a cylinder from point a to point b (model space)"""
    a, b = Vector(a), Vector(b); d = b - a
    R = d.normalized().to_track_quat('Y', 'Z').to_matrix()
    return B.cyl(name, (a + b) / 2, r, d.length, m, parent, axis='Y', r2=r2, rot=R)
def track(d, up='Z'):
    return Vector(d).normalized().to_track_quat('Y', up).to_matrix()
def ring_bolts(prefix, c, R, n, size, m, parent, axis='Y', a0=0.0):
    """n small boxes round a ring (rivets / vanes) in the plane square to axis"""
    for k in range(n):
        a = a0 + 2 * math.pi * k / n
        if axis == 'Y': off = Vector((math.cos(a) * R, 0, math.sin(a) * R))
        elif axis == 'X': off = Vector((0, math.cos(a) * R, math.sin(a) * R))
        else: off = Vector((math.cos(a) * R, math.sin(a) * R, 0))
        B.box(f"{prefix}{k}", Vector(c) + off, size, m, parent, 0.0)

# ============ MENDER DRONE: Shoulder Dock (a docked heal drone between the shoulder blades) ============
def build_omender():
    torso = OS_("Torso")
    m_g = kmat("K_MendMint", "6dffa8", 0.0, 0.4, 3.0)
    out = {"glow": m_g}
    c = Vector((0.0, 0.75, 1.3))
    B.box("OM_Saddle", c, (1.2, 1.15, 0.2), K["slate"], torso, 0.05)
    for s, side in ((1, "L"), (-1, "R")):
        B.box(f"OM_Post{side}", c + Vector((s * 0.5, 0, 0.26)), (0.16, 0.5, 0.4), K["dark"], torso, 0.02)
        B.box(f"OM_Lamp{side}", c + Vector((s * 0.59, 0, 0.26)), (0.02, 0.36, 0.08), m_g, torso, 0)
    B.torus("OM_Cradle", c + Vector((0, 0, 0.42)), 0.5, 0.05, K["grey"], torso, axis='Z')
    dr = B.empty("OM_Drone", c + Vector((0, 0, 0.72)), torso, 0.2)                 # lifts off and flies in the move
    d0 = c + Vector((0, 0, 0.72))
    B.cyl("OM_Shell", d0, 0.46, 0.3, K["slate"], dr, axis='Z', r2=0.38)
    B.sphere("OM_Core", d0 + Vector((0, 0, 0.2)), 0.22, m_g, dr, sub=3)
    B.torus("OM_Band", d0 + Vector((0, 0, 0.02)), 0.46, 0.035, K["steel"], dr, axis='Z')
    B.cyl("OM_Lens", d0 + Vector((0, 0, -0.18)), 0.18, 0.06, m_g, dr, axis='Z')
    rot = B.empty("OM_Rotor", d0, dr, 0.15)                                        # spins about Z
    for k in range(4):
        a = math.radians(45 + 90 * k)
        u = Vector((math.cos(a), math.sin(a), 0))
        B.box(f"OM_Arm{k}", d0 + u * 0.55, (0.6, 0.12, 0.07), K["grey"], rot, 0.01, rot=RZ(45 + 90 * k))
        B.cyl(f"OM_Prop{k}", d0 + u * 0.86 + Vector((0, 0, 0.05)), 0.22, 0.02, K["steel"], rot, axis='Z')
        B.torus(f"OM_Guard{k}", d0 + u * 0.86 + Vector((0, 0, 0.05)), 0.24, 0.03, m_g, rot, axis='Z')
    out["drone"] = dr; out["rotor"] = rot; out["d0"] = d0
    return out

# ============ ARC LANTERN: Hip Lantern (a caged tesla lantern on a hook arm at the left haunch) ============
def build_olantern():
    leg = OS_("LegL")
    m_v = kmat("K_ArcVolt", "8fd8ff", 0.0, 0.35, 4.0)
    glass = kmat("K_ArcGlass", "d8f4ff", 0.0, 0.05, 0.0, alpha=0.25)
    out = {"glow": m_v}
    B.box("OL_Mount", (1.22, -0.72, -0.36), (0.12, 0.55, 0.5), K["slate"], leg, 0.02)
    rod("OL_ArmBar", (1.25, -0.72, -0.25), (1.95, -0.72, -0.4), 0.06, K["dark"], leg)
    B.torus("OL_Hook", (1.95, -0.72, -0.55), 0.13, 0.035, K["steel"], leg, axis='Y')
    c = Vector((1.95, -0.72, -1.25))
    lt = B.empty("OL_Lantern", c + Vector((0, 0, 0.5)), leg, 0.2)                 # comes off the hook and flies in the move
    B.cyl("OL_Top", c + Vector((0, 0, 0.42)), 0.3, 0.12, K["slate"], lt, axis='Z', r2=0.2)
    B.cyl("OL_Bottom", c + Vector((0, 0, -0.42)), 0.3, 0.12, K["slate"], lt, axis='Z', r2=0.34)
    B.torus("OL_Bail", c + Vector((0, 0, 0.58)), 0.12, 0.03, K["steel"], lt, axis='Y')
    for k in range(4):
        a = math.radians(45 + 90 * k)
        B.box(f"OL_Bar{k}", c + Vector((math.cos(a) * 0.27, math.sin(a) * 0.27, 0)), (0.05, 0.05, 0.72), K["steel"], lt, 0)
    B.cyl("OL_Glass", c, 0.25, 0.72, glass, lt, axis='Z')
    B.sphere("OL_Core", c, 0.13, m_v, lt, sub=3)
    for k, z in enumerate((-0.2, 0.0, 0.2)):
        B.torus(f"OL_Coil{k}", c + Vector((0, 0, z)), 0.18, 0.025, m_v if k == 1 else K["grey"], lt, axis='Z')
    B.cyl("OL_Spike", c + Vector((0, 0, -0.56)), 0.06, 0.2, K["steel"], lt, axis='Z', r2=0.0)
    out["lantern"] = lt; out["c"] = c
    return out

# ============ SAP WALL: Shoulder Pod (a glass sap pod in a ring cradle behind the left shoulder) ============
def build_osapwall():
    torso = OS_("Torso")
    m_a = kmat("K_SapAmber", "ffb43a", 0.0, 0.4, 3.0)
    glass = kmat("K_SapGlass", "ffd9a0", 0.0, 0.05, 0.0, alpha=0.3)
    out = {"glow": m_a}
    B.box("OS_Mount", (0.95, 1.9, 1.1), (0.3, 0.7, 0.3), K["slate"], torso, 0.03)
    rod("OS_Strut", (0.95, 1.9, 1.2), (1.45, 1.9, 1.62), 0.08, K["dark"], torso)
    c = Vector((1.62, 1.9, 1.85))
    B.torus("OS_Cradle", c + Vector((-0.08, 0, 0)), 0.58, 0.07, K["grey"], torso, axis='X')
    ring_bolts("OS_Clip", c + Vector((-0.08, 0, 0)), 0.58, 6, (0.12, 0.12, 0.12), K["dark"], torso, axis='X')
    pd = B.empty("OS_Pod", c, torso, 0.2)                                         # thrown in the move
    B.sphere("OS_Glass", c, 0.52, glass, pd, sub=3)
    B.sphere("OS_Sap", c, 0.4, m_a, pd, sub=3)
    B.torus("OS_Band", c, 0.53, 0.045, K["steel"], pd, axis='Z')
    B.torus("OS_Band2", c, 0.53, 0.045, K["steel"], pd, axis='X')
    B.cyl("OS_Cap", c + Vector((0, 0, 0.52)), 0.17, 0.12, K["slate"], pd, axis='Z')
    out["pod"] = pd; out["c"] = c
    return out

# ============ FEATHER SHED: Flank Plates (a stack of three feather plates on each flank, blown off in the burst) ============
def build_oshed():
    torso = OS_("Torso")
    m_y = kmat("K_ShedGold", "ffd25a", 0.0, 0.4, 3.0)
    out = {"glow": m_y, "stacks": []}
    for s, side in ((1, "L"), (-1, "R")):
        B.box(f"OF_Rail{side}", (s * 1.18, 0.4, 1.12), (0.12, 2.3, 0.14), K["dark"], torso, 0.02)
        st = B.empty(f"OF_Stack{side}", (s * 1.25, 0.4, 0.9), torso, 0.2)        # blasts outward in the burst
        for k in range(3):
            y = 1.15 - 0.72 * k
            R = RY(s * (8 + 4 * k)) @ RX(-10)
            B.box(f"OF_Plate{side}{k}", (s * 1.28, y, 0.72), (0.08, 0.86, 0.95), K["slate"] if k != 1 else K["silver"], st, 0.03, rot=R)
            B.box(f"OF_Edge{side}{k}", (s * 1.33, y, 0.24), (0.06, 0.8, 0.05), m_y, st, 0, rot=R)
            B.box(f"OF_Quill{side}{k}", (s * 1.33, y, 0.82), (0.04, 0.06, 0.7), K["steel"], st, 0, rot=R)
        out["stacks"].append((st, s))
    return out

# ============ PORTAL FEATHERS: Tail Rings (two portal rings round the tail, dropped as the rift ends) ============
def build_oportal():
    t2 = OS_("Tail2")
    m_t = kmat("K_PortalTeal", "40f0d8", 0.0, 0.4, 3.5)
    out = {"glow": m_t, "rings": []}
    for nm, y, z, R in (("A", -4.48, 0.76, 0.82), ("B", -6.24, 0.88, 0.74)):
        c = Vector((0, y, z))
        rg = B.empty(f"OP_Ring{nm}", c, t2, 0.2)                                     # drops to the ground as a portal end
        B.torus(f"OP_Hoop{nm}", c, R, 0.08, K["slate"], rg, axis='Y')
        B.torus(f"OP_Glow{nm}", c + Vector((0, -0.06, 0)), R - 0.1, 0.04, m_t, rg, axis='Y')
        for k in range(6):
            a = math.radians(30 + 60 * k)
            p = c + Vector((math.cos(a) * (R + 0.1), 0, math.sin(a) * (R + 0.1)))
            B.box(f"OP_Vane{nm}{k}", p, (0.08, 0.3, 0.26), K["steel"] if k % 2 else K["grey"], rg, 0.01, rot=RY(-math.degrees(a)))
        for s in (1, -1):
            B.box(f"OP_Clamp{nm}{'L' if s > 0 else 'R'}", c + Vector((s * (R - 0.18), 0, -0.05)), (0.24, 0.22, 0.2), K["dark"], rg, 0.02)
        out["rings"].append((rg, c, R))
    return out

# ============ BLOOM TANK: Tail-Base Cell (a glass bloom tank on the tail root, feeding the glow zones; passive) ============
def build_obloom():
    t1 = OS_("Tail1")
    m_l = kmat("K_BloomLime", "a8ff3c", 0.0, 0.4, 3.0)
    glass = kmat("K_BloomGlass", "e8ffd0", 0.0, 0.05, 0.0, alpha=0.28)
    out = {"glow": m_l, "bubbles": []}
    c = Vector((0.0, -2.78, 2.05))
    for k, y in enumerate((-2.2, -3.36)):
        for s in (1, -1):
            B.box(f"OB_Leg{k}{'L' if s > 0 else 'R'}", (s * 0.3, y, 1.35), (0.12, 0.22, 0.62), K["dark"], t1, 0.02)
        B.box(f"OB_Bridge{k}", (0, y, 1.66), (0.8, 0.3, 0.1), K["slate"], t1, 0.02)
    B.cyl("OB_Glass", c, 0.5, 1.3, glass, t1, axis='Y')
    B.cyl("OB_Fluid", c + Vector((0, 0, -0.04)), 0.4, 1.22, m_l, t1, axis='Y')
    for k, y in enumerate((-0.72, 0.72)):
        B.cyl(f"OB_End{k}", c + Vector((0, y, 0)), 0.54, 0.16, K["slate"], t1, axis='Y')
        B.cyl(f"OB_Boss{k}", c + Vector((0, y * 1.18, 0)), 0.24, 0.12, K["grey"], t1, axis='Y')
    for k, y in enumerate((-0.35, 0.35)):
        B.torus(f"OB_Hoop{k}", c + Vector((0, y, 0)), 0.52, 0.04, K["steel"], t1, axis='Y')
    B.cyl("OB_Valve", c + Vector((0, 0, 0.58)), 0.1, 0.2, K["grey"], t1, axis='Z')
    B.cyl("OB_Wheel", c + Vector((0, 0, 0.72)), 0.16, 0.04, m_l, t1, axis='Z')
    B.cyl("OB_Nozzle", c + Vector((0, -1.05, 0)), 0.1, 0.3, K["steel"], t1, axis='Y', r2=0.14)
    for k in range(5):
        b = B.sphere(f"OB_Bubble{k}", c + Vector((0.18 * math.cos(k * 2.3), -0.45 + 0.22 * k, -0.25)), 0.05 + 0.015 * (k % 3), K["steel"], t1, sub=1)
        out["bubbles"].append(b)
    out["c"] = c
    return out

# ============ BLOOM BURST: Chest Bud (a closed bloom bud in a claw cradle under the chest) ============
def build_oburst():
    torso = OS_("Torso")
    m_r = kmat("K_BurstRose", "ff6fae", 0.0, 0.4, 3.0)
    out = {"glow": m_r, "petals": []}
    B.box("OU_Mount", (0.0, 3.3, -0.3), (0.6, 0.7, 0.12), K["slate"], torso, 0.02)
    for s in (1, -1):
        rod(f"OU_Claw{'L' if s > 0 else 'R'}", (s * 0.28, 3.3, -0.32), (s * 0.36, 3.45, -0.75), 0.06, K["dark"], torso)
    c = Vector((0.0, 3.45, -0.95))
    bd = B.empty("OU_Bud", c, torso, 0.2)                                             # thrown in the move
    B.sphere("OU_Core", c, 0.3, m_r, bd, sub=3)
    for k in range(4):
        a = math.radians(45 + 90 * k)
        u = Vector((math.cos(a), math.sin(a), 0))
        pv = B.empty(f"OU_Petal{k}", c + u * 0.16 + Vector((0, 0, -0.28)), bd, 0.1, rot=RZ(45 + 90 * k))  # opens about its local Y
        B.box(f"OU_Leaf{k}", c + u * 0.28 + Vector((0, 0, 0.03)), (0.08, 0.38, 0.68), K["silver"], pv, 0.02, rot=RZ(45 + 90 * k) @ RY(-12))
        B.box(f"OU_Vein{k}", c + u * 0.33 + Vector((0, 0, 0.03)), (0.02, 0.08, 0.55), m_r, pv, 0, rot=RZ(45 + 90 * k) @ RY(-12))
        out["petals"].append(pv)
    B.cyl("OU_Stem", c + Vector((0, 0, -0.42)), 0.09, 0.22, K["grey"], bd, axis='Z')
    out["bud"] = bd; out["c"] = c
    return out

# ============ SHIELD DOME: Dome Puck (a dome emitter puck clipped on the right side of the tail root) ============
def build_odome():
    t1 = OS_("Tail1")
    m_b = kmat("K_DomeBlue", "5aa8ff", 0.0, 0.4, 3.5)
    out = {"glow": m_b}
    B.box("OD_Clip", (-0.55, -2.76, 0.68), (0.1, 0.62, 0.62), K["dark"], t1, 0.02)
    pk = B.empty("OD_Puck", (-0.75, -2.76, 0.68), t1, 0.2)                          # thrown in the move
    c = Vector((-0.75, -2.76, 0.68))
    B.cyl("OD_Body", c, 0.46, 0.22, K["slate"], pk, axis='X')
    B.torus("OD_Rim", c + Vector((-0.1, 0, 0)), 0.42, 0.04, K["steel"], pk, axis='X')
    B.cyl("OD_Lens", c + Vector((-0.13, 0, 0)), 0.3, 0.03, m_b, pk, axis='X')
    B.cyl("OD_Hub", c + Vector((-0.16, 0, 0)), 0.1, 0.04, K["silver"], pk, axis='X')
    for k in range(3):
        a = math.radians(90 + 120 * k)
        B.box(f"OD_Prong{k}", c + Vector((-0.12, math.cos(a) * 0.5, math.sin(a) * 0.5)), (0.12, 0.12, 0.2), K["grey"], pk, 0.01, rot=RX(-math.degrees(a) + 90))
    out["puck"] = pk; out["c"] = c
    return out

# ============ SLEEP DART: Head Dart (a dart rifle along the left of the crest, violet sight) ============
def build_osleep():
    head = OS_("Head")
    m_p = kmat("K_SleepViolet", "b88cff", 0.0, 0.4, 3.5)
    out = {"glow": m_p}
    B.box("OZ_Mount", (0.42, 6.05, 3.95), (0.3, 0.5, 0.12), K["slate"], head, 0.02)
    B.box("OZ_Riser", (0.62, 6.05, 4.08), (0.2, 0.36, 0.2), K["dark"], head, 0.02)
    B.cyl("OZ_Barrel", (0.78, 6.4, 4.22), 0.14, 1.3, K["slate"], head, axis='Y')
    B.cyl("OZ_Muzzle", (0.78, 7.1, 4.22), 0.17, 0.12, K["steel"], head, axis='Y')
    B.cyl("OZ_Bore", (0.78, 7.17, 4.22), 0.09, 0.02, K["hole"], head, axis='Y')
    B.cyl("OZ_Breech", (0.78, 5.72, 4.22), 0.18, 0.22, K["grey"], head, axis='Y')
    B.torus("OZ_Band", (0.78, 6.5, 4.22), 0.16, 0.03, m_p, head, axis='Y')
    B.cyl("OZ_Sight", (0.78, 6.0, 4.43), 0.07, 0.3, m_p, head, axis='Y')
    dt = B.empty("OZ_Dart", (0.78, 5.8, 4.22), head, 0.1)                            # the loaded dart (shown in the breech window)
    B.cyl("OZ_DartBody", (0.78, 5.98, 4.32), 0.035, 0.3, K["steel"], dt, axis='Y')
    B.cyl("OZ_DartTip", (0.78, 6.16, 4.32), 0.035, 0.08, m_p, dt, axis='Y', r2=0.0)
    out["muzzle"] = Vector((0.78, 7.2, 4.22))
    return out

# ============ SENTRY POD: Back Turret (a folded mini turret on the rear of the back; thrown, it unfolds) ============
def build_osentry():
    torso = OS_("Torso")
    m_o = kmat("K_SentryOrange", "ff8a2a", 0.0, 0.4, 3.0)
    out = {"glow": m_o, "legs": []}
    B.box("OT_Saddle", (0, -0.84, 1.08), (1.1, 0.8, 0.16), K["slate"], torso, 0.03)
    tr = B.empty("OT_Turret", (0, -0.84, 1.25), torso, 0.2)                          # thrown in the move
    c = Vector((0, -0.84, 1.25))
    B.cyl("OT_Base", c + Vector((0, 0, 0.06)), 0.48, 0.14, K["grey"], tr, axis='Z')
    B.torus("OT_BaseGlow", c + Vector((0, 0, 0.13)), 0.42, 0.03, m_o, tr, axis='Z')
    for k in range(3):
        a = math.radians(90 + 120 * k)
        lg = B.empty(f"OT_LegPiv{k}", c + Vector((math.cos(a) * 0.3, math.sin(a) * 0.3, 0.05)), tr, 0.1, rot=RZ(math.degrees(a) - 90))
        B.box(f"OT_Leg{k}", c + Vector((math.cos(a) * 0.3, math.sin(a) * 0.3, 0.3)), (0.08, 0.08, 0.5), K["dark"], lg, 0.01, rot=RZ(math.degrees(a) - 90))
        out["legs"].append(lg)
    hd = B.empty("OT_Head", c + Vector((0, 0, 0.35)), tr, 0.15)                    # turns to aim
    B.cyl("OT_Neck", c + Vector((0, 0, 0.25)), 0.16, 0.22, K["dark"], hd, axis='Z')
    B.box("OT_Body", c + Vector((0, 0.05, 0.55)), (0.62, 0.7, 0.4), K["slate"], hd, 0.05)
    B.box("OT_Visor", c + Vector((0, 0.41, 0.6)), (0.44, 0.04, 0.1), m_o, hd, 0)
    for s in (1, -1):
        B.cyl(f"OT_Barrel{'L' if s > 0 else 'R'}", c + Vector((s * 0.12, 0.78, 0.5)), 0.07, 0.7, K["steel"], hd, axis='Y')
        B.cyl(f"OT_Bore{'L' if s > 0 else 'R'}", c + Vector((s * 0.12, 1.14, 0.5)), 0.045, 0.02, K["hole"], hd, axis='Y')
    B.cyl("OT_Drum", c + Vector((0.36, 0.0, 0.55)), 0.17, 0.14, K["grey"], hd, axis='X')
    B.torus("OT_DrumGlow", c + Vector((0.44, 0.0, 0.55)), 0.12, 0.03, m_o, hd, axis='X')
    out["turret"] = tr; out["head"] = hd; out["c"] = c
    return out

def build_all():
    return {"omender": build_omender(), "olantern": build_olantern(), "osapwall": build_osapwall(), "oshed": build_oshed(),
            "oportal": build_oportal(), "obloom": build_obloom(), "oburst": build_oburst(), "odome": build_odome(),
            "osleep": build_osleep(), "osentry": build_osentry()}
