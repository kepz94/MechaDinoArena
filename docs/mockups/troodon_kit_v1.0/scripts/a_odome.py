# Scene: SHIELD DOME (Dome Puck) - the puck is thrown (up to 30 studs), lands and throws up a blue dome, radius 60 at full
# power, for 6.75 s: every shot or lob that comes in from outside stops on it; the troodon's side walks in and out freely.
# Recharges in 18.5 s.
import bpy, math, random
from mathutils import Vector
random.seed(101)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); od = KIT["odome"]
show_only("odome")
RY0 = 92.0
rroot.location = (6.0, RY0, RZ0); rroot.rotation_euler.z = rad(185)
WIND, THROW, FLY = 6, 15, 11
LAND = THROW + FLY
OPEN = LAND + 5
GROW = 8
SHOT, HIT = OPEN + 34, OPEN + 50
DC = Vector((0.0, 22.0, 0.0))
R = 60.0
p_idle(F0, F1, lean=lambda f: -5 * env(f, WIND, THROW + 3, 3) + 4 * pulse(f, THROW, 1, 6))
d_walk(F0, F1, crouch=lambda f: 0.25 * env(f, WIND, THROW + 3, 3))
r_idle(F0, F1, lean=lambda f: -10 * pulse(f, SHOT, 1, 5), jaw=lambda f: -24 * env(f, SHOT - 6, SHOT + 4, 3))
no_hooks(F0, F1)
for f in range(F0, F1 + 1):
    mkey(od["glow"], f, 3 + 6 * env(f, WIND, THROW, 3))
fly = fly_copy(od["puck"], "OD_Fly", THROW)
PK = world_of(od["c"], PS["Tail1"], THROW)
for f in range(F0, F1 + 1):
    t = min(1.0, max(0.0, (f - THROW) / FLY))
    keyed_world(fly, f, arc_pts(t, PK, DC + Vector((0, 0, 0.3)), 6.0) if f >= THROW else PK)
    fly.rotation_euler.y = rad(-90 * sstep(THROW, LAND, f)); fly.keyframe_insert("rotation_euler", index=1, frame=f)
M_B = (0.35, 0.66, 1.0, 1)
glob("OD_Trail", THROW + 1, LAND, lambda f: arc_pts(min(1.0, (f - THROW) / FLY), PK, DC + Vector((0, 0, 0.3)), 6.0), M_B, 0.18, 7, 4)
flash_fx("OD_Open", OPEN, DC + Vector((0, 0, 1.5)), M_B, 8.0, 16, 8)
dome = fxobj("OD_Dome", ico_mesh("ODDomeM", 1.0, 4), emit_mat("FX_DomeShell", M_B, 1.6, fresnel=True))
dome.location = DC
key_scale(dome, 1, 0); key_scale(dome, OPEN - 1, 0)
for f in range(OPEN, F1 + 1):
    s = R * sstep(OPEN, OPEN + GROW, f) * (1 + 0.004 * math.sin(f * 0.5))
    key_scale(dome, f, max(0.01, s)); key_color(dome, f, (1, 1, 1, 0.55 + 0.35 * pulse(f, HIT, 1, 8)))
grid = fxobj("OD_Rim", torus_mesh("ODRimM", 1.0, 0.004, 'Z', 96, 6), emit_mat("FX_DomeRim", M_B, 6.0)); grid.location = DC + Vector((0, 0, 0.2))
key_scale(grid, 1, 0); key_scale(grid, OPEN - 1, 0)
for f in range(OPEN, F1 + 1):
    key_scale(grid, f, max(0.01, R * sstep(OPEN, OPEN + GROW, f)))
# a raptor outside spits; it stops on the dome
M_SPIT = (0.75, 1.0, 0.35, 1)
A = Vector((6.0, RY0 - 3, RZ0 + 2.5))
HP = DC + (Vector((5.5, RY0 - 3, RZ0 + 1.0)) - DC).normalized() * R
glob("OD_Spit", SHOT, HIT, lambda f: A.lerp(HP, (f - SHOT) / (HIT - SHOT)), M_SPIT, 0.6, 10, 4)
flash_fx("OD_Block", HIT, HP, (0.7, 0.85, 1.0, 1), 6.0, 18, 7)
for k in range(10):
    spark(f"OD_Sp{k}", HIT, HP, Vector((random.uniform(-8, 8), random.uniform(2, 10), random.uniform(-2, 8))), 12, M_B, 12, 0.1)
cam1 = mk_cam("Cam1_Puck", 30)
cam_path(cam1, [(1, (-9, -8, ZZ + 3), (-0.7, -2.8, ZZ + 0.6)), (THROW + 2, (-10, -6, ZZ + 4), (-0.5, 0, ZZ + 1))], (1, THROW + 2))
cam2 = mk_cam("Cam2_Dome", 20)
cam_path(cam2, [(THROW + 3, (96, -52, 48), (0, 24, 12)), (SHOT - 2, (104, -36, 52), (0, 26, 14))], (THROW + 3, SHOT - 2))
cam3 = mk_cam("Cam3_Block", 24)
cam_path(cam3, [(SHOT - 1, (40, RY0 + 30, 18), (4, DC.y + R - 2, 6)), (F1, (44, RY0 + 34, 20), (4, DC.y + R - 2, 6))], (SHOT - 1, F1),
         shake_fn=lambda f: 0.25 * pulse(f, HIT, 1, 4))
text_tag("OD_Size", "RADIUS 60, 6.75 S", OPEN + 8, DC + Vector((0, 0, R - 6)), cam2, "5aa8ff", SHOT - OPEN - 10, 7.0)
text_tag("OD_Blk", "BLOCKED", HIT + 2, HP + Vector((0, 3, 6)), cam3, "ffffff", 40, 1.8)
text_tag("OD_In", "YOUR SIDE WALKS THROUGH", HIT + 30, HP + Vector((0, 3, 10)), cam3, "5aa8ff", F1 - HIT - 30, 1.5)
cuts([(1, cam1), (THROW + 3, cam2), (SHOT - 1, cam3)])
SCENE = {"name": "odome"}
