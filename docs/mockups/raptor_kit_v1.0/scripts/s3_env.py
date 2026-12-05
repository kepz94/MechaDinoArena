# Micro Missiles mockup v0.3 - step 3: arena set, lighting, render settings
import bpy, bmesh, math, random
from mathutils import Matrix, Vector

scn = bpy.context.scene
random.seed(7)

def srgb2lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def hexcol(h):
    return (srgb2lin(int(h[0:2], 16) / 255), srgb2lin(int(h[2:4], 16) / 255), srgb2lin(int(h[4:6], 16) / 255), 1.0)

env = bpy.data.collections.new("ENV"); scn.collection.children.link(env)

def studmat(name, h, rough=0.5, studs=True):
    m = bpy.data.materials.new(name); m.use_nodes = True
    N = m.node_tree.nodes; L = m.node_tree.links
    b = N["Principled BSDF"]; c = hexcol(h)
    b.inputs["Base Color"].default_value = c; b.inputs["Roughness"].default_value = rough
    if studs:
        gn = N.new("ShaderNodeGroup"); gn.node_tree = bpy.data.node_groups["StudPattern"]
        mr = N.new("ShaderNodeMapRange"); mr.inputs[3].default_value = 0.86; mr.inputs[4].default_value = 1.0
        L.new(gn.outputs[0], mr.inputs[0])
        cr = N.new("ShaderNodeCombineColor")
        for i in range(3): L.new(mr.outputs[0], cr.inputs[i])
        mix = N.new("ShaderNodeMix"); mix.data_type = 'RGBA'; mix.blend_type = 'MULTIPLY'; mix.inputs[0].default_value = 1
        mix.inputs[6].default_value = c; L.new(cr.outputs[0], mix.inputs[7]); L.new(mix.outputs[2], b.inputs["Base Color"])
        bump = N.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = 0.4; bump.inputs["Distance"].default_value = 0.06
        L.new(gn.outputs[0], bump.inputs["Height"]); L.new(bump.outputs[0], b.inputs["Normal"])
    return m

def block(name, c, d, m, rot_z=0.0):
    me = bpy.data.meshes.new(name)
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co.x *= d[0]; v.co.y *= d[1]; v.co.z *= d[2]
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); ob.data.materials.append(m)
    ob.location = c; ob.rotation_euler.z = rot_z
    ob["dims"] = tuple(d)
    md = ob.modifiers.new("Bevel", 'BEVEL'); md.width = 0.05; md.segments = 2; md.limit_method = 'ANGLE'
    env.objects.link(ob)
    return ob

# ground: arena baseplate in tiles (keeps the stud grid aligned, 1 stud cells)
G1 = studmat("Arena_Grass", "4b9a4a", 0.6)
G2 = studmat("Arena_Grass2", "56a653", 0.6)
PATH = studmat("Arena_Path", "a89c80", 0.7)
for i in range(-6, 7):
    for j in range(-4, 10):
        cx, cy = i * 16, j * 16
        m = G1 if (i + j) % 2 == 0 else G2
        if abs(cx) <= 4 and -10 < cy < 70:
            m = PATH
        block(f"Ground_{i}_{j}", (cx, cy, -0.5), (16, 16, 1), m)

# arena wall: ring of stone blocks behind the action, towers with banners
STONE = studmat("Arena_Stone", "8a8f98", 0.7)
STONE2 = studmat("Arena_StoneDark", "5d636d", 0.7)
TRIM = studmat("Arena_Trim", "d9a63a", 0.45)
BAN_R = studmat("Arena_BannerR", "c8443a", 0.6, False)
BAN_B = studmat("Arena_BannerB", "2f6fc4", 0.6, False)
R = 78.0
cx0, cy0 = 0.0, 24.0
n = 64
for k in range(n):
    a = 2 * math.pi * k / n
    x, y = cx0 + R * math.cos(a), cy0 + R * math.sin(a)
    h = 7.0 + (1.5 if k % 2 else 0)
    block(f"Wall_{k}", (x, y, h / 2), (8.2, 3.0, h), STONE if k % 3 else STONE2, a + math.pi / 2)
    block(f"WallTrim_{k}", (x, y, h + 0.25), (8.4, 3.2, 0.5), TRIM, a + math.pi / 2)
    if k % 8 == 0:
        block(f"Tower_{k}", (x, y, 7.5), (6, 6, 15), STONE2, a + math.pi / 2)
        block(f"TowerTop_{k}", (x, y, 15.4), (7, 7, 0.8), TRIM, a + math.pi / 2)
        bx, by = cx0 + (R - 3.2) * math.cos(a), cy0 + (R - 3.2) * math.sin(a)
        block(f"Banner_{k}", (bx, by, 9.5), (3.0, 0.2, 7.0), BAN_R if (k // 8) % 2 else BAN_B, a + math.pi / 2)

# props: crates and boulders inside the arena (kept out of the firing lane)
CRATE = studmat("Prop_Crate", "a0723e", 0.6)
CRATE2 = studmat("Prop_CrateDark", "6e4a2a", 0.6)
ROCK = studmat("Prop_Rock", "7d7f86", 0.8)
spots = [(-14, -6), (-18, 10), (16, 4), (20, 22), (-22, 34), (18, 52), (-12, 60), (26, 38), (-28, 18), (12, -10)]
for i, (x, y) in enumerate(spots):
    s = random.uniform(2.0, 3.2)
    if i % 2:
        block(f"Crate_{i}", (x, y, s / 2), (s, s, s), CRATE, random.uniform(0, 1.5))
        block(f"CrateBand_{i}", (x, y, s / 2), (s + 0.06, s * 0.25, s + 0.06), CRATE2, 0)
        bpy.data.objects[f"CrateBand_{i}"].rotation_euler.z = bpy.data.objects[f"Crate_{i}"].rotation_euler.z
    else:
        block(f"Rock_{i}", (x, y, s * 0.4), (s * 1.3, s, s * 0.8), ROCK, random.uniform(0, 3))
        block(f"Rock_{i}b", (x + 0.8, y + 0.5, s * 0.9), (s * 0.7, s * 0.7, s * 0.6), ROCK, random.uniform(0, 3))

# world: gradient sky + sun
w = bpy.data.worlds.get("W") or bpy.data.worlds.new("W")
scn.world = w; w.use_nodes = True
N = w.node_tree.nodes; L = w.node_tree.links
for nd in list(N):
    if nd.type not in ('OUTPUT_WORLD',): N.remove(nd)
out = [nd for nd in N if nd.type == 'OUTPUT_WORLD'][0]
tc = N.new("ShaderNodeTexCoord")
sep = N.new("ShaderNodeSeparateXYZ"); L.new(tc.outputs["Generated"], sep.inputs[0])
ramp = N.new("ShaderNodeValToRGB")
ramp.color_ramp.elements[0].position = 0.5; ramp.color_ramp.elements[0].color = (0.55, 0.72, 0.95, 1)
ramp.color_ramp.elements[1].position = 0.75; ramp.color_ramp.elements[1].color = (0.08, 0.25, 0.75, 1)
L.new(sep.outputs[2], ramp.inputs[0])
bg = N.new("ShaderNodeBackground"); bg.inputs[1].default_value = 0.7
L.new(ramp.outputs[0], bg.inputs[0]); L.new(bg.outputs[0], out.inputs[0])

for ob in list(scn.collection.objects):
    if ob.name in ("Sun", "CamTest"):
        bpy.data.objects.remove(ob)
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", 'SUN')); scn.collection.objects.link(sun)
sun.data.energy = 5.0; sun.data.color = (1.0, 0.95, 0.86); sun.data.angle = math.radians(1.5)
sun.rotation_euler = (math.radians(48), 0, math.radians(-125))
rim = bpy.data.objects.new("RimSun", bpy.data.lights.new("RimSun", 'SUN')); scn.collection.objects.link(rim)
rim.data.energy = 1.2; rim.data.color = (0.75, 0.85, 1.0); rim.data.use_shadow = False
rim.rotation_euler = (math.radians(60), 0, math.radians(60))

# render settings
scn.render.engine = 'BLENDER_EEVEE'
ee = scn.eevee
for attr, val in (("taa_render_samples", 32), ("use_raytracing", True), ("use_shadows", True),
                  ("shadow_ray_count", 2), ("shadow_step_count", 6), ("use_volumetric_shadows", False)):
    try: setattr(ee, attr, val)
    except Exception: pass
try:
    ee.ray_tracing_options.resolution_scale = '2'
except Exception: pass
scn.render.use_motion_blur = True
try: scn.render.motion_blur_shutter = 0.3
except Exception: pass
scn.view_settings.view_transform = 'Standard'
scn.view_settings.look = 'None'
scn.view_settings.exposure = 0.0
scn.render.resolution_x, scn.render.resolution_y = 1920, 1080
scn.render.resolution_percentage = 100
scn.render.fps = 24

# compositor: bloom for the neon
def setup_comp():
    ng = bpy.data.node_groups.new("Comp", "CompositorNodeTree")
    scn.compositing_node_group = ng
    N = ng.nodes; L = ng.links
    rl = N.new("CompositorNodeRLayers")
    gl = N.new("CompositorNodeGlare")
    gl.inputs["Type"].default_value = 'Bloom'
    gl.inputs["Quality"].default_value = 'High'
    gl.inputs["Threshold"].default_value = 1.2
    gl.inputs["Strength"].default_value = 0.6
    gl.inputs["Size"].default_value = 0.75
    L.new(rl.outputs["Image"], gl.inputs["Image"])
    ng.interface.new_socket("Image", in_out='OUTPUT', socket_type='NodeSocketColor')
    go = N.new("NodeGroupOutput"); L.new(gl.outputs[0], go.inputs[0])
    return "bloom"
S3 = {"comp": setup_comp(), "env_objects": len(env.objects)}
