// ===== np.js (Troodon new parts v0.1: Orbit Pods + Swap Pod) =====
// Kepu 2026-12-11 19:18 picks from docs/mockups/troodon_attack_speed_parts_v0.1.html: "Attack A2 Orbit Pods; Speed S5 Swap
// Pod" (19:2x: "Just these 2"). This page runs on the Troodon animations engine (tools/troodon_parts_anim_mockup app.js +
// vfx.js helpers, not edited): the real Troodon (TroodonModelData geometry, x2) posed through the same springs. New here:
// for each part 3 looks (hardware on the body), 3 body animations and 3 effect packages, mixed freely (27 combos per part).
// Numbers are the pick-sheet proposals (rank I): Orbit Pods 3 pods, 12 studs out, 6 s, a touch = 10 damage + 6-stud
// knockback + 1 s slow; Swap Pod 60 studs, a hit = swap places + 0.5 s daze. Timings proposed here (wind-up 0.32 / 0.34 s,
// pods out in 0.24 s, one turn per 1.6 s, swap pod 120 studs / s, swap 0.1 s after the hit) go into the plan.
// Effects use only what Roblox draws (ParticleEmitters, Beams / Trails, Neon parts, PointLights, BillboardGuis).

// ---------- looks (hardware on the body; positions in model space, x1, front = -Z, +X = the left side) ----------
const NP_LOOKS = {};
const _np_m = new THREE.Matrix4();
function npLook(id) { const L = {id, g: new THREE.Group(), pieces: []}; L.g.visible = false; scene.add(L.g); NP_LOOKS[id] = L; return L; }
const NPMAT = {};
function npMat(color, kind) { const k = color + kind; if (!NPMAT[k]) NPMAT[k] = kind === "N" ? new THREE.MeshBasicMaterial({color}) : new THREE.MeshLambertMaterial({color}); return NPMAT[k]; }
function piece(L, seg, geo, color, kind, pos, rotDeg, scl, tag) {
  const mesh = new THREE.Mesh(geo, npMat(color, kind)); mesh.matrixAutoUpdate = false; mesh.castShadow = kind !== "N"; L.g.add(mesh);
  const r = rotDeg || [0, 0, 0];
  const model = new THREE.Matrix4().compose(V(pos[0], pos[1], pos[2]), new THREE.Quaternion().setFromEuler(new THREE.Euler(rad(r[0]), rad(r[1]), rad(r[2]))), V(...(scl || [1, 1, 1])));
  L.pieces.push({seg, mesh, model, tag, rootInv: dino.roots[seg].clone().invert()});
}
function placeLook(L, hideTags) {
  for (const p of L.pieces) { p.mesh.matrix.copy(dino.TS).multiply(dino.W[p.seg]).multiply(p.rootInv).multiply(p.model); p.mesh.visible = !(p.tag && hideTags && hideTags(p.tag)); }
}
function lookPos(L, tag) { const p = L.pieces.find(q => q.tag === tag); return new THREE.Vector3().setFromMatrixPosition(_np_m.copy(dino.TS).multiply(dino.W[p.seg]).multiply(p.rootInv).multiply(p.model)); }
const METAL = 0x2b2f35, STEEL = 0x8e99a6, LIME = 0x9cf05a, TEAL = 0x5fe8ff, VIOLET = 0xa66bff, HOTV = 0xd9c2ff;
const gTorus = (r, tube) => new THREE.TorusGeometry(r, tube, 8, 40), gCyl = (r, h, n) => new THREE.CylinderGeometry(r, r, h, n || 16), gSph = r => new THREE.SphereGeometry(r, 14, 10), gBox = (x, y, z) => new THREE.BoxGeometry(x, y, z);
// Orbit Pods A: belt rail around the waist, 3 pods docked in cups (left, right, under the chest)
{ const L = npLook("orbitA");
  piece(L, "Torso", gTorus(1, 0.07), STEEL, "M", [0, 0.1, -0.55], [90, 0, 0], [0.66, 1.4, 1]);
  const cups = [[0.7, 0.16, -0.25], [-0.7, 0.16, -0.25], [0, 0.06, -1.95]];
  cups.forEach((c, i) => { piece(L, "Torso", gCyl(0.19, 0.12), METAL, "M", [c[0], c[1] - 0.14, c[2]]); piece(L, "Torso", gSph(0.17), LIME, "N", c, null, null, "pod" + i); });
  for (const z of [-1.3, 0.2]) for (const s of [1, -1]) piece(L, "Torso", gBox(0.06, 0.12, 0.08), STEEL, "M", [0.63 * s, 0.1, z]); }
// Orbit Pods B: a revolver drum standing on the back, pods in its top
{ const L = npLook("orbitB");
  piece(L, "Torso", gBox(0.56, 0.06, 0.62), METAL, "M", [0, 0.8, -0.4]);
  piece(L, "Torso", gCyl(0.33, 0.3, 18), STEEL, "M", [0, 0.97, -0.4]);
  piece(L, "Torso", gCyl(0.12, 0.38, 10), METAL, "M", [0, 1.0, -0.4]);
  piece(L, "Torso", gTorus(0.33, 0.03), LIME, "N", [0, 1.12, -0.4], [90, 0, 0]);
  for (let i = 0; i < 3; i++) { const a = i / 3 * Math.PI * 2 + 0.5; piece(L, "Torso", gSph(0.12), LIME, "N", [Math.cos(a) * 0.2, 1.16, -0.4 + Math.sin(a) * 0.2], null, null, "pod" + i); } }
// Orbit Pods C: a carousel on the tail base, pods on 3 short arms
{ const L = npLook("orbitC");
  piece(L, "Tail1", gCyl(0.34, 0.06, 20), METAL, "M", [0, 0.74, 1.4]);
  piece(L, "Tail1", gCyl(0.09, 0.16, 10), STEEL, "M", [0, 0.82, 1.4]);
  for (let i = 0; i < 3; i++) { const a = i / 3 * Math.PI * 2 + 0.3; piece(L, "Tail1", gBox(0.34, 0.04, 0.05), STEEL, "M", [Math.cos(a) * 0.2, 0.8, 1.4 - Math.sin(a) * 0.2], [0, a * 180 / Math.PI, 0]);
    piece(L, "Tail1", gSph(0.12), LIME, "N", [Math.cos(a) * 0.38, 0.86, 1.4 - Math.sin(a) * 0.38], null, null, "pod" + i); } }
// Swap Pod A: a twin-chamber capsule on the right hip
{ const L = npLook("swapA");
  piece(L, "Torso", gCyl(0.13, 0.62, 14), METAL, "M", [-0.6, 0.05, -0.4], [90, 0, 0]);
  piece(L, "Torso", gSph(0.13), STEEL, "M", [-0.6, 0.05, -0.71]); piece(L, "Torso", gSph(0.13), STEEL, "M", [-0.6, 0.05, -0.09]);
  piece(L, "Torso", gBox(0.05, 0.1, 0.22), TEAL, "N", [-0.72, 0.05, -0.55]); piece(L, "Torso", gBox(0.05, 0.1, 0.22), VIOLET, "N", [-0.72, 0.05, -0.25]);
  piece(L, "Torso", gTorus(0.14, 0.025), STEEL, "M", [-0.6, 0.05, -0.4]);
  piece(L, "Torso", gSph(0.11), HOTV, "N", [-0.6, 0.05, -0.4], null, [1, 1, 1.6], "pod"); }
// Swap Pod B: a launcher tube on the right forearm
{ const L = npLook("swapB");
  piece(L, "ArmR", gCyl(0.12, 0.62, 12), METAL, "M", [-0.58, -1.3, -1.62], [90, 0, 0]);
  piece(L, "ArmR", gTorus(0.12, 0.035), VIOLET, "N", [-0.58, -1.3, -1.93]);
  piece(L, "ArmR", gBox(0.06, 0.14, 0.3), STEEL, "M", [-0.5, -1.3, -1.55]);
  piece(L, "ArmR", gBox(0.04, 0.06, 0.2), TEAL, "N", [-0.62, -1.24, -1.55]);
  piece(L, "ArmR", gSph(0.09), HOTV, "N", [-0.58, -1.3, -1.9], null, null, "pod"); }
// Swap Pod C: a twin-lens beacon on the head crest
{ const L = npLook("swapC");
  piece(L, "Head", gBox(0.32, 0.06, 0.34), METAL, "M", [0, 1.98, -2.78]);
  piece(L, "Head", gBox(0.06, 0.22, 0.06), STEEL, "M", [0, 2.1, -2.62]);
  piece(L, "Head", gSph(0.075), TEAL, "N", [0.1, 2.06, -2.9]); piece(L, "Head", gSph(0.075), VIOLET, "N", [-0.1, 2.06, -2.9]);
  piece(L, "Head", gSph(0.05), HOTV, "N", [0, 2.24, -2.62], null, null, "pod"); }

// ---------- body animations (TrooPose keys; P() plants the feet) ----------
const NA = {};
NA.OT_SET = P({RootJoint: [-6, 0, 0], Neck: [6, 0, 0], Head: [-4, 0, 0], ArmL: [-30, 0, -24], LegL: [12, 0, 0], KneeL: [-26, 0, 0], AnkleL: [10, 0, 0], Tail1: [4, 0, 0]}, null, {up: -0.5});
NA.OT_OUT = P({RootJoint: [4, 0, 0], Neck: [12, 0, 0], Head: [-8, 0, 0], Jaw: [-18, 0, 0], ArmL: [-14, -20, -84], KneeL: [-8, 0, 0], Tail1: [-8, 0, 0], Tail2: [-6, 0, 0]}, null, {up: 0.4});
NA.OF_CROUCH = P({RootJoint: [-12, 0, 0], Neck: [-10, 0, 0], Head: [8, 0, 0], ArmL: [-40, 0, 10], LegL: [20, 0, 0], KneeL: [-44, 0, 0], AnkleL: [18, 0, 0], Tail1: [10, 0, 0], Tail2: [6, 0, 0]}, null, {up: -0.7});
NA.OF_FLARE = P({RootJoint: [16, 0, 0], Neck: [30, 0, 0], Head: [-18, 0, 0], Jaw: [-34, 0, 0], ArmL: [-30, -30, -120], LegL: [-6, 0, 0], KneeL: [-6, 0, 0], AnkleL: [-4, 0, 0], Tail1: [-18, 0, 0], Tail2: [-12, 0, 0], Tail3: [-8, 0, 0]}, null, {up: 1.0, fwd: -0.5});
NA.OF_HOLD = P({RootJoint: [6, 0, 0], Neck: [14, 0, 0], Head: [-10, 0, 0], Jaw: [-8, 0, 0], ArmL: [-16, -10, -60], KneeL: [-10, 0, 0], Tail1: [-6, 0, 0]});
NA.OS_LIFT = P({RootJoint: [6, 0, -8], Neck: [10, 0, 0], Head: [-6, 0, 0], ArmL: [-14, 0, -10], KneeL: [-8, 0, 0], Tail1: [6, 0, 0]}, {LegL: [40, 0, 0], KneeL: [-74, 0, 0], AnkleL: [30, 0, 0], KneeR: [-18, 0, 0], AnkleR: [8, 0, 0]}, {side: -0.3, up: 0.2});
NA.OS_STOMP = P({RootJoint: [-10, 0, 0], Neck: [-12, 0, 0], Head: [8, 0, 0], Jaw: [-22, 0, 0], ArmL: [-24, 0, -34], KneeL: [-32, 0, 0], AnkleL: [12, 0, 0], Tail1: [-14, 0, 0], Tail2: [-10, 0, 0], Tail3: [-6, 0, 0]}, {LegL: [-4, 0, 0], LegR: [-12, 0, 0]}, {up: -0.8});
NA.OS_GUARD = P({RootJoint: [2, 0, 0], Neck: [8, 0, 0], Head: [-6, 0, 0], ArmL: [-20, 0, -30], KneeL: [-14, 0, 0], AnkleL: [6, 0, 0], Tail1: [-4, 0, 0]}, null, {up: -0.2});
NA.SW_SET = P({RootJoint: [-4, 0, 0], Neck: [-6, 0, 0], Head: [4, 0, 0], ArmL: [-10, 0, 0], KneeL: [-14, 0, 0], AnkleL: [6, 0, 0]}, {ArmR: [-40, 0, 20]}, {up: -0.3});
NA.SW_POINT = P({RootJoint: [-6, 0, 0], Neck: [-12, 0, 0], Head: [8, 0, 0], Jaw: [-10, 0, 0], ArmL: [-14, 0, 0], KneeL: [-10, 0, 0], Tail1: [-6, 0, 0]}, {ArmR: [84, 0, 8]}, {fwd: 0.6});
NA.SW_RECOIL = P({RootJoint: [4, 0, 0], Neck: [6, 0, 0], Head: [-4, 0, 0], ArmL: [-14, 0, 0], KneeL: [-8, 0, 0]}, {ArmR: [100, 0, 10]}, {fwd: -0.4});
NA.SW_ARRIVE = P({RootJoint: [-10, 0, 0], Neck: [12, 0, 0], Head: [-10, 0, 0], ArmL: [-30, 0, -20], LegL: [26, 0, 0], KneeL: [-52, 0, 0], AnkleL: [22, 0, 0], Tail1: [8, 0, 0], Tail2: [6, 0, 0]}, null, {up: -0.6});
NA.SW_SKID = plus(N.PR_SKID, {});
NA.SW_TALL = P({RootJoint: [8, 0, 0], Neck: [20, 0, 0], Head: [-14, 0, 0], Jaw: [-12, 0, 0], ArmL: [-24, 0, -30], KneeL: [-6, 0, 0], Tail1: [-10, 0, 0], Tail2: [-8, 0, 0]}, null, {up: 0.5});

const OR = {rel: 0.32, dep: 0.56, R: 12, w: 2 * Math.PI / 1.6, n: window.NP_PODS || 3, len: 4.6, a0: -Math.PI / 2};
const SW = {rel: 0.34, speed: 120, delay: 0.1, len: 2.6};
const ANIMS = {
  orbit: {
    A: {name: "A · Twirl", sub: "a spin slings them out", keys: [[0, READY], [0.18, NA.OT_SET, "io"], [0.36, NA.OT_OUT, "out"], [0.9, NA.OT_OUT], [1.5, READY, "io"]], spin: [0.12, 0.42, 360], shake: [[0.32, 0.2]],
      notes: ["Crouches, then spins all the way round in 0.3 s with the arms out; the pods are flung off on the turn.", "Ends facing forward again, jaw open, arms still wide while the pods settle into their circle."], ref: "Spin-to-deploy (Fortnite Shockwave twirl, Sonic spin dash)."},
    B: {name: "B · Flare", sub: "rears up, arms wide", keys: [[0, READY], [0.22, NA.OF_CROUCH, "io"], [0.34, NA.OF_FLARE, "out5"], [0.8, NA.OF_FLARE], [1.1, NA.OF_HOLD, "io"], [1.8, READY, "io"]], shake: [[0.34, 0.3]],
      osc: [osc("RootJoint", 2, 2, 14, 0.05, 0.3, 0.2, 0)],
      notes: ["Crouches with a shiver, then rears up with both arms thrown wide and the jaw open; the pods burst out of the hardware.", "Holds the threat pose a beat, arms half out, before settling."], ref: "Threat displays (frilled lizard), Lucio's Sound Barrier pose (Overwatch)."},
    C: {name: "C · Stomp", sub: "lift a foot, stamp", keys: [[0, READY], [0.2, NA.OS_LIFT, "io"], [0.32, NA.OS_STOMP, "in2"], [0.7, NA.OS_STOMP], [1.0, NA.OS_GUARD, "io"], [1.7, READY, "io"]], shake: [[0.32, 0.45]],
      notes: ["Lifts the left foot high, then stamps down at 0.32 s; the pods pop up off the hardware on the stamp and spread out.", "Settles into a low guard while they circle."], ref: "Ground stamps (Pokémon Stomp, Teno Fault Line wind-up)."},
  },
  swap: {
    A: {name: "A · Point shot", sub: "aim the arm, fire", keys: [[0, READY], [0.2, NA.SW_SET, "io"], [0.32, NA.SW_POINT, "out5"], [0.42, NA.SW_RECOIL, "out"], [0.7, NA.SW_POINT, "io"], [0.81, NA.SW_POINT], [0.9, NA.SW_ARRIVE, "out5"], [1.5, READY, "io"]],
      notes: ["Raises the right arm and points it straight at the target; the pod fires with a small recoil.", "Arrives at the target's spot low and braced (0.81 s), then stands."], ref: "Point-and-shoot gadgets (Overwatch Sombra translocator throw)."},
    B: {name: "B · Overhand", sub: "the pod throw", keys: THROW_W.slice(0, 5).concat([[0.81, K.TA_FOLLOW], [0.9, NA.SW_SKID, "out5"], [1.3, NA.SW_SKID], [1.8, READY, "io"]]),
      notes: ["Today's two-arm pod throw (the Glow Pod Toss timing).", "Lands at the target's spot in a skid with the tail out, as the Portal Rift exit."], ref: "The Troodon's own Glow Pod Toss, so it reads as \"one of its pods\"."},
    C: {name: "C · Head flick", sub: "a crest shot", keys: [[0, READY], [0.22, N.SLEEP_COIL || K.SLEEP_COIL, "io"], [0.34, K.SLEEP_SNAP, "in2"], [0.62, READY, "io"], [0.81, READY], [0.88, NA.SW_TALL, "out5"], [1.6, READY, "io"]],
      osc: [osc("Head", 1, 4, 9, 0.6, 0.8, 0.05, 0.05)],
      notes: ["Coils the neck and snaps the head forward (the Sleep Dart flick); the pod leaves from the head.", "Pops up tall at the new spot and looks around (0.88 s)."], ref: "The Troodon's Sleep Dart flick."},
  },
};

// ---------- the orbit scene: enemies walk in, pods sweep through them (simulated once, deterministic) ----------
const podAng = (k, t) => OR.a0 + OR.w * (t - OR.dep) + k * 2 * Math.PI / OR.n;
const ORB_EN = [{d: EN[0], s: V(0, 0, -40), t0: 0.45, v: 24}, {d: EN[1], s: V(-38, 0, -10), t0: 1.4, v: 24}];
const ORB = (() => {
  const dt = 1 / 240, N = Math.ceil(OR.len / dt) + 4, tracks = ORB_EN.map(() => []), pops = [], dead = [];
  const st = ORB_EN.map(e => ({p: e.s.clone(), kT: -9, kFrom: null, kDir: null, slow: -9}));
  for (let i = 0; i < N; i++) {
    const t = i * dt;
    ORB_EN.forEach((e, j) => {
      const s = st[j];
      if (t - s.kT < 0.3) s.p.copy(s.kFrom).addScaledVector(s.kDir, 6 * easeOut((t - s.kT) / 0.3));
      else if (t >= e.t0) { const to = s.p.clone().setY(0).negate(), dist = to.length(), stop = OR.R + 1.5, v = e.v * (t < s.slow ? 0.5 : 1); if (dist > stop) s.p.addScaledVector(to.normalize(), Math.min(v * dt, dist - stop)); }
      if (t >= OR.dep && t - s.kT >= 0.3) {
        const ang = Math.atan2(s.p.z, s.p.x), dist = Math.hypot(s.p.x, s.p.z);
        if (dist <= OR.R + 3.6) for (let k = 0; k < OR.n; k++) { if (dead[k]) continue; const a = podAng(k, t), d = Math.atan2(Math.sin(a - ang), Math.cos(a - ang));
          if (Math.abs(d) < 0.14) { dead[k] = t; pops.push({k, t, j, at: V(Math.cos(a) * OR.R, 0, Math.sin(a) * OR.R)}); s.kT = t; s.kFrom = s.p.clone(); s.kDir = s.p.clone().setY(0).normalize(); s.slow = t + 0.3 + 1; break; } }
      }
      tracks[j].push(s.p.clone());
    });
  }
  return {dt, tracks, pops, dead};
})();
const enPos = (j, t) => ORB.tracks[j][Math.max(0, Math.min(ORB.tracks[j].length - 1, Math.round(t / ORB.dt)))];
const podDead = (k, t) => ORB.dead[k] !== undefined && t >= ORB.dead[k];
const POD_Y = () => rootNow().y + 0.6;
function podWorld(L, k, t) {
  const c = rootNow(); const y = POD_Y() + 0.5 * Math.sin(t * 5 + k * 2);
  const orbit = V(c.x + Math.cos(podAng(k, Math.max(t, OR.dep))) * OR.R, y, c.z + Math.sin(podAng(k, Math.max(t, OR.dep))) * OR.R);
  if (t >= OR.dep) return orbit;
  const from = lookPos(L, "pod" + k), u = easeOut((t - OR.rel) / (OR.dep - OR.rel));
  const p = from.clone().lerp(orbit, u); p.y += 3 * Math.sin(Math.PI * u); return p;
}

// ---------- the swap scene ----------
const SWT = (() => { const tHit = SW.rel + 42 / SW.speed; return {tHit, tS: tHit + SW.delay}; })();
const SW_FROM = V(0, 0, 0), SW_TO = EN[0].home.clone();
let SW_PODFROM = null;

// ---------- effects packages ----------
const FXP = {
  orbit: {A: {name: "A · Comets", sub: "lime comets, long trails"}, B: {name: "B · Buzz saws", sub: "spinning blades, sparks"}, C: {name: "C · Spore bulbs", sub: "pulsing glow, spore clouds"}},
  swap: {A: {name: "A · Twin flash", sub: "a tether, then a flash"}, B: {name: "B · Warp streak", sub: "they fly past each other"}, C: {name: "C · Feather swap", sub: "feather cocoons burst"}},
};
const FXN = {
  orbit: {
    A: ["The pods leave the hardware with a flash and a lime ring, then fly out in a spiral to 12 studs.", "Each pod is a bright lime comet with a long trail; a faint lime ring on the ground shows the reach.", "Pop: a white-lime flash, a shock ring and a spray of sparks; the target flashes white, POP and -10 over it, the SLOW badge for 1 s, knocked 6 studs back."],
    B: ["The pods unfold into spinning saw discs with an orange edge as they fly out.", "Sparks stream off each blade as it circles; a faint scorch ring on the ground.", "Pop: a burst of orange sparks and grey metal shards; the target flashes white, POP and -10, SLOW for 1 s, knocked 6 studs back."],
    C: ["The pods are glowing bulbs that pulse as they circle, trailing drifting spores (the Troodon's glow-pod look).", "A soft lime haze hangs on the ring.", "Pop: a puff of spore cloud and a lime splash on the ground; the target flashes white, POP and -10, SLOW for 1 s, knocked 6 studs back."],
  },
  swap: {
    A: ["The pod flies as a violet-teal capsule with a trail.", "On the hit a violet tether snaps between you and the target for 0.1 s, then both of you vanish in a flash and reappear swapped with a ring burst at each spot.", "The target flashes white with DAZED and stars for 0.5 s."],
    B: ["The pod flies with a spiralling twin trail (teal and violet).", "On the hit you and the target turn into two streaks of light that fly past each other in 0.18 s along curved paths, with a sonic ring where each lands.", "The target flashes white with DAZED and stars for 0.5 s."],
    C: ["The pod trails violet feathers.", "On the hit feathers wrap round you and the target for 0.1 s like cocoons, then burst outward with you swapped.", "The target flashes white with DAZED and stars for 0.5 s."],
  },
};
const DRAW2 = {};
DRAW2.orbit = (t, L, f) => {
  const c = rootNow();
  if (t >= OR.rel && t < OR.rel + 0.35) { const u = (t - OR.rel) / 0.35; for (let k = 0; k < OR.n; k++) flash(f === "B" ? 0xffb060 : LIME, lookPos(L, "pod" + k), 5 * (1 - u), 1); ringA(f === "B" ? 0xff9b3a : LIME, V(c.x, 0.3, c.z), 2 + 12 * easeOut(u), 0.7 * (1 - u)); }
  if (t >= OR.dep) { const fade = Math.min(1, (t - OR.dep) / 0.3); if (f === "A") ringA(LIME, V(c.x, 0.25, c.z), OR.R, 0.22 * fade); if (f === "B") discA(0x3a2010, V(c.x, 0.13, c.z), OR.R + 1.2, 0.12 * fade); if (f === "C") { ringA(LIME, V(c.x, 0.25, c.z), OR.R, 0.12 * fade); discA(LIME, V(c.x, 0.14, c.z), OR.R + 1.5, 0.05 * fade); } }
  for (let k = 0; k < OR.n; k++) {
    if (t < OR.rel || podDead(k, t)) continue;
    const p = podWorld(L, k, t);
    if (f === "A") { const s = solid("npod", G_BALL, LIME, 1); s.position.copy(p); s.scale.setScalar(0.85); flash(LIME, p, 4, 0.9);
      if (t >= OR.dep) for (let i = 1; i <= 12; i++) { const tt2 = t - i * 0.025; if (tt2 < OR.dep) break; const a = podAng(k, tt2); sp("glow", true, LIME, 3.2 * (1 - i / 13), 0.8 * (1 - i / 13), V(c.x + Math.cos(a) * OR.R, p.y, c.z + Math.sin(a) * OR.R)); } }
    if (f === "B") { const tilt = 0.45; const d = solid("nsaw", G_DISC, 0x59616c, 1); d.position.copy(p); d.rotation.set(-Math.PI / 2 + tilt, 0, t * 30); d.scale.setScalar(2.0);
      const hub = solid("nhub", G_BALL, 0xff9b3a, 1); hub.position.copy(p); hub.scale.set(0.45, 0.45, 0.45); flash(0xff9b3a, p, 4.5, 0.9);
      for (let s = 0; s < 8; s++) { const a = t * 30 + s * Math.PI / 4; const dir = V(Math.cos(a), Math.sin(a) * Math.sin(tilt), Math.sin(a) * Math.cos(tilt)); const tooth = solid("ntooth", G_SPINE, 0xc9d2dc, 1); tooth.position.copy(p).addScaledVector(dir, 2.25); tooth.quaternion.setFromUnitVectors(V(0, 1, 0), dir); tooth.scale.set(1.4, 0.45, 1.4); }
      sp("glow", true, 0xffb060, 2.4, 0.5, p);
      emit(t, {o: () => podWorld(L, k, Math.max(t - 0.02, OR.rel)), t0: OR.dep, t1: ORB.dead[k] || 99, rate: 40, life: [0.2, 0.4], spd: [3, 7], g: 20, s0: 0.5, s1: 0.1, c0: 0xffd08a, c1: 0xff6a20, tex: "spark", seed: 300 + k, floor: 0.2}); }
    if (f === "C") { const pul = 1 + 0.18 * Math.sin(t * 9 + k); const s = solid("nbulb", G_BALL, 0x7be0a0, 0.9); s.position.copy(p); s.scale.setScalar(0.85 * pul); flash(LIME, p, 5 * pul, 0.7); flash(TEAL, p, 3, 0.5);
      emit(t, {o: () => podWorld(L, k, Math.max(t - 0.05, OR.rel)), t0: OR.rel, t1: ORB.dead[k] || 99, rate: 22, life: [0.8, 1.4], spd: [0.3, 1.2], acc: V(0, 2.5, 0), s0: 0.8, s1: 0.2, c0: LIME, c1: TEAL, seed: 400 + k}); }
  }
  for (const pp of ORB.pops) {
    const u = t - pp.t; if (u < 0 || u > 1.2) continue;
    const at = enPos(pp.j, pp.t).clone().setY(POD_Y());
    if (u < 0.3) { flash(f === "B" ? 0xffd08a : 0xeaffd0, at, 12 * (1 - u / 0.3), 1); ringA(f === "B" ? 0xff9b3a : LIME, at, 2 + 9 * easeOut(u / 0.3), 0.9 * (1 - u / 0.3), V(0, 0, 1).applyAxisAngle(V(0, 1, 0), Math.atan2(at.x, at.z))); lightPulse(f === "B" ? 0xff9b3a : LIME, at, 14 * (1 - u / 0.3), 1); }
    if (f === "A") emit(t, {tb: pp.t, n: 26, o: at, spd: [8, 16], drag: 2, life: [0.3, 0.6], s0: 0.9, s1: 0.1, c0: 0xffffff, c1: LIME, tex: "spark", seed: 500 + pp.k});
    if (f === "B") { emit(t, {tb: pp.t, n: 30, o: at, spd: [10, 20], g: 30, drag: 1, life: [0.3, 0.7], s0: 0.7, s1: 0.15, c0: 0xffe2a0, c1: 0xff6a20, tex: "spark", seed: 520 + pp.k, floor: 0.2}); emit(t, {tb: pp.t, n: 10, o: at, spd: [6, 12], g: 40, life: [0.6, 0.9], s0: 0.6, c0: 0x8e99a6, add: false, tex: "spark", seed: 540 + pp.k, floor: 0.2}); }
    if (f === "C") { emit(t, {tb: pp.t, n: 16, o: at, spd: [3, 7], drag: 2.5, life: [0.7, 1.1], s0: 2.2, s1: 4.5, c0: 0xc8ff9a, c1: 0x5fd08a, add: false, op: 0.55, tex: "smoke", seed: 560 + pp.k}); if (u < 0.6) discA(LIME, at.clone().setY(0.15), 3 + 5 * easeOut(u / 0.6), 0.35 * (1 - u / 0.6)); }
  }
};
DRAW2.swap = (t, L, f) => {
  const {tHit, tS} = SWT, tgt0 = SW_TO.clone().setY(9);
  if (t >= SW.rel - 0.05 && t < SW.rel) SW_PODFROM = lookPos(L, "pod");
  if (!SW_PODFROM || t < SW.rel) SW_PODFROM = lookPos(L, "pod");
  if (t >= SW.rel && t < tHit) {
    const u = (t - SW.rel) / (tHit - SW.rel), p = arcP(SW_PODFROM, tgt0, u, f === "B" ? 0.5 : 2);
    const s = solid("swpod", G_BALL, HOTV, 1); s.position.copy(p); s.scale.set(0.45, 0.45, 0.7); flash(VIOLET, p, 3, 1);
    if (f === "A") for (let i = 1; i <= 10; i++) { const q = u - i * 0.03; if (q < 0) break; sp("glow", true, i % 2 ? TEAL : VIOLET, 2.4 * (1 - i / 11), 0.8, arcP(SW_PODFROM, tgt0, q, 2)); }
    if (f === "B") for (let i = 0; i < 16; i++) { const q = u - i * 0.02; if (q < 0) break; const b = arcP(SW_PODFROM, tgt0, q, 0.5), a = q * 40; sp("glow", true, VIOLET, 1.2, 0.85, b.clone().add(V(Math.cos(a), Math.sin(a), 0).multiplyScalar(0.9))); sp("glow", true, TEAL, 1.2, 0.85, b.clone().add(V(-Math.cos(a), -Math.sin(a), 0).multiplyScalar(0.9))); }
    if (f === "C") emit(t, {o: () => arcP(SW_PODFROM, tgt0, Math.max(0, (t - SW.rel) / (tHit - SW.rel) - 0.02), 2), t0: SW.rel, t1: tHit, rate: 60, life: [0.4, 0.7], spd: [0.5, 2], g: 4, s0: 1.2, s1: 0.8, c0: VIOLET, c1: HOTV, add: false, tex: "feather", spin: 6, seed: 610});
  }
  const me0 = V(SW_FROM.x, 5.5, SW_FROM.z), en0 = tgt0.clone();
  if (t >= tHit && t < tS + 0.4) {
    const u = t - tHit;
    if (u < 0.12) flash(HOTV, en0, 8 * (1 - u / 0.12), 1);
    if (f === "A" && t < tS) { boltA(VIOLET, me0, en0, 0.25, 0.95, Math.floor(t / 0.03), 2.5, 0); beamA(0xffffff, me0, en0, 0.08, 0.9); }
    if (f === "C" && t < tS + 0.05) for (const c of [me0, en0]) for (let i = 0; i < 14; i++) { const a = i / 14 * Math.PI * 2 + t * 14, h = (i % 5) * 1.4 - 2.8; sp("feather", false, i % 2 ? VIOLET : HOTV, 2.2, 0.95, c.clone().add(V(Math.cos(a) * 3, h, Math.sin(a) * 3)), a); }
    if (f === "B" && t >= tS && t < tS + 0.18) { const q = easeOut((t - tS) / 0.18); const a = arcSide(en0, me0, q, 1), b = arcSide(me0, en0, q, -1); flash(TEAL, a, 7, 1); flash(VIOLET, b, 7, 1); beamA(TEAL, arcSide(en0, me0, Math.max(0, q - 0.25), 1), a, 1.0, 0.8); beamA(VIOLET, arcSide(me0, en0, Math.max(0, q - 0.25), -1), b, 1.0, 0.8); }
    if (t >= tS) { const w = t - tS - (f === "B" ? 0.18 : 0); if (w >= 0 && w < 0.35) for (const [c, col] of [[me0, VIOLET], [en0, TEAL]]) { flash(col, c, 10 * (1 - w / 0.35), 1); ringA(col, c.clone().setY(0.3), 2 + 10 * easeOut(w / 0.35), 0.85 * (1 - w / 0.35)); if (f !== "C") ringA(col, c, 2 + 6 * easeOut(w / 0.35), 0.7 * (1 - w / 0.35), V(0, 0, 1)); lightPulse(col, c, 12 * (1 - w / 0.35), 1); }
      if (f === "C") for (const c of [me0, en0]) emit(t, {tb: tS, n: 22, o: c, spd: [8, 16], drag: 2.5, g: 6, life: [0.5, 0.9], s0: 1.6, s1: 1.0, c0: VIOLET, c1: HOTV, add: false, tex: "feather", spin: 8, seed: c === me0 ? 640 : 660});
      if (f === "A" && t < tS + 0.3) for (const c of [me0, en0]) emit(t, {tb: tS, n: 18, o: c, spd: [6, 12], drag: 2, life: [0.25, 0.45], s0: 0.8, s1: 0.1, c0: 0xffffff, c1: VIOLET, tex: "spark", seed: c === me0 ? 680 : 700}); }
  }
};
const arcSide = (a, b, u, s) => { const p = a.clone().lerp(b, u); p.x += s * 9 * Math.sin(Math.PI * u); p.y += 3 * Math.sin(Math.PI * u); return p; };
const swapHidden = (f, t) => f === "B" ? (t >= SWT.tS && t < SWT.tS + 0.18) : (t >= SWT.tS - 0.04 && t < SWT.tS + 0.05);

// ---------- the page: 2 parts, each Look x Animation x Effect ----------
const NP_IDS = ["orbit", "swap"];
const NP_LEN = {orbit: OR.len, swap: SW.len};
const VM3 = {};
for (const id of NP_IDS) { VM3[id] = {}; for (const l of "ABC") for (const a of "ABC") for (const f of "ABC") { const an = ANIMS[id][a]; VM3[id][l + a + f] = Object.assign({}, an, {look: l, anim: a, fxp: f, len: NP_LEN[id], name: l + a + f}); } }
VM = VM3;
KIT_BY.none = {key: "none", g: new THREE.Group(), rigs: {}, pieces: []};
MOVES = [
  {id: "orbit", key: "none", name: "Orbit Pods", area: "attack", len: OR.len, part: "Orbit Pods (Attack)", partWhy: "Button: 3 glow pods circle you 12 studs out for 6 s. An enemy that touches one pops it: 10 damage, knocked 6 studs back, slowed 1 s. II: 4 pods · III: recharge 11.9 s (16 s at I) · ★: when the 6 s end, pods still circling fly at the nearest enemy within 40 studs."},
  {id: "swap", key: "none", name: "Swap Pod", area: "speed", len: SW.len, part: "Swap Pod (Speed)", partWhy: "Button: throw a swap pod up to 60 studs. If it hits a dino, you and it swap places and it is dazed 0.5 s. If it hits the ground, half the recharge comes back. II: 81 studs · III: recharge 11.9 s (16 s at I) · ★: works on squadmates too."},
];
const LOOKN = {
  orbit: {A: {name: "A · Belt rail", sub: "pods in cups at the waist", notes: "A rail belt round the waist with 3 lime pods docked in cups: left, right and under the chest. Reads from every side."},
    B: {name: "B · Back drum", sub: "a revolver drum on the back", notes: "A short revolver drum standing on the back with a lime ring; the 3 pods sit in its top. Easy to see from the player camera."},
    C: {name: "C · Tail carousel", sub: "a turntable on the tail base", notes: "A small turntable on the tail base with the 3 pods on short arms; it reads as the thing that spins them out."}},
  swap: {A: {name: "A · Hip capsule", sub: "twin chambers, right hip", notes: "A capsule on the right hip with a teal and a violet window: two chambers, two places."},
    B: {name: "B · Wrist launcher", sub: "a tube on the right forearm", notes: "A short launcher tube on the outside of the right forearm with a violet muzzle ring; pairs with the Point shot."},
    C: {name: "C · Crest beacon", sub: "twin lenses on the head", notes: "A small plate on top of the head with a teal and a violet lens and a stub antenna; pairs with the Head flick."}},
};
PH = {
  orbit: (() => { const p = ORB.pops; const r = [[0, OR.rel, "Press: wind-up"], [OR.rel, OR.dep, "Pods fly out to 12 studs"], [OR.dep, p[0] ? p[0].t : OR.len, "Pods circle (6 s)"]];
    p.forEach((q, i) => r.push([q.t, i + 1 < p.length ? p[i + 1].t : OR.len, `Pop ${i + 1}: 10 damage, knocked 6 studs, slowed 1 s`])); return r; })(),
  swap: [[0, SW.rel, "Press: wind-up"], [SW.rel, SWT.tHit, "Swap pod flies (120 studs / s)"], [SWT.tHit, SWT.tS + 0.2, "Hit: you swap places"], [SWT.tS + 0.2, SWT.tS + 0.7, "Target dazed 0.5 s"], [SWT.tS + 0.7, SW.len, "Recover"]],
};
FOCUS.orbit = [0, -14, 38]; FOCUS.swap = [0, -22, 34];
window.FX_DIST = {orbit: 62, swap: 70}; window.FX_Y = {orbit: 4, swap: 6};
const SEL = {orbit: ["A", "A", "A"], swap: ["A", "A", "A"]};
const NPICKS = {};
window.HOOK_BASE = (m, v, t, base) => {
  if (m.id !== "swap") return base;
  if (v.fxp === "B" && t >= SWT.tS && t < SWT.tS + 0.18) return SW_FROM.clone().lerp(SW_TO, easeOut((t - SWT.tS) / 0.18));
  return t >= SWT.tS ? SW_TO.clone() : SW_FROM.clone();
};
window.HOOK_FX = (m, v, kit, t) => {
  REACT = {hits: [], sleep: [], stun: [], heal: []};
  SHAKE = (v.shake || []).concat(m.id === "orbit" ? ORB.pops.map(p => [p.t, 0.15]) : [[SWT.tS, 0.2]]);
  for (const k in NP_LOOKS) NP_LOOKS[k].g.visible = false;
  const L = NP_LOOKS[m.id + v.look]; L.g.visible = true;
  return () => {
    placeLook(L, tag => (m.id === "orbit" && /^pod/.test(tag) && t >= OR.rel) || (m.id === "swap" && tag === "pod" && t >= SW.rel && t < SW.rel + 1.2));
    if (m.id === "swap" && swapHidden(v.fxp, t)) L.g.visible = false;
    DRAW2[m.id](t, L, v.fxp);
  };
};
window.HOOK_AFTER = (m, v, t) => {
  dino.g.visible = !(m.id === "swap" && swapHidden(v.fxp, t)); ALLY.g.visible = false;
  const white = (d, t0) => { const u = t - t0; if (u >= 0 && u < 0.15) d.mat.color.lerp(new THREE.Color(0xffffff), 1 - u / 0.15); };
  if (m.id === "orbit") {
    ORB_EN.forEach((e, j) => e.d.g.position.copy(enPos(j, t)));
    for (const p of ORB.pops) { const d = ORB_EN[p.j].d, u = t - p.t; if (u < 0) continue; white(d, p.t);
      if (u < 0.5) d.g.rotation.x = -0.35 * Math.exp(-u * 6) * Math.sin(u * 20);
      if (u < 0.9) { txt("POP", "#eaffd0", topOf(d).add(V(0, 7 + 3 * u, 0)), 5, 1 - u / 0.9); txt("-10", "#ff6b5b", topOf(d).add(V(0, 3.6 + 2 * u, 0)), 3.6, 1 - u / 0.9); }
      if (u < 1.3) txt("SLOW", "#7cc4ff", topOf(d).add(V(0, 1, 0)), 3.2, u < 1.1 ? 1 : (1.3 - u) / 0.2); }
  } else {
    const d = EN[0], {tHit, tS} = SWT;
    if (v.fxp === "B" && t >= tS && t < tS + 0.18) d.g.position.copy(arcSide(SW_TO, SW_FROM, easeOut((t - tS) / 0.18), 1).setY(0));
    else d.g.position.copy(t >= tS ? SW_FROM : SW_TO);
    d.g.visible = !swapHidden(v.fxp, t);
    white(d, tHit); white(d, tS + (v.fxp === "B" ? 0.18 : 0));
    const u = t - tS; if (u >= 0 && u < 0.7) { stars(d, t, tS, tS + 0.6); txt("DAZED", "#ffe27a", topOf(d).add(V(0, 2.5, 0)), 4, u < 0.55 ? 1 : (0.7 - u) / 0.15); }
  }
  if (m.id !== "swap") EN[0].g.visible = true;
};
// UI: three pickers (Look / Animation / Effect) per part; the engine plays the combo
renderAll = function () {
  const id = M().id, S = SEL[id]; variant = S.join(""); simV = null; SW_PODFROM = null;
  const VS = VM[id], v = VS[variant], AR = AREA[M().area];
  $("ver").textContent = "v0.1";
  $("moves").innerHTML = MOVES.map((mm, i) => `<button class="tab" data-i="${i}" aria-pressed="${i === cur}">${mm.name}<small style="color:${AREA[mm.area][1]}">${NPICKS[mm.id] ? "picked " + NPICKS[mm.id] : AREA[mm.area][0]}</small></button>`).join("");
  const row = (lab, kind, idx, src) => `<div class="row" style="width:100%"><span class="lbl" style="min-width:86px">${lab}</span>` + ["A", "B", "C"].map(k => `<button class="var" data-np="${idx}" data-k="${k}" aria-pressed="${S[idx] === k}">${src[k].name}<small>${src[k].sub}</small></button>`).join("") + `</div>`;
  $("varRow").innerHTML = row("Look", "look", 0, LOOKN[id]) + row("Animation", "anim", 1, ANIMS[id]) + row("Effect", "fx", 2, FXP[id]) +
    `<div class="row" style="width:100%"><button class="btn go" id="npPick">Pick look ${S[0]} · animation ${S[1]} · effect ${S[2]} for ${M().name}</button><span class="lbl" id="npPicked">${NPICKS[id] ? "Picked: " + NPICKS[id] : ""}</span></div>`;
  $("phases").innerHTML = PH[id].map(p => `<button class="ph" data-t="${p[0]}" aria-current="false"><i>${p[0].toFixed(2)}–${p[1].toFixed(2)} s</i>${p[2]}</button>`).join("");
  const an = ANIMS[id][S[1]];
  $("info").innerHTML = `<div class="kind" style="color:${AR[1]}">${AR[0]} · ${M().name} · ${S.join("")}</div><h2>Look ${LOOKN[id][S[0]].name}</h2><p class="note">${LOOKN[id][S[0]].notes}</p><h2>Animation ${an.name}</h2><ul>${an.notes.map(n => `<li>${n}</li>`).join("")}</ul><p class="note"><b>Borrowed from:</b> ${an.ref}</p><h2>Effect ${FXP[id][S[2]].name}</h2><ul>${FXN[id][S[2]].map(n => `<li>${n}</li>`).join("")}</ul>`;
  $("part").innerHTML = `<div class="kind" style="color:${AR[1]}">The part (pick sheet numbers, rank I)</div><h2>${M().part}</h2><p class="note">${M().partWhy}</p><p class="note">Timings drawn here (proposals for the plan): ${id === "orbit" ? "wind-up 0.32 s, pods out in 0.24 s, one turn every 1.6 s, the knockback over 0.3 s." : "wind-up 0.34 s, the pod at 120 studs / s, the swap 0.1 s after the hit, 0.5 s daze."} The hardware is new (no game model yet); sizes are on the x2 Troodon.</p><p class="note">Picked so far: ${MOVES.map(mm => mm.name + " " + (NPICKS[mm.id] || "-")).join(" · ")}</p>`;
};
$("varRow").addEventListener("click", e => {
  if (e.target.closest("#npPick")) { const id = M().id; NPICKS[id] = SEL[id].join(""); const txt2 = "Troodon new parts v0.1 looks / animations / effects:\n" + MOVES.map(mm => { const s = NPICKS[mm.id]; return mm.name + ": " + (s ? `look ${LOOKN[mm.id][s[0]].name}, animation ${ANIMS[mm.id][s[1]].name}, effect ${FXP[mm.id][s[2]].name}` : "no pick"); }).join("\n"); try { navigator.clipboard.writeText(txt2).catch(() => {}); } catch (_) {} renderAll(); return; }
  const b = e.target.closest("[data-np]"); if (!b) return; SEL[M().id][+b.dataset.np] = b.dataset.k; tt = 0; renderAll();
});
window.__np = {SEL, NPICKS, ORB, SWT, set(id, combo, t, camv) { cur = MOVES.findIndex(mm => mm.id === id); SEL[id] = combo.split(""); window.__troo.set(id, combo, t, camv); renderAll(); variant = combo; tt = t; playing = false; }};
cur = 0; view = "three"; document.querySelectorAll("[data-view]").forEach(x => x.setAttribute("aria-pressed", x.dataset.view === view));
renderAll(); syncPlay(); pcHud();
// a close-up camera on the Troodon (to see the hardware and the body animation); the engine's other views are unchanged
{ const orig = placeCam;
  placeCam = function (dt, snap) {
    if (view !== "close") return orig(dt, snap);
    const look = V(dino.pos.x, 6.5, dino.pos.z - 2), goal = look.clone().add(V(-17, 7, -19));
    if (cam.fov !== 34) { cam.fov = 34; cam.updateProjectionMatrix(); }
    const k = snap ? 1 : 1 - Math.pow(0.002, dt); camPos.lerp(goal, k); camLook.lerp(look, k);
    const sh = shakeAt(tt); cam.position.copy(camPos).add(sh); cam.lookAt(camLook.clone().add(sh.multiplyScalar(0.5)));
  };
  const b = document.createElement("button"); b.className = "btn"; b.dataset.view = "close"; b.setAttribute("aria-pressed", "false"); b.textContent = "Close-up";
  const before = document.querySelector('[data-view="three"]'); before.after(b);
  document.querySelectorAll("[data-view]").forEach(x => x.addEventListener("click", () => { view = x.dataset.view; document.querySelector(".stage").classList.toggle("phone", view === "game"); document.querySelectorAll("[data-view]").forEach(y => y.setAttribute("aria-pressed", y === x)); pcHud(); }));
}
{ const st = document.createElement("style"); st.textContent = "#varRow{display:flex!important;flex-direction:column;align-items:stretch;gap:6px}#varRow>.row{flex-wrap:wrap}@media (max-width:640px){#varRow>.row>.lbl{min-width:100%!important}#varRow .var{flex:1 1 30%;min-width:0;font-size:12px;padding:6px 8px}#varRow .var small{font-size:9px}}"; document.head.appendChild(st); }
