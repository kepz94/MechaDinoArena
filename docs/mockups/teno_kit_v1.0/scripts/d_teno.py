# Teno kit v1.0 - the 7 Teno parts redesigned in the Raptor / Pachy / Herrera Kit v1.0 language
# (slate / silver / grey / dark / hole / steel + one signature glow per part, the same kmat() materials), keeping the
# concepts Kepu picked for the Teno before (2026-11-05: Pincer Tail, Back Cannon, Quake Hooves, Shriek Sacs, Alarm Beacon,
# Chicken-Leg Rams, Shield Mane).
# Blender model space: the Teno faces +Y, +Z up, +X = the Teno's "...L" side. Positions are relative to TENO_Root at rest
# (= the Torso joint = the HumanoidRootPart). rb(x, y, z) turns a Roblox HumanoidRootPart-space point into it.
# Model space is the scale-1 TenoModelData; the Builder maps it x KS (2) into the world (1 Blender unit = 1 stud).
import bpy, math
from mathutils import Matrix, Vector

TROOT = O["TENO_Root"]
TCOL = bpy.data.collections["TENO"]
KS = 2.0                                       # in game the Teno is ScaleTo(2) (RaptorScale TenoScale): build x2
B = Builder(TCOL, TROOT.matrix_world.copy() @ Matrix.Scale(KS, 4))
K = kit()
TSEG = lambda n: O[f"TENO_{n}"]
def rb(x, y, z): return Vector((x, -z, y))
RX = lambda d: Matrix.Rotation(math.radians(d), 3, 'X')
RY = lambda d: Matrix.Rotation(math.radians(d), 3, 'Y')
RZ = lambda d: Matrix.Rotation(math.radians(d), 3, 'Z')
def at(R, c, v): return Vector(c) + R @ Vector(v)
def rod(name, a, b, r, m, parent, r2=None):
    """a cylinder from point a to point b (model space)"""
    a, b = Vector(a), Vector(b); d = b - a
    R = d.normalized().to_track_quat('Y', 'Z').to_matrix()
    return B.cyl(name, (a + b) / 2, r, d.length, m, parent, axis='Y', r2=r2, rot=R)

# ============ TAIL GRAB & FLING: Pincer Tail (a grapple head on the tail tip, two hydraulic jaws) ============
def build_tgrab():
    t5, t4 = TSEG("Tail5"), TSEG("Tail4")
    R = RX(30)                                   # Tail5 runs back (-Y) and 30 deg down
    c = rb(0, 1.2, 14.94)
    out = {"jaws": [], "glow": K["amber"]}
    B.box("TG_Sleeve", at(R, c, (0, -0.55, 0)), (0.6, 1.5, 0.54), K["slate"], t5, 0.04, rot=R)
    B.torus("TG_Collar", at(R, c, (0, 0.22, 0)), 0.33, 0.05, K["silver"], t5, axis='Y', rot=R)
    B.box("TG_Spine", at(R, c, (0, -0.5, 0.3)), (0.16, 1.4, 0.08), K["grey"], t5, 0.01, rot=R)
    for k in range(3):
        B.box(f"TG_Clip{k}", at(R, c, (0, 0.6 - k * 0.5, 0.29)), (0.3, 0.1, 0.06), K["dark"], t5, 0, rot=R)
    head = at(R, c, (0, -1.55, -0.02))
    B.box("TG_Head", head, (0.9, 0.62, 0.66), K["slate"], t5, 0.06, rot=R)
    B.box("TG_HeadTop", at(R, head, (0, 0.05, 0.33)), (0.6, 0.45, 0.06), K["grey"], t5, 0.02, rot=R)
    B.cyl("TG_Throat", at(R, head, (0, -0.31, 0)), 0.18, 0.04, K["hole"], t5, axis='Y', rot=R)
    B.box("TG_LampL", at(R, head, (0.4, -0.12, 0.1)), (0.03, 0.22, 0.12), K["amber"], t5, 0, rot=R)
    B.box("TG_LampR", at(R, head, (-0.4, -0.12, 0.1)), (0.03, 0.22, 0.12), K["amber"], t5, 0, rot=R)
    # piston along the top of the sleeve to the head
    rod("TG_Piston", at(R, c, (0, 0.1, 0.38)), at(R, c, (0, -0.9, 0.38)), 0.09, K["dark"], t5)
    rod("TG_PistonRod", at(R, c, (0, -0.85, 0.38)), at(R, c, (0, -1.3, 0.38)), 0.045, K["steel"], t5)
    # jaws: left / right, each a hinge empty at the head's front corners; built closed, scenes open them (rotate about Z)
    for s, side in ((1, "L"), (-1, "R")):
        hp = at(R, head, (s * 0.34, -0.28, 0))
        hv = B.empty(f"TG_Jaw{side}", hp, t5, 0.2, rot=R)
        B.cyl(f"TG_Hinge{side}", hp, 0.13, 0.5, K["dark"], hv, axis='Z', rot=R)
        # three segments curving in toward the centre line: a pincer (closed: the tips meet)
        cur = Vector(hp); d = -16.0                 # rest: a little open (the tips 0.35 apart)
        for k, (ln, th, turn) in enumerate(((0.85, 0.3, 0), (0.7, 0.26, 26), (0.5, 0.22, 34))):
            d += turn
            dirv = R @ (RZ(s * d) @ Vector((0, -1, 0)))
            mid = cur + dirv * (ln / 2)
            Rj = R @ RZ(s * d)
            B.box(f"TG_Jaw{side}{k}", mid, (th, ln, 0.36 - k * 0.06), K["steel"] if k == 2 else K["silver"], hv, 0.02, rot=Rj)
            if k == 0:
                B.box(f"TG_JawGlow{side}", mid + R @ (RZ(s * d) @ Vector((-s * th / 2, 0, 0))), (0.03, ln * 0.8, 0.08), K["amber"], hv, 0, rot=Rj)
            cur = cur + dirv * ln
        out["jaws"].append((hv, s))
    out["tip"] = at(R, head, (0, -1.9, 0))
    return out

# ============ BOULDER MORTAR: Back Cannon (dorsal mortar turret + a 2-boulder rack on the hips) ============
def build_tmortar():
    torso = TSEG("Torso")
    m_hot = kmat("K_MortarHot", "ff7a1a", 0.0, 0.4, 3.0)
    m_rock = kmat("K_Rock", "8a8478", 0.0, 0.85)
    out = {"hot": m_hot, "rocks": []}
    B.cyl("TM_Ring", (0, 1.05, 0.98), 0.66, 0.16, K["slate"], torso, axis='Z')
    B.torus("TM_RingTrim", (0, 1.05, 1.06), 0.66, 0.04, K["silver"], torso, axis='Z')
    for s, side in ((1, "L"), (-1, "R")):
        B.box(f"TM_Cheek{side}", (s * 0.46, 1.05, 1.42), (0.14, 0.8, 0.7), K["grey"], torso, 0.03)
        B.cyl(f"TM_Pin{side}", (s * 0.55, 1.05, 1.5), 0.14, 0.1, K["steel"], torso, axis='X')
    piv = B.empty("TM_Elev", (0, 1.05, 1.5), torso, 0.25)
    R = RX(48)
    o = Vector((0, 1.05, 1.5))
    B.cyl("TM_Tube", at(R, o, (0, 0.55, 0)), 0.36, 1.7, K["dark"], piv, axis='Y', rot=R)
    B.box("TM_Breech", at(R, o, (0, -0.45, 0)), (0.66, 0.5, 0.66), K["slate"], piv, 0.05, rot=R)
    B.box("TM_Vent", at(R, o, (0, -0.45, 0.34)), (0.42, 0.3, 0.03), m_hot, piv, 0, rot=R)
    for k in range(3):
        B.torus(f"TM_Band{k}", at(R, o, (0, 0.05 + k * 0.45, 0)), 0.37, 0.035, K["grey"], piv, axis='Y', rot=R)
    B.torus("TM_Muzzle", at(R, o, (0, 1.42, 0)), 0.39, 0.07, K["steel"], piv, axis='Y', rot=R)
    B.cyl("TM_Bore", at(R, o, (0, 1.42, 0)), 0.27, 0.05, K["hole"], piv, axis='Y', rot=R)
    out["glow"] = B.torus("TM_Glow", at(R, o, (0, 1.38, 0)), 0.28, 0.035, m_hot, piv, axis='Y', rot=R)
    out["muzzle"] = at(R, o, (0, 1.6, 0))
    # rack on the hips with the 2 boulders (Lobs 2 boulders side by side)
    B.box("TM_Rack", (0, -0.35, 1.2), (1.1, 0.75, 0.12), K["slate"], torso, 0.03)
    for s, side in ((1, "L"), (-1, "R")):
        B.box(f"TM_RackPost{side}", (s * 0.53, -0.35, 1.42), (0.06, 0.7, 0.36), K["grey"], torso, 0.01)
        out["rocks"].append(B.sphere(f"TM_Rock{side}", (s * 0.25, -0.35, 1.52), 0.27, m_rock, torso, sub=1))
    B.box("TM_RackBar", (0, -0.35, 1.62), (1.1, 0.06, 0.06), K["silver"], torso, 0)
    out["pivot"] = piv
    return out

# ============ STOMP SHOCKWAVE: Quake Hooves (iron boots on both front feet, magma vents, forearm rams) ============
def build_tstomp():
    m_mag = kmat("K_Magma", "ff6212", 0.0, 0.4, 3.0)
    out = {"magma": m_mag, "soles": []}
    for s, side in ((1, "L"), (-1, "R")):
        arm = TSEG("Arm" + side)
        x = s * 0.655
        B.box(f"TS_Shell{side}", (x, 2.45, -3.08), (0.7, 0.66, 0.46), K["slate"], arm, 0.05)
        B.box(f"TS_Toe{side}", (x, 2.82, -3.2), (0.66, 0.14, 0.3), K["grey"], arm, 0.03)
        sole = B.box(f"TS_Sole{side}", (x, 2.48, -3.33), (0.8, 0.8, 0.08), K["steel"], arm, 0.02)
        out["soles"].append(sole)
        for k in (-1, 0, 1):
            B.box(f"TS_Vent{side}{k + 1}", (x + s * 0.355, 2.45 + k * 0.17, -3.1), (0.02, 0.1, 0.22), m_mag, arm, 0)
        B.box(f"TS_VentIn{side}", (x - s * 0.355, 2.45, -3.1), (0.02, 0.42, 0.12), m_mag, arm, 0)
        B.box(f"TS_Cuff{side}", (x, 2.24, -2.45), (0.5, 0.48, 0.32), K["grey"], arm, 0.03)
        rod(f"TS_Ram{side}", (x, 2.0, -2.25), (x, 2.12, -2.78), 0.08, K["dark"], arm)
        rod(f"TS_RamRod{side}", (x, 2.12, -2.72), (x, 2.2, -2.96), 0.04, K["steel"], arm)
    return out

# ============ HERD BELLOW: Shriek Sacs (throat collar with two horn speakers and a resonator) ============
def build_tbellow():
    neck = TSEG("Neck")
    m_g = kmat("K_BellowGlow", "62ff9a", 0.0, 0.4, 2.8)
    out = {"glow": m_g, "horns": []}
    R = RX(-14)
    c = Vector((0, 3.72, 0.02))
    B.box("TB_Collar", c, (1.16, 0.4, 1.3), K["slate"], neck, 0.05, rot=R)
    for k in (-1, 1):
        B.box(f"TB_Rib{'F' if k > 0 else 'B'}", at(R, c, (0, k * 0.22, 0)), (1.2, 0.05, 1.34), K["silver"], neck, 0.01, rot=R)
    B.cyl("TB_Resonator", at(R, c, (0, 0.05, -0.72)), 0.22, 0.75, K["grey"], neck, axis='Y', rot=R)
    B.box("TB_ResGlow", at(R, c, (0, 0.05, -0.95)), (0.08, 0.5, 0.03), m_g, neck, 0, rot=R)
    for s, side in ((1, "L"), (-1, "R")):
        base = at(R, c, (s * 0.6, 0.05, 0.12))
        Rh = R @ RZ(s * -25)                     # horns flare out and a little forward
        B.box(f"TB_Mount{side}", base, (0.14, 0.34, 0.34), K["dark"], neck, 0.02, rot=R)
        hc = Vector(base) + Rh @ Vector((s * 0.38, 0, 0))
        B.cyl(f"TB_Horn{side}", hc, 0.13, 0.62, K["silver"], neck, axis='X', r2=0.36, rot=Rh) if s > 0 else \
            B.cyl(f"TB_Horn{side}", hc, 0.36, 0.62, K["silver"], neck, axis='X', r2=0.13, rot=Rh)
        mouth = hc + Rh @ Vector((s * 0.32, 0, 0))
        B.cyl(f"TB_Cone{side}", mouth, 0.31, 0.03, K["hole"], neck, axis='X', rot=Rh)
        B.torus(f"TB_Ring{side}", mouth, 0.36, 0.04, m_g, neck, axis='X', rot=Rh)
        out["horns"].append((mouth, Rh @ Vector((s, 0, 0))))
    return out

# ============ CHALLENGE CALL: Alarm Beacon (crown beacon with a spinning reflector, brow lamps, antenna) ============
def build_tchallenge():
    head = TSEG("Head")
    m_red = kmat("K_AlarmRed", "ff3048", 0.0, 0.3, 3.0)
    m_glass = kmat("K_AlarmGlass", "ff5a6e", 0.0, 0.08, 1.2, alpha=0.55)
    out = {"red": m_red}
    base = Vector((0, 5.12, 0.84))
    B.box("TC_Base", base, (0.56, 0.56, 0.14), K["slate"], head, 0.03)
    B.cyl("TC_Plinth", base + Vector((0, 0, 0.12)), 0.22, 0.1, K["silver"], head, axis='Z')
    B.cyl("TC_Core", base + Vector((0, 0, 0.32)), 0.12, 0.3, m_red, head, axis='Z')
    spin = B.empty("TC_Spin", base + Vector((0, 0, 0.32)), head, 0.15)
    B.box("TC_Reflector", base + Vector((0.07, 0, 0.32)), (0.03, 0.2, 0.28), K["steel"], spin, 0)
    B.sphere("TC_Dome", base + Vector((0, 0, 0.36)), 0.22, m_glass, head, sub=2)
    for k in range(4):
        a = math.radians(45 + 90 * k)
        B.cyl(f"TC_Post{k}", base + Vector((math.cos(a) * 0.22, math.sin(a) * 0.22, 0.32)), 0.022, 0.42, K["grey"], head, axis='Z')
    B.torus("TC_CageRing", base + Vector((0, 0, 0.55)), 0.23, 0.025, K["grey"], head, axis='Z')
    rod("TC_Antenna", base + Vector((0, -0.2, 0.1)), base + Vector((0, -0.55, 0.95)), 0.025, K["steel"], head)
    B.sphere("TC_AntennaTip", base + Vector((0, -0.55, 0.97)), 0.06, m_red, head, sub=1)
    for s, side in ((1, "L"), (-1, "R")):
        B.box(f"TC_Brow{side}", (s * 0.46, 5.33, 0.72), (0.3, 0.12, 0.06), m_red, head, 0)
        B.box(f"TC_BrowHood{side}", (s * 0.46, 5.32, 0.77), (0.36, 0.18, 0.05), K["dark"], head, 0.01)
    out["spin"] = spin; out["beacon"] = base + Vector((0, 0, 0.36))
    return out

# ============ HYDRAULIC LEAP: Chicken-Leg Rams (outer thigh-to-shin rams, knee coils, heel springs) ============
def build_tleap():
    m_y = kmat("K_LeapCoil", "ffd34d", 0.0, 0.4, 3.0)
    out = {"coil": m_y, "rams": []}
    for s, side in ((1, "L"), (-1, "R")):
        leg, shin, foot = TSEG("Leg" + side), TSEG("Shin" + side), TSEG("Foot" + side)
        x = s * 1.12
        B.box(f"TL_ThighClamp{side}", (s * 1.06, 0.06, -0.72), (0.14, 0.7, 0.62), K["slate"], leg, 0.03)
        B.cyl(f"TL_Pivot{side}", (x, 0.06, -0.86), 0.12, 0.12, K["steel"], leg, axis='X')
        rod(f"TL_Barrel{side}", (x, 0.06, -0.86), (x, 0.2, -1.95), 0.12, K["dark"], leg)
        for k in range(3):
            B.torus(f"TL_Coil{side}{k}", (x, 0.08 + 0.03 * k, -1.02 - 0.12 * k), 0.15, 0.03, m_y, leg, axis='Z')
        B.box(f"TL_ShinClamp{side}", (s * 0.98, 0.25, -2.6), (0.12, 0.5, 0.42), K["slate"], shin, 0.03)
        rod(f"TL_Rod{side}", (x, 0.18, -1.7), (x, 0.26, -2.62), 0.055, K["steel"], shin)
        B.cyl(f"TL_Knuckle{side}", (x, 0.26, -2.62), 0.1, 0.1, K["silver"], shin, axis='X')
        B.box(f"TL_Heel{side}", (s * 0.72, -0.12, -3.2), (0.36, 0.3, 0.14), K["grey"], foot, 0.02)
        B.box(f"TL_HeelGlow{side}", (s * 0.72, -0.28, -3.2), (0.28, 0.03, 0.07), m_y, foot, 0)
        out["rams"].append(s)
    return out

# ============ SHIELD ARMOR: Shield Mane (emitter fins along the shoulders, twin shoulder nodes) ============
def build_tmud():
    torso, neck = TSEG("Torso"), TSEG("Neck")
    m_p = kmat("K_ShieldGlow", "9646ff", 0.0, 0.35, 3.2)
    out = {"glow": m_p, "fins": []}
    R = RX(-12)
    B.box("TA_Spine", (0, 2.4, 0.5), (0.7, 1.25, 0.14), K["slate"], torso, 0.03, rot=R)
    for k in range(4):
        y = 1.9 + k * 0.32; h = 0.5 - 0.05 * k
        z = 0.57 - (y - 1.9) * 0.21
        fin = B.box(f"TA_Fin{k}", (0, y, z + h / 2), (0.08, 0.3, h), K["grey"], torso, 0.01, rot=R @ RX(-18))
        B.box(f"TA_FinTip{k}", (0, y + 0.06, z + h + 0.02), (0.1, 0.18, 0.06), m_p, torso, 0, rot=R @ RX(-18))
        out["fins"].append(fin)
    B.box("TA_NeckFin", (0, 2.95, 0.42), (0.08, 0.26, 0.32), K["grey"], neck, 0.01, rot=RX(-30))
    B.box("TA_NeckFinTip", (0, 3.0, 0.6), (0.1, 0.16, 0.05), m_p, neck, 0, rot=RX(-30))
    for s, side in ((1, "L"), (-1, "R")):
        c = Vector((s * 0.74, 2.3, 0.08))
        B.box(f"TA_NodeMount{side}", c - Vector((s * 0.06, 0, 0)), (0.12, 0.42, 0.42), K["slate"], torso, 0.02)
        B.cyl(f"TA_Node{side}", c + Vector((s * 0.06, 0, 0)), 0.17, 0.16, K["silver"], torso, axis='X')
        B.torus(f"TA_NodeRing{side}", c + Vector((s * 0.15, 0, 0)), 0.15, 0.03, m_p, torso, axis='X')
        B.sphere(f"TA_NodeCore{side}", c + Vector((s * 0.12, 0, 0)), 0.09, m_p, torso, sub=1)
    out["center"] = Vector((0, 0.0, 0.2))
    return out

def build_all():
    return {"tgrab": build_tgrab(), "tmortar": build_tmortar(), "tstomp": build_tstomp(), "tbellow": build_tbellow(),
            "tchallenge": build_tchallenge(), "tleap": build_tleap(), "tmud": build_tmud()}
