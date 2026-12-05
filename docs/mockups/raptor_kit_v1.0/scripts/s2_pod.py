# Micro Missiles mockup v0.3 - step 2: the launcher pod, built in the kit's own language
# (slate pod + silver plates like the Shock Cannon, Thrusters grey, cyan coil rings, Blade Claw orange tips)
import bpy, bmesh, math
from mathutils import Matrix, Vector

scn = bpy.context.scene
root = bpy.data.objects["RAPTOR_Root"]
torso = bpy.data.objects["RAPTOR_Torso"]
col = bpy.data.collections["RAPTOR"]
RW = root.matrix_world.copy()   # model space -> world

def srgb2lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def hexcol(h):
    return (srgb2lin(int(h[0:2], 16) / 255), srgb2lin(int(h[2:4], 16) / 255), srgb2lin(int(h[4:6], 16) / 255), 1.0)

def mat(name, h, metal=0.0, rough=0.4, emit=0.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    c = hexcol(h)
    b.inputs["Base Color"].default_value = c
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    if emit > 0:
        b.inputs["Emission Color"].default_value = c
        b.inputs["Emission Strength"].default_value = emit
    return m

M_SLATE = mat("Pod_Slate", "3a4350", 0.85, 0.34)
M_SILVER = mat("Pod_Silver", "8e9aa8", 0.9, 0.26)
M_GREY = mat("Pod_Grey", "7b8590", 0.85, 0.3)
M_DARK = mat("Pod_Dark", "2b2f35", 0.6, 0.45)
M_HOLE = mat("Pod_Hole", "0d1118", 0.0, 0.8)
M_RING = mat("Pod_Ring", "7fe9ff", 0.0, 0.4, 3.0)
M_STRIP = mat("Pod_Strip", "7fe9ff", 0.0, 0.4, 2.5)
M_HEAT = mat("Pod_Heat", "ff8a2a", 0.0, 0.5, 0.0)
M_MBODY = mat("Missile_Body", "c9d2dc", 0.9, 0.25)
M_MNOSE = mat("Missile_Nose", "f0463c", 0.0, 0.4, 3.0)
M_MFIN = mat("Missile_Fin", "3a4350", 0.8, 0.35)
M_CHEV = mat("Pod_Chevron", "f0463c", 0.0, 0.4, 3.0)
AMMO = [mat(f"Pod_Ammo{i}", "f0463c", 0.0, 0.4, 3.0) for i in range(4)]

def link(ob, parent):
    col.objects.link(ob)
    if parent is not None:
        ob.parent = parent
        ob.matrix_parent_inverse = parent.matrix_world.inverted()
    return ob

def box(name, c, d, m, parent, bev=0.03, rot=None):
    me = bpy.data.meshes.new(name)
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co.x *= d[0]; v.co.y *= d[1]; v.co.z *= d[2]
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); ob.data.materials.append(m)
    M = (rot.to_4x4() if rot else Matrix.Identity(4)); M.translation = Vector(c)
    ob.matrix_world = RW @ M
    if bev > 0:
        md = ob.modifiers.new("Bevel", 'BEVEL'); md.width = bev; md.segments = 2; md.limit_method = 'ANGLE'
    bpy.context.view_layer.update()
    return link(ob, parent)

def cyl(name, c, r, length, m, parent, axis='Y', r2=None, segs=28):
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=segs, radius1=r, radius2=(r if r2 is None else r2), depth=length)
    if axis == 'Y':
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(math.radians(-90), 3, 'X'))
    elif axis == 'X':
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(math.radians(90), 3, 'Y'))
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(name, me); ob.data.materials.append(m)
    M = Matrix.Identity(4); M.translation = Vector(c)
    ob.matrix_world = RW @ M
    bpy.context.view_layer.update()
    return link(ob, parent)

def torus(name, c, R, r, m, parent):
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    segs, rs = 32, 10
    verts = []
    for i in range(segs):
        a = 2 * math.pi * i / segs
        ring = []
        for j in range(rs):
            b = 2 * math.pi * j / rs
            x = (R + r * math.cos(b)) * math.cos(a)
            z = (R + r * math.cos(b)) * math.sin(a)
            y = r * math.sin(b)
            ring.append(bm.verts.new((x, y, z)))
        verts.append(ring)
    for i in range(segs):
        for j in range(rs):
            bm.faces.new((verts[i][j], verts[(i + 1) % segs][j], verts[(i + 1) % segs][(j + 1) % rs], verts[i][(j + 1) % rs]))
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(name, me); ob.data.materials.append(m)
    M = Matrix.Identity(4); M.translation = Vector(c)
    ob.matrix_world = RW @ M
    bpy.context.view_layer.update()
    return link(ob, parent)

def empty(name, c, parent, size=0.3):
    e = bpy.data.objects.new(name, None); e.empty_display_size = size; e.empty_display_type = 'ARROWS'
    M = Matrix.Identity(4); M.translation = Vector(c)
    e.matrix_world = RW @ M
    bpy.context.view_layer.update()
    return link(e, parent)

# ---- layout (model space, metres = studs; raptor faces +Y, +Z up, pod on the -X flank) ----
CX, CY, CZ = -2.05, 0.95, 2.32      # pod centre
W, L, H = 1.25, 2.5, 1.15           # pod size
FY = CY + L / 2                     # front face
HINGE = (CX, CY - L / 2 + 0.15, CZ - H / 2 - 0.05)

# fixed mount on the torso flank (below the Thrusters, above the Cloak plates)
box("Pod_Bracket", (-1.5, 0.75, 1.34), (0.62, 1.5, 0.42), M_SLATE, torso, 0.04)  # clears the Cloak Field plates (top 1.12)
box("Pod_BracketCap", (-1.5, 0.75, 1.58), (0.66, 1.2, 0.08), M_GREY, torso, 0.02)
box("Pod_Strut", (-1.78, 0.2, 1.55), (0.26, 0.3, 0.6), M_DARK, torso, 0.03)
cyl("Pod_HingeBarrel", HINGE, 0.2, 1.42, M_SILVER, torso, axis='X')
cyl("Pod_HingeCapO", (HINGE[0] - 0.73, HINGE[1], HINGE[2]), 0.14, 0.06, M_STRIP, torso, axis='X')

pivot = empty("Pod_Pivot", HINGE, torso, 0.4)

# housing
box("Pod_Shell", (CX, CY, CZ), (W, L, H), M_SLATE, pivot, 0.06)
box("Pod_TopArmor", (CX, CY - 0.1, CZ + H / 2 + 0.06), (W + 0.12, L - 0.3, 0.12), M_GREY, pivot, 0.04)
box("Pod_TopRidge", (CX, CY - 0.1, CZ + H / 2 + 0.16), (0.3, L - 0.6, 0.1), M_SILVER, pivot, 0.03)
box("Pod_SidePlate", (CX - W / 2 - 0.05, CY - 0.05, CZ), (0.1, L - 0.4, H - 0.2), M_SILVER, pivot, 0.03)
box("Pod_SideStrip", (CX - W / 2 - 0.11, CY - 0.05, CZ + 0.18), (0.04, L - 0.7, 0.07), M_STRIP, pivot, 0)
box("Pod_SideChevron", (CX - W / 2 - 0.11, CY + 0.55, CZ - 0.22), (0.04, 0.5, 0.1), M_CHEV, pivot, 0)
for i in range(4):   # ammo lights: one per missile, they go out as each one fires
    box(f"Pod_AmmoLight{i}", (CX - W / 2 - 0.11, CY - 0.75 + i * 0.28, CZ - 0.22), (0.04, 0.16, 0.16), AMMO[i], pivot, 0)
box("Pod_FaceFrame", (CX, FY - 0.04, CZ), (W + 0.04, 0.12, H + 0.04), M_DARK, pivot, 0.03)
# rear vents (heat glow when firing)
box("Pod_Rear", (CX, CY - L / 2 - 0.05, CZ + 0.05), (W - 0.2, 0.12, H - 0.35), M_DARK, pivot, 0.02)
for k in range(3):
    box(f"Pod_Vent{k}", (CX, CY - L / 2 - 0.12, CZ - 0.18 + k * 0.2), (W - 0.35, 0.04, 0.08), M_HEAT, pivot, 0)

# 2x2 tubes
TUBES = []
for i, (ox, oz) in enumerate([(-0.29, 0.27), (0.29, 0.27), (-0.29, -0.27), (0.29, -0.27)]):
    tc = (CX + ox, FY + 0.04, CZ + oz)
    cyl(f"Pod_Tube{i}", tc, 0.22, 0.22, M_SILVER, pivot)
    cyl(f"Pod_TubeHole{i}", (tc[0], tc[1] + 0.02, tc[2]), 0.17, 0.22, M_HOLE, pivot)
    torus(f"Pod_TubeRing{i}", (tc[0], tc[1] + 0.12, tc[2]), 0.2, 0.035, M_RING, pivot)
    TUBES.append(tc)

# shutter: hinged on the top front edge, swings up and over to open
sh_hinge = (CX, FY + 0.2, CZ + H / 2 + 0.02)
shp = empty("Pod_ShutterPivot", sh_hinge, pivot, 0.25)
box("Pod_Shutter", (CX, FY + 0.22, CZ), (W + 0.06, 0.09, H + 0.02), M_SLATE, shp, 0.03)
box("Pod_ShutterPlate", (CX, FY + 0.28, CZ), (W - 0.25, 0.04, H - 0.3), M_GREY, shp, 0.02)
box("Pod_ShutterChev1", (CX - 0.18, FY + 0.31, CZ), (0.09, 0.03, 0.55), M_CHEV, shp, 0, rot=Matrix.Rotation(math.radians(30), 3, 'Y'))
box("Pod_ShutterChev2", (CX + 0.18, FY + 0.31, CZ), (0.09, 0.03, 0.55), M_CHEV, shp, 0, rot=Matrix.Rotation(math.radians(-30), 3, 'Y'))

# missiles (one model each; step 4 animates them)
MIS = []
for i, tc in enumerate(TUBES):
    mroot = empty(f"Missile{i}", (tc[0], tc[1] - 0.35, tc[2]), pivot, 0.2)
    c = (tc[0], tc[1] - 0.35, tc[2])
    cyl(f"Missile{i}_Body", c, 0.13, 0.78, M_MBODY, mroot)
    cyl(f"Missile{i}_Nose", (c[0], c[1] + 0.5, c[2]), 0.13, 0.24, M_MNOSE, mroot, r2=0.02, segs=20)
    cyl(f"Missile{i}_Band", (c[0], c[1] + 0.25, c[2]), 0.135, 0.06, M_STRIP, mroot)
    for k in range(4):
        a = math.radians(45 + 90 * k)
        fx, fz = math.cos(a) * 0.17, math.sin(a) * 0.17
        box(f"Missile{i}_Fin{k}", (c[0] + fx, c[1] - 0.3, c[2] + fz), (0.05, 0.22, 0.14), M_MFIN, mroot, 0,
            rot=Matrix.Rotation(-a + math.radians(90), 3, 'Y'))
    cyl(f"Missile{i}_Nozzle", (c[0], c[1] - 0.43, c[2]), 0.09, 0.1, M_DARK, mroot, r2=0.11)
    MIS.append(mroot.name)

S2 = {"pivot": pivot.name, "missiles": MIS, "tubes": TUBES}
