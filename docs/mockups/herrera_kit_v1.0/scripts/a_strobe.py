# Scene: STROBE FRILL - the crest lamps charge round the frill, then one blinding flash in a 60-degree cone
# (20 studs): the raptor in it is dazed (can't attack) for 1 s.
import bpy, math, random
from mathutils import Vector, Matrix
random.seed(41)
F0, F1 = 1, 120
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); sf = KIT["strobe"]
show_only("strobe")
CH0, FLASH, DAZE1 = 8, 34, 58
RY0 = 21.0
rroot.location = (0.0, RY0, RZ0)
# each lamp gets its own material so they can light one after another
mats = []
for k, lamp in enumerate(sf["lamps"]):
    m = sf["led"].copy(); m.name = f"K_StrobeLED_{k}"; lamp.data = lamp.data.copy(); lamp.data.materials[0] = m; mats.append(m)
order = sorted(range(len(mats)), key=lambda k: abs(k - (len(mats) - 1) / 2), reverse=True)
for f in range(F0, F1 + 1):
    for rank, k in enumerate(order):
        on = sstep(CH0 + rank * 2, CH0 + rank * 2 + 3, f)
        mkey(mats[k], f, 1.0 + 6 * on * (1 - sstep(FLASH, FLASH + 2, f)) + 60 * pulse(f, FLASH, 1, 3) + 1.0 * sstep(FLASH + 30, FLASH + 50, f))
    skey("r_glow", f, 0.6 * pulse(f, FLASH, 1, 5)); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
scn["r_glowcol"] = (1.0, 0.95, 0.8)
p_idle(F0, F1, lean=lambda f: 4 * env(f, CH0, FLASH + 4, 4) - 6 * pulse(f, FLASH, 1, 5), neck=lambda f: -10 * env(f, CH0, FLASH + 4, 4),
       head=lambda f: -12 * env(f, CH0, FLASH + 2, 4) + 8 * pulse(f, FLASH, 1, 4))
h_run(F0, F1, crouch=lambda f: 0.2 * env(f, CH0, FLASH + 6, 4))
r_idle(F0, F1, lean=lambda f: 18 * env(f, FLASH + 1, DAZE1, 3), head=lambda f: 20 * env(f, FLASH + 1, DAZE1, 3) + 6 * math.sin(f * 0.7) * env(f, FLASH + 4, DAZE1, 3),
       jaw=lambda f: -12 * env(f, FLASH + 2, DAZE1, 3))
bake(rroot, "location", 1, lambda f: RY0 + 2.0 * (1 - (1 - min(1, max(0, f - FLASH) / 12)) ** 2), F0, F1)
# the flash: a white-gold cone of light from the frill (60 degrees, 20 studs) + a flash ball
C = world_of(sf["centre"], PS["Head"], FLASH) + Vector((0, 0.4, 0.4))
M_CONE = emit_mat("FX_StrobeCone", (1.0, 0.95, 0.8, 1), 6.0, True, True)
L = 20.0; R = L * math.tan(math.radians(30))
cone = fxobj("SF_Cone", cone_mesh("SF_ConeM", R, L, 40), M_CONE)
cone.location = C; cone.rotation_euler = (0, 0, math.pi)
key_scale(cone, 1, 0); key_scale(cone, FLASH - 1, 0); key_scale(cone, FLASH, (0.3, 1.0, 0.3)); key_scale(cone, FLASH + 2, 1.0); key_scale(cone, FLASH + 9, (1.05, 1.0, 1.05)); key_scale(cone, FLASH + 10, 0)
for f in range(FLASH, FLASH + 10): key_color(cone, f, (1, 1, 1, 0.55 * (1 - (f - FLASH) / 10)))
flash_fx("SF_Flash", FLASH, C, (1.0, 0.96, 0.85, 1), 6.0, 30, 7)
point_light("SF_Light", C + Vector((0, 2, 0)), (1.0, 0.95, 0.8), [(FLASH - 1, 0), (FLASH, 60000), (FLASH + 7, 0)], radius=1.5)
# dazed: stars spin over the raptor's head
M_STAR = emit_mat("FX_DazeStar", (1.0, 0.85, 0.3, 1), 8.0)
for k in range(5):
    st = fxobj(f"SF_Star{k}", ico_mesh("StarM", 0.22, 1), M_STAR)
    key_scale(st, 1, 0); key_scale(st, FLASH + 2, 0)
    for f in range(FLASH + 3, DAZE1 + 1):
        a = 2 * math.pi * k / 5 + (f - FLASH) * 0.32
        hp = world_of(Vector((0, 0, 0)), RS["Head"], None) if False else None
        st.location = Vector((math.cos(a) * 1.6, RY0 + 2.0 - 2.5 + math.sin(a) * 1.6, RZ0 + 9.6)); st.keyframe_insert("location", frame=f)
        key_scale(st, f, 1.0)
    key_scale(st, DAZE1 + 1, 0)
cam1 = mk_cam("Cam1_Charge", 34)
cam_path(cam1, [(1, (7, 13, 9.5), (0, 5.3, 7.3)), (FLASH - 1, (5.5, 12, 9.0), (0, 5.3, 7.3))], (1, FLASH - 1))
cam2 = mk_cam("Cam2_Flash", 28)
cam_path(cam2, [(FLASH, (19, 4, 11), (0, 9, 7)), (F1, (20, 7, 11), (0, 10, 7))], (FLASH, F1), shake_fn=lambda f: 0.2 * pulse(f, FLASH, 1, 3))
text_tag("SF_Dazed", "DAZED", FLASH + 3, Vector((0, RY0 - 0.5, RZ0 + 12.5)), cam2, "ffe7b0", DAZE1 - FLASH, 1.3)
cuts([(1, cam1), (FLASH, cam2)])
SCENE = {"name": "strobe"}
