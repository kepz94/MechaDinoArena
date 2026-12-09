# Scene: MENDER DRONE (Shoulder Dock) - the drone lifts off the back, flies to the most hurt squadmate within 40 studs and
# heals 4 per second for 5.4 s (full power), then hops to the next hurt one (star) and comes home. Recharges in 14.8 s.
import bpy, math, random
from mathutils import Vector
random.seed(31)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); om = KIT["omender"]
show_only("omender")
RY0 = 22.0
rroot.location = (7.0, RY0, RZ0); rroot.rotation_euler.z = rad(200)
LIFT, ARRIVE, LEAVE, HOME = 12, 34, 122, 144
p_idle(F0, F1, lean=lambda f: -3 * env(f, 4, LIFT + 6, 4), head=lambda f: 4 * env(f, LIFT, ARRIVE, 4))
d_walk(F0, F1)
r_idle(F0, F1, lean=lambda f: 8 * env(f, 1, ARRIVE, 6) - 8 * env(f, ARRIVE + 30, F1, 10), head=lambda f: -6 * env(f, 1, ARRIVE + 20, 6))
no_hooks(F0, F1)
for f in range(F0, F1 + 1):
    mkey(om["glow"], f, 2.5 + 5 * env(f, LIFT - 4, LIFT + 6, 3) + 3 * env(f, ARRIVE, LEAVE, 4) * (0.6 + 0.4 * math.sin(f * 0.7)))
fly = fly_copy(om["drone"], "OM_Fly", LIFT, HOME + 1)
spin_child(fly, "OM_Rotor", 2, 40, F0, F1)
DOCK = {f: world_of(om["d0"], PS["Torso"], f) for f in range(F0, F1 + 1)}
OVER = Vector((7.0, RY0, RZ0 + 5.2))
def path(f):
    if f < LIFT: return DOCK[f]
    if f < ARRIVE:
        t = sstep(LIFT, ARRIVE, f); lift = DOCK[f] + Vector((0, 0, 2.5 * sstep(LIFT, LIFT + 8, f)))
        return lift.lerp(OVER, t) + Vector((0, 0, 3.0 * math.sin(math.pi * t)))
    if f < LEAVE: return OVER + Vector((math.sin(f * 0.15) * 0.6, math.cos(f * 0.11) * 0.5, 0.25 * math.sin(f * 0.3)))
    t = sstep(LEAVE, HOME, f)
    return OVER.lerp(DOCK[f], t) + Vector((0, 0, 3.0 * math.sin(math.pi * t)))
for f in range(F0, F1 + 1):
    keyed_world(fly, f, path(f))
M_G = (0.43, 1.0, 0.66, 1)
flash_fx("OM_Launch", LIFT, DOCK[LIFT] + Vector((0, 0, 0.3)), M_G, 2.0, 14, 5)
ring_fx("OM_LaunchRing", LIFT, 10, DOCK[LIFT], 0.4, 2.6, emit_mat("FX_MendRing", M_G, 5.0), 0.06)
# the heal beam: drone lens -> the squadmate's back, a soft cone of mint light
M_BEAM = emit_mat("FX_MendBeam", M_G, 7.0)
beam = keyed_curve("OM_Beam", lambda f: [path(f) + Vector((0, 0, -0.4)), (path(f) + OVER) / 2 + Vector((0, 0, -3.0)), Vector((7.0, RY0, RZ0 + 1.2))], ARRIVE, LEAVE, 0.09, M_BEAM)
key_hide(beam, 1, True); key_hide(beam, ARRIVE - 1, True); key_hide(beam, ARRIVE, False); key_hide(beam, LEAVE, True)
for k in range(6):
    ring_fx(f"OM_HealRing{k}", ARRIVE + 4 + k * 14, 16, Vector((7.0, RY0, RZ0 - 5.5)), 1.0, 5.0, emit_mat("FX_MendHeal", M_G, 4.0), 0.07)
for k in range(14):
    spark(f"OM_Sp{k}", ARRIVE + 4 + k * 6, Vector((7.0 + random.uniform(-1.5, 1.5), RY0 + random.uniform(-1.5, 1.5), RZ0 - 2)),
          Vector((0, 0, random.uniform(4, 7))), 18, M_G, 10, 0.07, g=0.0)
cam1 = mk_cam("Cam1_Dock", 30)
cam_path(cam1, [(1, (8, -9, ZZ + 6), (0, 0.6, ZZ + 1.6)), (ARRIVE - 4, (10, -6, ZZ + 9), (3, 8, ZZ + 4))], (1, ARRIVE - 4))
cam2 = mk_cam("Cam2_Heal", 28)
cam_path(cam2, [(ARRIVE - 3, (26, RY0 - 18, 16), (6, RY0 - 1, 10)), (F1, (28, RY0 - 8, 17), (5, RY0 - 2, 10))], (ARRIVE - 3, F1))
text_tag("OM_Mate", "SQUADMATE", ARRIVE - 2, Vector((2.0, RY0 - 4, RZ0 - 1.5)), cam2, "ffffff", 40, 1.2)
for k in range(5):
    number(f"OM_Num{k}", "+4", ARRIVE + 8 + k * 18, Vector((12.5, RY0 - 3, RZ0 + 1.5)), cam2, "6dffa8", 2.0, 26, 2.2)
text_tag("OM_Rate", "4 PER SECOND, 5.4 S", ARRIVE + 30, Vector((4.0, RY0 + 2, RZ0 + 10.5)), cam2, "6dffa8", 56, 1.2)
text_tag("OM_Hop", "HOPS TO THE NEXT HURT ONE", LEAVE - 6, Vector((4.0, RY0 + 2, RZ0 + 10.5)), cam2, "ffffff", 30, 1.1)
cuts([(1, cam1), (ARRIVE - 3, cam2)])
SCENE = {"name": "omender"}
