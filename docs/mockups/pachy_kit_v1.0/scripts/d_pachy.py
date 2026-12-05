# Pachy kit quality pass v1.0 - the 8 Pachy parts redesigned in the Raptor Kit v1.0 language
# (slate / silver / grey / dark / hole / steel + one signature glow per part, the same kmat() materials).
# Blender model space: the Pachy faces +Y, +Z up, +X = the Pachy's right. Positions relative to PACHY_Root at rest.
# 1 Blender unit = 1 stud (the Blender Pachy is the 2x in-game build).
import bpy, math
from mathutils import Matrix, Vector

PROOT = O["PACHY_Root"]
PCOL = bpy.data.collections["PACHY"]
B = Builder(PCOL, PROOT.matrix_world.copy())
K = kit()
PSEG = lambda n: O[f"PACHY_{n}"]
def frame(xv, yv, zv):
    return Matrix((Vector(xv), Vector(yv), Vector(zv))).transposed()
def nrm(v): return Vector(v).normalized()

# ============ MED-STATION (dorsal cradle + drop pad) ============
def med_pad(name, c, parent, rot=None):
    """the pad itself (folded); returns parts for the unfold animation. c = pad centre, rot = pad frame (z = up)"""
    rot = rot or Matrix.Identity(3)
    m_green = kmat("K_MedGreen", "46e08a", 0.0, 0.35, 2.5)
    m_cross = kmat("K_MedCross", "b8ffd4", 0.0, 0.3, 4.0)
    def P(x, y, z): return Vector(c) + rot @ Vector((x, y, z))
    rt = B.empty(name, P(0, 0, 0), parent, 0.3, rot=rot)
    B.cyl(f"{name}_Body", P(0, 0, 0), 0.95, 0.42, K["slate"], rt, axis='Z', rot=rot)
    B.torus(f"{name}_Rim", P(0, 0, 0.05), 0.95, 0.07, K["silver"], rt, axis='Z', rot=rot)
    B.cyl(f"{name}_Ring", P(0, 0, 0.23), 0.72, 0.05, m_green, rt, axis='Z', rot=rot)
    B.cyl(f"{name}_Top", P(0, 0, 0.26), 0.62, 0.06, K["dark"], rt, axis='Z', rot=rot)
    core = B.empty(f"{name}_CoreLift", P(0, 0, 0.26), rt, 0.15, rot=rot)
    B.cyl(f"{name}_Core", P(0, 0, 0.33), 0.32, 0.14, K["grey"], core, axis='Z', rot=rot)
    B.box(f"{name}_CrossA", P(0, 0, 0.42), (0.46, 0.13, 0.05), m_cross, core, 0, rot=rot)
    B.box(f"{name}_CrossB", P(0, 0, 0.42), (0.13, 0.46, 0.05), m_cross, core, 0, rot=rot)
    legs = []
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        hx, hy = math.cos(a) * 0.82, math.sin(a) * 0.82
        R = rot @ Matrix.Rotation(a, 3, 'Z')
        hv = B.empty(f"{name}_Hinge{k}", P(hx, hy, -0.1), rt, 0.08, rot=R)
        B.box(f"{name}_Leg{k}", P(hx + math.cos(a) * 0.32, hy + math.sin(a) * 0.32, -0.1), (0.7, 0.16, 0.1), K["grey"], hv, 0.01, rot=R)
        B.box(f"{name}_Foot{k}", P(hx + math.cos(a) * 0.64, hy + math.sin(a) * 0.64, -0.16), (0.16, 0.24, 0.08), m_green, hv, 0, rot=R)
        legs.append(hv)
    return {"root": rt, "core": core, "legs": legs, "green": m_green, "cross": m_cross}

def build_med():
    torso = PSEG("Torso")
    tilt = Matrix.Rotation(math.radians(15), 3, 'X')
    B.box("MS_Saddle", (0, 0.6, 3.52), (2.3, 2.7, 0.32), K["slate"], torso, 0.05, rot=tilt)
    B.box("MS_SaddleTrim", (0, 0.6, 3.7), (2.0, 2.4, 0.06), K["silver"], torso, 0.02, rot=tilt)
    for s in (-1, 1):
        B.box(f"MS_Strap{s}", (s * 1.2, 0.6, 2.7), (0.16, 0.7, 1.7), K["dark"], torso, 0.02, rot=tilt)
        B.box(f"MS_Light{s}", (s * 1.17, 0.6, 3.52), (0.04, 1.8, 0.08), kmat("K_MedGreen", "46e08a", 0.0, 0.35, 2.5), torso, 0, rot=tilt)
    clamps = []
    for k, (cx, cy) in enumerate(((1.0, 1.55), (-1.0, 1.55), (1.0, -0.35), (-1.0, -0.35))):
        hv = B.empty(f"MS_ClampHinge{k}", (cx, cy, 3.75 + (cy - 0.6) * 0.27), torso, 0.08, rot=tilt)
        B.box(f"MS_Clamp{k}", (cx * 0.86, cy, 4.0 + (cy - 0.6) * 0.27), (0.18, 0.3, 0.5), K["silver"], hv, 0.02, rot=tilt)
        clamps.append((hv, 1 if cx > 0 else -1))
    pad = med_pad("MS_Pad", (0, 0.6, 4.02), torso, rot=tilt)
    return {"pad": pad, "clamps": clamps, "tilt": tilt}

# ============ GRAPPLING HOOK (right forearm winch gauntlet, replaces the forearm) ============
HK_E = Vector((1.74, 5.18, -0.37))          # elbow
HK_D = nrm((0.0, 0.51, -0.86))              # along the forearm (59 deg down at rest; +59 deg about X lifts it level)
HK_N = Vector((1, 0, 0)).cross(HK_D)        # the top of the forearm
HK_R = frame((1, 0, 0), HK_D, HK_N)
def fa(u, v=0.0, w=0.0): return HK_E + HK_D * u + HK_N * v + Vector((w, 0, 0))
def build_hook():
    arm = PSEG("ArmL")
    m_amber = K["amber"]; m_brass = kmat("K_Brass", "c9a34a", 0.9, 0.3)
    m_cable = kmat("K_Cable", "4a4f58", 0.7, 0.45)
    m_tip = kmat("K_HookTip", "ffc45a", 0.0, 0.35, 3.5)
    B.cyl("HK_Cuff", fa(-0.05), 0.5, 0.36, K["silver"], arm, rot=HK_R)
    B.cyl("HK_CuffBand", fa(-0.05), 0.53, 0.1, K["dark"], arm, rot=HK_R)
    B.box("HK_Housing", fa(1.0), (0.98, 2.1, 0.92), K["slate"], arm, 0.07, rot=HK_R)
    B.box("HK_TopPlate", fa(1.0, 0.48), (0.8, 1.7, 0.08), K["grey"], arm, 0.02, rot=HK_R)
    B.box("HK_Strip", fa(1.0, 0.52), (0.08, 1.4, 0.04), m_amber, arm, 0, rot=HK_R)
    for k in range(3):
        B.box(f"HK_Pip{k}", fa(0.35 + k * 0.22, 0.52, -0.28), (0.1, 0.12, 0.04), m_amber, arm, 0, rot=HK_R)
    B.box("HK_Belly", fa(1.1, -0.5), (0.7, 1.6, 0.12), K["dark"], arm, 0.02, rot=HK_R)
    # winch drum on the outer side (+X), turns while reeling
    drum = B.empty("HK_Drum", fa(0.95, 0.0, 0.62), arm, 0.25, rot=HK_R)
    B.cyl("HK_DrumCore", fa(0.95, 0.0, 0.62), 0.36, 0.34, m_cable, drum, axis='X', rot=HK_R)
    for k in range(3):
        B.torus(f"HK_Wrap{k}", fa(0.95, 0.0, 0.52 + k * 0.1), 0.37, 0.045, m_brass, drum, axis='X', rot=HK_R)
    B.cyl("HK_DrumCheekA", fa(0.95, 0.0, 0.45), 0.46, 0.05, m_brass, drum, axis='X', rot=HK_R)
    B.cyl("HK_DrumCheekB", fa(0.95, 0.0, 0.8), 0.46, 0.05, m_brass, drum, axis='X', rot=HK_R)
    for k in range(4):
        a = k * math.pi / 2
        B.box(f"HK_Spoke{k}", fa(0.95 + math.cos(a) * 0.22, math.sin(a) * 0.22, 0.84), (0.04, 0.32, 0.06), K["silver"], drum, 0,
              rot=HK_R @ Matrix.Rotation(a, 3, 'X'))
    B.box("HK_DrumGuard", fa(0.95, 0.5, 0.62), (0.4, 1.0, 0.1), K["slate"], arm, 0.02, rot=HK_R)
    # muzzle collar + the grapple head seated in it
    B.cyl("HK_Muzzle", fa(2.16), 0.5, 0.26, K["silver"], arm, rot=HK_R)
    B.torus("HK_MuzzleLip", fa(2.3), 0.44, 0.05, K["grey"], arm, rot=HK_R)
    B.cyl("HK_Bore", fa(2.3), 0.3, 0.04, K["hole"], arm, rot=HK_R)
    head = B.empty("HK_Head", fa(2.3), arm, 0.25, rot=HK_R)
    B.cyl("HK_Shank", fa(2.55), 0.13, 0.55, K["steel"], head, rot=HK_R)
    B.cyl("HK_Nose", fa(2.9), 0.16, 0.18, K["slate"], head, rot=HK_R, r2=0.06)
    claws = []
    for k in range(3):
        a = math.pi / 2 + 2 * math.pi * k / 3
        ca, sa = math.cos(a), math.sin(a)
        R = HK_R @ Matrix.Rotation(math.pi / 2 - a, 3, 'Y')
        hv = B.empty(f"HK_ClawHinge{k}", fa(2.42, sa * 0.2, ca * 0.2), head, 0.06, rot=R)
        B.box(f"HK_Claw{k}", fa(2.72, sa * 0.27, ca * 0.27), (0.12, 0.62, 0.12), K["steel"], hv, 0.01, rot=R)
        B.box(f"HK_ClawTip{k}", fa(3.04, sa * 0.2, ca * 0.2), (0.13, 0.2, 0.13), m_tip, hv, 0, rot=R @ Matrix.Rotation(math.radians(35), 3, 'X'))
        claws.append((hv, a))
    return {"head": head, "drum": drum, "claws": claws, "cable": m_cable, "tip": m_tip,
            "muzzle_local": fa(2.3), "arm": arm}

# ============ MECHA LEGS (piston shins + heel vents) ============
def build_legs():
    m_vent = kmat("K_LegVent", "ff8a2a", 0.0, 0.4, 1.0)
    out = {"rods": [], "vents": [], "vent_mat": m_vent, "nozzles": []}
    for s, side in ((1, "L"), (-1, "R")):     # rig "L" = the +X leg
        x = s * 1.73
        shin = PSEG("Shin" + side); foot = PSEG("Foot" + side)
        Kn = Vector((x, 0.7, -3.2)); A = Vector((x, -0.9, -5.8))
        up = (Kn - A).normalized()
        zb = Vector((1, 0, 0)).cross(up)        # back of the shin
        R = frame((1, 0, 0), up, zb)
        C = (Kn + A) / 2
        def S(t, back=0.0, side_=0.0): return C + up * t + zb * back + Vector((side_, 0, 0))
        B.box(f"ML_Plate{side}", S(0.0, -0.58), (1.18, 2.7, 0.22), K["slate"], shin, 0.05, rot=R)
        B.box(f"ML_PlateRidge{side}", S(0.1, -0.72), (0.34, 2.2, 0.1), K["silver"], shin, 0.02, rot=R)
        B.box(f"ML_PlateStrip{side}", S(0.1, -0.78), (0.08, 1.6, 0.04), m_vent, shin, 0, rot=R)
        for k, sd in enumerate((-0.6, 0.6)):
            B.box(f"ML_Side{side}{k}", S(-0.1, 0.0, sd), (0.12, 2.3, 0.95), K["grey"], shin, 0.03, rot=R)
            B.cyl(f"ML_Bolt{side}{k}", S(0.85, 0.0, sd * 1.12), 0.1, 0.08, K["steel"], shin, axis='X', rot=R)
        B.box(f"ML_KneeCap{side}", S(1.55, -0.35), (0.98, 0.6, 0.62), K["silver"], shin, 0.08, rot=R)
        # piston behind the shin: sleeve (fixed) + rod (slides along "up")
        B.cyl(f"ML_Sleeve{side}", S(0.55, 0.78), 0.2, 1.4, K["slate"], shin, rot=R)
        B.torus(f"ML_SleeveLip{side}", S(-0.15, 0.78), 0.2, 0.04, K["silver"], shin, rot=R)
        rod = B.empty(f"ML_Rod{side}", S(0.0, 0.78), shin, 0.12, rot=R)
        B.cyl(f"ML_RodShaft{side}", S(-0.5, 0.78), 0.11, 1.3, K["steel"], rod, rot=R)
        B.cyl(f"ML_RodFoot{side}", S(-1.2, 0.78), 0.2, 0.18, K["grey"], rod, rot=R)
        B.box(f"ML_KneeMount{side}", S(1.3, 0.72), (0.5, 0.4, 0.36), K["dark"], shin, 0.03, rot=R)
        # heel vent on the back of the foot (fires down and back)
        vR = frame((1, 0, 0), nrm((0, -0.55, -0.83)), Vector((1, 0, 0)).cross(nrm((0, -0.55, -0.83))))
        vc = Vector((x, -1.05, -6.85))
        B.box(f"ML_VentBox{side}", vc, (0.95, 0.5, 0.8), K["slate"], foot, 0.05, rot=vR)
        B.cyl(f"ML_VentBell{side}", vc + vR @ Vector((0, 0.32, 0)), 0.3, 0.22, K["dark"], foot, rot=vR, r2=0.38)
        B.cyl(f"ML_VentGlow{side}", vc + vR @ Vector((0, 0.4, 0)), 0.26, 0.04, m_vent, foot, rot=vR)
        for k in (-1, 1):
            B.box(f"ML_VentFin{side}{k}", vc + vR @ Vector((k * 0.5, 0.0, 0)), (0.06, 0.45, 0.7), K["silver"], foot, 0.01, rot=vR)
        out["rods"].append((rod, up)); out["vents"].append(foot)
        out["nozzles"].append((foot, vc + vR @ Vector((0, 0.45, 0)), vR @ Vector((0, 1, 0))))
    return out

# ============ OVERCLOCKED SERVO DASH (hip thruster pods with overclock coils) ============
def build_servo():
    torso = PSEG("Torso")
    m_coil = kmat("K_ServoCoil", "ffb23c", 0.0, 0.35, 1.0)
    m_bell = kmat("K_ServoBell", "ffd27a", 0.0, 0.4, 0.6)
    out = {"coil": m_coil, "bell": m_bell, "nozzles": [], "pods": []}
    for s, side in ((1, "R"), (-1, "L")):
        x = s * 3.0
        B.box(f"SD_Pylon{side}", (s * 2.45, -0.9, 1.5), (1.0, 1.2, 0.5), K["slate"], torso, 0.04)
        pod = B.empty(f"SD_Pod{side}", (x, -1.2, 1.55), torso, 0.3)
        B.cyl(f"SD_Body{side}", (x, -1.0, 1.55), 0.56, 2.2, K["slate"], pod)
        for k, yy in enumerate((-0.05, -0.75, -1.45)):
            B.cyl(f"SD_Band{side}{k}", (x, yy + 0.2, 1.55), 0.58, 0.1, K["silver"], pod)
        B.cyl(f"SD_Intake{side}", (x, 0.12, 1.55), 0.48, 0.08, K["hole"], pod)
        B.torus(f"SD_IntakeLip{side}", (x, 0.15, 1.55), 0.5, 0.06, K["silver"], pod)
        for k in range(5):
            B.box(f"SD_Grille{side}{k}", (x, 0.13, 1.25 + k * 0.15), (0.86, 0.04, 0.04), K["grey"], pod, 0)
        B.cyl(f"SD_Bell{side}", (x, -2.45, 1.55), 0.66, 0.6, K["dark"], pod, r2=0.44)
        B.torus(f"SD_BellLip{side}", (x, -2.75, 1.55), 0.66, 0.05, K["silver"], pod)
        B.cyl(f"SD_BellGlow{side}", (x, -2.62, 1.55), 0.42, 0.04, m_bell, pod)
        # overclock coil block on top: four windings that glow white-hot in the dash
        B.box(f"SD_CoilBox{side}", (x, -1.0, 2.2), (0.62, 1.4, 0.36), K["dark"], pod, 0.03)
        for k in range(4):
            B.torus(f"SD_Coil{side}{k}", (x, -1.5 + k * 0.33, 2.25), 0.2, 0.06, m_coil, pod, axis='Y')
        for k in range(4):
            B.box(f"SD_Fin{side}{k}", (x + s * 0.62, -1.6 + k * 0.38, 1.55), (0.06, 0.16, 0.8), K["silver"], pod, 0.01)
        B.box(f"SD_Strip{side}", (x + s * 0.57, -0.5, 1.95), (0.03, 0.9, 0.05), K["amber"], pod, 0)
        out["pods"].append(pod); out["nozzles"].append((pod, Vector((x, -2.8, 1.55))))
    return out

# ============ DOME VISOR (goggles + projected field) ============
def build_visor():
    head = PSEG("Head")
    m_lens = kmat("K_VisorLens", "5fe3ff", 0.0, 0.2, 1.2)
    m_tip = kmat("K_VisorTip", "bff6ff", 0.0, 0.3, 2.0)
    out = {"lens": m_lens, "tip": m_tip, "emitters": []}
    for s, side in ((1, "R"), (-1, "L")):
        x = s * 1.42
        B.cyl(f"DV_Cup{side}", (x, 9.15, 7.22), 0.46, 0.4, K["slate"], head, axis='X')
        B.torus(f"DV_Rim{side}", (x + s * 0.2, 9.15, 7.22), 0.44, 0.06, K["silver"], head, axis='X')
        B.cyl(f"DV_Lens{side}", (x + s * 0.21, 9.15, 7.22), 0.37, 0.03, m_lens, head, axis='X', segs=6)
        B.box(f"DV_Strap{side}", (s * 1.33, 7.7, 7.22), (0.1, 2.6, 0.3), K["dark"], head, 0.01)
        B.box(f"DV_Temple{side}", (x, 9.45, 7.78), (0.3, 0.5, 0.2), K["slate"], head, 0.03)
        B.box(f"DV_Prong{side}", (x, 9.85, 7.86), (0.08, 0.6, 0.08), K["silver"], head, 0.01)
        B.box(f"DV_ProngTip{side}", (x, 10.17, 7.86), (0.12, 0.12, 0.12), m_tip, head, 0)
        out["emitters"].append(Vector((x, 10.2, 7.86)))
    B.box("DV_StrapBack", (0, 6.35, 7.22), (2.66, 0.12, 0.3), K["dark"], head, 0.01)
    B.box("DV_Bridge", (0, 10.05, 7.5), (1.6, 0.36, 0.2), K["slate"], head, 0.04)
    B.box("DV_BridgeSlit", (0, 10.24, 7.5), (1.1, 0.03, 0.06), m_lens, head, 0)
    return out
def visor_field_mesh(name, R=5.8, h=5.3, a0=-60, a1=60, segs=24, rows=8):
    import bmesh
    me = bpy.data.meshes.new(name); bm = bmesh.new(); grid = []
    for j in range(rows + 1):
        z = -h / 2 + h * j / rows; row = []
        for i in range(segs + 1):
            a = math.radians(a0 + (a1 - a0) * i / segs)
            bulge = 1.0 + 0.06 * math.cos(math.pi * (j / rows - 0.5))
            row.append(bm.verts.new((math.sin(a) * R * bulge, math.cos(a) * R * bulge, z)))
        grid.append(row)
    for j in range(rows):
        for i in range(segs):
            bm.faces.new((grid[j][i], grid[j][i + 1], grid[j + 1][i + 1], grid[j + 1][i]))
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    return me

# ============ INK SHOOTER (left shoulder pressure cannon) ============
def build_ink():
    torso = PSEG("Torso")
    m_glass = kmat("K_InkGlass", "c8d2ff", 0.0, 0.05, 0.0, alpha=0.25)
    m_ink = kmat("K_Ink", "0d0a14", 0.2, 0.08, 0.0)
    m_violet = kmat("K_InkViolet", "9b5cff", 0.0, 0.35, 2.5)
    tx, ty, tz = -1.6, 3.9, 5.15
    B.box("IK_Saddle", (-1.45, 3.95, 4.35), (1.5, 1.9, 0.34), K["slate"], torso, 0.05, rot=Matrix.Rotation(math.radians(15), 3, 'X'))
    B.cyl("IK_Base", (tx, ty, 4.62), 0.66, 0.2, K["silver"], torso, axis='Z')
    B.cyl("IK_Glass", (tx, ty, 5.4), 0.56, 1.36, m_glass, torso, axis='Z')
    lvl = B.empty("IK_Level", (tx, ty, 4.74), torso, 0.15)
    B.cyl("IK_InkFluid", (tx, ty, 5.32), 0.5, 1.16, m_ink, lvl, axis='Z')
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        B.box(f"IK_Bar{k}", (tx + math.cos(a) * 0.6, ty + math.sin(a) * 0.6, 5.4), (0.06, 0.06, 1.36), K["grey"], torso, 0)
    B.cyl("IK_Cap", (tx, ty, 6.15), 0.64, 0.16, K["silver"], torso, axis='Z')
    B.cyl("IK_Gauge", (tx - 0.3, ty - 0.1, 6.34), 0.2, 0.1, K["slate"], torso, axis='Z')
    B.cyl("IK_GaugeFace", (tx - 0.3, ty - 0.1, 6.4), 0.16, 0.02, kmat("K_GaugeFace", "e8ecf2", 0.0, 0.5), torso, axis='Z')
    needle = B.empty("IK_Needle", (tx - 0.3, ty - 0.1, 6.42), torso, 0.05)
    B.box("IK_NeedleBar", (tx - 0.3, ty - 0.03, 6.42), (0.02, 0.14, 0.01), K["orange"], needle, 0)
    B.cyl("IK_Valve", (tx + 0.25, ty + 0.1, 6.38), 0.18, 0.05, m_violet, torso, axis='Z')
    # pump bellows behind the tank
    pump = B.empty("IK_Pump", (tx, ty - 0.95, 5.1), torso, 0.15)
    for k in range(4):
        B.box(f"IK_Bellow{k}", (tx, ty - 0.82 - k * 0.16, 5.1), (0.62 - (k % 2) * 0.1, 0.12, 0.62 - (k % 2) * 0.1), K["rubber"], pump, 0.02)
    B.box("IK_PumpPlate", (tx, ty - 1.5, 5.1), (0.7, 0.08, 0.7), K["silver"], pump, 0.02)
    # barrel forward past the neck, over the blood vial
    bx, bz = -1.85, 5.7
    B.box("IK_Breech", (bx, 4.75, bz), (0.6, 0.6, 0.6), K["slate"], torso, 0.04)
    B.cyl("IK_Barrel", (bx, 6.0, bz), 0.24, 2.2, K["silver"], torso)
    B.cyl("IK_BarrelBand", (bx, 5.4, bz), 0.29, 0.12, K["slate"], torso)
    B.cyl("IK_Brake", (bx, 7.15, bz), 0.33, 0.36, K["slate"], torso)
    B.torus("IK_GlowRing", (bx, 7.36, bz), 0.27, 0.05, m_violet, torso)
    B.cyl("IK_Bore", (bx, 7.34, bz), 0.2, 0.03, K["hole"], torso)
    cu = bpy.data.curves.new("IK_Hose", 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = 0.08; cu.bevel_resolution = 3
    pts = [Vector((tx - 0.3, ty + 0.35, 4.85)), Vector((-1.9, 4.3, 4.7)), Vector((bx, 4.6, 5.3))]
    sp = cu.splines.new('NURBS'); sp.points.add(len(pts) - 1); sp.use_endpoint_u = True; sp.order_u = 3
    for i, p in enumerate(pts): sp.points[i].co = (p.x, p.y, p.z, 1)
    cu.materials.append(K["rubber"])
    ob = bpy.data.objects.new("IK_Hose", cu); PCOL.objects.link(ob); ob.matrix_world = B.RW
    bpy.context.view_layer.update(); ob.parent = torso; ob.matrix_parent_inverse = torso.matrix_world.inverted()
    return {"level": lvl, "needle": needle, "pump": pump, "violet": m_violet, "ink": m_ink,
            "muzzle": Vector((bx, 7.45, bz)), "glass": m_glass}

# ============ TETHER SPIKE (tail-base mortar) ============
def build_tether():
    t1 = PSEG("Tail1")
    m_yel = kmat("K_TetherYellow", "ffc832", 0.3, 0.35, 0.0)
    m_glow = kmat("K_TetherGlow", "ffd84a", 0.0, 0.35, 3.0)
    B.box("TS_Plate", (0, -4.2, 2.12), (1.9, 2.4, 0.26), K["slate"], t1, 0.05)
    for s in (-1, 1):
        B.box(f"TS_Strap{s}", (s * 0.98, -4.2, 1.5), (0.14, 0.5, 1.2), K["dark"], t1, 0.02)
    B.cyl("TS_Ring", (0, -4.1, 2.32), 0.78, 0.14, K["silver"], t1, axis='Z')
    tilt = Matrix.Rotation(math.radians(35), 3, 'X')
    pv = B.empty("TS_Mortar", (0, -4.0, 2.75), t1, 0.3)
    B.box("TS_Trunnion", (0, -4.0, 2.75), (1.3, 0.62, 0.62), K["slate"], pv, 0.05)
    axis = tilt @ Vector((0, 1, 0))
    def T(u): return Vector((0, -4.0, 2.75)) + axis * u
    B.cyl("TS_Tube", T(1.1), 0.36, 2.4, K["silver"], pv, rot=tilt)
    for k, u in enumerate((0.3, 1.0, 1.7)):
        B.cyl(f"TS_Band{k}", T(u), 0.4, 0.12, K["slate"], pv, rot=tilt)
    B.cyl("TS_Muzzle", T(2.35), 0.44, 0.26, K["slate"], pv, rot=tilt)
    B.torus("TS_MuzzleGlow", T(2.49), 0.36, 0.05, m_glow, pv, rot=tilt)
    spike = B.empty("TS_Spike", T(2.4), pv, 0.2, rot=tilt)
    B.cyl("TS_SpikeBody", T(2.55), 0.12, 0.7, K["steel"], spike, rot=tilt)
    B.cyl("TS_SpikeTip", T(3.05), 0.16, 0.32, K["steel"], spike, rot=tilt, r2=0.0)
    B.cyl("TS_SpikeBand", T(2.68), 0.14, 0.06, m_glow, spike, rot=tilt)
    for k in range(4):
        a = k * math.pi / 2
        B.box(f"TS_SpikeFin{k}", T(2.28) + tilt @ Vector((math.cos(a) * 0.16, 0, math.sin(a) * 0.16)), (0.04, 0.3, 0.2), K["grey"], spike, 0,
              rot=tilt @ Matrix.Rotation(-a, 3, 'Y'))
    drums = []
    for s in (-1, 1):
        d = B.empty(f"TS_Drum{s}", (s * 0.95, -4.0, 2.75), pv, 0.2)
        B.cyl(f"TS_DrumCore{s}", (s * 0.95, -4.0, 2.75), 0.42, 0.34, m_yel, d, axis='X')
        B.cyl(f"TS_DrumCheek{s}", (s * 1.14, -4.0, 2.75), 0.5, 0.05, K["silver"], d, axis='X')
        for k in range(6):
            a = k * math.pi / 3
            B.box(f"TS_Link{s}{k}", (s * 0.95, -4.0 + math.cos(a) * 0.43, 2.75 + math.sin(a) * 0.43), (0.3, 0.1, 0.06), K["dark"], d, 0,
                  rot=Matrix.Rotation(a, 3, 'X'))
        drums.append(d)
    for k in range(3):
        B.box(f"TS_Light{k}", (0.55, -4.95 + k * 0.25, 2.27), (0.12, 0.14, 0.04), m_glow, t1, 0)
    return {"mortar": pv, "spike": spike, "drums": drums, "glow": m_glow, "yellow": m_yel, "muzzle": T(2.5), "axis": axis}

# ============ BLOOD RUSH (neck collar + two horizontal vials) ============
def build_blood():
    neck = PSEG("Neck")
    nb = O["PACHY_Neck_body"]
    bpy.context.view_layer.update()
    Rn = (PROOT.matrix_world.inverted() @ nb.matrix_world).to_3x3().normalized()
    cn = (PROOT.matrix_world.inverted() @ nb.matrix_world).translation
    m_glass = kmat("K_BloodGlass", "dfe6ee", 0.0, 0.05, 0.0, alpha=0.22)
    m_blood = kmat("K_Blood", "c8102e", 0.0, 0.15, 1.6)
    m_red = kmat("K_BloodRed", "ff3048", 0.0, 0.35, 3.0)
    B.box("BR_Collar", cn, (0.75, 2.7, 2.8), K["slate"], neck, 0.06, rot=Rn)
    B.box("BR_CollarTrim", cn + Rn @ Vector((0.4, 0, 0)), (0.08, 2.76, 2.86), K["silver"], neck, 0.02, rot=Rn)
    B.box("BR_Monitor", cn + Rn @ Vector((0, 0, -1.42)), (0.5, 1.2, 0.06), K["hole"], neck, 0.01, rot=Rn)
    B.box("BR_MonitorLine", cn + Rn @ Vector((0, 0, -1.46)), (0.08, 1.0, 0.02), m_red, neck, 0, rot=Rn)
    out = {"levels": [], "nozzles": [], "blood": m_blood, "red": m_red}
    for s, side in ((-1, "L"), (1, "R")):
        y, z = cn.y, cn.z
        B.box(f"BR_Mount{side}", (s * 1.42, y, z), (0.36, 0.9, 0.9), K["slate"], neck, 0.04)
        B.cyl(f"BR_CapIn{side}", (s * 1.68, y, z), 0.5, 0.2, K["silver"], neck, axis='X')
        B.cyl(f"BR_Glass{side}", (s * 2.5, y, z), 0.42, 1.5, m_glass, neck, axis='X')
        lv = B.empty(f"BR_Level{side}", (s * 1.78, y, z), neck, 0.1)
        B.cyl(f"BR_BloodFluid{side}", (s * 2.48, y, z), 0.35, 1.36, m_blood, lv, axis='X')
        for k in range(4):
            a = math.pi / 4 + k * math.pi / 2
            B.box(f"BR_Bar{side}{k}", (s * 2.5, y + math.cos(a) * 0.46, z + math.sin(a) * 0.46), (1.5, 0.06, 0.06), K["grey"], neck, 0)
        B.cyl(f"BR_CapOut{side}", (s * 3.3, y, z), 0.5, 0.2, K["silver"], neck, axis='X')
        B.cyl(f"BR_Nozzle{side}", (s * 3.55, y, z), 0.22 if s > 0 else 0.13, 0.32, K["dark"], neck, axis='X', r2=0.13 if s > 0 else 0.22)
        B.torus(f"BR_NozzleGlow{side}", (s * 3.43, y, z), 0.25, 0.04, m_red, neck, axis='X')
        out["levels"].append((lv, s)); out["nozzles"].append(Vector((s * 3.75, y, z)))
    return out

def build_all():
    hide_right_forearm(True)
    return {"med": build_med(), "hook": build_hook(), "legs": build_legs(), "servo": build_servo(),
            "visor": build_visor(), "ink": build_ink(), "tether": build_tether(), "blood": build_blood()}
