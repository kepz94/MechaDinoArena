# Scene: CHALLENGE CALL (Alarm Beacon) - the crown beacon spins up and sweeps red, a 45-stud alarm ring goes out: the
# raptor is MARKED for 7 s: it deals 40% less damage, bots go for the Teno, and it is slowed 20% (star).
import bpy, bmesh, math, random
from mathutils import Vector
random.seed(61)
F0, F1 = 1, 130
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); tc = KIT["tchallenge"]
show_only("tchallenge")
RX0, RY0 = 12.0, 40.0
CALL, RING = 10, 16
REACH = RING + int(18 * (math.hypot(RX0, RY0 - 8) / 45.0) ** 0.6)
rroot.location = (RX0, RY0, RZ0); rroot.rotation_euler.z = rad(180 + 14)
p_idle(F0, F1, lean=lambda f: 4 * env(f, CALL, CALL + 40, 6), neck=lambda f: 10 * env(f, CALL, CALL + 40, 8),
       head=lambda f: 6 * env(f, CALL, CALL + 40, 8), jaw=lambda f: -20 * env(f, CALL + 2, CALL + 26, 4))
t_walk(F0, F1)
r_idle(F0, F1, head=lambda f: 12 * pulse(f, REACH, 1, 6), run=lambda f: 0.45 * sstep(REACH + 8, REACH + 16, f), per=9.0)
bake(rroot, "location", 1, lambda f: RY0 - 9 * sstep(REACH + 10, F1, f), F0, F1)
spin = tc["spin"]
bake(spin, "rotation_euler", 2, lambda f: rad(3 * f + 900 * sstep(CALL - 4, CALL + 30, f)), F0, F1)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.9 * pulse(f, REACH, 1, 4) + 0.45 * env(f, REACH, F1, 3) * (0.6 + 0.4 * math.sin(f * 0.7)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(tc["red"], f, 2.0 + 7 * env(f, CALL - 4, CALL + 60, 6) * (0.55 + 0.45 * math.sin(f * 1.1)))
scn["r_glowcol"] = (1.0, 0.12, 0.18)
# sweeping beam: a flat red wedge that turns with the reflector
M_BEAM = emit_mat("FX_AlarmBeam", (1.0, 0.15, 0.2, 1), 3.0)
me = bpy.data.meshes.new("TCBeamM"); bm = bmesh.new()
vs = [bm.verts.new(v) for v in ((0, 0, 0), (15, -2.6, -0.4), (15, 2.6, -0.4), (15, 2.6, 0.6), (15, -2.6, 0.6))]
for fc in ((0, 1, 2), (0, 2, 3), (0, 3, 4), (0, 4, 1)): bm.faces.new([vs[i] for i in fc])
bm.to_mesh(me); bm.free()
beam = fxobj("TC_Beam", me, M_BEAM)
key_scale(beam, 1, 0); key_scale(beam, CALL - 3, 0)
for f in range(CALL - 2, CALL + 60):
    beam.location = world_of(tc["beacon"], PS["Head"], f)
    beam.rotation_euler = (0, 0, spin.matrix_world.to_euler().z)
    beam.keyframe_insert("location", frame=f); beam.keyframe_insert("rotation_euler", frame=f)
    key_color(beam, f, (1, 1, 1, 0.28 * env(f, CALL - 2, CALL + 60, 6)))
    key_scale(beam, f, 1.0)
key_scale(beam, CALL + 61, 0)
ring_fx("TC_Ring", RING, 26, Vector((0, 8, 0.12)), 1.0, 45.0, emit_mat("FX_AlarmRing", (1.0, 0.2, 0.25, 1), 3.5), 0.25)
ring_fx("TC_Ring2", RING + 6, 26, Vector((0, 8, 0.12)), 1.0, 45.0, emit_mat("FX_AlarmRing2", (1.0, 0.45, 0.45, 1), 2.0), 0.12)
flash_fx("TC_Flash", CALL + 2, world_of(tc["beacon"], PS["Head"], CALL + 2), (1.0, 0.2, 0.25, 1), 2.4, 16, 8)
# the mark: a red reticle that rides above the raptor
M_RET = emit_mat("FX_Reticle", (1.0, 0.15, 0.2, 1), 4.0)
ret = fxobj("TC_Reticle", torus_mesh("TCRetM", 1.1, 0.07, 'Y', 40, 6), M_RET)
ticks = []
for k in range(4):
    tk = fxobj(f"TC_Tick{k}", bpy.data.meshes.new(f"TCTickM{k}"), M_RET, ret)
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= 0.12; v.co.z *= 0.5; v.co.y *= 0.08
    bm.to_mesh(tk.data); bm.free()
    a = math.pi / 2 * k; tk.location = (math.cos(a) * 1.5, 0, math.sin(a) * 1.5); tk.rotation_euler = (0, -a + math.pi / 2, 0)
key_scale(ret, 1, 0); key_scale(ret, REACH - 1, 0)
for f in range(REACH, F1 + 1):
    ret.location = Vector((RX0, RY0 - 9 * sstep(REACH + 10, F1, f), RZ0 + 7.2)); ret.keyframe_insert("location", frame=f)
    ret.rotation_euler = (0, rad(4 * f), 0); ret.keyframe_insert("rotation_euler", frame=f)
    key_scale(ret, f, 2.2 - 1.2 * sstep(REACH, REACH + 5, f))
cam1 = mk_cam("Cam1_Beacon", 32)
cam_path(cam1, [(1, (16, 24, 16), (0, 10.2, 9.0)), (RING + 6, (17, 26, 18), (0, 10.8, 9.5))], (1, RING + 6))
cam2 = mk_cam("Cam2_Mark", 26)
cam_path(cam2, [(RING + 7, (-26, -14, 26), (5, 20, 5)), (F1, (-28, -8, 24), (6, 26, 6))], (RING + 7, F1))
text_tag("TC_Marked", "MARKED 7 S", REACH + 2, Vector((RX0, RY0, RZ0 + 10)), cam2, "ff4a5a", 70, 1.1)
text_tag("TC_Weak", "-40% DAMAGE", REACH + 14, Vector((RX0 - 1, RY0 - 3, RZ0 + 12.6)), cam2, "ffffff", 60, 0.95)
text_tag("TC_Slow", "SLOWED 20%", REACH + 26, Vector((RX0 + 1, RY0 - 6, RZ0 + 15)), cam2, "ffd23c", 60, 0.95)
cuts([(1, cam1), (RING + 7, cam2)])
SCENE = {"name": "tchallenge"}
