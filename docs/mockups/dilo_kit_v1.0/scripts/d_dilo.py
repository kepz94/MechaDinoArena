# Dilo kit v1.0 - the 8 Dilo parts redesigned in the Raptor / Pachy / Herrera / Teno / Therizino Kit v1.0 language
# (slate / silver / grey / dark / hole / steel + one signature glow per part, the same kmat() materials), keeping the
# looks Kepu picked for the Dilo (2026-11-06: Twin Hood Repeaters, Chest Launcher, Hood Speakers, Frill Barbs, Back Pump,
# Tail Booster, Venom Reactor; 2026-11-13: Sniper Scope on the head).
# Blender model space: the Dilo faces +Y, +Z up, +X = its "...L" side. Positions are in the in-game (x2) build,
# relative to DILO_Root at rest (= the Torso joint = the HumanoidRootPart). rb(x, y, z) turns a Roblox
# HumanoidRootPart-space point into it. 1 Blender unit = 1 stud.
# Pieces on the hood ride the Neck (as in game, where they show while the hood is open).
import bpy, math
from mathutils import Matrix, Vector, Quaternion

DROOT = O["DILO_Root"]
DCOL = bpy.data.collections["DILO"]
B = Builder(DCOL, DROOT.matrix_world.copy())
K = kit()
DS = lambda n: O[f"DILO_{n}"]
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
PF = {}
for _l in open(D + "dilo_export.csv").read().splitlines():
    _c = _l.split(",")
    if _c[0] != "P": continue
    _sx, _sy, _sz, _px, _py, _pz, _qx, _qy, _qz, _qw = map(float, _c[4:14])
    _M = cvq(_qx, _qy, _qz, _qw).to_4x4(); _M.translation = cvp(_px, _py, _pz)
    PF[_c[2]] = (_M, Vector((_sx, _sz, _sy)))
FRILL_C = Vector((0.0, 5.0, 4.6))            # roughly the centre the frill rays fan out from
def plate(name):
    """a frill plate: (centre, rotation, forward normal)"""
    M, d = PF[name]
    R = M.to_3x3().normalized()
    n = R @ Vector((0, 1, 0))
    if n.y < 0: n = -n
    return M.translation.copy(), R, n.normalized()

# ============ VENOM GATLING: Twin Venom Repeaters (a 3-barrel rotary on each side of the neck, drum fed) ============
def build_dgatling():
    neck = DS("Neck")
    m_g = kmat("K_GatGreen", "9cf05a", 0.0, 0.4, 3.0)
    out = {"glow": m_g, "spins": [], "muzzles": []}
    for s, side in ((1, "L"), (-1, "R")):
        x, y0, z = s * 1.5, 4.35, 2.15                                            # low on the neck: the barrels pass under the jaw
        B.box(f"DG_Clamp{side}", (s * 0.98, y0 - 0.3, z + 0.05), (0.34, 1.1, 0.8), K["dark"], neck, 0.03)
        B.box(f"DG_Body{side}", (x, y0, z), (0.74, 1.7, 0.8), K["slate"], neck, 0.06)
        B.box(f"DG_Top{side}", (x, y0 + 0.05, z + 0.46), (0.5, 1.2, 0.14), K["grey"], neck, 0.02)
        B.box(f"DG_Lamp{side}", (x + s * 0.38, y0 + 0.05, z + 0.05), (0.03, 0.9, 0.12), m_g, neck, 0)
        B.cyl(f"DG_Drum{side}", (x + s * 0.05, y0 - 0.7, z - 0.4), 0.42, 0.62, K["dark"], neck, axis='X')
        B.torus(f"DG_DrumGlow{side}", (x + s * 0.37, y0 - 0.7, z - 0.4), 0.28, 0.045, m_g, neck, axis='X')
        B.cyl(f"DG_Shroud{side}", (x, y0 + 1.0, z), 0.36, 0.5, K["grey"], neck, axis='Y')
        sp = B.empty(f"DG_Spin{side}", (x, y0 + 1.25, z), neck, 0.2)              # spins about Y
        for k in range(3):
            a = math.radians(90 + 120 * k)
            off = Vector((math.cos(a) * 0.19, 0, math.sin(a) * 0.19))
            B.cyl(f"DG_Barrel{side}{k}", Vector((x, y0 + 1.9, z)) + off, 0.1, 1.5, K["steel"], sp, axis='Y')
            B.cyl(f"DG_Bore{side}{k}", Vector((x, y0 + 2.66, z)) + off, 0.06, 0.04, K["hole"], sp, axis='Y')
        B.cyl(f"DG_Hub{side}", (x, y0 + 1.5, z), 0.3, 0.12, K["silver"], sp, axis='Y')
        B.torus(f"DG_Collar{side}", (x, y0 + 2.4, z), 0.33, 0.05, m_g, sp, axis='Y')
        out["spins"].append((sp, s))
        out["muzzles"].append(Vector((x, y0 + 2.7, z)))
    return out

# ============ TOXIN MORTAR: Shoulder Mortar (a short tube on the left shoulder, two spare canisters) ============
def build_dmortar():
    torso = DS("Torso")
    m_a = kmat("K_MortarAcid", "ffd21a", 0.0, 0.4, 3.0)
    out = {"glow": m_a}
    base = Vector((1.15, 2.55, 2.85))
    B.box("DM_Saddle", base + Vector((0, 0, -0.1)), (1.2, 1.5, 0.3), K["slate"], torso, 0.04)
    B.cyl("DM_Ring", base + Vector((0, 0, 0.12)), 0.62, 0.16, K["grey"], torso, axis='Z')
    tube_axis = (RX(-48) @ Vector((0, 0, 1))).normalized()                    # up and forward
    piv = base + Vector((0, 0, 0.35))
    tub = B.empty("DM_Tube", piv, torso, 0.2, rot=track(tube_axis, 'X'))       # recoils along its Y
    B.box("DM_Yoke", piv + Vector((0, 0, 0.05)), (1.0, 0.5, 0.5), K["dark"], tub, 0.03)
    R = track(tube_axis, 'X')
    B.cyl("DM_Barrel", piv + tube_axis * 1.05, 0.42, 2.0, K["slate"], tub, axis='Y', rot=R)
    B.torus("DM_Band0", piv + tube_axis * 0.55, 0.45, 0.06, m_a, tub, axis='Y', rot=R)
    B.torus("DM_Band1", piv + tube_axis * 1.35, 0.45, 0.06, K["grey"], tub, axis='Y', rot=R)
    B.torus("DM_Muzzle", piv + tube_axis * 2.05, 0.46, 0.09, K["steel"], tub, axis='Y', rot=R)
    B.cyl("DM_Bore", piv + tube_axis * 2.07, 0.34, 0.03, K["hole"], tub, axis='Y', rot=R)
    out["muzzle"] = piv + tube_axis * 2.1; out["axis"] = tube_axis; out["tube"] = tub
    # rack: two spare canisters on the outer side
    B.box("DM_Rack", base + Vector((0.72, -0.15, 0.1)), (0.16, 1.2, 0.7), K["dark"], torso, 0.02)
    out["cans"] = []
    for k, dy in enumerate((-0.4, 0.2)):
        c = base + Vector((0.98, dy - 0.15, 0.25))
        can = B.empty(f"DM_Can{k}", c, torso, 0.15)
        B.cyl(f"DM_CanBody{k}", c, 0.22, 0.62, K["silver"], can, axis='Z')
        B.torus(f"DM_CanBand{k}", c, 0.23, 0.04, m_a, can, axis='Z')
        B.sphere(f"DM_CanCap{k}", c + Vector((0, 0, 0.32)), 0.16, m_a, can, sub=2)
        out["cans"].append(can)
    return out

# ============ SONIC HISS: Speaker Hood (three speakers in each side of the hood, an amp on the back of the neck) ============
def build_dhiss():
    neck = DS("Neck")
    m_p = kmat("K_HissMagenta", "ff4fd8", 0.0, 0.4, 3.0)
    out = {"glow": m_p, "cones": []}
    for side in ("L", "R"):
        for k in (1, 3, 5):
            c, R, n = plate(f"Neck_frill{side}{k}b")
            Rn = track(n, 'Z')
            spk = B.empty(f"DH_Spk{side}{k}", c, neck, 0.15, rot=Rn)             # rides its hood plate in game
            B.cyl(f"DH_Ring{side}{k}", c + n * 0.1, 0.42, 0.1, K["slate"], spk, axis='Y', rot=Rn)
            B.torus(f"DH_Glow{side}{k}", c + n * 0.16, 0.4, 0.045, m_p, spk, axis='Y', rot=Rn)
            cone = B.cyl(f"DH_Cone{side}{k}", c + n * 0.2, 0.34, 0.12, K["dark"], spk, axis='Y', r2=0.12, rot=Rn)
            B.sphere(f"DH_Cap{side}{k}", c + n * 0.27, 0.11, K["silver"], spk, sub=2)
            out["cones"].append((cone, c + n * 0.3, n))
    amp = Vector((0.0, 3.55, 3.55))
    B.box("DH_Amp", amp, (1.1, 0.55, 1.25), K["slate"], neck, 0.05)
    for k in range(4):
        B.box(f"DH_Vent{k}", amp + Vector((0, -0.29, -0.4 + k * 0.27)), (0.75, 0.03, 0.08), m_p if k % 2 == 0 else K["dark"], neck, 0)
    for s in (1, -1):
        rod(f"DH_Cable{'L' if s > 0 else 'R'}", amp + Vector((s * 0.4, 0.1, 0.55)), Vector((s * 1.4, 4.9, 5.4)), 0.06, K["rubber"], neck)
    out["amp"] = amp
    return out

# ============ SPINE BURST: Barb Crown (twelve barb launchers along the hood rim, two magazines on the neck) ============
def build_dspine():
    neck = DS("Neck")
    m_c = kmat("K_SpineCyan", "5fe8ff", 0.0, 0.4, 3.0)
    out = {"glow": m_c, "barbs": []}
    for side in ("L", "R"):
        for k in range(1, 7):
            M, d = PF[f"Neck_frill{side}rim{k}"]
            c = M.translation.copy()
            out_d = (c - FRILL_C); out_d.x *= 1.0; out_d = out_d.normalized()
            R = track(out_d, "Z")
            b = B.empty(f"DS_Barb{side}{k}", c, neck, 0.15, rot=R)
            B.cyl(f"DS_Sleeve{side}{k}", c + out_d * 0.18, 0.16, 0.5, K["dark"], b, axis='Y', rot=R)
            B.cyl(f"DS_Spike{side}{k}", c + out_d * 0.95, 0.13, 1.1, K["steel"], b, axis='Y', r2=0.0, rot=R, segs=12)
            B.torus(f"DS_Tip{side}{k}", c + out_d * 0.44, 0.15, 0.045, m_c, b, axis='Y', rot=R)
            out["barbs"].append((b, c + out_d * 1.5, out_d))
    for s, side in ((1, "L"), (-1, "R")):
        c = Vector((s * 0.92, 3.55, 1.85))
        B.cyl(f"DS_Mag{side}", c, 0.3, 1.0, K["grey"], neck, axis='Z')
        B.box(f"DS_MagWin{side}", c + Vector((s * 0.28, 0, 0)), (0.04, 0.2, 0.7), m_c, neck, 0)
        B.cyl(f"DS_MagCap{side}", c + Vector((0, 0, 0.55)), 0.24, 0.12, K["dark"], neck, axis='Z')
    return out

# ============ ANTIVENOM PUMP: Back Pump (a glass antivenom cylinder with a plunger, hoses to the neck) ============
def build_dpump():
    torso = DS("Torso")
    m_b = kmat("K_PumpBlue", "4da3ff", 0.0, 0.4, 3.0)
    glass = kmat("K_PumpGlass", "bfe2ff", 0.0, 0.05, 0.0, alpha=0.3)
    out = {"glow": m_b}
    c = Vector((0.0, -0.55, 2.0))
    B.box("DP_Saddle", c + Vector((0, 0, 0.12)), (1.7, 1.7, 0.3), K["slate"], torso, 0.05)
    B.cyl("DP_Base", c + Vector((0, 0, 0.38)), 0.58, 0.22, K["grey"], torso, axis='Z')
    B.cyl("DP_Fluid", c + Vector((0, 0, 1.15)), 0.36, 1.3, m_b, torso, axis='Z')
    B.cyl("DP_Glass", c + Vector((0, 0, 1.15)), 0.46, 1.4, glass, torso, axis='Z')
    for k, z in enumerate((0.55, 1.15, 1.75)):
        B.torus(f"DP_Hoop{k}", c + Vector((0, 0, z)), 0.48, 0.045, K["steel"], torso, axis='Z')
    B.cyl("DP_Cap", c + Vector((0, 0, 1.95)), 0.52, 0.22, K["slate"], torso, axis='Z')
    pl = B.empty("DP_Plunger", c + Vector((0, 0, 2.05)), torso, 0.2)             # slides down at the jolt
    B.cyl("DP_Rod", c + Vector((0, 0, 2.45)), 0.09, 0.8, K["steel"], pl, axis='Z')
    B.box("DP_Handle", c + Vector((0, 0, 2.88)), (1.0, 0.22, 0.18), K["dark"], pl, 0.03)
    B.box("DP_HandleGlow", c + Vector((0, 0.12, 2.88)), (0.7, 0.03, 0.06), m_b, pl, 0)
    for s, side in ((1, "L"), (-1, "R")):
        rod(f"DP_Hose{side}", c + Vector((s * 0.5, 0.3, 0.45)), Vector((s * 0.75, 3.35, 2.45)), 0.08, K["rubber"], torso)
        B.cyl(f"DP_Gauge{side}", c + Vector((s * 0.62, 0, 0.75)), 0.16, 0.08, K["silver"], torso, axis='X')
        B.box(f"DP_GaugeNeedle{side}", c + Vector((s * 0.67, 0, 0.78)), (0.02, 0.04, 0.12), m_b, torso, 0)
    out["c"] = c; out["plunger"] = pl
    return out

# ============ SPRING JETS: Tail Booster (two spring-loaded thrusters on the tail root) ============
def build_djets():
    t1 = DS("Tail1")
    m_o = kmat("K_JetOrange", "ff7a1a", 0.0, 0.4, 3.0)
    out = {"glow": m_o, "nozzles": []}
    B.box("DJ_Saddle", (0, -3.3, 1.8), (1.5, 2.0, 0.28), K["slate"], t1, 0.05)
    for k in range(3):
        B.torus(f"DJ_Spring{k}", (0, -2.7 - k * 0.42, 2.06), 0.32, 0.05, K["steel"] if k % 2 else m_o, t1, axis='Y')
    for s, side in ((1, "L"), (-1, "R")):
        x = s * 0.5
        B.box(f"DJ_Mount{side}", (x, -3.6, 2.08), (0.5, 0.9, 0.3), K["dark"], t1, 0.03)
        B.cyl(f"DJ_Body{side}", (x, -3.7, 2.45), 0.3, 1.1, K["silver"], t1, axis='Y')
        B.cyl(f"DJ_Bell{side}", (x, -4.55, 2.45), 0.26, 0.7, K["slate"], t1, axis='Y', r2=0.42)
        B.cyl(f"DJ_Hole{side}", (x, -4.91, 2.45), 0.36, 0.03, K["hole"], t1, axis='Y')
        B.torus(f"DJ_Glow{side}", (x, -4.88, 2.45), 0.4, 0.05, m_o, t1, axis='Y')
        B.box(f"DJ_Fin{side}", (x + s * 0.32, -3.9, 2.45), (0.06, 0.7, 0.4), K["grey"], t1, 0.01)
        out["nozzles"].append(Vector((x, -4.95, 2.45)))
    return out

# ============ VENOM OVERDRIVE: Venom Reactor (a glass reactor core on the chest, three cooling fins on the back) ============
def build_dover():
    torso = DS("Torso")
    m_v = kmat("K_OverViolet", "a66bff", 0.0, 0.4, 3.0)
    glass = kmat("K_OverGlass", "e3d4ff", 0.0, 0.05, 0.0, alpha=0.28)
    out = {"glow": m_v, "fins": []}
    c = Vector((0.0, 4.5, 0.2))
    B.cyl("DO_Cradle", c + Vector((0, -0.25, 0)), 0.78, 0.3, K["slate"], torso, axis='Y')
    B.torus("DO_Ring", c + Vector((0, 0.05, 0)), 0.72, 0.08, K["steel"], torso, axis='Y')
    B.sphere("DO_Core", c + Vector((0, 0.2, 0)), 0.34, m_v, torso, sub=3)
    B.sphere("DO_Glass", c + Vector((0, 0.2, 0)), 0.56, glass, torso, sub=3)
    for k in range(4):
        a = math.radians(45 + 90 * k)
        p = c + Vector((math.cos(a) * 0.72, 0.1, math.sin(a) * 0.72))
        B.box(f"DO_Clip{k}", p, (0.18, 0.35, 0.18), K["dark"], torso, 0.02)
    for s, side in ((1, "L"), (-1, "R")):
        rod(f"DO_Line{side}", c + Vector((s * 0.55, -0.2, 0.35)), Vector((s * 0.9, 1.8, 2.25)), 0.06, m_v, torso)
    for k, y in enumerate((0.7, 1.55, 2.4)):
        base = Vector((0, y, 2.2 + 0.08 * k))
        fin = B.empty(f"DO_Fin{k}", base, torso, 0.15)                              # flares (turns about X) in overdrive
        B.box(f"DO_FinPlate{k}", base + Vector((0, -0.15, 0.5)), (0.12, 0.75, 1.0), K["slate"], fin, 0.02)
        B.box(f"DO_FinEdge{k}", base + Vector((0, -0.15, 1.02)), (0.14, 0.65, 0.06), m_v, fin, 0)
        out["fins"].append(fin)
    B.box("DO_FinBase", (0, 1.55, 2.25), (0.5, 2.3, 0.18), K["dark"], torso, 0.02)
    out["core"] = c + Vector((0, 0.2, 0))
    return out

# ============ SNIPER SCOPE: Head Scope (a long scope on a hinged arm by the left eye, red lens) ============
def build_dscope():
    head = DS("Head")
    m_r = kmat("K_ScopeRed", "ff3040", 0.0, 0.3, 4.0)
    out = {"glow": m_r}
    B.box("DC_Rail", (1.2, 6.35, 6.25), (0.12, 1.2, 0.32), K["dark"], head, 0.02)
    arm = B.empty("DC_Arm", (1.3, 5.9, 6.4), head, 0.2)                          # swings down over the eye (about Y)
    B.box("DC_Hinge", (1.32, 5.9, 6.42), (0.22, 0.35, 0.35), K["grey"], arm, 0.02)
    B.box("DC_Strut", (1.42, 6.3, 6.7), (0.12, 0.7, 0.14), K["slate"], arm, 0.02)
    B.cyl("DC_Tube", (1.55, 6.75, 6.95), 0.19, 1.7, K["slate"], arm, axis='Y')
    B.cyl("DC_Objective", (1.55, 7.65, 6.95), 0.26, 0.3, K["dark"], arm, axis='Y', r2=0.22)
    B.cyl("DC_Lens", (1.55, 7.81, 6.95), 0.2, 0.03, m_r, arm, axis='Y')
    B.cyl("DC_Eyepiece", (1.55, 5.85, 6.95), 0.17, 0.22, K["rubber"], arm, axis='Y')
    for k, y in enumerate((6.2, 7.1)):
        B.torus(f"DC_Band{k}", (1.55, y, 6.95), 0.21, 0.035, K["steel"], arm, axis='Y')
    B.cyl("DC_Knob", (1.55, 6.65, 7.18), 0.08, 0.14, K["grey"], arm, axis='Z')
    B.box("DC_Laser", (1.55, 7.05, 6.66), (0.14, 0.6, 0.12), K["dark"], arm, 0.01)
    B.box("DC_Dot", (1.55, 7.36, 6.66), (0.06, 0.02, 0.06), m_r, arm, 0)
    out["arm"] = arm; out["lens"] = Vector((1.55, 7.84, 6.95))
    return out

def build_all():
    return {"dgatling": build_dgatling(), "dmortar": build_dmortar(), "dhiss": build_dhiss(), "dspine": build_dspine(),
            "dpump": build_dpump(), "djets": build_djets(), "dover": build_dover(), "dscope": build_dscope()}
