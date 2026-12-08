# Herrera kit v1.0 - the 10 Herrera parts redesigned in the Raptor Kit v1.0 language
# (slate / silver / grey / dark / hole / steel + one signature glow per part, the same kmat() materials), keeping the
# concepts Kepu picked for the Herrera before (Missile Pods, Sword Wings, Stealth Generator, Lamellar Armour, Flash Crest,
# Tesla Coils, Drop Chute, Spit Sacs, Stim Shot) and a new back launcher for the Cruise Missile.
# Blender model space: the Herrera faces +Y, +Z up, +X = the Herrera's right ("...L" segments). Positions are relative to
# HERRERA_Root at rest (= the Torso joint). 1 Blender unit = 1 stud (the 2x in-game build).
import bpy, math
from mathutils import Matrix, Vector

HROOT = O["HERRERA_Root"]
HCOL = bpy.data.collections["HERRERA"]
B = Builder(HCOL, HROOT.matrix_world.copy())
K = kit()
HSEG = lambda n: O[f"HERRERA_{n}"]
def frame(xv, yv, zv):
    return Matrix((Vector(xv), Vector(yv), Vector(zv))).transposed()
def nrm(v): return Vector(v).normalized()
RX = lambda d: Matrix.Rotation(math.radians(d), 3, 'X')
RY = lambda d: Matrix.Rotation(math.radians(d), 3, 'Y')
RZ = lambda d: Matrix.Rotation(math.radians(d), 3, 'Z')
def at(R, c, v): return Vector(c) + R @ Vector(v)

# ============ QUILL LAUNCHER (twin shoulder pods, 3 + 2 quill tubes = the 5-quill volley) ============
def build_quills():
    torso = HSEG("Torso")
    m_hot = kmat("K_QuillHot", "ff6212", 0.0, 0.4, 3.5)
    out = {"pods": [], "tips": [], "mouths": [], "hot": m_hot}
    for s, side, n in ((1, "L", 3), (-1, "R", 2)):
        base = Vector((s * 1.32, 1.85, 2.15))
        B.box(f"QL_Yoke{side}", base + Vector((-s * 0.18, 0, -0.38)), (0.34, 0.7, 0.36), K["dark"], torso, 0.03)
        pod = B.empty(f"QL_Pod{side}", base + Vector((0, -0.55, 0)), torso, 0.25, rot=RX(12))
        R = RX(12)
        B.box(f"QL_Body{side}", at(R, base, (0, 0.1, 0)), (0.82, 1.55, 0.74), K["slate"], pod, 0.06, rot=R)
        B.box(f"QL_Top{side}", at(R, base, (0, 0.05, 0.4)), (0.68, 1.2, 0.07), K["grey"], pod, 0.02, rot=R)
        B.box(f"QL_Strip{side}", at(R, base, (s * 0.42, 0.1, 0.12)), (0.04, 1.1, 0.07), m_hot, pod, 0, rot=R)
        B.box(f"QL_Face{side}", at(R, base, (0, 0.9, 0)), (0.86, 0.08, 0.78), K["silver"], pod, 0.02, rot=R)
        # tube layout on the front face
        spots = [(-0.2, 0.17), (0.2, 0.17), (0.0, -0.17)] if n == 3 else [(-0.18, 0.0), (0.18, 0.0)]
        for k, (u, v) in enumerate(spots):
            B.cyl(f"QL_Tube{side}{k}", at(R, base, (u, 0.86, v)), 0.15, 0.2, K["dark"], pod, axis='Y', rot=R)
            B.cyl(f"QL_Mouth{side}{k}", at(R, base, (u, 0.97, v)), 0.11, 0.02, K["hole"], pod, axis='Y', rot=R)
            B.torus(f"QL_Ring{side}{k}", at(R, base, (u, 0.96, v)), 0.15, 0.025, m_hot, pod, axis='Y', rot=R)
            tip = B.cyl(f"QL_Tip{side}{k}", at(R, base, (u, 0.9, v)), 0.07, 0.24, K["steel"], pod, axis='Y', r2=0.0, rot=R)
            out["tips"].append(tip); out["mouths"].append(at(R, base, (u, 1.0, v)))
        for k in range(3):
            B.box(f"QL_Fin{side}{k}", at(R, base, (0, -0.55 + k * 0.2, -0.4)), (0.6, 0.06, 0.1), K["grey"], pod, 0, rot=R)
        out["pods"].append((pod, s))
    return out

# ============ GLIDER WINGS (sword wings: spar + 3 finger rods + canvas, folded along the flanks) ============
def build_glider():
    torso = HSEG("Torso")
    m_can = kmat("K_WingCanvas", "e0742a", 0.0, 0.55, 0.25, alpha=0.82)
    m_tip = kmat("K_WingTip", "ffb23c", 0.0, 0.4, 4.0)
    out = {"wings": [], "canvas": m_can, "tip": m_tip}
    for s, side in ((1, "L"), (-1, "R")):
        root = Vector((s * 1.05, 1.15, 1.75))
        B.box(f"GW_Mount{side}", root + Vector((-s * 0.1, 0, -0.1)), (0.4, 0.8, 0.5), K["slate"], torso, 0.04)
        B.cyl(f"GW_Knuckle{side}", root + Vector((s * 0.12, 0, 0)), 0.2, 0.36, K["silver"], torso, axis='X')
        # the wing is built open (span along +-X) on a pivot; the scene folds it back along the body
        piv = B.empty(f"GW_Wing{side}", root + Vector((s * 0.3, 0, 0)), torso, 0.3)
        o = root + Vector((s * 0.3, 0, 0))
        span = 6.2
        B.box(f"GW_Spar{side}", o + Vector((s * span / 2, 0.05, 0.05)), (span, 0.26, 0.18), K["slate"], piv, 0.03)
        B.box(f"GW_Edge{side}", o + Vector((s * span / 2, 0.2, 0.05)), (span * 0.96, 0.06, 0.1), K["steel"], piv, 0.0)
        B.box(f"GW_Tip{side}", o + Vector((s * (span + 0.15), 0.05, 0.05)), (0.3, 0.3, 0.16), m_tip, piv, 0.02)
        rods = []
        for k, (ang, ln) in enumerate(((-22, 5.4), (-46, 4.4), (-72, 3.3))):
            a = math.radians(ang)
            d = Vector((s * math.cos(a), math.sin(a), 0))
            mid = o + d * (ln / 2)
            Rr = frame(d, Vector((0, 0, 1)).cross(d), (0, 0, 1)) if s > 0 else frame(-d, Vector((0, 0, 1)).cross(-d), (0, 0, 1))
            rods.append(B.box(f"GW_Rod{side}{k}", mid, (ln, 0.1, 0.1), K["silver"], piv, 0.0, rot=Rr))
        # canvas panels between spar and rods (thin boxes, fanned)
        for k, (a0, a1, ln) in enumerate(((0, -22, 5.6), (-22, -46, 4.9), (-46, -72, 3.9))):
            am = math.radians((a0 + a1) / 2)
            d = Vector((s * math.cos(am), math.sin(am), 0))
            w = ln * math.radians(abs(a1 - a0)) * 0.55
            Rr = frame(d, Vector((0, 0, 1)).cross(d), (0, 0, 1)) if s > 0 else frame(-d, Vector((0, 0, 1)).cross(-d), (0, 0, 1))
            B.box(f"GW_Canvas{side}{k}", o + d * (ln * 0.5) + Vector((0, 0, 0.02)), (ln * 0.95, w * 1.6, 0.03), m_can, piv, 0.0, rot=Rr)
        out["wings"].append((piv, s))
    return out

# ============ SMOKE PODS (stealth generator: twin canisters on the hips, louvred rear vents) ============
def build_smoke():
    torso = HSEG("Torso")
    m_vio = kmat("K_SmokeGlow", "b48cff", 0.0, 0.4, 2.8)
    out = {"vents": [], "glow": m_vio, "louvres": []}
    B.box("SP_Saddle", (0, -1.05, 1.0), (1.3, 1.3, 0.2), K["slate"], torso, 0.04)
    for s, side in ((1, "L"), (-1, "R")):
        c = Vector((s * 0.42, -1.2, 1.38))
        B.cyl(f"SP_Can{side}", c, 0.3, 1.5, K["grey"], torso, axis='Y')
        for k in range(3):
            B.torus(f"SP_Band{side}{k}", c + Vector((0, 0.5 - k * 0.42, 0)), 0.31, 0.03, K["dark"], torso, axis='Y')
        B.cyl(f"SP_Cap{side}", c + Vector((0, 0.78, 0)), 0.24, 0.1, K["silver"], torso, axis='Y', r2=0.16)
        B.cyl(f"SP_Vent{side}", c + Vector((0, -0.8, 0)), 0.3, 0.12, K["hole"], torso, axis='Y')
        B.torus(f"SP_VentRing{side}", c + Vector((0, -0.84, 0)), 0.3, 0.035, m_vio, torso, axis='Y')
        lv = []
        for k in range(3):
            hv = B.empty(f"SP_LouvreHinge{side}{k}", c + Vector((0, -0.88, 0.16 - k * 0.16)), torso, 0.05)
            lv.append((hv, B.box(f"SP_Louvre{side}{k}", c + Vector((0, -0.88, 0.16 - k * 0.16)), (0.5, 0.03, 0.11), K["silver"], hv, 0)))
        out["louvres"] += lv
        out["vents"].append(c + Vector((0, -0.95, 0)))
    B.box("SP_Gauge", (0, -0.45, 1.15), (0.36, 0.16, 0.22), K["dark"], torso, 0.02)
    B.box("SP_GaugeLit", (0, -0.36, 1.17), (0.26, 0.02, 0.1), m_vio, torso, 0)
    return out

# ============ STROBE FRILL (flash crest: lamp band along the frill rim) ============
def build_strobe():
    head = HSEG("Head")
    m_led = kmat("K_StrobeLED", "ffe7b0", 0.0, 0.3, 3.0)
    m_reflect = kmat("K_StrobeReflector", "dfe6ee", 1.0, 0.08)
    out = {"lamps": [], "led": m_led}
    C0 = Vector((0, 5.27, 0.6))
    n = 11
    for k in range(n):
        a = math.radians(-82 + 164 * k / (n - 1))      # 0 = straight up
        r = 3.05 - 0.45 * abs(math.sin(a)) ** 2       # the frill is a little lower at the sides
        d = Vector((math.sin(a), 0, math.cos(a)))
        p = C0 + d * r
        R = frame(Vector((0, 1, 0)).cross(d), Vector((0, 1, 0)), d)
        B.box(f"SF_Band{k}", C0 + d * (r - 0.22), (0.62, 0.3, 0.2), K["slate"], head, 0.02, rot=R)
        B.cyl(f"SF_Bezel{k}", p + Vector((0, 0.08, 0)), 0.21, 0.12, K["silver"], head, axis='Y')
        B.cyl(f"SF_Dish{k}", p + Vector((0, 0.15, 0)), 0.17, 0.03, m_reflect, head, axis='Y')
        out["lamps"].append(B.cyl(f"SF_Lamp{k}", p + Vector((0, 0.18, 0)), 0.11, 0.05, m_led, head, axis='Y'))
    B.box("SF_Hub", C0 + Vector((0, 0.05, 0.55)), (0.7, 0.24, 0.4), K["slate"], head, 0.04)
    B.box("SF_HubLit", C0 + Vector((0, 0.18, 0.55)), (0.4, 0.02, 0.12), m_led, head, 0)
    out["centre"] = C0
    return out

# ============ BACK PLATING (lamellar armour: overlapping plates down the spine, replaces the back quills) ============
def build_plating():
    out = {"plates": []}
    m_rivet = K["steel"]
    spec = [  # (segment, y, z, width, length, tilt deg)
        ("Torso", 2.9, 3.0, 1.75, 1.2, -18), ("Torso", 2.0, 3.05, 1.9, 1.25, -4), ("Torso", 1.1, 2.6, 1.85, 1.2, 14),
        ("Torso", 0.25, 2.05, 1.7, 1.15, 22), ("Torso", -0.6, 1.5, 1.55, 1.1, 20), ("Tail1", -1.5, 1.2, 1.35, 1.1, 10),
        ("Tail1", -2.5, 1.38, 1.15, 1.05, 6), ("Tail1", -3.5, 1.5, 1.0, 1.0, 4), ("Tail2", -4.5, 1.7, 0.85, 0.95, 6),
        ("Tail2", -5.45, 1.9, 0.72, 0.9, 8),
    ]
    for k, (seg, y, z, w, ln, t) in enumerate(spec):
        par = HSEG(seg); R = RX(t)
        c = Vector((0, y, z))
        B.box(f"BP_Plate{k}", c, (w, ln, 0.16), K["slate"], par, 0.04, rot=R)
        B.box(f"BP_Ridge{k}", at(R, c, (0, 0, 0.1)), (0.18, ln * 0.9, 0.08), K["silver"], par, 0.02, rot=R)
        for s in (-1, 1):
            B.box(f"BP_Edge{k}{'L' if s > 0 else 'R'}", at(R, c, (s * (w / 2 - 0.04), 0, -0.06)), (0.1, ln * 0.96, 0.22), K["grey"], par, 0.02, rot=R)
            B.sphere(f"BP_Rivet{k}{'L' if s > 0 else 'R'}", at(R, c, (s * (w / 2 - 0.22), ln * 0.3, 0.09)), 0.05, m_rivet, par, 1)
        out["plates"].append(c)
    return out

# ============ STUN BREAKER (twin tesla coils behind the shoulders) ============
def build_breaker():
    torso = HSEG("Torso")
    m_volt = kmat("K_Volt", "7fe9ff", 0.0, 0.35, 4.0)
    m_copper = kmat("K_Copper", "c46a32", 0.95, 0.28)
    out = {"tops": [], "volt": m_volt, "coils": []}
    B.box("SB_Base", (0, 0.35, 2.12), (1.6, 0.9, 0.22), K["slate"], torso, 0.04, rot=RX(20))
    B.box("SB_BaseLit", (0, 0.72, 2.25), (0.9, 0.04, 0.06), m_volt, torso, 0, rot=RX(20))
    for s, side in ((1, "L"), (-1, "R")):
        c = Vector((s * 0.5, 0.35, 2.3))
        B.cyl(f"SB_Foot{side}", c, 0.28, 0.16, K["dark"], torso, axis='Z')
        B.cyl(f"SB_Column{side}", c + Vector((0, 0, 0.55)), 0.13, 0.95, K["grey"], torso, axis='Z')
        coil = []
        for k in range(6):
            coil.append(B.torus(f"SB_Coil{side}{k}", c + Vector((0, 0, 0.25 + k * 0.12)), 0.2, 0.045, m_copper, torso, axis='Z'))
        B.cyl(f"SB_Neck{side}", c + Vector((0, 0, 1.08)), 0.07, 0.2, K["silver"], torso, axis='Z')
        B.torus(f"SB_Toroid{side}", c + Vector((0, 0, 1.22)), 0.27, 0.1, K["silver"], torso, axis='Z')
        out["tops"].append(B.sphere(f"SB_Orb{side}", c + Vector((0, 0, 1.25)), 0.13, m_volt, torso, 2))
        out["coils"] += coil
    return out

# ============ RAZOR CALTROPS (drop chute: hopper on the tail base, rear flap) ============
def build_caltrops():
    tail = HSEG("Tail1")
    m_red = kmat("K_CaltropRed", "ff3048", 0.0, 0.4, 3.0)
    m_hz = kmat("K_Hazard", "ffb23c", 0.2, 0.45, 0.6)
    out = {"red": m_red, "spikes": []}
    c = Vector((0, -2.85, 1.62))
    R = RX(6)
    B.box("RC_Hopper", c, (1.05, 1.5, 0.78), K["slate"], tail, 0.06, rot=R)
    B.box("RC_Lid", at(R, c, (0, 0.05, 0.42)), (0.9, 1.25, 0.08), K["grey"], tail, 0.02, rot=R)
    for k in range(4):
        B.box(f"RC_Stripe{k}", at(R, c, (0.54, -0.45 + k * 0.3, 0.0)), (0.03, 0.14, 0.62), m_hz if k % 2 == 0 else K["dark"], tail, 0, rot=R)
        B.box(f"RC_StripeR{k}", at(R, c, (-0.54, -0.45 + k * 0.3, 0.0)), (0.03, 0.14, 0.62), m_hz if k % 2 == 0 else K["dark"], tail, 0, rot=R)
    B.box("RC_Window", at(R, c, (0, 0.3, 0.465)), (0.6, 0.6, 0.02), K["hole"], tail, 0, rot=R)
    for k in range(6):   # the spike magazine seen through the lid window
        u, v = (k % 3 - 1) * 0.17, (k // 3) * 0.24 + 0.18
        sp = B.cyl(f"RC_Spike{k}", at(R, c, (u, v, 0.5)), 0.07, 0.16, K["steel"], tail, axis='Z', r2=0.0, rot=R)
        out["spikes"].append(sp)
    B.box("RC_Light", at(R, c, (0, 0.78, 0.25)), (0.2, 0.04, 0.1), m_red, tail, 0, rot=R)
    flap = B.empty("RC_FlapHinge", at(R, c, (0, -0.78, 0.35)), tail, 0.1, rot=R)
    B.box("RC_Flap", at(R, c, (0, -0.8, 0.0)), (0.86, 0.06, 0.66), K["silver"], flap, 0.02, rot=R)
    B.box("RC_Chute", at(R, c, (0, -0.95, -0.32)), (0.6, 0.4, 0.18), K["dark"], tail, 0.02, rot=R @ RX(-25))
    out["flap"] = flap; out["mouth"] = at(R, c, (0, -1.1, -0.35))
    return out

# ============ GOO BLOB SHOOTER (spit sacs on the throat + jaw nozzle) ============
def build_goo():
    neck = HSEG("Neck"); head = HSEG("Head")
    m_goo = kmat("K_Goo", "9cff3a", 0.0, 0.25, 1.6)
    m_glass = kmat("K_GooGlass", "dfeee0", 0.0, 0.04, 0.0, alpha=0.32)
    out = {"goo": m_goo, "sacs": []}
    B.box("GB_Saddle", (0, 4.3, 2.05), (1.1, 0.7, 0.18), K["slate"], neck, 0.03, rot=RX(-28))
    for s_ in (1, -1):
        B.box(f"GB_Brace{'L' if s_ > 0 else 'R'}", (s_ * 0.92, 4.45, 1.2), (0.16, 0.5, 1.6), K["grey"], neck, 0.02, rot=RX(-20))
    for s, side in ((1, "L"), (-1, "R")):
        c = Vector((s * 1.12, 4.55, 0.42))
        g = B.sphere(f"GB_Sac{side}", c, 0.48, m_glass, neck, 2); g.scale = (0.85, 1.15, 0.9)
        f = B.sphere(f"GB_Goo{side}", c + Vector((0, 0, -0.05)), 0.4, m_goo, neck, 2); f.scale = (0.85, 1.15, 0.85)
        B.torus(f"GB_Clamp{side}", c, 0.43, 0.05, K["grey"], neck, axis='Y')
        B.box(f"GB_Strap{side}", c + Vector((-s * 0.3, 0, 0.1)), (0.3, 0.5, 0.16), K["dark"], neck, 0.02)
        out["sacs"].append((f, c))
    # the feed line forward to the nozzle under the jaw hinge
    B.cyl("GB_Feed", (0, 5.6, -0.15), 0.12, 1.4, K["rubber"], neck, axis='Y', rot=RX(8))
    B.box("GB_NozzleBlock", (0, 6.55, -0.32), (0.55, 0.6, 0.4), K["slate"], head, 0.03)
    B.cyl("GB_Nozzle", (0, 7.0, -0.38), 0.17, 0.5, K["silver"], head, axis='Y', r2=0.12, rot=RX(-10))
    B.cyl("GB_Mouth", (0, 7.26, -0.43), 0.1, 0.03, K["hole"], head, axis='Y', rot=RX(-10))
    B.torus("GB_MouthRing", (0, 7.24, -0.42), 0.13, 0.03, m_goo, head, axis='Y', rot=RX(-10))
    out["mouth"] = Vector((0, 7.32, -0.44))
    return out

# ============ ADRENALINE INJECTOR (stim shot: side injector on the chest + hose into the neck) ============
def build_hadren():
    torso = HSEG("Torso")
    m_stim = kmat("K_Stim", "5fd16a", 0.0, 0.3, 2.2)
    m_glass = kmat("K_StimGlass", "e8f2ea", 0.0, 0.04, 0.0, alpha=0.3)
    out = {"stim": m_stim}
    c = Vector((1.42, 2.95, 1.05))
    R = RY(-18)
    B.box("AI_Frame", at(R, c, (-0.12, 0, 0)), (0.18, 0.5, 1.5), K["slate"], torso, 0.03, rot=R)
    B.cyl("AI_CapTop", at(R, c, (0.12, 0, 0.66)), 0.24, 0.16, K["silver"], torso, axis='Z', rot=R)
    B.cyl("AI_CapBot", at(R, c, (0.12, 0, -0.66)), 0.24, 0.16, K["silver"], torso, axis='Z', rot=R)
    B.cyl("AI_Glass", at(R, c, (0.12, 0, 0)), 0.2, 1.18, m_glass, torso, axis='Z', rot=R)
    lvl = B.empty("AI_Level", at(R, c, (0.12, 0, -0.58)), torso, 0.08, rot=R)
    out["fluid"] = B.cyl("AI_Fluid", at(R, c, (0.12, 0, -0.04)), 0.16, 1.06, m_stim, lvl, axis='Z', rot=R)
    pl = B.empty("AI_Plunger", at(R, c, (0.12, 0, 0.76)), torso, 0.08, rot=R)
    B.cyl("AI_Rod", at(R, c, (0.12, 0, 0.98)), 0.05, 0.44, K["steel"], pl, axis='Z', rot=R)
    B.cyl("AI_Thumb", at(R, c, (0.12, 0, 1.22)), 0.16, 0.07, K["grey"], pl, axis='Z', rot=R)
    B.box("AI_Pip", at(R, c, (0.3, 0, 0.4)), (0.04, 0.12, 0.3), m_stim, torso, 0, rot=R)
    # hose from the bottom cap round into the neck
    pts = [at(R, c, (0.12, 0, -0.74)), Vector((1.5, 3.4, 0.35)), Vector((1.15, 3.9, 0.85)), Vector((0.7, 4.1, 1.35))]
    hose = []
    for i in range(len(pts) - 1):
        a, b = pts[i], pts[i + 1]
        mid = (a + b) / 2; d = b - a
        Rr = d.to_track_quat('Y', 'Z').to_matrix()
        hose.append(B.cyl(f"AI_Hose{i}", mid, 0.07, d.length + 0.08, K["rubber"], torso, axis='Y', rot=Rr))
    B.cyl("AI_Needle", Vector((0.62, 4.15, 1.42)), 0.04, 0.3, K["steel"], torso, axis='Y', rot=Vector((-0.6, 0.3, 0.6)).to_track_quat('Y', 'Z').to_matrix())
    out["hose_pts"] = pts; out["plunger"] = pl; out["level"] = lvl
    return out

# ============ CRUISE MISSILE (back launcher: cradle on the hump, missile lies along the back) ============
def build_cmissile():
    torso = HSEG("Torso")
    m_thr = kmat("K_MissileThrust", "ff7a1a", 0.0, 0.4, 4.0)
    m_nose = kmat("K_MissileNose", "d8392e", 0.3, 0.35)
    m_nav = kmat("K_NavRed", "ff3048", 0.0, 0.4, 3.0)
    out = {"thrust": m_thr, "nav": m_nav}
    B.box("CM_Base", (0, 1.85, 3.15), (1.0, 2.2, 0.18), K["slate"], torso, 0.04, rot=RX(-6))
    for s in (-1, 1):
        B.box(f"CM_Rail{'L' if s > 0 else 'R'}", (s * 0.36, 1.85, 3.32), (0.1, 2.3, 0.14), K["silver"], torso, 0.02, rot=RX(-6))
    hinge = B.empty("CM_Cradle", (0, 0.85, 3.32), torso, 0.2)
    B.box("CM_Arm", (0, 1.85, 3.36), (0.58, 2.0, 0.12), K["grey"], hinge, 0.02, rot=RX(-6))
    msl = B.empty("CM_Missile", (0, 1.9, 3.72), hinge, 0.2, rot=RX(-6))
    R = RX(-6)
    o = Vector((0, 1.9, 3.72))
    B.cyl("CM_Body", at(R, o, (0, 0, 0)), 0.26, 2.0, K["steel"], msl, axis='Y', rot=R)
    B.cyl("CM_Nose", at(R, o, (0, 1.25, 0)), 0.26, 0.5, m_nose, msl, axis='Y', r2=0.04, rot=R)
    B.torus("CM_Band", at(R, o, (0, 0.6, 0)), 0.27, 0.03, K["dark"], msl, axis='Y', rot=R)
    for k in range(4):
        a = math.radians(45 + 90 * k)
        B.box(f"CM_Fin{k}", at(R, o, (math.cos(a) * 0.36, -0.85, math.sin(a) * 0.36)), (0.06, 0.36, 0.26), K["slate"], msl, 0.01,
              rot=R @ Matrix.Rotation(-a + math.pi / 2, 3, 'Y'))
    B.cyl("CM_Nozzle", at(R, o, (0, -1.08, 0)), 0.2, 0.18, K["dark"], msl, axis='Y', r2=0.24, rot=R)
    out["glow"] = B.cyl("CM_Glow", at(R, o, (0, -1.18, 0)), 0.15, 0.03, m_thr, msl, axis='Y', rot=R)
    B.box("CM_Nav", (0, 2.95, 3.3), (0.16, 0.06, 0.08), m_nav, torso, 0)
    out["cradle"] = hinge; out["missile"] = msl
    return out

def build_all():
    # the lamellar armour replaces the 7 back quills
    for n in range(1, 8):
        ob = O.get(f"HERRERA_Torso_quill{n}")
        if ob: ob.hide_render = True; ob.hide_viewport = True
    return {"quills": build_quills(), "glider": build_glider(), "smoke": build_smoke(), "strobe": build_strobe(),
            "plating": build_plating(), "breaker": build_breaker(), "caltrops": build_caltrops(), "goo": build_goo(),
            "hadren": build_hadren(), "cmissile": build_cmissile()}
