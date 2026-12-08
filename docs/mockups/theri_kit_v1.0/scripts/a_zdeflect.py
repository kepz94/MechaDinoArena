# Scene: DEFLECTOR CLAWS (Mane Rotor, Shield Wall) - the elbow rotors spin up and the mane vanes light: a blue wall unrolls
# across the front (2 s at full power). A spit dart and a cannon shot hit it: BLOCKED, and both bounce back at the
# shooter (star).
import bpy, bmesh, math, random
from mathutils import Vector
random.seed(51)
F0, F1 = 1, 130
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); zd = KIT["zdeflect"]
show_only("zdeflect")
RY0 = 44.0
rroot.location = (4.0, RY0, RZ0); rroot.rotation_euler.z = rad(180 + 5)
UP, DOWN = 10, 66
WR, WH, ANG, NP = 18.0, 18.0, 70.0, 14
C = Vector((0, 0, 0))
SHOTS = [(18, 28, "dart"), (40, 52, "boulder")]
p_idle(F0, F1, lean=lambda f: -4 * env(f, UP - 2, DOWN, 4), neck=lambda f: -6 * env(f, UP, DOWN, 6))
z_walk(F0, F1, crouch=lambda f: 0.2 * env(f, UP - 2, DOWN, 4), arms=lambda f: 35 * env(f, UP - 4, DOWN, 4))
for rot, s, R in zd["rotors"]:
    bake(rot, "rotation_euler", 0, lambda f, s=s: rad(s * (3 * f + 2200 * sstep(UP - 6, DOWN + 10, f) * min(1.0, (f - UP + 6) / 60.0 if f > UP - 6 else 0))), F0, F1)
HITS = [h for _, h, _ in SHOTS]
BACK = [h + 9 for h in HITS]
r_idle(F0, F1, lean=lambda f: sum(-12 * pulse(f, b, 1, 5) for b in BACK), head=lambda f: 10 * pulse(f, SHOTS[0][0] - 2, 2, 4) + sum(12 * pulse(f, b, 1, 5) for b in BACK))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.9 * max(pulse(f, b, 1, 4) for b in BACK)); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
    skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(zd["glow"], f, 2.5 + 6 * env(f, UP - 4, DOWN, 4) + sum(10 * pulse(f, h, 1, 4) for h in HITS))
scn["r_glowcol"] = (1.0, 0.85, 0.3)
M_W = emit_mat("FX_WallPanel", (0.24, 0.6, 1.0, 1), 1.6)
M_WL = emit_mat("FX_WallLine", (0.62, 0.82, 1.0, 1), 5.0)
def box_mesh(name, dx, dy, dz):
    me = bpy.data.meshes.new(name); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= dx; v.co.y *= dy; v.co.z *= dz
    bm.to_mesh(me); bm.free(); return me
step = 2 * ANG / NP
pw = 2 * WR * math.sin(rad(step / 2)) + 0.05
def shown(i, f):
    d = abs(i - (NP - 1) / 2)
    on = sstep(UP + d * 0.7, UP + d * 0.7 + 2, f)
    off = 1 - sstep(DOWN + (NP / 2 - d) * 0.6, DOWN + (NP / 2 - d) * 0.6 + 2, f)
    return on * off
for i in range(NP):
    a = rad(-ANG + step * (i + 0.5))
    pos = C + Vector((math.sin(a) * WR, math.cos(a) * WR, 0))
    for nm, me, z, m, alpha in (("Panel", box_mesh(f"ZDPM{i}", pw, 0.15, WH), WH / 2, M_W, 0.2),
                                ("Rim", box_mesh(f"ZDRM{i}", pw, 0.3, 0.3), WH, M_WL, 0.9),
                                ("Mid", box_mesh(f"ZDMM{i}", pw, 0.2, 0.14), WH / 2, M_WL, 0.5),
                                ("Arc", box_mesh(f"ZDAM{i}", pw, 0.4, 0.06), 0.06, M_WL, 0.9)):
        ob = fxobj(f"ZD_{nm}{i}", me, m); ob.location = pos + Vector((0, 0, z)); ob.rotation_euler.z = -a
        key_scale(ob, 1, 0)
        for f in range(UP - 1, DOWN + 14):
            k = shown(i, f)
            key_scale(ob, f, (1.0, 1.0, max(0.001, k) if nm == "Panel" else 1.0) if k > 0 else 0)
            key_color(ob, f, (1, 1, 1, alpha * k * ((0.85 + 0.15 * math.sin(f * 1.3 + i)) if nm == "Panel" else 1)))
for sgn in (-1, 1):
    a = rad(sgn * ANG)
    post = fxobj(f"ZD_Post{sgn}", box_mesh(f"ZDPostM{sgn}", 0.35, 0.35, WH), M_WL)
    post.location = C + Vector((math.sin(a) * WR, math.cos(a) * WR, WH / 2))
    key_scale(post, 1, 0); key_scale(post, UP + NP * 0.35, 0); key_scale(post, UP + NP * 0.35 + 2, 1); key_scale(post, DOWN, 1); key_scale(post, DOWN + 2, 0)
# shots: from the raptor's head toward the Therizino's chest, stopped where the line meets the wall, then sent back
M_DART = emit_mat("FX_SpitDart", (0.55, 1.0, 0.35, 1), 5.0, False)
M_ROCK = kmat("K_Rock", "8a8478", 0.0, 0.85)
M_BACK = emit_mat("FX_BounceTrail", (1.0, 0.85, 0.3, 1), 5.0)
SRC = Vector((4.0, RY0 - 5.5, RZ0 + 3.5))
TGT = Vector((0, 6, ZZ + 4))
d = (TGT - SRC); dxy = Vector((d.x, d.y))
# where the line from SRC meets the circle of radius WR (XY)
A = dxy.dot(dxy); Bq = 2 * Vector((SRC.x, SRC.y)).dot(dxy); Cq = Vector((SRC.x, SRC.y)).length_squared - WR * WR
t_hit = (-Bq - math.sqrt(Bq * Bq - 4 * A * Cq)) / (2 * A)
WP = SRC + d * t_hit
for n, (f0, h, kind) in enumerate(SHOTS):
    me = ico_mesh(f"ZDShotM{n}", 0.45 if kind == "dart" else 1.1, 1)
    sh = fxobj(f"ZD_Shot{n}", me, M_DART if kind == "dart" else M_ROCK)
    key_scale(sh, 1, 0); key_scale(sh, f0 - 1, 0)
    for f in range(f0, h + 1):
        u = (f - f0) / (h - f0)
        p = SRC.lerp(WP, u) + Vector((0, 0, (3.0 if kind == "boulder" else 0.6) * math.sin(math.pi * u)))
        sh.location = p; sh.keyframe_insert("location", frame=f); key_scale(sh, f, (1, 1.6, 1) if kind == "dart" else 1.0)
        if kind == "boulder": sh.rotation_euler = (rad(20 * f), rad(9 * f), 0); sh.keyframe_insert("rotation_euler", frame=f)
    if kind == "boulder":
        flash_fx(f"ZD_Muzzle{n}", f0, SRC, (1.0, 0.6, 0.2, 1), 2.4, 14, 5)
    for f in range(h + 1, BACK[n] + 1):
        u = (f - h) / (BACK[n] - h)
        p = WP.lerp(SRC, u) + Vector((0, 0, 1.5 * math.sin(math.pi * u)))
        sh.location = p; sh.keyframe_insert("location", frame=f); key_scale(sh, f, 1.0)
        tr = fxobj(f"ZD_Tr{n}_{f}", ico_mesh("ZDTrM", 0.4, 1), M_BACK); tr.location = p
        key_scale(tr, 1, 0); key_scale(tr, f - 1, 0); key_scale(tr, f, 1.2); key_scale(tr, f + 6, 0.2); key_scale(tr, f + 7, 0)
        key_color(tr, f, (1, 1, 1, 0.9)); key_color(tr, f + 6, (1, 1, 1, 0))
    key_scale(sh, BACK[n] + 1, 0)
    rip = fxobj(f"ZD_Ripple{n}", torus_mesh(f"ZDRipM{n}", 1.0, 0.08, 'Y', 40, 6), M_WL)
    rip.location = WP; rip.rotation_euler.z = -math.atan2(WP.x, WP.y)
    key_scale(rip, 1, 0); key_scale(rip, h - 1, 0)
    for k in range(11): key_scale(rip, h + k, 0.5 + 0.45 * k); key_color(rip, h + k, (1, 1, 1, 1 - k / 11))
    key_scale(rip, h + 11, 0)
    flash_fx(f"ZD_Block{n}", h, WP, (0.6, 0.85, 1.0, 1), 3.0, 16, 6)
    for k in range(8):
        spark(f"ZD_Sp{n}_{k}", h, WP, Vector((random.uniform(-6, 6), random.uniform(2, 9), random.uniform(-2, 8))), 10, (0.7, 0.9, 1.0, 1), 12, 0.08)
    flash_fx(f"ZD_BackHit{n}", BACK[n], SRC, (1.0, 0.8, 0.3, 1), 3.0, 16, 6)
cam1 = mk_cam("Cam1_Wall", 26)
cam_path(cam1, [(1, (12, -30, 30), (0, 22, 10)), (SHOTS[0][1] + 10, (14, -26, 28), (1, 24, 10))], (1, SHOTS[0][1] + 10))
cam2 = mk_cam("Cam2_Side", 24)
cam_path(cam2, [(SHOTS[0][1] + 11, (46, 10, 16), (0, 24, 9)), (F1, (48, 18, 18), (0, 26, 9))], (SHOTS[0][1] + 11, F1))
text_tag("ZD_B1", "BLOCKED", HITS[0] + 1, WP + Vector((0, -2, 5)), cam1, "9fd0ff", 26, 1.4)
text_tag("ZD_Bk1", "BOUNCED BACK", BACK[0] + 1, SRC + Vector((0, 0, 7)), cam1, "ffd23c", 30, 1.2)
text_tag("ZD_B2", "BLOCKED", HITS[1] + 1, WP + Vector((0, -2, 5)), cam2, "9fd0ff", 26, 1.4)
text_tag("ZD_Bk2", "BOUNCED BACK", BACK[1] + 1, SRC + Vector((0, 0, 7)), cam2, "ffd23c", 34, 1.2)
text_tag("ZD_T", "2 S WALL", DOWN - 18, Vector((0, WR + 1, WH + 3)), cam2, "ffffff", 30, 1.3)
cuts([(1, cam1), (SHOTS[0][1] + 11, cam2)])
SCENE = {"name": "zdeflect"}
