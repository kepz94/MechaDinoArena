# Therizino kit v1.0 - the 7 Therizino parts redesigned in the Raptor / Pachy / Herrera / Teno Kit v1.0 language
# (slate / silver / grey / dark / hole / steel + one signature glow per part, the same kmat() materials), keeping the
# concepts Kepu picked for the Therizino before (2026-11-04: Reaper Crane / Launcher on the chest, Blade Wings on the
# forearms, Reaper Sleeves on the claws, Storm Core on the belly + shoulders, Mane Rotor, Piston Legs, Tail Spool Rig).
# Blender model space: the Therizino faces +Y, +Z up, +X = its "...L" side. Positions are in the in-game (x2) build,
# relative to THERI_Root at rest (= the Torso joint = the HumanoidRootPart). rb(x, y, z) turns a Roblox
# HumanoidRootPart-space point into it. KS = 1: the export is already x2 (1 Blender unit = 1 stud).
import bpy, math
from mathutils import Matrix, Vector, Quaternion

ZROOT = O["THERI_Root"]
ZCOL = bpy.data.collections["THERI"]
KS = 1.0
B = Builder(ZCOL, ZROOT.matrix_world.copy())
K = kit()
ZS = lambda n: O[f"THERI_{n}"]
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
def frame(u, side):
    """a proper rotation with columns (x, u, w): u along the limb, w up-ish, x = +X-ish on both sides (outward on L,
    inward on R), so the same local rotations mirror. Outward = side * column 0."""
    u = Vector(u).normalized()
    o = Vector((side, 0, 0)); o = (o - u * o.dot(u)).normalized()
    x = o * side
    w = x.cross(u)
    return Matrix((x, u, w)).transposed()
# the model's own part frames (rows P of theri_export.csv), for pieces that hug a part
PF = {}
for _l in open(D + "theri_export.csv").read().splitlines():
    _c = _l.split(",")
    if _c[0] != "P": continue
    _sx, _sy, _sz, _px, _py, _pz, _qx, _qy, _qz, _qw = map(float, _c[4:14])
    _M = cvq(_qx, _qy, _qz, _qw).to_4x4(); _M.translation = cvp(_px, _py, _pz)
    PF[_c[2]] = (_M, Vector((_sx, _sz, _sy)))     # Blender dims: x, y (= Roblox z), z (= Roblox y)
def pbox(name, part, off, dims, m, parent, bev=0.02):
    """a box in a model part's own frame (off / dims in that part's local Blender axes)"""
    M, _ = PF[part]
    R = M.to_3x3().normalized()
    return B.box(name, M @ Vector(off), dims, m, parent, bev, rot=R)

# ============ REAPER'S HOOK: Reaper Winch (chest launcher, grapple claw on a chain, chain drum) ============
def build_zhook():
    torso = ZS("Torso")
    m_red = kmat("K_HookRed", "ff3b30", 0.0, 0.4, 3.0)
    out = {"glow": m_red}
    B.box("ZH_Plate", (0, 6.9, 3.9), (3.5, 0.5, 3.3), K["slate"], torso, 0.06)
    for z, nm in ((5.62, "Top"), (2.18, "Bot")):
        B.box(f"ZH_Trim{nm}", (0, 6.95, z), (3.7, 0.6, 0.22), K["grey"], torso, 0.03)
    for s, side in ((1, "L"), (-1, "R")):
        B.box(f"ZH_Lamp{side}", (s * 1.45, 7.17, 3.9), (0.14, 0.06, 2.3), m_red, torso, 0)
        B.box(f"ZH_Cheek{side}", (s * 1.0, 7.9, 4.55), (0.22, 1.6, 1.4), K["grey"], torso, 0.03)
        rod(f"ZH_Rail{side}", (s * 0.55, 7.4, 2.7), (s * 0.55, 8.9, 3.95), 0.07, K["dark"], torso)
    B.box("ZH_Housing", (0, 7.75, 4.55), (1.7, 1.4, 1.5), K["slate"], torso, 0.05)
    B.cyl("ZH_Tube", (0, 8.85, 4.55), 0.6, 2.4, K["dark"], torso, axis='Y')
    for k in range(2):
        B.torus(f"ZH_Band{k}", (0, 8.35 + k * 0.7, 4.55), 0.62, 0.05, K["grey"], torso, axis='Y')
    B.torus("ZH_Muzzle", (0, 10.05, 4.55), 0.66, 0.1, K["steel"], torso, axis='Y')
    B.cyl("ZH_Bore", (0, 10.07, 4.55), 0.5, 0.05, K["hole"], torso, axis='Y')
    B.torus("ZH_Glow", (0, 10.0, 4.55), 0.5, 0.045, m_red, torso, axis='Y')
    # the grapple claw: a hub with 3 hooked prongs; it rides in the muzzle, scenes fly it out on its empty
    head = B.empty("ZH_Head", (0, 10.25, 4.55), torso, 0.3)
    B.sphere("ZH_Hub", (0, 10.25, 4.55), 0.36, K["silver"], head, sub=2)
    B.cyl("ZH_Neck", (0, 10.0, 4.55), 0.18, 0.5, K["steel"], head, axis='Y')
    for k in range(3):
        a = math.radians(90 + 120 * k)
        rdir = Vector((math.cos(a), 0, math.sin(a)))
        p0 = Vector((0, 10.35, 4.55)) + rdir * 0.25
        p1 = p0 + rdir * 0.45 + Vector((0, 0.45, 0))
        p2 = p1 + Vector((0, 0.55, 0)) - rdir * 0.2
        rod(f"ZH_Prong{k}a", p0, p1, 0.1, K["steel"], head)
        rod(f"ZH_Prong{k}b", p1, p2, 0.08, K["steel"], head)
        B.sphere(f"ZH_Tip{k}", p2, 0.09, m_red, head, sub=1)
    # chain drum under the launcher
    B.cyl("ZH_Drum", (0, 7.75, 2.55), 0.7, 2.0, K["silver"], torso, axis='X')
    for s, side in ((1, "L"), (-1, "R")):
        B.cyl(f"ZH_Flange{side}", (s * 1.08, 7.75, 2.55), 0.9, 0.14, K["grey"], torso, axis='X')
    for k in range(4):
        B.torus(f"ZH_Chain{k}", (-0.66 + k * 0.44, 7.75, 2.55), 0.74, 0.07, K["dark"], torso, axis='X')
    out["head"] = head
    out["muzzle"] = Vector((0, 10.3, 4.55))
    return out

# ============ FEATHER BARRAGE: Blade Wings (an armoured rack on each forearm; 6 steel feather blades hang from it where the
# fringe feathers are, the blades flip up and fire in the Wing Volley) ============
def build_zfeather():
    m_cy = kmat("K_FeatherCyan", "6fe6ff", 0.0, 0.35, 3.0)
    out = {"glow": m_cy, "blades": [], "racks": [], "fire": []}
    for s, side in ((1, "L"), (-1, "R")):
        fore = ZS("Fore" + side)
        part = f"Arm{side}_fore"
        M, d = PF[part]
        pbox(f"ZF_Housing{side}", part, (0, 0, 0.1), (d.x * 1.65, d.y * 1.65, d.z * 0.86), K["slate"], fore, 0.05)
        for k, t in enumerate((-1.25, 0.0, 1.25)):
            pbox(f"ZF_Clamp{side}{k}", part, (0, 0, t), (d.x * 1.9, d.y * 1.9, 0.24), K["grey"] if k != 1 else K["dark"], fore, 0.02)
        for k, sx in enumerate((1, -1)):
            pbox(f"ZF_Strip{side}{k}", part, (sx * d.x * 0.84, 0, 0.1), (0.05, 0.12, d.z * 0.7), m_cy, fore, 0)
        # blades on the fringe feathers' frames, longer, hinged at the top and splayed back toward the elbow like a wing
        el = rb(s * 6.771, 0.616, -4.462)
        for k in range(6):
            fp = f"Arm{side}_fringe{k + 1}"
            Mf, df = PF[fp]
            Rf0 = Mf.to_3x3().normalized()
            a, b = Mf @ Vector((0, 0, df.z / 2)), Mf @ Vector((0, 0, -df.z / 2))
            top, sgn = (a, 1) if a.z > b.z else (b, -1)
            ln = df.z * 1.45 + 0.25 * k
            ang = 6 + 9 * k
            best = None
            for sg2 in (1, -1):
                Rk = Rf0 @ RY(sg2 * ang)
                bot = top + Rk @ Vector((0, 0, -sgn * ln))
                dd = (bot - el).length
                if best is None or dd < best[0]: best = (dd, Rk)
            Rf = best[1]
            hv = B.empty(f"ZF_Bl{side}{k}", top, fore, 0.1, rot=Rf)
            c = top + Rf @ Vector((0, 0, -sgn * ln / 2))
            B.box(f"ZF_Blade{side}{k}", c, (df.x * 1.5, 0.1, ln), K["steel"], hv, 0.01, rot=Rf)
            for e2 in (1, -1):
                B.box(f"ZF_Edge{side}{k}{'a' if e2 > 0 else 'b'}", c + Rf @ Vector((e2 * df.x * 0.77, 0, -sgn * ln * 0.06)), (0.07, 0.13, ln * 0.8), m_cy, hv, 0, rot=Rf)
            B.box(f"ZF_Root{side}{k}", top + Rf @ Vector((0, 0, -sgn * 0.18)), (df.x * 0.7, 0.22, 0.36), K["dark"], hv, 0.01, rot=Rf)
            out["blades"].append((hv, s, k))
        el, wr = rb(s * 6.771, 0.616, -4.462), rb(s * 8.771, -0.154, -6.771)
        out["fire"].append(((el + wr) / 2, fore))
    return out

# ============ HARVEST FIELD: Reaper Sleeves (steel sheaths on the 3 claws, wrist cuff with the sickle emitter) ============
def build_zharvest():
    m_or = kmat("K_HarvestGlow", "ff6a2a", 0.0, 0.35, 3.0)
    out = {"glow": m_or, "tips": []}
    for s, side in ((1, "L"), (-1, "R")):
        hand, fore = ZS("Hand" + side), ZS("Fore" + side)
        for n in (1, 2, 3):
            for seg in ("a", "b"):
                part = f"Arm{side}_claw{n}{seg}"
                M, d = PF[part]
                pbox(f"ZV_Sheath{side}{n}{seg}", part, (0, 0, 0), (d.x * 1.3, d.y * 0.86, d.z * 1.5),
                     K["silver"] if seg != "a" else K["slate"], hand, 0.02)
                pbox(f"ZV_Edge{side}{n}{seg}", part, (0, 0, d.z * 0.78), (d.x * 0.4, d.y * 0.8, 0.05), m_or, hand, 0)
            Md, dd = PF[f"Arm{side}_claw{n}d"]
            out["tips"].append(Md.translation.copy())
        Mh, dh = PF[f"Arm{side}_hand"]
        pbox(f"ZV_Knuckle{side}", f"Arm{side}_hand", (0, 0, dh.z * 0.62), (dh.x * 1.15, dh.y * 1.1, 0.26), K["slate"], hand, 0.03)
        pbox(f"ZV_KnuckleGlow{side}", f"Arm{side}_hand", (0, 0, dh.z * 0.62 + 0.15), (dh.x * 0.5, dh.y * 0.5, 0.05), m_or, hand, 0)
        el, wr = rb(s * 6.771, 0.616, -4.462), rb(s * 8.771, -0.154, -6.771)
        u = (wr - el).normalized(); R = frame(u, s)
        cc = wr - u * 0.55
        B.cyl(f"ZV_Cuff{side}", cc, 0.62, 0.55, K["slate"], fore, axis='Y', rot=R)
        B.torus(f"ZV_CuffRing{side}", cc + u * 0.3, 0.62, 0.06, m_or, fore, axis='Y', rot=R)
        B.torus(f"ZV_CuffTrim{side}", cc - u * 0.3, 0.64, 0.05, K["grey"], fore, axis='Y', rot=R)
    out["ground"] = Vector((0, 8.5, -11.4))
    return out

# ============ DASH: Storm Core (glass capacitor under the belly, tesla coils on both shoulders) ============
def build_zgrapple():
    torso = ZS("Torso")
    m_bl = kmat("K_StormViolet", "b48cff", 0.0, 0.3, 3.2)
    m_gl = kmat("K_StormGlass", "dccbff", 0.0, 0.05, 0.6, alpha=0.35)
    out = {"glow": m_bl, "coils": []}
    c = Vector((0, 2.4, -1.75))
    B.cyl("ZG_Glass", c, 0.72, 2.2, m_gl, torso, axis='Y')
    B.cyl("ZG_Core", c, 0.3, 2.0, m_bl, torso, axis='Y')
    for k in (-1, 1):
        B.cyl(f"ZG_Cap{'F' if k > 0 else 'B'}", c + Vector((0, k * 1.2, 0)), 0.82, 0.3, K["silver"], torso, axis='Y')
        B.torus(f"ZG_CapRing{'F' if k > 0 else 'B'}", c + Vector((0, k * 1.38, 0)), 0.55, 0.05, m_bl, torso, axis='Y')
    for k, y in enumerate((1.6, 3.2)):
        B.box(f"ZG_Strap{k}", (0, y, -1.15), (1.9, 0.28, 0.5), K["grey"], torso, 0.03)
    for k in range(3):
        B.torus(f"ZG_Band{k}", c + Vector((0, -0.6 + 0.6 * k, 0)), 0.74, 0.03, K["dark"], torso, axis='Y')
    for s, side in ((1, "L"), (-1, "R")):
        arm = ZS("Arm" + side)
        b = Vector((s * 3.05, 5.2, 4.0))
        B.box(f"ZG_Mount{side}", b, (1.3, 1.0, 0.3), K["slate"], arm, 0.04)
        B.cyl(f"ZG_Post{side}", b + Vector((0, 0, 0.45)), 0.3, 0.6, K["dark"], arm, axis='Z')
        B.cyl(f"ZG_Stem{side}", b + Vector((0, 0, 1.2)), 0.16, 1.6, K["steel"], arm, axis='Z')
        for k in range(6):
            B.torus(f"ZG_Coil{side}{k}", b + Vector((0, 0, 0.45 + 0.28 * k)), 0.5 - 0.05 * k, 0.08, m_bl if k % 2 == 0 else K["silver"], arm, axis='Z')
        top = b + Vector((0, 0, 2.25))
        B.sphere(f"ZG_Ball{side}", top, 0.42, K["silver"], arm, sub=2)
        B.torus(f"ZG_Halo{side}", top, 0.6, 0.045, m_bl, arm, axis='Z')
        out["coils"].append((top, arm))
    out["core"] = c
    return out

# ============ DEFLECTOR CLAWS: Mane Rotor (wrist rotor hubs + a vane mane down the neck: the Shield Wall emitters) ============
def build_zdeflect():
    neck = ZS("Neck")
    m_am = kmat("K_DeflectBlue", "3d9bff", 0.0, 0.35, 3.0)
    out = {"glow": m_am, "rotors": []}
    for s, side in ((1, "L"), (-1, "R")):
        fore = ZS("Fore" + side)
        el = rb(s * 6.771, 0.616, -4.462)
        R = None
        hc = el + Vector((s * 0.75, 0, 0.1))
        B.cyl(f"ZD_Saddle{side}", hc, 0.72, 0.3, K["slate"], fore, axis='X')
        rot = B.empty(f"ZD_Rotor{side}", hc + Vector((s * 0.2, 0, 0)), fore, 0.2)              # spins about X
        B.cyl(f"ZD_Hub{side}", hc + Vector((s * 0.22, 0, 0)), 0.52, 0.3, K["silver"], rot, axis='X')
        B.torus(f"ZD_Ring{side}", hc + Vector((s * 0.4, 0, 0)), 0.45, 0.06, m_am, rot, axis='X')
        for k in range(4):
            a = math.radians(45 + 90 * k)
            dv = Vector((0, math.cos(a), math.sin(a)))
            Rv = dv.to_track_quat('Y', 'X').to_matrix()
            B.box(f"ZD_Vane{side}{k}", hc + Vector((s * 0.22, 0, 0)) + dv * 0.85, (0.14, 0.7, 0.22), K["grey"], rot, 0.01, rot=Rv)
            B.box(f"ZD_VaneTip{side}{k}", hc + Vector((s * 0.22, 0, 0)) + dv * 1.25, (0.15, 0.1, 0.24), m_am, rot, 0, rot=Rv)
        out["rotors"].append((rot, s, R))
    # mane: 5 vanes down the back of the neck, amber tips
    for k in range(5):
        p = rb(0, 7.2 + k * 1.3, -5.5 - 0.06 * k)
        B.box(f"ZD_ManeBase{k}", p, (0.5, 0.5, 0.3), K["slate"], neck, 0.02, rot=RX(-30))
        B.box(f"ZD_Mane{k}", p + Vector((0, -0.45, 0.25)), (0.12, 0.9, 0.5), K["grey"], neck, 0.01, rot=RX(-30))
        B.box(f"ZD_ManeTip{k}", p + Vector((0, -0.92, 0.5)), (0.14, 0.18, 0.18), m_am, neck, 0, rot=RX(-30))
    out["front"] = Vector((0, 11.5, 0.5))
    return out

# ============ OVERCLOCK JOINTS: Piston Legs (thigh rams, geared knees, shin springs, ankle guards) ============
def build_zclock():
    m_y = kmat("K_ClockYellow", "ffd34d", 0.0, 0.35, 3.0)
    out = {"glow": m_y, "gears": []}
    for s, side in ((1, "L"), (-1, "R")):
        leg, shin, foot = ZS("Leg" + side), ZS("Shin" + side), ZS("Foot" + side)
        hip, knee, ank = rb(s * 1.693, 0, 0), rb(s * 1.693, -5.232, -1.693), rb(s * 1.693, -9.54, 0.616)
        x = s * 2.75
        B.box(f"ZC_HipClamp{side}", (x - s * 0.1, 0.0, -0.75), (0.3, 1.1, 0.9), K["slate"], leg, 0.03)
        cn = Vector((s * 2.95, -0.95, -1.3))                  # steam canister behind the ram (the Steam Engine puffs)
        B.cyl(f"ZC_Can{side}", cn, 0.42, 1.5, K["silver"], leg, axis='Z')
        B.torus(f"ZC_CanBand{side}", cn + Vector((0, 0, -0.2)), 0.44, 0.05, m_y, leg, axis='Z')
        B.cyl(f"ZC_CanCap{side}", cn + Vector((0, 0, 0.82)), 0.3, 0.16, K["dark"], leg, axis='Z')
        B.cyl(f"ZC_Vent{side}", cn + Vector((0, 0, 0.92)), 0.18, 0.06, K["hole"], leg, axis='Z')
        out.setdefault("vents", []).append((cn + Vector((0, 0, 0.95)), leg))
        a, b = Vector((x, 0.1, -0.9)), Vector((x, 1.45, -4.55))
        rod(f"ZC_Barrel{side}", a, a.lerp(b, 0.58), 0.27, K["dark"], leg)
        rod(f"ZC_Rod{side}", a.lerp(b, 0.5), b, 0.13, K["steel"], leg)
        B.torus(f"ZC_Seal{side}", a.lerp(b, 0.58), 0.28, 0.05, m_y, leg, axis='Y', rot=(b - a).normalized().to_track_quat('Y', 'Z').to_matrix())
        gc = knee + Vector((s * 0.85, 0, 0))
        g = B.empty(f"ZC_Gear{side}", gc, shin, 0.2)
        B.cyl(f"ZC_GearDisc{side}", gc, 0.72, 0.28, K["silver"], g, axis='X')
        B.cyl(f"ZC_GearHub{side}", gc + Vector((s * 0.16, 0, 0)), 0.3, 0.1, K["dark"], g, axis='X')
        B.torus(f"ZC_GearGlow{side}", gc + Vector((s * 0.15, 0, 0)), 0.5, 0.05, m_y, g, axis='X')
        for k in range(10):
            a2 = 2 * math.pi * k / 10
            B.box(f"ZC_Tooth{side}{k}", gc + Vector((0, math.cos(a2) * 0.8, math.sin(a2) * 0.8)), (0.24, 0.16, 0.18), K["grey"], g, 0.01,
                  rot=RX(math.degrees(a2)))
        out["gears"].append((g, s))
        # shin spring: a coil round the shin
        d = (ank - knee)
        Rs = d.normalized().to_track_quat('Y', 'Z').to_matrix()
        for k in range(5):
            B.torus(f"ZC_Spring{side}{k}", knee + d * (0.22 + 0.13 * k), 0.7, 0.06, m_y if k % 2 == 0 else K["steel"], shin, axis='Y', rot=Rs)
        B.box(f"ZC_Ankle{side}", ank + Vector((0, 0.35, -0.2)), (1.2, 0.5, 0.9), K["slate"], foot, 0.03)
        B.box(f"ZC_AnkleGlow{side}", ank + Vector((0, 0.62, -0.2)), (0.7, 0.04, 0.1), m_y, foot, 0)
    return out

# ============ SNARE WIRES: Tail Spool Rig (wire spool on the tail, a sling arm and a bola in its cradle) ============
def build_zsnare():
    t2, t3, t4 = ZS("Tail2"), ZS("Tail3"), ZS("Tail4")
    m_v = kmat("K_SnareLime", "9cff3a", 0.0, 0.35, 3.0)
    out = {"glow": m_v}
    B.box("ZS_Saddle", (0, -6.75, 1.1), (1.6, 1.6, 0.25), K["slate"], t2, 0.03)
    B.cyl("ZS_Spool", (0, -6.75, 1.75), 0.55, 1.3, K["silver"], t2, axis='X')
    for s, side in ((1, "L"), (-1, "R")):
        B.cyl(f"ZS_Flange{side}", (s * 0.72, -6.75, 1.75), 0.78, 0.12, K["grey"], t2, axis='X')
        B.box(f"ZS_Post{side}", (s * 0.72, -6.75, 1.3), (0.12, 0.5, 0.7), K["dark"], t2, 0.01)
    B.torus("ZS_Wire", (0, -6.75, 1.75), 0.58, 0.07, m_v, t2, axis='X')
    for k in range(2):
        B.torus(f"ZS_Guide{k}", (0, -8.6 - k * 1.2, 0.85 - 0.2 * k), 0.75 - 0.08 * k, 0.06, K["grey"], t3, axis='Y')
    rod("ZS_Arm", (0, -8.0, 1.0), (0, -10.4, 0.55), 0.12, K["dark"], t3)
    B.box("ZS_Lamp", (0, -9.0, 1.05), (0.24, 0.6, 0.05), m_v, t3, 0)
    # bola: two weights on a short wire, sitting in the cradle on Tail4
    B.box("ZS_Cradle", (0, -10.6, 0.05), (1.6, 0.8, 0.22), K["slate"], t4, 0.03)
    bola = B.empty("ZS_Bola", (0, -10.6, 0.45), t4, 0.2)
    for s, side in ((1, "L"), (-1, "R")):
        B.sphere(f"ZS_Weight{side}", (s * 0.55, -10.6, 0.45), 0.32, K["dark"], bola, sub=2)
        B.torus(f"ZS_WRing{side}", (s * 0.55, -10.6, 0.45), 0.33, 0.04, m_v, bola, axis='X')
    rod("ZS_Cord", (-0.5, -10.6, 0.45), (0.5, -10.6, 0.45), 0.035, m_v, bola)
    out["bola"] = bola
    out["spool"] = Vector((0, -6.75, 1.75))
    return out

def build_all():
    return {"zhook": build_zhook(), "zfeather": build_zfeather(), "zharvest": build_zharvest(), "zgrapple": build_zgrapple(),
            "zdeflect": build_zdeflect(), "zclock": build_zclock(), "zsnare": build_zsnare()}
