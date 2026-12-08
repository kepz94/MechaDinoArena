# Scene: VENOM OVERDRIVE (Venom Reactor) - the chest reactor charges, the back fins flare and the Dilo roars; for 8 s
# (full power) its spit darts recharge at once and its venom does double damage: a fast volley of spit at the raptor.
import bpy, math, random
from mathutils import Vector
random.seed(72)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); do = KIT["dover"]
show_only("dover")
RY0 = 28.0
rroot.location = (0.0, RY0, RZ0)
WIND, ON = 6, 23
SPITS = [ON + 12 + 7 * i for i in range(10)]
FLY = 7
HITS = [s + FLY for s in SPITS]
p_idle(F0, F1, lean=lambda f: -6 * env(f, WIND, ON, 4) + 4 * pulse(f, ON, 1, 8), neck=lambda f: -10 * env(f, WIND + 6, ON + 8, 4),
       head=lambda f: 18 * env(f, WIND + 6, ON + 8, 4) + sum(4 * pulse(f, s, 1, 3) for s in SPITS),
       jaw=lambda f: -34 * env(f, WIND + 8, ON + 8, 3) + sum(-16 * pulse(f, s - 1, 1, 3) for s in SPITS))
d_walk(F0, F1, crouch=lambda f: 0.25 * env(f, WIND, ON, 4))
r_idle(F0, F1, lean=lambda f: sum(-5 * pulse(f, h, 1, 4) for h in HITS), head=lambda f: sum(4 * pulse(f, h, 1, 4) for h in HITS))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.7 * max(pulse(f, h, 1, 3) for h in HITS) + 0.45 * env(f, HITS[0], F1, 3) * (0.5 + 0.5 * math.sin(f * 0.9)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_stun", f, 0.0)
    skey("p_flash", f, 0.0)
    mkey(do["glow"], f, 2.5 + 8 * sstep(WIND, ON, f) * (0.7 + 0.3 * math.sin(f * 1.7)) + 14 * pulse(f, ON, 1, 6))
scn["r_glowcol"] = (0.6, 1.0, 0.3)
for k, fin in enumerate(do["fins"]):
    local_rot(fin, 'X', lambda f, k=k: -28 * sstep(WIND + 2 * k, ON, f) + 4 * math.sin(f * 0.8 + k) * sstep(ON, ON + 4, f), F0, F1)
M_V = (0.7, 0.45, 1.0, 1); M_G = (0.62, 1.0, 0.3, 1)
CORE = world_of(do["core"], PS["Torso"], ON)
flash_fx("DO_On", ON, CORE, M_V, 4.5, 18, 8)
for k in range(3):
    ring_fx(f"DO_Ring{k}", ON + k * 4, 16, Vector((0, 1.5, ZZ - 3 + k * 2.5)), 1.5, 7.0, emit_mat("FX_OverRing", M_V, 5.0), 0.14)
# the aura: violet rings climbing the body while it is on
for k in range(9):
    ring_fx(f"DO_Aura{k}", ON + 14 + k * 12, 14, Vector((0, 1.5, ZZ - 6)), 3.2, 3.8, emit_mat("FX_OverAura", M_V, 3.0), 0.06)
# the spit volley (TGT = the raptor's chest)
TGT = Vector((0.0, RY0 - 1.4, RZ0 + 1.4))
for i, s in enumerate(SPITS):
    mo = {f: world_of(Vector((0, 9.2, 4.6)), PS["Head"], f) for f in range(s, s + FLY + 1)}
    aim = TGT + Vector((random.uniform(-0.5, 0.5), 0, random.uniform(-0.4, 0.6)))
    glob(f"DO_Spit{i}", s, s + FLY, lambda f, mo=mo, s=s, aim=aim: arc_pts((f - s) / FLY, mo[s], aim, 0.8), M_G, 0.34, 12, 3)
    flash_fx(f"DO_SpHit{i}", s + FLY, aim, M_G, 2.2, 12, 5)
cam1 = mk_cam("Cam1_Reactor", 30)
cam_path(cam1, [(1, (12, 16, 9.5), (0, 4.3, ZZ + 1.2)), (ON + 4, (14, 18, 12), (0, 3.5, ZZ + 3.0))], (1, ON + 4),
         shake_fn=lambda f: 0.15 * pulse(f, ON, 1, 5))
cam2 = mk_cam("Cam2_Volley", 26)
cam_path(cam2, [(ON + 5, (30, 4, 16), (0, 15, 10.5)), (F1, (32, 10, 17), (0, 18, 10.5))], (ON + 5, F1))
text_tag("DO_Over", "OVERDRIVE 8 S", ON + 6, Vector((0, 3, ZZ + 9.0)), cam2, "c9a6ff", 32, 1.4)
text_tag("DO_Fast", "DARTS RECHARGE AT ONCE", ON + 40, Vector((0, 6, ZZ + 9)), cam2, "ffffff", 56, 1.1)
text_tag("DO_X2", "VENOM X2", HITS[3], Vector((0, RY0 + 1, RZ0 + 7.5)), cam2, "9cf05a", 64, 1.3)
cuts([(1, cam1), (ON + 5, cam2)])
SCENE = {"name": "dover"}
