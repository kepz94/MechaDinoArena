# Micro Missiles mockup v0.3 - step 5: render speed. FX objects only exist while alive; no shadows from smoke / fire / glow
import bpy
scn = bpy.context.scene
F0, F1 = scn.frame_start, scn.frame_end
fx = bpy.data.collections["FX"]
n_hidden = 0
for ob in fx.objects:
    if ob.type in ('MESH', 'FONT', 'EMPTY'):
        if ob.type == 'MESH':
            ob.visible_shadow = False
        ad = ob.animation_data
        fc = None
        if ad and ad.action:
            for c in ad.action.fcurves if hasattr(ad.action, "fcurves") else []:
                if c.data_path == "scale" and c.array_index == 0:
                    fc = c; break
        if fc is None:
            # layered actions (Blender 4.4+ / 5.x)
            try:
                for layer in ad.action.layers:
                    for strip in layer.strips:
                        for bag in strip.channelbags:
                            for c in bag.fcurves:
                                if c.data_path == "scale" and c.array_index == 0:
                                    fc = c
            except Exception:
                pass
        if fc is None:
            continue
        # also follow the parent's scale (flames ride on missiles; text on its empty)
        prev = None
        for f in range(F0, F1 + 1):
            vis = fc.evaluate(f) > 0.001
            if vis != prev:
                ob.hide_render = not vis
                ob.keyframe_insert("hide_render", frame=f)
                prev = vis
                n_hidden += 1
# children of animated empties inherit visibility from their parent's scale
for ob in fx.objects:
    if ob.parent and ob.parent.name.startswith(("Missile", "Dmg")) and ob.type in ('MESH', 'FONT'):
        ob.visible_shadow = False
for ob in bpy.data.collections["RAPTOR"].objects:
    if ob.name.startswith("Missile") and ob.type == 'MESH':
        ob.visible_shadow = True
try:
    scn.eevee.motion_blur_steps = 1
except Exception:
    pass
scn.eevee.taa_render_samples = 32
S5 = {"vis_keys": n_hidden}
