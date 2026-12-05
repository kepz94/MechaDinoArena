# Raptor kit quality pass v1.0 - new part designs (one kit language; every part keeps its signature colour)
# Model space (Blender): Raptor faces +Y, +Z up, +X = Raptor's right. Positions are relative to RAPTOR_Root at rest.
import bpy, math
from mathutils import Matrix, Vector

RROOT = O["RAPTOR_Root"]
RCOL = bpy.data.collections["RAPTOR"]
B = Builder(RCOL, RROOT.matrix_world.copy())
K = kit()
SEG = lambda n: O[f"RAPTOR_{n}"]

def blade_chain(name, base, start_x, segs, parent, m_body, m_edge, width=0.08, start_z=0.0):
    """segments grow along local +Y; positive bend curls the tip down (-Z). Edge glow on the inner (-Z) side."""
    cur = Matrix.Translation(Vector(base)) @ Matrix.Rotation(rad(start_z), 4, 'Z') @ Matrix.Rotation(rad(start_x), 4, 'X')
    obs = []
    for i, (L, T, bend) in enumerate(segs):
        cur = cur @ Matrix.Rotation(rad(-bend), 4, 'X')
        mid = cur @ Matrix.Translation((0, L / 2, 0))
        b = B.box(f"{name}_{i}", (0, 0, 0), (width, L, T), m_body, None, 0.012)
        b.matrix_world = B.RW @ mid
        e = B.box(f"{name}_{i}e", (0, 0, 0), (width * 1.08, L * 0.97, max(0.035, T * 0.28)), m_edge, None, 0)
        e.matrix_world = B.RW @ (mid @ Matrix.Translation((0, 0, -T * 0.42)))
        obs += [b, e]
        cur = cur @ Matrix.Translation((0, L, 0))
    tip = B.box(f"{name}_tip", (0, 0, 0), (width * 0.9, 0.18, T * 0.6), m_edge, None, 0)
    tip.matrix_world = B.RW @ (cur @ Matrix.Rotation(rad(-20), 4, 'X') @ Matrix.Translation((0, 0.06, -T * 0.2)))
    obs.append(tip)
    bpy.context.view_layer.update()
    for ob in obs:
        ob.parent = parent; ob.matrix_parent_inverse = parent.matrix_world.inverted()
    return obs

# ============ BLADE CLAWS (always on) ============
def build_blades():
    m_blade = K["steel"]; m_edge = kmat("K_BladeEdge", "ff5a3c", 0.0, 0.35, 4.0)
    out = {"edges": m_edge, "blades": {}}
    for s, side in ((1, "L"), (-1, "R")):
        arm = SEG("Arm" + side); foot = SEG("Foot" + side)
        x = s * 1.24
        rot = Matrix.Rotation(rad(25), 3, 'X')
        B.box(f"BC_Gauntlet{side}", (x, 4.42, -2.25), (0.66, 0.62, 1.05), K["slate"], arm, 0.05, rot=rot)
        B.box(f"BC_GauntletPlate{side}", (x + s * 0.34, 4.42, -2.25), (0.06, 0.5, 0.85), K["silver"], arm, 0.02, rot=rot)
        B.box(f"BC_GauntletLight{side}", (x + s * 0.38, 4.38, -2.15), (0.03, 0.08, 0.55), m_edge, arm, 0, rot=rot)
        B.box(f"BC_Knuckle{side}", (x, 4.95, -3.05), (0.7, 0.36, 0.42), K["grey"], arm, 0.04)
        out["blades"][side] = []
        for k, dx in enumerate((-0.2, 0.0, 0.2)):
            out["blades"][side] += blade_chain(f"BC_Blade{side}{k}", (x + dx, 5.05, -3.15), -18,
                                               [(0.62, 0.2, 0), (0.56, 0.16, 20), (0.46, 0.12, 26)], arm, m_blade, m_edge, 0.075)
        # foot: raised sickle + three toe claws
        sx = s * 0.8
        blade_chain(f"BC_Sickle{side}", (sx, 0.25, -5.75), 62, [(0.42, 0.24, 0), (0.42, 0.2, 38), (0.36, 0.15, 42)], foot, m_blade, m_edge, 0.09)
        for k, dx in enumerate((-0.26, 0.0, 0.26)):
            B.box(f"BC_Toe{side}{k}", (s * 1.1 + dx, 1.18, -6.5), (0.15, 0.42, 0.16), m_blade, foot, 0.02, rot=Matrix.Rotation(rad(-18), 3, 'X'))
            B.box(f"BC_ToeTip{side}{k}", (s * 1.1 + dx, 1.42, -6.6), (0.16, 0.16, 0.1), m_edge, foot, 0, rot=Matrix.Rotation(rad(-30), 3, 'X'))
        o = O.get(f"RAPTOR_Foot{side}_sickle")
        if o: o.hide_render = True; o.hide_viewport = True
    return out

# ============ THRUSTERS ============
def build_thrusters():
    torso = SEG("Torso")
    m_glow = kmat("K_ThrustGlow", "ff8a2a", 0.0, 0.4, 0.5)
    out = {"pivots": [], "nozzles": [], "fans": [], "glow": m_glow}
    for s, side in ((1, "R"), (-1, "L")):
        x = s * 0.72
        B.box(f"TH_Pylon{side}", (x * 0.85, -0.15, 1.68), (0.36, 1.3, 0.34), K["slate"], torso, 0.04)
        pv = B.empty(f"TH_Pivot{side}", (x, 0.75, 2.05), torso, 0.3)
        B.cyl(f"TH_Engine{side}", (x, -0.2, 2.05), 0.42, 2.0, K["slate"], pv)
        for k, yy in enumerate((0.45, -0.25, -0.85)):
            B.cyl(f"TH_Band{side}{k}", (x, yy, 2.05), 0.44, 0.1, K["silver"], pv)
        B.torus(f"TH_Intake{side}", (x, 0.82, 2.05), 0.38, 0.07, K["silver"], pv)
        B.cyl(f"TH_IntakeHole{side}", (x, 0.78, 2.05), 0.34, 0.06, K["hole"], pv)
        fan = B.empty(f"TH_Fan{side}", (x, 0.76, 2.05), pv, 0.2)
        for k in range(6):
            a = math.pi * 2 * k / 6
            B.box(f"TH_Blade{side}{k}", (x + math.cos(a) * 0.16, 0.76, 2.05 + math.sin(a) * 0.16), (0.07, 0.03, 0.3), K["grey"], fan, 0,
                  rot=Matrix.Rotation(-a + rad(90), 3, 'Y') @ Matrix.Rotation(rad(25), 3, 'Z'))
        B.cyl(f"TH_Hub{side}", (x, 0.8, 2.05), 0.08, 0.08, K["silver"], fan)
        B.cyl(f"TH_Bell{side}", (x, -1.45, 2.05), 0.36, 0.55, K["dark"], pv, r2=0.5)
        B.torus(f"TH_BellLip{side}", (x, -1.73, 2.05), 0.5, 0.045, K["silver"], pv)
        B.cyl(f"TH_BellGlow{side}", (x, -1.62, 2.05), 0.3, 0.05, m_glow, pv)
        B.box(f"TH_Fin{side}", (x, -0.75, 2.6), (0.06, 0.9, 0.42), K["silver"], pv, 0.02, rot=Matrix.Rotation(rad(-14), 3, 'X'))
        B.box(f"TH_Strip{side}", (x + s * 0.43, -0.2, 2.1), (0.03, 1.2, 0.06), K["amber"], pv, 0)
        out["pivots"].append(pv); out["fans"].append(fan)
        out["nozzles"].append((pv, Vector((x, -1.75, 2.05))))
    return out

# ============ SHOCK CANNON (right shoulder) ============
def build_cannon():
    torso = SEG("Torso")
    m_cell = [kmat(f"K_CannonCell{i}", "7fe9ff", 0.0, 0.3, 0.6) for i in range(3)]
    m_coil = kmat("K_CannonCoil", "7fe9ff", 0.0, 0.4, 2.0)
    m_prong = kmat("K_CannonProng", "bff6ff", 0.0, 0.3, 2.5)
    B.box("SC_Saddle", (1.32, 1.7, 0.95), (0.42, 1.0, 0.7), K["slate"], torso, 0.04)
    pv = B.empty("SC_Pivot", (1.95, 1.4, 1.2), torso, 0.35)
    B.box("SC_Housing", (1.95, 1.6, 1.2), (0.95, 1.6, 1.0), K["slate"], pv, 0.06)
    B.box("SC_TopPlate", (1.95, 1.5, 1.74), (1.0, 1.2, 0.1), K["grey"], pv, 0.03)
    B.box("SC_CellFrame", (2.44, 1.55, 1.2), (0.06, 1.25, 0.6), K["dark"], pv, 0.02)
    cells = []
    for i in range(3):
        cells.append(B.box(f"SC_Cell{i}", (2.48, 1.1 + i * 0.42, 1.2), (0.04, 0.32, 0.46), m_cell[i], pv, 0))
    B.cyl("SC_Barrel", (1.95, 4.5, 1.3), 0.28, 4.2, K["silver"], pv)
    coils = []
    for k, yy in enumerate((3.0, 3.8, 4.6, 5.4)):
        B.cyl(f"SC_Collar{k}", (1.95, yy, 1.3), 0.36, 0.16, K["slate"], pv)
        coils.append(B.torus(f"SC_Coil{k}", (1.95, yy + 0.16, 1.3), 0.36, 0.06, m_coil, pv))
    B.cyl("SC_Muzzle", (1.95, 6.62, 1.3), 0.42, 0.3, K["slate"], pv)
    prong_tips = []
    for k in range(3):
        a = math.pi / 2 + 2 * math.pi * k / 3
        px, pz = 1.95 + math.cos(a) * 0.32, 1.3 + math.sin(a) * 0.32
        B.box(f"SC_Prong{k}", (px, 7.05, pz), (0.1, 0.7, 0.1), K["grey"], pv, 0.01)
        B.box(f"SC_ProngTip{k}", (px, 7.42, pz), (0.12, 0.12, 0.12), m_prong, pv, 0)
        prong_tips.append(Vector((px, 7.45, pz)))
    return {"pivot": pv, "cells": m_cell, "coil": m_coil, "prongs": prong_tips, "muzzle": Vector((1.95, 7.5, 1.3))}

# ============ ADRENALINE INJECTOR (spine) ============
def build_adrenaline():
    torso = SEG("Torso")
    m_glass = kmat("K_AdrGlass", "bff5c8", 0.0, 0.05, 0.0, alpha=0.28)
    m_fluid = kmat("K_AdrFluid", "5fd16a", 0.0, 0.2, 2.5)
    B.box("AD_Cradle", (0, 2.95, 1.78), (1.05, 1.25, 0.26), K["slate"], torso, 0.05)
    B.box("AD_CradleTrim", (0, 2.95, 1.93), (0.85, 1.05, 0.06), K["silver"], torso, 0.02)
    fluids, plungers = [], []
    for s in (-1, 1):
        x = s * 0.27
        B.cyl(f"AD_Base{s}", (x, 2.95, 2.0), 0.24, 0.16, K["silver"], torso, axis='Z')
        B.cyl(f"AD_Glass{s}", (x, 2.95, 2.55), 0.21, 0.95, m_glass, torso, axis='Z')
        fl = B.empty(f"AD_FluidRoot{s}", (x, 2.95, 2.1), torso, 0.15)
        B.cyl(f"AD_Fluid{s}", (x, 2.95, 2.5), 0.17, 0.8, m_fluid, fl, axis='Z')
        B.cyl(f"AD_Cap{s}", (x, 2.95, 3.06), 0.24, 0.12, K["silver"], torso, axis='Z')
        pl = B.empty(f"AD_Plunger{s}", (x, 2.95, 3.12), torso, 0.15)
        B.cyl(f"AD_Rod{s}", (x, 2.95, 3.3), 0.05, 0.42, K["steel"], pl, axis='Z')
        B.cyl(f"AD_Knob{s}", (x, 2.95, 3.55), 0.13, 0.1, K["orange"], pl, axis='Z')
        for k in range(4):
            a = math.pi / 4 + k * math.pi / 2
            B.box(f"AD_Bar{s}{k}", (x + math.cos(a) * 0.23, 2.95 + math.sin(a) * 0.23, 2.55), (0.04, 0.04, 0.95), K["grey"], torso, 0)
        fluids.append(fl); plungers.append(pl)
    # hoses into the neck base (two arcs)
    hose_pts = []
    for s in (-1, 1):
        pts = [Vector((s * 0.27, 3.45, 1.95)), Vector((s * 0.3, 3.9, 2.05)), Vector((s * 0.28, 4.3, 1.75)), Vector((s * 0.22, 4.55, 1.35))]
        cu = bpy.data.curves.new(f"AD_Hose{s}", 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = 0.07; cu.bevel_resolution = 3
        sp = cu.splines.new('NURBS'); sp.points.add(len(pts) - 1); sp.use_endpoint_u = True; sp.order_u = 3
        for i, p in enumerate(pts): sp.points[i].co = (p.x, p.y, p.z, 1)
        cu.materials.append(K["rubber"])
        ob = bpy.data.objects.new(f"AD_Hose{s}", cu); RCOL.objects.link(ob)
        ob.matrix_world = B.RW
        bpy.context.view_layer.update(); ob.parent = torso; ob.matrix_parent_inverse = torso.matrix_world.inverted()
        hose_pts.append(pts)
    B.box("AD_Port", (0, 4.5, 1.3), (0.7, 0.3, 0.3), K["slate"], torso, 0.04)
    return {"fluids": fluids, "plungers": plungers, "hoses": hose_pts, "fluid_mat": m_fluid}

# ============ ENERGY SHIELD (chest pylons) ============
def build_shield():
    torso = SEG("Torso")
    m_lens = kmat("K_ShieldLens", "5aa0ff", 0.0, 0.3, 2.5)
    out = {"lenses": [], "fins": [], "lens_mat": m_lens}
    for s, side in ((1, "R"), (-1, "L")):
        x = s * 1.3
        B.box(f"SH_Pylon{side}", (x, 2.9, 0.75), (0.32, 0.85, 0.62), K["slate"], torso, 0.04)
        B.box(f"SH_Trim{side}", (x + s * 0.17, 2.9, 0.75), (0.04, 0.7, 0.48), K["silver"], torso, 0.01)
        B.cyl(f"SH_LensRing{side}", (x + s * 0.2, 2.95, 0.75), 0.22, 0.08, K["grey"], torso, axis='X')
        out["lenses"].append(B.cyl(f"SH_Lens{side}", (x + s * 0.23, 2.95, 0.75), 0.16, 0.06, m_lens, torso, axis='X'))
        for k, yy in enumerate((2.65, 3.15)):
            hv = B.empty(f"SH_FinHinge{side}{k}", (x, yy, 1.06), torso, 0.1)
            B.box(f"SH_Fin{side}{k}", (x, yy, 1.28), (0.05, 0.16, 0.44), K["silver"], hv, 0.01)
            B.box(f"SH_FinTip{side}{k}", (x, yy, 1.52), (0.06, 0.1, 0.06), m_lens, hv, 0)
            out["fins"].append((hv, s))
    return out

# ============ CLOAK FIELD (flank rails + dorsal mast) ============
def build_cloak():
    torso = SEG("Torso")
    m_lens = kmat("K_CloakLens", "5ff3ff", 0.0, 0.3, 2.0)
    for s, side in ((1, "R"), (-1, "L")):
        x = s * 1.21
        B.box(f"CL_Rail{side}", (x, 0.7, 0.75), (0.12, 3.2, 0.36), K["slate"], torso, 0.03)
        B.box(f"CL_RailTrim{side}", (x + s * 0.06, 0.7, 0.93), (0.04, 3.0, 0.04), K["silver"], torso, 0)
        for k in range(5):
            B.cyl(f"CL_Lens{side}{k}", (x + s * 0.07, -0.6 + k * 0.65, 0.73), 0.15, 0.06, m_lens, torso, axis='X', segs=6)
    B.box("CL_MastBase", (0, -1.75, 1.62), (0.34, 0.4, 0.16), K["slate"], torso, 0.03)
    B.cyl("CL_Mast", (0, -1.75, 2.05), 0.04, 0.8, K["silver"], torso, axis='Z')
    B.sphere("CL_MastTip", (0, -1.75, 2.48), 0.08, m_lens, torso, 2)
    return {"lens_mat": m_lens}

# ============ SHOCK MINE (tail cradle) + mine model ============
def mine_model(name, c, parent, armed_mat=None, scale=1.0):
    """a mine with 3 fold-out legs; returns root empty and leg hinges"""
    m_core = kmat("K_MineCore", "7fe9ff", 0.0, 0.3, 2.0)
    m_led = armed_mat or kmat("K_MineLED", "f0463c", 0.0, 0.3, 3.0)
    rt = B.empty(name, c, parent, 0.2)
    cx, cy, cz = c
    r = 0.34 * scale
    B.cyl(f"{name}_Body", (cx, cy, cz), r, 0.2 * scale, K["slate"], rt, axis='Z')
    B.torus(f"{name}_Rim", (cx, cy, cz), r, 0.04 * scale, K["silver"], rt, axis='Z')
    B.cyl(f"{name}_Dome", (cx, cy, cz + 0.12 * scale), 0.2 * scale, 0.08 * scale, K["dark"], rt, axis='Z', r2=0.14 * scale)
    B.cyl(f"{name}_Core", (cx, cy, cz + 0.17 * scale), 0.11 * scale, 0.04 * scale, m_core, rt, axis='Z')
    B.box(f"{name}_LED", (cx + r * 0.7, cy, cz + 0.1 * scale), (0.06, 0.06, 0.04), m_led, rt, 0)
    legs = []
    for k in range(3):
        a = 2 * math.pi * k / 3 + math.pi / 6
        hx, hy = cx + math.cos(a) * r * 0.9, cy + math.sin(a) * r * 0.9
        hv = B.empty(f"{name}_Hinge{k}", (hx, hy, cz - 0.05 * scale), rt, 0.05,
                     rot=Matrix.Rotation(a, 3, 'Z'))
        B.box(f"{name}_Leg{k}", (hx + math.cos(a) * 0.14 * scale, hy + math.sin(a) * 0.14 * scale, cz - 0.05 * scale),
              (0.3 * scale, 0.06 * scale, 0.05 * scale), K["grey"], hv, 0, rot=Matrix.Rotation(a, 3, 'Z'))
        legs.append(hv)
    return rt, legs, m_core
def build_mine_rack():
    t2 = SEG("Tail2")
    B.box("SM_Cradle", (0, -6.45, 2.28), (0.82, 1.9, 0.18), K["slate"], t2, 0.03, rot=Matrix.Rotation(rad(-12), 3, 'X'))
    B.box("SM_CradleRail", (0, -6.45, 2.4), (0.9, 1.7, 0.05), K["silver"], t2, 0.01, rot=Matrix.Rotation(rad(-12), 3, 'X'))
    mines = []
    for k, yy in enumerate((-5.85, -6.45, -7.05)):
        z = 2.48 - (yy + 6.45) * math.tan(rad(12))
        mines.append(mine_model(f"SM_Mine{k}", (0, yy, z), t2, scale=0.85))
    return {"mines": mines}

# ============ MICRO MISSILES (v0.3 pod, now in the kit materials) ============
def build_pod():
    ns2 = {"O": O}
    exec(open(r"C:\Users\Kepu_\Videos\MDA_MicroMissiles\s2_pod.py").read(), ns2)
    return ns2["S2"]
