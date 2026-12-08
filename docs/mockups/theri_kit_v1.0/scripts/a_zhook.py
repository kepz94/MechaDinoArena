# Scene: REAPER'S HOOK (Reaper Winch) - the chest launcher fires its grapple claw on a chain at the raptor 46 studs ahead
# (reach 160 studs at full power), it clamps, the drum reels the Therizino in, two claw slashes: 10 damage, STUNNED 1 s and
# cut 1 starts on it (star). The claw reels back into the muzzle.
import bpy, math, random
from mathutils import Vector
random.seed(11)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); zh = KIT["zhook"]
show_only("zhook")
RY0 = 46.0
rroot.location = (0.0, RY0, RZ0)
BRACE, FIRE, CLAMP, REEL0, REEL1, SL1, SL2, BACK0, BACK1 = 6, 14, 21, 24, 42, 45, 51, 66, 76
GAP = 24.0
def root_y(f): return (RY0 - GAP) * sstep(REEL0, REEL1, f)
bake(proot, "location", 1, root_y, F0, F1)
lean = lambda f: 10 * env(f, REEL0 - 2, REEL1 + 4, 6) - 4 * env(f, BRACE, FIRE + 2, 3)
p_idle(F0, F1, lean=lean, neck=lambda f: -8 * env(f, REEL0, SL2 + 6, 6), head=lambda f: 6 * env(f, FIRE, SL2, 6))
def arms(f):
    return 18 * env(f, REEL0, SL1 - 1, 6) + 40 * pulse(f, SL1 - 3, 3, 5) + 40 * pulse(f, SL2 - 3, 3, 5)
z_walk(F0, F1, run=lambda f: 0.0, crouch=lambda f: 0.25 * env(f, BRACE, FIRE + 2, 3) + 0.15 * env(f, REEL0, REEL1, 4), arms=arms)
# the slashing arm drops hard (L at SL1, R at SL2)
for s, t in (("L", SL1), ("R", SL2)):
    bake(PS["Fore" + s], "rotation_euler", 0, lambda f, t=t: rad(-30 * pulse(f, t - 3, 2, 3) + 25 * pulse(f, t, 1, 6)), F0, F1)
HIT = [SL1 + 1, SL2 + 1]
r_idle(F0, F1, lean=lambda f: sum(-12 * pulse(f, h, 1, 5) for h in HIT) - 6 * pulse(f, CLAMP, 1, 4),
       head=lambda f: sum(14 * pulse(f, h, 1, 5) for h in HIT))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.9 * max(pulse(f, h, 1, 4) for h in HIT) + 0.4 * env(f, SL2 + 2, SL2 + 26, 2) * (0.5 + 0.5 * math.sin(f)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(zh["glow"], f, 2.5 + 8 * pulse(f, FIRE, 1, 4) + 4 * env(f, REEL0, REEL1, 3) * (0.6 + 0.4 * math.sin(f * 1.4)))
scn["r_glowcol"] = (1.0, 0.2, 0.15)
# the flying claw: a copy of the head; the real one hides while it is out
scn.frame_set(1); bpy.context.view_layer.update()
fly = dup_tree(zh["head"], "ZH_Fly")
hide_tree(zh["head"], FIRE, BACK1 + 1)
show_tree(fly, FIRE, BACK1 + 1)
TGT = Vector((0.0, RY0 - 2.2, RZ0 + 1.6))
MZ = {f: world_of(zh["muzzle"], PS["Torso"], f) for f in range(F0, F1 + 1)}
HP = {}
for f in range(F0, F1 + 1):
    if f < FIRE: p = MZ[f]
    elif f < CLAMP: p = MZ[FIRE].lerp(TGT, sstep(FIRE, CLAMP, f) ** 0.8)
    elif f < BACK0: p = TGT + Vector((0, 0, -1.2 * pulse(f, HIT[0], 1, 5) - 1.2 * pulse(f, HIT[1], 1, 5)))
    else: p = TGT.lerp(MZ[f], sstep(BACK0, BACK1, f))
    HP[f] = p
    keyed_world(fly, f, p)
# chain: muzzle -> claw, a little sag while it is long
M_CHAIN = kmat("K_ChainSteel", "c9d2dc", 0.9, 0.25)
def chain_pts(f):
    a, b = MZ[f], HP[f]
    mid = a.lerp(b, 0.5) + Vector((0, 0, -0.06 * (b - a).length * (1 - env(f, CLAMP, REEL1, 4))))
    return [a, mid, b]
ch = keyed_curve("ZH_Chain", chain_pts, F0, F1, 0.09, M_CHAIN, 3)
for o in [ch]:
    key_hide(o, 1, True); key_hide(o, FIRE - 1, True); key_hide(o, FIRE, False); key_hide(o, BACK1, True)
flash_fx("ZH_MuzzleFlash", FIRE, MZ[FIRE], (1.0, 0.3, 0.2, 1), 2.2, 14, 5)
for k in range(4):
    puff(f"ZH_Smoke{k}", FIRE + k, MZ[FIRE], (0.6, 0.58, 0.56), 0.4, 2.0, 18, Vector((random.uniform(-1, 1), 1.0, 1.2)), 0.6)
flash_fx("ZH_Clamp", CLAMP, TGT, (1.0, 0.3, 0.2, 1), 2.6, 16, 6)
for k in range(8):
    spark(f"ZH_ClampSpark{k}", CLAMP, TGT, Vector((random.uniform(-6, 6), random.uniform(-8, -2), random.uniform(2, 8))), 10, (1.0, 0.5, 0.3, 1), 10, 0.08)
speed_lines("ZH_Speed", REEL0, REEL1, lambda f: Vector((0, root_y(f), 10.0)), 3, (6, 12), (4, 22))
# the two slashes: white claw arcs across the raptor
M_SLASH = emit_mat("FX_Slash", (1.0, 0.95, 0.92, 1), 6.0)
for i, (h, tilt) in enumerate(((HIT[0], 35), (HIT[1], -35))):
    arc = fxobj(f"ZH_Arc{i}", torus_mesh(f"ZHArcM{i}", 4.2, 0.12, 'Y', 40, 6), M_SLASH)
    arc.location = TGT + Vector((0, -1.5, 0.5)); arc.rotation_euler = (0, rad(tilt), 0)
    key_scale(arc, 1, 0); key_scale(arc, h - 2, 0)
    for k, sc in enumerate((0.6, 1.0, 1.1, 1.15)):
        key_scale(arc, h - 1 + k, (sc, sc, 0.25)); key_color(arc, h - 1 + k, (1, 1, 1, 1.0 - 0.25 * k))
    key_scale(arc, h + 4, 0)
    flash_fx(f"ZH_Hit{i}", h, TGT + Vector((0, -1, 0.6)), (1.0, 0.25, 0.2, 1), 3.0, 16, 6)
    for k in range(6):
        spark(f"ZH_HitSpark{i}_{k}", h, TGT, Vector((random.uniform(-7, 7), random.uniform(-3, 6), random.uniform(2, 9))), 10, (1.0, 0.85, 0.7, 1), 10, 0.07)
cam1 = mk_cam("Cam1_Launcher", 30)
cam_path(cam1, [(1, (16, 22, 20), (0, 9, 15.5)), (FIRE + 2, (14, 24, 19), (0, 11, 15.5))], (1, FIRE + 2))
cam2 = mk_cam("Cam2_Reel", 24)
cam_path(cam2, [(FIRE + 3, (44, 8, 16), (0, 22, 10)), (REEL1, (40, 26, 15), (0, 34, 9))], (FIRE + 3, REEL1))
cam3 = mk_cam("Cam3_Slash", 28)
cam_path(cam3, [(REEL1 + 1, (34, RY0 - 2, 15), (0, RY0 - 11, 10)), (F1, (36, RY0 + 6, 16), (0, RY0 - 11, 10))], (REEL1 + 1, F1),
         shake_fn=lambda f: 0.15 * max(pulse(f, h, 1, 3) for h in HIT))
number("ZH_Num", "10", HIT[1] + 1, TGT + Vector((0, 2, 6)), cam3, "ff5a4a", 2.0, 32, 2.4)
text_tag("ZH_Stun", "STUNNED 1 S", HIT[1] + 8, Vector((0, RY0 + 2, RZ0 + 9.5)), cam3, "ffd23c", 60, 1.2)
text_tag("ZH_Cut", "CUT 1 STARTS", HIT[1] + 22, Vector((0, RY0 + 2, RZ0 + 7)), cam3, "ffffff", 56, 1.0)
cuts([(1, cam1), (FIRE + 3, cam2), (REEL1 + 1, cam3)])
SCENE = {"name": "zhook"}
