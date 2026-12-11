// Dilo parts rework mockup v0.1 (Mecha Dino Arena), appended after app.js (same engine: the real Dilo + kit, springs, ground
// lock, the game's cameras). Kepu 2026-12-10 19:09 "some of these mecha parts need to be reworked for their abilities" ->
// "Defense parts, Spring Jets" / "Too passive / boring, Too weak / not worth a slot" / ideas "Nope".
// 3 parts x (Now + A / B / C). Each option is a new ability (new numbers), shown against raptor targets (RAPTOR = the raptor
// model export used by the Dilo kit mockup). The kit looks stay the game's (DiloKitLooksV2); new pieces of FX are drawn here.
window.PAGE_VER = "v0.1";
window.PART_NOTE = "The kit look stays the one in game. A / B / C are new abilities (new numbers): the pick decides what the part does, then the build makes it real (server, FX, Lab texts, bots).";

// ---------- raptor targets ----------
function buildRig(D) {
  const g = new THREE.Group(); scene.add(g);
  const mats = [], cache = {}, mat = hex => cache[hex] || (cache[hex] = (m => (mats.push(m), m))(new THREE.MeshLambertMaterial({color: parseInt(hex, 16), emissive: 0x000000})));
  const parts = [], roots = {};
  for (const s of D.segs) { roots[s.n] = cfm(s.root); const inv = roots[s.n].clone().invert(); for (const p of s.parts) { const m = new THREE.Mesh(new THREE.BoxGeometry(p.s[0], p.s[1], p.s[2]), mat(p.c)); m.matrixAutoUpdate = false; m.castShadow = true; g.add(m); parts.push({seg: s.n, mesh: m, local: inv.clone().multiply(cfm(p.cf)), size: p.s}); } }
  const joints = D.joints.map(j => ({n: j.n, p0: j.p0, p1: j.p1, c0: cfm(j.c0), c1inv: cfm(j.c1).invert()}));
  const R = {g, mats, parts, joints, rest: 0};
  R.pose = (A, pos, yaw, y) => { const W = {HRP: new THREE.Matrix4()}; for (const j of joints) { const v = A[j.n] || [0, 0, 0]; W[j.p1] = W[j.p0].clone().multiply(j.c0).multiply(rot(v[0], v[1], v[2])).multiply(j.c1inv); }
    const TS = new THREE.Matrix4().makeTranslation(pos.x, y, pos.z).multiply(new THREE.Matrix4().makeRotationY(yaw)).multiply(new THREE.Matrix4().makeScale(2, 2, 2));
    for (const p of parts) p.mesh.matrix.copy(TS).multiply(W[p.seg]).multiply(p.local); };
  R.pose({}, new THREE.Vector3(), 0, 0); let minY = Infinity; for (const p of parts) for (let i = 0; i < 8; i++) { _c.set((i & 1 ? .5 : -.5) * p.size[0], (i & 2 ? .5 : -.5) * p.size[1], (i & 4 ? .5 : -.5) * p.size[2]).applyMatrix4(p.mesh.matrix); minY = Math.min(minY, _c.y); } R.rest = -minY;
  return R;
}
const RAPS = [0, 1, 2].map(() => buildRig(RAPTOR));
const ALLY_COL = new THREE.Color(0x2f6bff);
// enemy script: {path: [[t, x, z, yawDeg, run]], hits: [{t, dmg, tag, push:[dx,dz], text}], ally, venomFrom, stunned: [[a,b]], rooted: [[a,b]], slowed: [[a,b]]}
function enemyAt(E, t) {
  const P = E.path; let i = 0; while (i < P.length - 1 && t > P[i + 1][0]) i++;
  let x, z, yaw, run;
  if (t <= P[0][0] || P.length === 1) [, x, z, yaw, run] = P[0];
  else if (i >= P.length - 1) { [, x, z, yaw] = P[P.length - 1]; run = 0; }
  else { const a = P[i], b = P[i + 1], u = (t - a[0]) / (b[0] - a[0]); x = a[1] + (b[1] - a[1]) * u; z = a[2] + (b[2] - a[2]) * u; yaw = a[3] + (b[3] - a[3]) * Math.min(1, u * 2); run = b[4] != null ? b[4] : a[4]; }
  // knockback pushes (eased over 0.3 s)
  let px = 0, pz = 0, flinch = 0, flash = 0;
  for (const h of E.hits || []) { const u = t - h.t; if (u < 0) continue; if (h.push) { const k = 1 - Math.pow(1 - Math.min(1, u / 0.3), 3); px += h.push[0] * k; pz += h.push[1] * k; } flinch = Math.max(flinch, Math.max(0, 1 - u / 0.45)); if (u < 0.12) flash = 1; }
  return {x: x + px, z: z + pz, yaw, run, flinch, flash};
}
const inW = (L, t) => (L || []).some(([a, b]) => t >= a && t < b);
function drawEnemies(v, t) {
  const L = v.enemies || [];
  RAPS.forEach((R, i) => { const E = L[i]; R.g.visible = !!E; if (!E) return;
    const s = enemyAt(E, t), stun = inW(E.stunned, t), root = inW(E.rooted, t), slow = inW(E.slowed, t), ven = inW(E.venom, t);
    const run = (stun || root) ? 0 : s.run * (slow ? 0.6 : 1), ph = t * 15 * (slow ? 0.6 : 1), sn = Math.sin(ph), cs = Math.cos(ph), f = s.flinch;
    const A = {RootJoint: [10 * f - 6 * run + (stun ? -14 : 0), 0, stun ? 18 : 0], Neck: [12 * f - 4 * run + (stun ? -18 : 0), stun ? 14 * Math.sin(t * 3) : 0, 0], Head: [10 * f, 0, 0], Jaw: [-22 * f - (stun ? 18 : 0), 0, 0],
      ArmL: [-25 * f, 0, 0], ArmR: [-25 * f, 0, 0], Tail1: [-10 * f, Math.sin(t * 1.3) * 4, 0], Tail2: [0, Math.sin(t * 1.3 - .7) * 5, 0],
      LegL: [-8 * f + 34 * sn * run, 0, 0], LegR: [-8 * f - 34 * sn * run, 0, 0], KneeL: [-10 * f - (18 + 22 * Math.max(0, cs)) * run - (root ? 30 : 0), 0, 0], KneeR: [-10 * f - (18 + 22 * Math.max(0, -cs)) * run - (root ? 30 : 0), 0, 0]};
    R.pose(A, new THREE.Vector3(s.x, 0, s.z), rad(s.yaw), R.rest - (stun ? 1.2 : 0) - (root ? 0.8 : 0) + Math.abs(cs) * 1.0 * run);
    const g = ven ? 0.12 + 0.06 * Math.sin(t * 9) : 0;
    R.mats.forEach(m => { if (s.flash) m.emissive.setRGB(0.45, 0.42, 0.3); else if (stun) m.emissive.setRGB(0.35, 0.3, 0.05); else if (root) m.emissive.setRGB(0.05, 0.25, 0.32); else if (slow) m.emissive.setRGB(0.04, 0.12, 0.3); else m.emissive.setRGB(g * 0.25, g, g * 0.1); });
    if (E.ally) R.mats.forEach(m => m.emissive.lerp(ALLY_COL, 0.25));
    // tags over the head
    E.headPos = new THREE.Vector3(s.x, 15, s.z);
  });
}
// damage numbers / tags (sprites with text, drawn from each hit's time)
const textPool = [];
function textSprite(txt, col, pos, size, op) {
  let s = textPool.find(p => !p.visible); if (!s) { const c = document.createElement("canvas"); c.width = 256; c.height = 96; s = new THREE.Sprite(new THREE.SpriteMaterial({map: new THREE.CanvasTexture(c), transparent: true, depthTest: false})); s.userData.c = c; fxGroup.add(s); textPool.push(s); }
  if (s.userData.txt !== txt + col) { const c = s.userData.c, x = c.getContext("2d"); x.clearRect(0, 0, 256, 96); x.font = "900 54px Fredoka, Trebuchet MS, sans-serif"; x.textAlign = "center"; x.lineWidth = 9; x.strokeStyle = "rgba(0,0,0,.75)"; x.strokeText(txt, 128, 66); x.fillStyle = col; x.fillText(txt, 128, 66); s.material.map.needsUpdate = true; s.userData.txt = txt + col; }
  s.visible = true; s.position.copy(pos); s.scale.set(size * 2.67, size, 1); s.material.opacity = op; return s;
}
function popHits(v, t) {
  (v.enemies || []).forEach((E, i) => { const s = enemyAt(E, t);
    for (const h of E.hits || []) { const u = t - h.t; if (u < 0 || u > 0.9) continue; const col = h.heal ? "#7dff9a" : h.tag === "venom" ? "#9cf05a" : h.tag === "stun" ? "#ffd21a" : h.tag === "root" ? "#5fe8ff" : h.tag === "slow" ? "#4da3ff" : "#ffffff";
      textSprite(h.text || String(h.dmg), col, new THREE.Vector3(s.x, 13 + u * 6, s.z), 3.4, 1 - Math.max(0, (u - 0.6) / 0.3)); } });
  for (const h of v.self || []) { const u = t - h.t; if (u < 0 || u > 1.1) continue; const p = new THREE.Vector3().setFromMatrixPosition(dino.TS); textSprite(h.text, h.col || "#7dff9a", p.add(new THREE.Vector3(0, 18 + u * 5, 0)), 3.6, 1 - Math.max(0, (u - 0.8) / 0.3)); }
}
window.E_OUT = u => 1 - Math.pow(1 - u, 3);

// ---------- new FX pieces ----------
const G_ARC = (() => { const g = new THREE.SphereGeometry(10, 28, 14, Math.PI * 0.11, Math.PI * 0.78, Math.PI * 0.2, Math.PI * 0.5); return g; })(); // a dome slice facing -Z
const G_DISC = new THREE.CircleGeometry(1, 40), G_SPIKE = new THREE.ConeGeometry(0.5, 3.2, 5), G_BEAM = new THREE.CylinderGeometry(0.18, 0.18, 1, 6);
function beam(a, b, col, op, w) { const m = fxMesh("beam", G_BEAM, col, op); m.position.copy(a).lerp(b, 0.5); m.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), b.clone().sub(a).normalize()); m.scale.set(w || 1, a.distanceTo(b), w || 1); return m; }
function disc(p, r, col, op) { const m = fxMesh("disc", G_DISC, col, op); m.position.copy(p).setY(0.15); m.rotation.x = -Math.PI / 2; m.scale.set(r, r, r); return m; }
function ring(p, r, col, op) { const m = fxMesh("ring", G_RING, col, op); m.position.copy(p).setY(0.2); m.rotation.x = -Math.PI / 2; m.scale.set(r, r, r); return m; }
const dPos = () => new THREE.Vector3().setFromMatrixPosition(dino.TS);
function spinesOut(c0, n, u, dist, col, fan, dir0) { for (let i = 0; i < n; i++) { const a = fan ? dir0 + (i / (n - 1) - 0.5) * fan : i / n * Math.PI * 2 + 0.2; const dir = new THREE.Vector3(-Math.sin(a), 0.03, -Math.cos(a)); const m = fxMesh("spine", G_SPINE, col, 1); m.position.copy(c0).addScaledVector(dir, 3 + u * dist); m.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), dir); } }

// ---------- body keys (plant()ed, through P) ----------
const KR = {};
KR.SHIELD = P({RootJoint: [-6, 0, 0], Neck: [-4, 0, 0], Head: [10, 0, 0], Jaw: [-10, 0, 0], ArmL: [-26, 0, 0], LegL: [14, 0, 0], KneeL: [-30, 0, 0], AnkleL: [12, 0, 0], Tail1: [-6, 0, 0], Tail2: [-4, 0, 0]}, null, {fwd: -0.4});
KR.SHIELD_HIT = {RootJoint: [4, 0, 0], Neck: [6, 0, 0], root: {fwd: -0.7}};
KR.FAN = P({RootJoint: [-12, 0, 0], Neck: [-22, 0, 0], Head: [12, 0, 0], Jaw: [-40, 0, 0], ArmL: [-30, 0, -20], KneeL: [-22, 0, 0], AnkleL: [8, 0, 0], Tail1: [-14, 0, 0], Tail2: [-10, 0, 0]}, null, {fwd: 1.4});
KR.SLAM = P({RootJoint: [-10, 0, 0], Neck: [-18, 0, 0], Head: [14, 0, 0], Jaw: [-24, 0, 0], ArmL: [-34, 0, -16], LegL: [12, 0, 0], KneeL: [-40, 0, 0], AnkleL: [16, 0, 0], Tail1: [-16, 0, 0], Tail2: [-12, 0, 0]}, null, {up: -0.4});
KR.GUARD = P({RootJoint: [-2, 0, 0], Neck: [4, 0, 0], Head: [-2, 0, 0], Jaw: [-8, 0, 0], ArmL: [-14, 0, 0], KneeL: [-16, 0, 0], AnkleL: [6, 0, 0], Tail1: [-4, 0, 0]});
KR.PULL = P({RootJoint: [10, 0, 0], Neck: [20, 0, 0], Head: [-14, 0, 0], Jaw: [-40, 0, 0], ArmL: [-30, 0, -28], KneeL: [-14, 0, 0], AnkleL: [4, 0, 0], Tail1: [-12, 0, 0], Tail2: [-8, 0, 0]}, null, {fwd: -0.6});
KR.RUN = P({RootJoint: [-10, 0, 0], Neck: [-14, 0, 0], Head: [10, 0, 0], Jaw: [-6, 0, 0], ArmL: [-10, 0, 0], KneeL: [-14, 0, 0], Tail1: [-8, 0, 0], Tail2: [-6, 0, 0]});
KR.SPIT = P({RootJoint: [-8, 0, 0], Neck: [-20, 0, 0], Head: [4, 0, 0], Jaw: [-34, 0, 0], ArmL: [14, 0, 0], Tail1: [-8, 0, 0]}, null, {fwd: 1.2});
const runOsc = (t0, t1) => [osc("LegL", 0, 34, 2.4, t0, t1, 0.1, 0.15), osc("LegR", 0, -34, 2.4, t0, t1, 0.1, 0.15), osc("KneeL", 0, -20, 2.4, t0, t1, 0.1, 0.15, 1.2), osc("KneeR", 0, 20, 2.4, t0, t1, 0.1, 0.15, 1.2), osc("Tail2", 1, 6, 2.4, t0, t1, 0.1, 0.15)];

// ---------- the options ----------
VM = {
  spine: {
    now: {name: "Now", sub: "4 per spine, ring", keys: NOW.spine.keys, frill: NOW.spine.frill, osc: NOW.spine.osc,
      enemies: [{path: [[0, 10, -40, 170, 1], [1.1, 8, -24, 170, 1], [2.4, 6, -14, 170, 1]], hits: [{t: 0.62, dmg: 4}]}, {path: [[0, -26, -18, 120, 0]], hits: []}],
      notes: ["6 spines in a ring (8 at II, 12 at the star), 4 damage each, 44 studs, 12 s cooldown.", "A dino is usually crossed by 1 spine: 4 damage, less than one spit (10).", "Nothing stops it or pushes it away: it isn't really a defense."]},
    A: {name: "A · Quill Shield", sub: "block, then fire back", keys: [[0, READY], [0.25, KR.SHIELD, "out"], [2.2, KR.SHIELD], [2.27, KR.FAN, "out5"], [2.6, KR.FAN], [3.2, READY, "io"]], frill: [[0.05, 2.7]],
      pulses: {times: [0.95, 1.45], pose: KR.SHIELD_HIT, dur: 0.25},
      enemies: [{path: [[0, 8, -38, 175, 1], [0.85, 4, -19, 178, 1], [0.95, 4, -18, 178, 0], [3.4, 4, -20, 178, 0]], hits: [{t: 0.95, dmg: 8, tag: "venom", push: [0, -3], text: "8 THORNS"}, {t: 2.33, dmg: 8, tag: "venom"}], venom: [[0.95, 4]]},
        {path: [[0, -16, -30, 150, 0]], hits: [{t: 2.36, dmg: 8, tag: "venom"}], venom: [[2.36, 4]]}],
      self: [{t: 0.95, text: "BLOCKED", col: "#5fe8ff"}, {t: 1.45, text: "BLOCKED", col: "#5fe8ff"}],
      shield: [0.2, 2.25], fan: 2.27, spit: 1.25,
      notes: ["Press: the hood flares into a quill shield in front of you for 2 s. Everything that hits it from the front is blocked (attacks, spits, parts).", "Anything that bites the shield takes 8 thorn damage + your venom.", "When the 2 s end (or you press again), it fires 5 spines in a fan ahead: 8 damage each + venom.", "Numbers to start from: block 2 s, front 140°, thorns 8, fan 5 x 8, cooldown 12 s."], ref: "Reinhardt's barrier (Overwatch) + a porcupine's quills."},
    B: {name: "B · Barb Nova", sub: "two rings, knock away", keys: [[0, READY], [0.38, N.S_CURL, "io"], [0.42, N.S_CURL], [0.47, N.S_BURST, "out5"], [0.68, N.S_CURL, "io"], [0.82, N.S_CURL], [0.87, N.S_BURST, "out5"], [1.2, N.S_SETTLE, "io"], [1.8, READY, "io"]], frill: [[0.05, 1.5]],
      enemies: [{path: [[0, 8, -34, 172, 1], [0.42, 5, -19, 176, 1], [3, 5, -19, 176, 0]], hits: [{t: 0.5, dmg: 7, push: [3, -14]}, {t: 0.92, dmg: 7, tag: "slow"}], slowed: [[0.92, 2.4]]},
        {path: [[0, -24, -26, 130, 0]], hits: [{t: 0.97, dmg: 7, tag: "slow"}], slowed: [[0.97, 2.5]]}],
      nova: [0.42, 0.82],
      notes: ["Two rings of 12 spines, 0.4 s apart: 7 damage each ring.", "The first ring knocks back everything within 14 studs (14 studs): it gets them off you.", "The second ring slows what it hits by 30% for 1.5 s.", "Numbers to start from: 2 x 12 spines, 7 each, push 14 in 14 studs, slow 30% 1.5 s, range 44, cooldown 12 s."], ref: "Horizon Forbidden West's Spikesnout / Junker Queen's shout (push away + slow)."},
    C: {name: "C · Spine Trap", sub: "a spike field around you", keys: [[0, READY], [0.36, N.S_HUNCH, "io"], [0.42, KR.SLAM, "out5"], [0.8, KR.SLAM], [1.2, KR.GUARD, "io"], [3.6, KR.GUARD], [4.0, READY, "io"]], frill: [[0.05, 4.2]],
      enemies: [{path: [[0, 10, -40, 170, 1], [1.2, 6, -15, 172, 1], [1.25, 6, -14.5, 172, 0], [4.4, 6, -14.5, 172, 0]], hits: [{t: 1.2, dmg: 6, tag: "root", text: "ROOTED"}, {t: 1.3, dmg: 6, tag: "venom"}], rooted: [[1.2, 2.4]], venom: [[1.3, 3.3]]},
        {path: [[0, -30, -10, 100, 1], [1.8, -22, -6, 100, 1], [2.0, -16.5, -4, 100, 1], [2.05, -16.5, -4, 100, 0], [4.4, -16.5, -4, 100, 0]], hits: [{t: 2.0, dmg: 6, tag: "root", text: "ROOTED"}], rooted: [[2.0, 3.2]]}],
      self: [{t: 2.6, text: "-30% DMG", col: "#5fe8ff"}],
      trap: [0.42, 4.42],
      notes: ["Slams the barbs into the ground: a spike ring 16 studs around you for 4 s.", "The first time an enemy steps in, it is rooted for 1.2 s, takes 6 + venom.", "You take 30% less damage while you stand inside your field.", "Numbers to start from: radius 16, 4 s, root 1.2 s, 6 + venom, -30% damage inside, cooldown 14 s."], ref: "Spike traps / caltrops (Horizon tripcasters, Torbjörn turret zones)."},
  },
  pump: {
    now: {name: "Now", sub: "cleanse + heal", keys: NOW.pump.keys, self: [{t: 0.65, text: "+15"}],
      enemies: [{path: [[0, 8, -40, 170, 1], [2.6, 6, -18, 170, 1]], hits: []}],
      notes: ["Clears your debuffs (works while stunned) and heals 15 (20 at II, 30 at III); the star adds 4 s of stun / slow immunity. 20 s cooldown.", "Nothing happens to the enemy: it's a panic button, 20 s long.", "The heal (15) is small next to a 70 HP dino."]},
    A: {name: "A · Venom Siphon", sub: "cash in your venom", keys: [[0, READY], [0.55, N.U_BRACE, "io"], [0.62, N.U_BRACE], [0.68, KR.PULL, "out5"], [1.3, KR.PULL], [1.9, READY, "io"]], frill: [[0.6, 1.5]],
      enemies: [{path: [[0, 6, -26, 175, 0]], hits: [{t: 0.7, dmg: 12, tag: "venom"}], venom: [[0, 0.7]]}, {path: [[0, -18, -34, 150, 0]], hits: [{t: 0.75, dmg: 9, tag: "venom"}], venom: [[0, 0.75]]}, {path: [[0, -6, 30, 20, 0]], hits: []}],
      self: [{t: 0.8, text: "+21"}], siphon: [0.62, 1.2],
      notes: ["Every enemy within 45 studs that has YOUR venom on it: the rest of its venom hits at once x1.5, and you heal that much.", "It still clears your own debuffs and works while stunned (the old pump stays inside it).", "A combo with the spit: spit 2-3 dinos, then pump to cash it all in. No venom out = just the cleanse.", "Numbers to start from: 45 studs, remaining venom x1.5 now, heal = damage dealt, cooldown 14 s."], ref: "Twitch's Contaminate (League of Legends: detonates poison stacks) + lifesteal."},
    B: {name: "B · Adrenal Rush", sub: "break free and run", keys: [[0, N.U_WOOZY], [0.5, N.U_WOOZY], [0.62, N.U_WOOZY], [0.68, N.U_SNAP, "out5"], [0.9, KR.RUN, "io"], [2.8, KR.RUN], [3.3, READY, "io"]], osc: runOsc(0.9, 2.9).concat([osc("Neck", 1, 10, 10, 0.68, 1.0, 0, 0.3)]),
      enemies: [{path: [[0, 12, -22, 200, 0], [3.4, 12, -22, 200, 0]], hits: [{t: 0.1, dmg: 10, text: "STUN", tag: "stun"}]}], dash: [0.9, 3.6, 0, 0, -8, -46],
      self: [{t: 0.66, text: "FREE!", col: "#ffd21a"}, {t: 1.4, text: "x1.4 SPEED", col: "#7dff9a"}], rush: [0.62, 3.62], stunSelf: [0, 0.62],
      notes: ["Breaks free of stuns and clears debuffs as now, then for 3 s: run 1.4x faster, can't be stunned or slowed, take 25% less damage.", "Turns a stun into an escape (or a chase).", "Heal drops to 10 (it's speed now, not healing).", "Numbers to start from: 3 s, x1.4 run, immune to stun / slow, -25% damage, heal 10, cooldown 16 s."], ref: "Apex Legends' Octane stim / Doom berserk (speed + toughness)."},
    C: {name: "C · Antidote Blast", sub: "heal the squad, blast foes", keys: [[0, READY], [0.55, N.U_HUNCH, "io"], [0.62, N.U_HUNCH], [0.7, N.U_FLEX, "out5"], [1.4, N.U_FLEX], [2.0, READY, "io"]],
      enemies: [{path: [[0, 8, -22, 175, 1], [0.62, 6, -12, 175, 1]], hits: [{t: 0.7, dmg: 5, tag: "stun", push: [4, -16], text: "PUSHED"}], stunned: [[0.75, 1.25]]},
        {ally: true, path: [[0, -16, 6, 60, 0]], hits: [{t: 0.78, dmg: 0, heal: true, text: "+20"}]}],
      self: [{t: 0.78, text: "+20"}], blast: 0.62,
      notes: ["Clears debuffs and heals 20 for you AND every squadmate within 25 studs (clears theirs too).", "A shockwave throws enemies within 14 studs back 16 studs and dazes them 0.5 s.", "The support pick: best with a squad, still a get-off-me alone.", "Numbers to start from: heal 20 (team), cleanse (team), push 16 in 14 studs, daze 0.5 s, cooldown 18 s."], ref: "Lúcio's Sound Barrier / Overwatch Ana nade (team heal + a burst)."},
  },
  jets: {
    now: {name: "Now", sub: "a dash", keys: NOW.jets.keys, dash: [0, 0.25, 0, 16, 0, -24],
      enemies: [{path: [[0, 4, -40, 0, 0]], hits: []}],
      notes: ["Dash 40 studs (50 at II, 65 at III) on 1-3 charges, 4.2 s each; III leaves a 6 s poison trail.", "Pure movement: no damage, nothing for the enemy to fear.", "With the Cobra Leap on jump, the Dilo already moves well."]},
    A: {name: "A · Strike Dash", sub: "dash through and hit", keys: [[0, READY], [0.05, N.J_STREAM, "out5"], [0.27, N.J_STREAM], [0.36, N.J_SKID, "out"], [0.64, N.J_ABSORB, "io"], [1.15, READY, "io"]], dash: [0, 0.27, 0, 16, 0, -26],
      enemies: [{path: [[0, 1.5, -6, 170, 0]], hits: [{t: 0.13, dmg: 12, tag: "venom", push: [7, 2]}], venom: [[0.13, 2.1]], stunned: [[0.13, 0.55]]}, {path: [[0, -3, -14, 190, 0]], hits: [{t: 0.18, dmg: 12, tag: "venom", push: [-7, 2]}], venom: [[0.18, 2.2]]}],
      notes: ["The dash goes through dinos: each one it passes through takes 12 + venom and staggers 0.4 s.", "Charges, distance and recharge stay as now.", "Hit-and-run: dash in, spit, dash out.", "Numbers to start from: 12 + venom per dino passed, stagger 0.4 s, same charges / range / 4.2 s."], ref: "Genji's Swift Strike (Overwatch: dash through and cut)."},
    B: {name: "B · Venom Wake", sub: "every dash leaves poison", keys: [[0, READY], [0.05, N.J_STREAM, "out5"], [0.25, N.J_STREAM], [0.34, N.J_SKID, "out"], [0.62, N.J_ABSORB, "io"], [1.1, READY, "io"]], dash: [0, 0.25, -10, 14, 6, -22],
      enemies: [{path: [[0, 26, -6, 270, 1], [1.1, 4, -6, 270, 1], [3.0, -10, -6, 270, 1]], hits: [{t: 1.12, dmg: 3, tag: "venom", text: "SLOWED"}], slowed: [[1.12, 2.6]], venom: [[1.12, 3.6]]}],
      wake: [0.25, 6.25],
      notes: ["Every dash (all tiers, not just III) leaves a poison trail for 5 s.", "Anything that crosses it gets your venom and is slowed 30% while on it + 1 s.", "Dash between you and a chaser: it has to run through it.", "Numbers to start from: trail 5 s, 4 studs wide, venom + slow 30%, same charges / range / 4.2 s."], ref: "Singed's Poison Trail (League of Legends)."},
    C: {name: "C · Ambush Blink", sub: "vanish, then a big spit", keys: [[0, READY], [0.04, N.J_TUCK, "out5"], [0.2, N.J_TUCK], [0.3, N.J_SLIDE, "out"], [0.9, N.C_STALK, "io"], [1.5, N.C_STALK], [1.56, KR.SPIT, "out5"], [1.9, READY, "io"]], dash: [0, 0.2, 0, 16, 10, -10],
      enemies: [{path: [[0, -4, -34, 200, 0], [1.4, -4, -34, 200, 0]], hits: [{t: 1.82, dmg: 20, tag: "venom", text: "20 x2"}], venom: [[1.82, 3]]}],
      cloak: [0.15, 1.56], bigSpit: 1.56,
      notes: ["The dash ends with you camouflaged for 1.5 s (the Raptor's cloak look).", "Your next spit within 2 s does double damage and silences 1 s (and breaks the camo).", "An opener: blink to the side, vanish, punish.", "Numbers to start from: camo 1.5 s, next spit x2 + silence 1 s within 2 s, same charges / range / 4.2 s."], ref: "Wraith's Into the Void (Apex) / a rogue's shadowstep."},
  },
};
MOVES = [
  {id: "spine", key: "dspine", name: "Spine Burst", area: "defense", len: 3.4, part: "Barb Crown (on the hood rim)", partWhy: "Defense part. Today: a ring of spines (4 each)."},
  {id: "pump", key: "dpump", name: "Antivenom Pump", area: "defense", len: 3.6, part: "Back Pump (on the back)", partWhy: "Defense part. Today: cleanse + heal 15-30, break free of stuns."},
  {id: "jets", key: "djets", name: "Spring Jets", area: "speed", len: 2.8, part: "Tail Booster (at the tail base)", partWhy: "Speed part. Today: a 40-65 stud dash on 1-3 charges."},
];
const LENV = {spine: {C: 4.6, A: 3.5}, pump: {B: 3.7}, jets: {B: 3.4}};
for (const m of MOVES) for (const k in VM[m.id]) { const v = VM[m.id][k]; v.len = (LENV[m.id] && LENV[m.id][k]) || m.len; v.ref = v.ref || "What the game does today."; }
PH = {
  spine: [[0, 0.42, "Press"], [0.42, 1.2, "The part acts"], [1.2, 4.6, "Result"]],
  pump: [[0, 0.62, "Wind-up: plunger primes"], [0.62, 1.3, "Jolt"], [1.3, 3.7, "Result"]],
  jets: [[0, 0.3, "Dash"], [0.3, 1.2, "Stop"], [1.2, 3.4, "Result"]],
};
// option-specific phase chips
const PHV = {
  spine: {A: [[0, 0.2, "Hood flares into the shield"], [0.2, 2.25, "Shield up: blocks + thorns"], [2.25, 2.7, "Fires the fan"], [2.7, 3.5, "Recover"]],
    B: [[0, 0.42, "Curl"], [0.42, 0.82, "Ring 1: knock back"], [0.82, 1.3, "Ring 2: slow"], [1.3, 3.4, "Recover"]],
    C: [[0, 0.42, "Slam"], [0.42, 1.2, "Spike field up (4 s)"], [1.2, 2.4, "Enemy steps in: rooted"], [2.4, 4.6, "You're tougher inside"]]},
  pump: {A: [[0, 0.62, "Primes"], [0.62, 1.2, "Siphons every venomed enemy"], [1.2, 3.6, "Healed"]], B: [[0, 0.62, "Stunned, priming"], [0.62, 0.9, "Breaks free"], [0.9, 3.62, "Rush: fast + unstoppable 3 s"]], C: [[0, 0.62, "Primes"], [0.62, 1.2, "Blast: heal squad, push foes"], [1.2, 3.6, "Recover"]]},
  jets: {A: [[0, 0.27, "Dash through them"], [0.27, 1.2, "Skid"], [1.2, 2.8, "They're venomed"]], B: [[0, 0.25, "Dash"], [0.25, 1.1, "Trail left behind"], [1.1, 3.4, "A chaser runs through it"]], C: [[0, 0.2, "Blink"], [0.2, 1.56, "Camouflaged"], [1.56, 2.8, "Big spit x2"]]},
};
const PH_BASE = {spine: PH.spine, pump: PH.pump, jets: PH.jets};
const _origPH = PH;
PH = new Proxy(_origPH, {get(o, k) { const pv = PHV[k] && PHV[k][variant]; return pv || PH_BASE[k]; }});

// ---------- hooks ----------
window.HOOK_BASE = (m, v, t, base) => { if (!v.dash) return new THREE.Vector3(0, 0, 0); const [a, b, x0, z0, x1, z1] = v.dash; const u = Math.max(0, Math.min(1, (t - a) / (b - a))); return new THREE.Vector3(x0 + (x1 - x0) * u, 0, z0 + (z1 - z0) * u); };
window.HOOK_FX = (m, v, kit, t) => {
  // the kit's own moving bits as in game, on the option's timing
  const id = {spine: "spine", pump: "pump", jets: "jets"}[m.id];
  const shift = m.id === "spine" && variant === "A" ? v.fan - TM.spine.burst : 0; // the barbs slide out before the option's own burst
  const after0 = partFX(id, kit, t - shift);
  if (variant === "now") return after0;
  return () => {
    if (m.id !== "spine" || variant === "now") after0();
    const c = dPos();
    if (m.id === "spine") {
      if (variant === "A") { const [a, b] = v.shield; if (t >= a && t < b + 0.1) { const op = t < a + 0.12 ? (t - a) / 0.12 : t > b ? 1 - (t - b) / 0.1 : 1; const s = fxMesh("arc", G_ARC, COL.cyan, 0.3 * op + (inW([[0.95, 1.05], [1.45, 1.55]], t) ? 0.35 : 0)); s.position.copy(c).add(new THREE.Vector3(0, 2, -6)); s.scale.set(1, 1, 0.55); s.material.side = THREE.DoubleSide; }
        for (const hit of [0.95, 1.45]) { const u = t - hit; if (u >= 0 && u < 0.2) spr(COL.cyan, 8 * (1 - u / 0.2) + 2, 0.9, c.clone().add(new THREE.Vector3(1, 9, -9))); }
        { const u = t - v.spit; if (u >= 0 && u < 0.2) { const from = new THREE.Vector3(-16, 10, -30), to = c.clone().add(new THREE.Vector3(0, 9, -9)); const d = fxMesh("dart", G_DART, 0xff6040, 1); d.position.copy(from).lerp(to, u / 0.2); } }
        const u = t - v.fan; if (u >= 0 && u < 0.5) spinesOut(c.clone().setY(c.y + 8), 5, u, 44, COL.cyan, 0.9, 0); }
      if (variant === "B") for (const n of v.nova) { const u = t - n; if (u < 0 || u > 0.5) continue; spinesOut(c.clone().setY(c.y + 6), 12, u, 44, COL.cyan); if (n === v.nova[0]) { ring(c, 2 + u * 28, COL.cyan, 0.5 * (1 - u / 0.5)); } else ring(c, 2 + u * 28, COL.blue, 0.5 * (1 - u / 0.5)); if (u < 0.15) spr(COL.cyan, 14, 0.7, c.clone().setY(c.y + 6)); }
      if (variant === "C") { const [a, b] = v.trap; if (t >= a && t < b) { const op = Math.min(1, (t - a) / 0.15) * Math.min(1, (b - t) / 0.3); disc(c, 16, COL.cyan, 0.12 * op); ring(c, 16, COL.cyan, 0.6 * op); for (let i = 0; i < 18; i++) { const an = i / 18 * Math.PI * 2; const sp = fxMesh("spike", G_SPIKE, 0x5fe8ff, op); sp.position.set(c.x + Math.sin(an) * 15.5, 1.2 * Math.min(1, (t - a) / 0.12), c.z + Math.cos(an) * 15.5); } }
        if (t >= 0.42 && t < 0.6) spr(COL.cyan, 16, 0.6, c.clone().setY(1)); }
    }
    if (m.id === "pump") {
      if (variant === "A") { const [a, b] = v.siphon; if (t >= a && t < b) { const op = 1 - Math.max(0, (t - b + 0.2) / 0.2); (v.enemies || []).forEach((E, i) => { if (!E.venom) return; const s = enemyAt(E, a); const from = new THREE.Vector3(s.x, 9, s.z), to = c.clone().setY(c.y + 8); beam(from, to, COL.green, 0.7 * op, 1.4); const k = ((t - a) * 2.2) % 1; spr(COL.green, 2.4, 0.9, from.clone().lerp(to, k)); }); } }
      if (variant === "B") { const [a, b] = v.stunSelf; if (t >= a && t < b) for (let i = 0; i < 3; i++) { const an = t * 5 + i * 2.1; spr(0xffd21a, 1.6, 0.9, c.clone().add(new THREE.Vector3(Math.sin(an) * 2.5, 17, -8 + Math.cos(an) * 2.5))); }
        const [r0, r1] = v.rush; if (t >= r0 && t < r1) { const op = Math.min(1, (t - r0) / 0.15) * Math.min(1, (r1 - t) / 0.3); const au = fxMesh("aura", G_BALL, 0xff9b2e, 0.14 * op); au.position.copy(c).setY(c.y + 2); au.scale.set(8, 9, 15); for (let i = 1; i < 4; i++) spr(0xffb060, 3, 0.25 * op, c.clone().add(new THREE.Vector3(0, 3, 4 * i))); } }
      if (variant === "C") { const u = t - v.blast; if (u >= 0 && u < 0.55) { ring(c, 2 + u * 50, COL.blue, 0.6 * (1 - u / 0.55)); if (u < 0.3) disc(c, 25, 0x7dff9a, 0.12 * (1 - u / 0.3)); if (u < 0.2) spr(COL.blue, 16, 0.8, c.clone().setY(c.y + 6)); }
        const al = (v.enemies || []).find(E => E.ally); if (al && t > 0.7 && t < 1.2) { const s = enemyAt(al, t); spr(0x7dff9a, 6, 0.6, new THREE.Vector3(s.x, 8, s.z)); } }
    }
    if (m.id === "jets") {
      if (variant === "A") { (v.enemies || []).forEach(E => { const h = E.hits[0], u = t - h.t; if (u >= 0 && u < 0.2) { const s = enemyAt(E, t); spr(0xfff0c0, 9 * (1 - u / 0.2) + 2, 0.9, new THREE.Vector3(s.x, 9, s.z)); } }); }
      if (variant === "B") { const [a, b] = v.wake; if (t >= a) { const op = Math.min(1, (t - a) / 0.1) * Math.min(1, (b - t) / 0.6); if (op > 0) { const [, , x0, z0, x1, z1] = v.dash; const n = 14; for (let i = 0; i <= n; i++) { const p = new THREE.Vector3(x0 + (x1 - x0) * i / n, 0, z0 + (z1 - z0) * i / n); disc(p, 3.4, 0x7fd84a, 0.5 * op); if (i % 2 === 0) spr(0x9cf05a, 2.2, 0.35 * op, p.clone().setY(1 + ((t * 2 + i * 0.3) % 1) * 2)); } } } }
      if (variant === "C") { const u = t - v.bigSpit; if (u >= 0 && u < 0.27) { const E = v.enemies[0], s = enemyAt(E, t); const from = mouthNow(), to = new THREE.Vector3(s.x, 9, s.z); const d = fxMesh("dart", G_DART, COL.green, 1); d.position.copy(from).lerp(to, u / 0.26); d.scale.set(2.4, 2.4, 2.4); spr(COL.green, 4, 0.7, d.position); } }
    }
  };
};
const CLOAK_MATS = new Set();
window.HOOK_AFTER = (m, v, t) => {
  textPool.forEach(s => s.visible = false);
  drawEnemies(v, t); popHits(v, t);
  // camouflage (Ambush Blink): the dilo and its kit fade to a faint shimmer
  const cl = v.cloak && t >= v.cloak[0] && t < v.cloak[1] ? Math.min(1, (t - v.cloak[0]) / 0.15) * Math.min(1, (v.cloak[1] - t) / 0.1) : 0;
  const op = 1 - 0.85 * cl;
  const meshes = dino.parts.map(p => p.mesh).concat(KIT_BY[m.key].pieces.map(p => p.mesh));
  for (const ms of meshes) { const mt = ms.material; if (op < 1) { if (!mt.transparent || !CLOAK_MATS.has(mt)) { mt.userData.wasT = mt.transparent; mt.userData.wasO = mt.opacity; mt.transparent = true; mt.needsUpdate = true; CLOAK_MATS.add(mt); } mt.opacity = op * (mt.userData.wasO || 1); } }
  if (op >= 1) for (const mt of CLOAK_MATS) { mt.transparent = !!mt.userData.wasT; mt.opacity = mt.userData.wasO || 1; mt.needsUpdate = true; }
  if (op >= 1) CLOAK_MATS.clear();
};
const _setDilo = window.__dilo.set;
window.__dilo.set = (id, v, t, camv) => _setDilo(id, v, t, camv);
window.__dilo.MOVES = MOVES; window.__dilo.VM = VM;
cur = 0; variant = "A"; tt = 0; simV = null;
renderAll();
