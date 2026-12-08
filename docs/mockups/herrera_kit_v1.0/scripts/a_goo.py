# Scene: GOO BLOB SHOOTER - the throat sacs pump, the jaw nozzle lobs a goo blob ahead (60 studs in game); it splats
# into a 21-stud puddle for 5 s: the raptor wading in is slowed 50% (and stays slowed 3 s after it leaves).
import bpy, math, random
from mathutils import Vector
random.seed(81)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); gb = KIT["goo"]
show_only("goo")
PUMP, SPIT, SPLAT = 10, 28, 44
LAND = Vector((0.0, 24.0, 0.15))
def RYf(f):
    y0, v = 46.0, 0.42
    if f < SPLAT + 10: return y0 - v * f
    y1 = y0 - v * (SPLAT + 10)
    return y1 - v * 0.35 * (f - SPLAT - 10)
bake(rroot, "location", 1, RYf, F0, F1)
r_idle(F0, F1, run=lambda f: 0.9 - 0.55 * sstep(SPLAT + 8, SPLAT + 14, f), per=8.0)
scn["r_glowcol"] = (0.5, 1.0, 0.2)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.35 * sstep(SPLAT + 10, SPLAT + 14, f)); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
    mkey(gb["goo"], f, 1.6 + 3 * env(f, PUMP, SPIT + 2, 3) + 6 * pulse(f, SPIT, 1, 3))
for goo, c in gb["sacs"]:
    bake(goo, "scale", 0, lambda f: 0.85 * (1 + 0.12 * math.sin((f - PUMP) * 0.9) * env(f, PUMP, SPIT, 2) - 0.35 * sstep(SPIT, SPIT + 3, f) + 0.35 * sstep(SPIT + 20, SPIT + 50, f)), F0, F1)
    bake(goo, "scale", 2, lambda f: 0.85 * (1 + 0.12 * math.sin((f - PUMP) * 0.9) * env(f, PUMP, SPIT, 2) - 0.35 * sstep(SPIT, SPIT + 3, f) + 0.35 * sstep(SPIT + 20, SPIT + 50, f)), F0, F1)
p_idle(F0, F1, neck=lambda f: -8 * env(f, PUMP, SPIT, 4) + 14 * pulse(f, SPIT, 1, 5), head=lambda f: -6 * env(f, PUMP, SPIT, 4) + 12 * pulse(f, SPIT, 1, 5),
       jaw=lambda f: -18 * pulse(f, SPIT - 1, 2, 5))
h_run(F0, F1)
# the blob: lobbed from the nozzle, wobbling, with a dripping trail
M_GOO = emit_mat("FX_Goo", (0.6, 1.0, 0.2, 1), 2.4)
mouth = world_of(gb["mouth"], PS["Head"], SPIT)
blob = fxobj("GB_Blob", ico_mesh("BlobM", 0.6, 2), M_GOO)
key_scale(blob, 1, 0); key_scale(blob, SPIT - 1, 0)
for f in range(SPIT, SPLAT + 1):
    t = (f - SPIT) / (SPLAT - SPIT)
    p = mouth.lerp(LAND, t); p.z = mouth.z + (LAND.z - mouth.z) * t + 7.0 * math.sin(math.pi * t)
    blob.location = p; blob.keyframe_insert("location", frame=f)
    w = 1 + 0.15 * math.sin(f * 1.7)
    blob.scale = (w, 1.25 / w, w); blob.keyframe_insert("scale", frame=f); key_color(blob, f, (1, 1, 1, 1))
    if f % 2 == 0:
        dr = fxobj(f"GB_Drop{f}", ico_mesh("GDropM", 0.14, 1), M_GOO)
        key_scale(dr, 1, 0); key_scale(dr, f - 1, 0); key_scale(dr, f, 1.0); key_loc(dr, f, p); key_loc(dr, f + 7, Vector((p.x, p.y, 0.1))); key_scale(dr, f + 8, 0)
key_scale(blob, SPLAT + 1, 0)
flash_fx("GB_Spit", SPIT, mouth, (0.6, 1.0, 0.3, 1), 1.0, 10, 4)
# the puddle: splat ring + a glossy green pool that spreads to 21 studs, bubbles, then shrinks after 5 s
M_POOL = emit_mat("FX_GooPool", (0.45, 0.9, 0.15, 1), 1.2)
pool = fxobj("GB_Pool", bpy.data.meshes.new("GB_PoolM"), M_POOL)
import bmesh
bm = bmesh.new(); bmesh.ops.create_circle(bm, cap_ends=True, segments=40, radius=1.0); bm.to_mesh(pool.data); bm.free()
pool.location = LAND
key_scale(pool, 1, 0); key_scale(pool, SPLAT - 1, 0)
END = SPLAT + 120
for f in range(SPLAT, F1 + 1):
    r = 10.5 * back_ease(SPLAT, SPLAT + 8, f, 1.05) * (1 - sstep(END - 10, END, f))
    pool.scale = (r, r * (1 + 0.03 * math.sin(f * 0.5)), 1); pool.keyframe_insert("scale", frame=f); key_color(pool, f, (1, 1, 1, 0.72))
ring_fx("GB_SplatRing", SPLAT, 10, LAND + Vector((0, 0, 0.2)), 0.5, 11.5, M_GOO, 0.12, 'Z', 0.9)
for k in range(14):
    a = random.uniform(0, 2 * math.pi)
    spark(f"GB_Splash{k}", SPLAT, LAND + Vector((0, 0, 0.5)), Vector((math.cos(a) * 9, math.sin(a) * 9, random.uniform(4, 9))), 10, (0.6, 1.0, 0.3, 1), 6, 0.12)
for k in range(10):
    b = fxobj(f"GB_Bubble{k}", ico_mesh("GBubM", 0.25, 1), M_GOO)
    f0 = SPLAT + 10 + k * 7; p = LAND + Vector((random.uniform(-7, 7), random.uniform(-7, 7), 0.1))
    key_scale(b, 1, 0); key_scale(b, f0 - 1, 0); key_scale(b, f0, 0.3); key_scale(b, f0 + 6, 1.2); key_scale(b, f0 + 7, 0); key_loc(b, f0, p)
cam1 = mk_cam("Cam1_Sacs", 36)
cam_path(cam1, [(1, (11.5, 1.5, 5.8), (0, 5.0, 6.3)), (SPIT + 2, (11.0, 2.5, 5.6), (0, 5.5, 6.3))], (1, SPIT + 2))   # from the side: the sacs, not the back of the head
cam2 = mk_cam("Cam2_Lob", 26)
cam_path(cam2, [(SPIT + 3, (22, 6, 12), (0, 18, 5)), (F1, (24, 10, 12), (0, 22, 3))], (SPIT + 3, F1))
text_tag("GB_Slow", "SLOWED 50%", SPLAT + 12, Vector((0, RYf(SPLAT + 12) - 2.0, RZ0 + 4.8)), cam2, "b6ff6a", 70, 1.1)
cuts([(1, cam1), (SPIT + 3, cam2)])
SCENE = {"name": "goo"}
