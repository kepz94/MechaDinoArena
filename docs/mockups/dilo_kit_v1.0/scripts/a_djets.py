# Scene: SPRING JETS (Tail Booster) - the springs load and the twin thrusters fire: an instant 65-stud dash the way the
# Dilo runs (full power), three charges back to back, each leaving a poison trail that hurts anyone crossing it.
import bpy, math, random
from mathutils import Vector
random.seed(62)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); dj = KIT["djets"]
show_only("djets")
rroot.location = (-40.0, 70.0, RZ0); rroot.rotation_euler.z = rad(200)
P = [Vector((-30, -40, 0)), Vector((-30, 25, 0)), Vector((25, 45, 0)), Vector((30, -18, 0))]
J = [20, 58, 96]
DUR = 7
def root_xy(f):
    p = P[0]
    for i, j in enumerate(J):
        if f >= j: p = P[i].lerp(P[i + 1], min(1.0, ((f - j) / DUR) ** 0.7))
    return p
def heading(f):
    i = 0
    for k, j in enumerate(J):
        if f >= j - 10: i = k
    d = P[i + 1] - P[i]
    return math.atan2(-d.x, d.y)
bake(proot, "location", 0, lambda f: root_xy(f).x, F0, F1)
bake(proot, "location", 1, lambda f: root_xy(f).y, F0, F1)
hd = [heading(f) for f in range(F0, F1 + 1)]
for i in range(1, len(hd)):
    while hd[i] - hd[i - 1] > math.pi: hd[i] -= 2 * math.pi
    while hd[i] - hd[i - 1] < -math.pi: hd[i] += 2 * math.pi
bake(proot, "rotation_euler", 2, lambda f: hd[f - F0], F0, F1)
def load(f): return max(env(f, j - 10, j + 1, 4) for j in J)
p_idle(F0, F1, lean=lambda f: 6 * load(f) - sum(12 * pulse(f, j + DUR, 1, 6) for j in J), neck=lambda f: -6 * load(f))
d_walk(F0, F1, crouch=lambda f: 0.45 * load(f) + sum(0.3 * pulse(f, j + DUR, 1, 5) for j in J))
r_idle(F0, F1)
no_hooks(F0, F1)
for f in range(F0, F1 + 1):
    mkey(dj["glow"], f, 2.5 + 6 * load(f) + sum(14 * pulse(f, j, 1, 5) for j in J))
M_O = (1.0, 0.55, 0.15, 1)
M_FLAME = emit_mat("FX_JetFlame", (1.0, 0.6, 0.2, 1), 14.0)
for i, j in enumerate(J):
    a, b = P[i] + Vector((0, 0, ZZ)), P[i + 1] + Vector((0, 0, ZZ))
    # thruster flames: cones out of both nozzles while it fires
    for n, noz in enumerate(dj["nozzles"]):
        fl = fxobj(f"DJ_Flame{i}_{n}", cone_mesh(f"DJFlameM{i}{n}", 0.45, 3.2, 14), M_FLAME)
        key_scale(fl, 1, 0); key_scale(fl, j - 2, 0)
        for f in range(j - 1, j + DUR + 4):
            scn.frame_set(f); bpy.context.view_layer.update()
            p = world_of(noz, PS["Tail1"], f)
            back = (world_of(noz + Vector((0, -1, 0)), PS["Tail1"], f) - p).normalized()
            fl.location = p; fl.keyframe_insert("location", frame=f)
            fl.rotation_euler = back.to_track_quat('-Y', 'Z').to_euler(); fl.keyframe_insert("rotation_euler", frame=f)
            s = 1.6 if f < j + DUR else 0.9 * (1 - (f - j - DUR) / 4)
            key_scale(fl, f, (1, s, 1))
        key_scale(fl, j + DUR + 4, 0)
    flash_fx(f"DJ_Go{i}", j, a + Vector((0, 0, -3)), M_O, 5.0, 14, 5)
    # afterimages + the poison trail on the ground
    for k in range(1, 4):
        g = ghost_mesh(f"DJ_Ghost{i}_{k}", j + 2 * k, emit_mat("FX_JetGhost", (1.0, 0.6, 0.25, 1), 2.5, True, fresnel=True))
        key_scale(g, 1, 0); key_scale(g, j + 2 * k - 1, 0); key_scale(g, j + 2 * k, 1.0); key_scale(g, j + 2 * k + 10, 1.0); key_scale(g, j + 2 * k + 11, 0)
        key_color(g, j + 2 * k, (1, 1, 1, 0.6)); key_color(g, j + 2 * k + 10, (1, 1, 1, 0))
    tr = fxobj(f"DJ_Trail{i}", bpy.data.meshes.new(f"DJTrailM{i}"), emit_mat("FX_JetTrail", (0.55, 1.0, 0.25, 1), 2.2))
    import bmesh as _bm
    bm = _bm.new(); _bm.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= 4.0; v.co.y *= 1.0; v.co.z *= 0.08
    bm.to_mesh(tr.data); bm.free()
    d = (P[i + 1] - P[i]); tr.location = P[i] + Vector((0, 0, 0.15)); tr.rotation_euler.z = math.atan2(-d.x, d.y)
    key_scale(tr, 1, 0); key_scale(tr, j - 1, 0)
    for f in range(j, min(F1, j + 150) + 1):
        L = d.length * min(1.0, ((f - j) / DUR) ** 0.7)
        tr.scale = (1.0, L, 1.0); tr.location = P[i] + d.normalized() * L / 2 + Vector((0, 0, 0.15))
        tr.keyframe_insert("scale", frame=f); tr.keyframe_insert("location", frame=f)
        key_color(tr, f, (1, 1, 1, 0.5 + 0.15 * math.sin(f * 0.6)))
    for k in range(6):
        puff(f"DJ_Tox{i}_{k}", j + DUR + 2 + k * 5, P[i].lerp(P[i + 1], (k + 0.5) / 6) + Vector((0, 0, 0.6)), (0.6, 0.9, 0.3), 1.0, 3.5, 30,
             Vector((0, 0, 1.0)), 0.5)
    land = P[i + 1] + Vector((0, 0, 0.2))
    ring_fx(f"DJ_Land{i}", j + DUR, 12, land, 1.0, 10.0, emit_mat("FX_JetRing", M_O, 4.0), 0.15)
scn.frame_set(1)
cam1 = mk_cam("Cam1_Booster", 30)
cam_path(cam1, [(1, (-21, -50, 17), (-30, -43.5, ZZ + 2)), (J[0] - 1, (-22, -51, 16), (-30, -43.5, ZZ + 2))], (1, J[0] - 1))
cam2 = mk_cam("Cam2_Follow", 24)
LAG = {}
_p = root_xy(J[0])
for f in range(F0, F1 + 1):
    _p = _p.lerp(root_xy(f), 0.16); LAG[f] = Vector((_p.x, _p.y, 0))
cam_path(cam2, [(J[0], (-22, -30, 28), (0, 6, 5)), (F1, (-26, -26, 30), (0, 6, 5))], (J[0], F1),
         shake_fn=lambda f: 0.1 * max(pulse(f, j, 1, 3) for j in J), follow=lambda f: LAG[f])
text_tag("DJ_Dist", "65 STUDS", J[0] + 8, P[1] + Vector((0, 4, 16)), cam2, "ffb070", 30, 2.2)
text_tag("DJ_Ch", "3 CHARGES", J[1] + 8, P[2] + Vector((0, 4, 16)), cam2, "ffffff", 30, 2.2)
text_tag("DJ_Trail", "POISON TRAIL", J[2] + 10, P[3] + Vector((0, 4, 16)), cam2, "9cf05a", 34, 2.2)
cuts([(1, cam1), (J[0], cam2)])
SCENE = {"name": "djets"}
