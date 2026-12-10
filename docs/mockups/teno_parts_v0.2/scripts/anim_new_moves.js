// ===================== Teno Parts v0.3: Fault Line, Shock Claws, Drill Burrow (3 options each) =====================
// Units: 1 = 2 studs (GAME_SCALE 2). The Teno faces -Z. Poses use the game's TenoPose joint names and rot() convention.
const PARTS_VERSION = "0.3";
const ENEMY = 0x9b2c22;
const V3 = (x, y, z) => new THREE.Vector3(x, y, z);
function PW(name) { rig.updateMatrixWorld(true); return new THREE.Matrix4().multiplyMatrices(rig.matrixWorld, dino.byName[name].mesh.matrix); }
function PP(name) { return new THREE.Vector3().setFromMatrixPosition(PW(name)); }
const CLAW = s => PP(`Arm${s}_hoof2`);
const k01 = (tt, a, b) => clamp01((tt - a) / (b - a));
const bump = (tt, a, d) => (tt >= a && tt <= a + d) ? Math.sin(Math.PI * (tt - a) / d) : 0;
// ---- the game's Claw Slam (TenoPose 1.14) and the poses built from it
const CLAW_UP = {RootJoint: [40, 0, 0], Neck: [-12, 0, 0], Head: [-10, 0, 0], ArmR: [150, 0, 18], ArmL: [150, 0, -18], LegL: [-22, 0, 0], LegR: [-22, 0, 0], KneeL: [12, 0, 0], KneeR: [12, 0, 0], AnkleL: [10, 0, 0], AnkleR: [10, 0, 0], Tail1: [-8, 0, 0], Tail2: [-6, 0, 0], Tail3: [-4, 0, 0]};
const CLAW_DOWN = {RootJoint: [-16, 0, 0], Neck: [-6, 0, 0], Head: [6, 0, 0], ArmR: [-45, 0, -6], ArmL: [-45, 0, 6], LegL: [20, 0, 0], LegR: [-4, 0, 0], KneeL: [-18, 0, 0], KneeR: [-26, 0, 0], AnkleL: [6, 0, 0], AnkleR: [14, 0, 0], Tail1: [8, 0, 0], Tail2: [6, 0, 0], Tail3: [4, 0, 0]};
const STAB_UP = {RootJoint: [26, 0, 0], Neck: [-10, 0, 0], Head: [-8, 0, 0], ArmR: [125, 0, 14], ArmL: [125, 0, -14], LegL: [-14, 0, 0], LegR: [-14, 0, 0], KneeL: [8, 0, 0], KneeR: [8, 0, 0], Tail1: [-6, 0, 0], Tail2: [-4, 0, 0]};
const STAB_DN = {RootJoint: [-24, 0, 0], Neck: [-14, 0, 0], Head: [10, 0, 0], ArmR: [-70, 0, -4], ArmL: [-70, 0, 4], LegL: [18, 0, 0], LegR: [4, 0, 0], KneeL: [-14, 0, 0], KneeR: [-20, 0, 0], AnkleL: [6, 0, 0], AnkleR: [12, 0, 0], Tail1: [10, 0, 0], Tail2: [6, 0, 0]};
const STOMP_UP = {RootJoint: [44, 0, 0], Neck: [-14, 0, 0], Head: [-10, 0, 0], ArmR: [140, 0, 10], ArmL: [140, 0, -10], LegL: [-24, 0, 0], LegR: [-24, 0, 0], KneeL: [10, 0, 0], KneeR: [10, 0, 0], AnkleL: [8, 0, 0], AnkleR: [8, 0, 0], Tail1: [-8, 0, 0], Tail2: [-6, 0, 0]};
const STOMP_DN = {RootJoint: [-20, 0, 0], Neck: [-10, 0, 0], Head: [8, 0, 0], ArmR: [-60, 0, -4], ArmL: [-60, 0, 4], LegL: [16, 0, 0], LegR: [6, 0, 0], KneeL: [-18, 0, 0], KneeR: [-22, 0, 0], AnkleL: [8, 0, 0], AnkleR: [12, 0, 0], Tail1: [10, 0, 0], Tail2: [8, 0, 0]};
const STOMP_BOUNCE = plus(STOMP_DN, {RootJoint: [8, 0, 0], KneeL: [-10, 0, 0], KneeR: [-10, 0, 0], ArmL: [16, 0, 0], ArmR: [16, 0, 0]});
const RIP_PULL = {RootJoint: [-14, 0, 0], Neck: [-10, 0, 0], Head: [6, 0, 0], ArmR: [-18, 0, 0], ArmL: [-18, 0, 0], LegL: [22, 0, 0], LegR: [10, 0, 0], KneeL: [-22, 0, 0], KneeR: [-26, 0, 0], Tail1: [6, 0, 0]};
const FLEX = {RootJoint: [8, 0, 0], Neck: [-8, 0, 0], Head: [-6, 0, 0], ArmR: [70, 0, 24], ArmL: [70, 0, -24], LegL: [-6, 0, 0], LegR: [-6, 0, 0]};
const CROSS = {RootJoint: [6, 0, 0], Neck: [-10, 0, 0], Head: [-6, 0, 0], ArmR: [62, 0, 36], ArmL: [62, 0, -36], LegL: [-4, 0, 0], LegR: [-4, 0, 0]};
const CLAP = {RootJoint: [32, 0, 0], Neck: [-16, 0, 0], Head: [-14, 0, 0], ArmR: [168, 0, 34], ArmL: [168, 0, -34], LegL: [-20, 0, 0], LegR: [-20, 0, 0], KneeL: [10, 0, 0], KneeR: [10, 0, 0], Tail1: [-6, 0, 0]};
const CHIN = {RootJoint: [-8, 0, 0], Neck: [-12, 0, 0], Head: [-6, 0, 0], ArmR: [85, 0, 22], ArmL: [85, 0, -22], LegL: [22, 0, 0], LegR: [22, 0, 0], KneeL: [-30, 0, 0], KneeR: [-30, 0, 0], AnkleL: [18, 0, 0], AnkleR: [18, 0, 0]};
const DIVE = {RootJoint: [-45, 0, 0], Neck: [-20, 0, 0], Head: [-6, 0, 0], ArmR: [95, 0, 22], ArmL: [95, 0, -22], LegL: [-40, 0, 0], LegR: [-40, 0, 0], KneeL: [14, 0, 0], KneeR: [14, 0, 0], AnkleL: [-10, 0, 0], AnkleR: [-10, 0, 0], Tail1: [8, 0, 0], Tail2: [8, 0, 0]};
const BORE = {RootJoint: [-30, 0, 0], Neck: [-22, 0, 0], Head: [-10, 0, 0], ArmR: [95, 0, 22], ArmL: [95, 0, -22], LegL: [30, 0, 0], LegR: [-10, 0, 0], KneeL: [-20, 0, 0], KneeR: [-10, 0, 0]};
const BURST_UP = {RootJoint: [50, 0, 0], Neck: [10, 0, 0], Head: [-6, 0, 0], ArmR: [120, 0, 10], ArmL: [120, 0, -10], LegL: [-20, 0, 0], LegR: [-20, 0, 0], Tail1: [10, 0, 0], Tail2: [8, 0, 0]};

// ---- materials + pools (fx children are hidden at the start of every frame by fxOff)
const GLOWM = (c, o) => new THREE.MeshBasicMaterial({color: c, transparent: true, opacity: o === undefined ? 1 : o, blending: THREE.AdditiveBlending, depthWrite: false});
const M_CRACK = new THREE.MeshLambertMaterial({color: 0x2a1d12}), M_DIRT = new THREE.MeshLambertMaterial({color: 0x6b5236, map: studTex});
const M_ROCK = [0x7d7466, 0x8f8574, 0x6a6256].map(c => new THREE.MeshLambertMaterial({color: c, map: studTex}));
const M_STEEL = new THREE.MeshPhongMaterial({color: 0xa9b2bc, specular: 0xffffff, shininess: 90}), M_DARK = new THREE.MeshPhongMaterial({color: 0x2b2f36, shininess: 30});
const pool = (n, geo, mat) => Array.from({length: n}, () => mk(geo, Array.isArray(mat) ? mat[Math.floor(Math.random() * mat.length)] : mat));
const P_CRACK = pool(70, BOX, M_CRACK), P_HOT = pool(70, BOX, GLOWM(0xff6a1a)), P_CORE = pool(70, BOX, GLOWM(0xffd08a));
const ROCKG = new THREE.DodecahedronGeometry(1, 0), P_ROCK = pool(40, BOX, M_ROCK), P_CHUNK = pool(40, ROCKG, M_ROCK);
const P_SPARK = pool(60, BOX, GLOWM(0xffb050)), P_BOLT = pool(160, CYL, GLOWM(0x9fe6ff)), P_BOLTC = pool(80, CYL, GLOWM(0xffffff));
const P_GLOW = pool(6, BALL, GLOWM(0x6fd6ff, 0.9)), P_FLASH = pool(4, BALL, GLOWM(0xfff1c8, 0.9));
const RING = (c) => { const m = mk(new THREE.RingGeometry(0.85, 1, 56), GLOWM(c, 0.9)); m.material.side = THREE.DoubleSide; return m; };
const P_RING = [RING(0xffb060), RING(0x7fe9ff), RING(0x7fe9ff), RING(0xffe0a0)];
const P_DISC = pool(4, new THREE.CircleGeometry(1, 28), new THREE.MeshBasicMaterial({color: 0x15110d, transparent: true, opacity: 0.85, depthWrite: false}));
const P_MOUND = pool(2, BALL, M_DIRT), P_FUR = pool(60, BOX, new THREE.MeshLambertMaterial({color: 0x3b2c1c}));
const P_TIP = pool(2, new THREE.ConeGeometry(0.5, 1.4, 12), M_STEEL), P_PILLAR = pool(1, BOX, M_ROCK[1]), P_RIM = pool(1, new THREE.TorusGeometry(1.3, 0.25, 6, 20), M_DIRT);
let iCrack, iHot, iCore, iRock, iChunk, iSpark, iBolt, iBoltC, iGlow, iFlash, iRing, iDisc, iFur;
function poolsReset() { iCrack = iHot = iCore = iRock = iChunk = iSpark = iBolt = iBoltC = iGlow = iFlash = iRing = iDisc = iFur = 0; }
const take = (P, i) => P[i % P.length];
function strip(P, idx, a, b, w, h, y, op) { const m = take(P, idx); m.visible = true; const d = b.clone().sub(a); m.position.copy(a).add(b).multiplyScalar(0.5).setY(y); m.rotation.set(0, Math.atan2(d.x, d.z), 0); m.scale.set(w, h, d.length() + w * 0.4); if (op !== undefined && m.material.transparent) m.material.opacity = op; return m; }
function glowBall(P, i, pos, r, op) { const m = take(P, i); m.visible = true; m.position.copy(pos); m.scale.setScalar(r); m.material.opacity = op === undefined ? 0.9 : op; }
function ringAt(i, pos, r, op, vertical, color) { const m = take(P_RING, i); m.visible = op > 0.01; m.position.copy(pos); m.scale.setScalar(r); m.material.opacity = op; if (color) m.material.color.setHex(color); m.rotation.set(vertical ? 0 : -Math.PI / 2, 0, 0); }
function bolt(a, b, n, jag, seed, th, core) { // jagged lightning from a to b
  const d = b.clone().sub(a), side = d.clone().cross(UP); if (side.length() < 1e-3) side.set(1, 0, 0); side.normalize(); const up2 = d.clone().cross(side).normalize();
  let prev = a.clone(); let r = seed * 9301 + 49297;
  const rnd = () => { r = (r * 9301 + 49297) % 233280; return r / 233280 - 0.5; };
  for (let i = 1; i <= n; i++) { const u = i / n, j = jag * Math.sin(Math.PI * u); const p = a.clone().addScaledVector(d, u).addScaledVector(side, rnd() * 2 * j).addScaledVector(up2, rnd() * 2 * j); if (i === n) p.copy(b);
    setSeg(take(P_BOLT, iBolt++), prev, p, th * 1.8); if (core) setSeg(take(P_BOLTC, iBoltC++), prev, p, th * 0.7); prev = p; }
}
function sparks(center, k, n, speed, color, seed) { if (k <= 0 || k >= 1) return; for (let i = 0; i < n; i++) { const m = take(P_SPARK, iSpark++); m.visible = true; m.material.color.setHex(color);
  const a = (i * 2.399 + seed) % (Math.PI * 2), sp = speed * (0.6 + (i % 4) * 0.15); const t2 = k * 0.6;
  m.position.set(center.x + Math.cos(a) * sp * t2, center.y + (5 * t2 - 9 * t2 * t2) * (0.7 + (i % 3) * 0.2) + 0.3, center.z + Math.sin(a) * sp * t2); m.scale.set(0.12, 0.12, 0.35); m.lookAt(center); m.material.opacity = 1 - k; } }
function rockUp(pos, h, w, k, tilt, seed) { // a slab bursting out of the ground: k 0..1 over its life
  if (k <= 0 || k >= 1) return; const m = take(P_ROCK, iRock++); m.visible = true;
  const rise = k < 0.12 ? easeOut(k / 0.12) * 1.12 : (k < 0.2 ? 1.12 - 0.12 * (k - 0.12) / 0.08 : (k > 0.72 ? 1 - easeIn((k - 0.72) / 0.28) : 1));
  m.scale.set(w, h, w * 1.1); m.position.set(pos.x, -h * 0.5 + rise * h * 0.85, pos.z); m.rotation.set(tilt[0], seed, tilt[2]); }
function chunks(center, k, n, speed, seed) { if (k <= 0 || k >= 1) return; for (let i = 0; i < n; i++) { const m = take(P_CHUNK, iChunk++); m.visible = true;
  const a = (i * 2.4 + seed) % (Math.PI * 2), t2 = k * 0.9, sp = speed * (0.5 + (i % 3) * 0.25);
  m.position.set(center.x + Math.cos(a) * sp * t2, Math.max(0.2, center.y + 6 * t2 - 10 * t2 * t2), center.z + Math.sin(a) * sp * t2); m.scale.setScalar(0.25 + (i % 3) * 0.1); m.rotation.set(t2 * 9 + i, t2 * 7, 0); } }
const NUMS = {d15: label("15", "#ffd23c"), slow: label("SLOWED 40%", "#ffd23c", 448), d20: label("20", "#7fe9ff"), d20b: label("20", "#7fe9ff"), stun: label("STUNNED", "#7fe9ff", 384), stunb: label("STUNNED", "#7fe9ff", 384),
  sh3: label("SHOCK x3", "#7fe9ff", 384), sh2: label("SHOCK x2", "#7fe9ff", 384), sh1: label("SHOCK x1", "#7fe9ff", 384), d10: label("10", "#ffd23c"), up: label("KNOCKED UP", "#ffd23c", 448), imm: label("IMMUNE", "#7fe9ff", 320), tap: label("TAP: UP", "#ffffff", 320)};
function tag(s, pos, on) { s.visible = on; if (on) { s.position.copy(pos); s.material.opacity = 1; } }
function raptorHit(z, tHit, tt, o) { o = o || {}; const k = tt - tHit; const lift = o.lift ? o.lift(k) : 0;
  raptorPose({pos: V3(0.4, lift, z + (k > 0 ? Math.min(1, k * 6) * (o.push || 0.8) : 0)), yaw: Math.PI, run: tt * 3, runAmt: 0.12, flash: k > 0 && k < 0.1, color: ENEMY, spin: k > 0 && k < 0.5 && o.jitter ? [Math.sin(tt * 60) * 0.06, 0, Math.sin(tt * 47) * 0.08] : undefined}); }

// ---- the drill: 3 wedge pieces of one cone (snout, left forearm, right forearm)
const WEDGE = i => new THREE.ConeGeometry(0.62, 1.9, 14, 1, false, i * Math.PI * 2 / 3, Math.PI * 2 / 3);
const DRILL = [0, 1, 2].map(i => { const g = new THREE.Group(); const w = new THREE.Mesh(WEDGE(i), M_STEEL); g.add(w);
  const band = new THREE.Mesh(new THREE.CylinderGeometry(0.66, 0.66, 0.16, 14, 1, true, i * Math.PI * 2 / 3, Math.PI * 2 / 3), GLOWM(0xff8a2b)); band.material.side = THREE.DoubleSide; band.position.y = -0.85; g.add(band);
  const ridge = new THREE.Mesh(new THREE.BoxGeometry(0.06, 1.6, 0.1), M_DARK); ridge.position.set(Math.sin(i * Math.PI * 2 / 3 + 1) * 0.32, 0, Math.cos(i * Math.PI * 2 / 3 + 1) * 0.32); ridge.rotation.z = 0.35; g.add(ridge);
  g.visible = false; scene.add(g); return g; });
const COILS = []; // Coil Gauntlets: 3 rings per forearm
for (const s of ["L", "R"]) for (let k = 0; k < 3; k++) { const g = new THREE.Group(); const band = new THREE.Mesh(new THREE.TorusGeometry(0.78 - 0.06 * k, 0.12, 8, 28), M_DARK); const core = new THREE.Mesh(new THREE.TorusGeometry(0.78 - 0.06 * k, 0.17, 8, 28), GLOWM(0x6fd6ff, 0.95)); g.add(band); g.add(core); g.visible = false; scene.add(g); COILS.push({s, k, g, core}); }
const NEW_PARTS = {drill: 0, coils: 0, coilsLit: 0, drillU: 0, drillSpin: 0};
function headDir() { return PP("Head_beak").sub(PP("Head_cranium")).normalize(); }
function placeDrill() {
  for (const g of DRILL) g.visible = NEW_PARTS.drill > 0 && rig.visible;
  if (!NEW_PARTS.drill || !rig.visible) return;
  const dir = headDir(), tipBase = PP("Head_beak").addScaledVector(dir, 0.75);
  const qa = new THREE.Quaternion().setFromUnitVectors(UP, dir), spin = new THREE.Quaternion().setFromAxisAngle(UP, NEW_PARTS.drillSpin);
  const rest = [{p: PP("Head_top").addScaledVector(dir, -0.2).add(V3(0, 0.45, 0)), d: dir},
    ...["L", "R"].map(s => { const a = PP(`Arm${s}_fore`), b = PP(`Arm${s}_hoof2`), d = b.clone().sub(a).normalize(), out = PP(`Arm${s}_fore`).sub(PP("Torso_chest")).setY(0).normalize(); return {p: a.addScaledVector(out, 0.35), d}; })];
  const u = NEW_PARTS.drillU;
  DRILL.forEach((g, i) => { const r = rest[i], qr = new THREE.Quaternion().setFromUnitVectors(UP, r.d);
    g.position.copy(r.p).lerp(tipBase, u); g.quaternion.copy(qr).slerp(qa.clone().multiply(spin), u); g.scale.setScalar(1); });
}
function placeCoils() {
  for (const c of COILS) { c.g.visible = NEW_PARTS.coils > 0 && rig.visible; if (!c.g.visible) continue;
    const a = PP(`Arm${c.s}_fore`), b = PP(`Arm${c.s}_hand`), d = b.clone().sub(a).normalize();
    c.g.position.copy(a).lerp(b, 0.1 + 0.3 * c.k); c.g.quaternion.setFromUnitVectors(V3(0, 0, 1), d);
    const lit = c.k < NEW_PARTS.coilsLit; c.core.visible = lit; c.g.rotateZ(lit ? t * 8 : 0); }
}
window.afterEquip = () => { placeDrill(); placeCoils(); };

// ---- shared scene pieces
const PR = 0.3; // the press
const Z_CLAW = -4.5, LINE = 20, LSPEED = 50; // claws bite in 9 studs ahead; the line runs 40 studs at 100 studs/s
const RZ_F = Z_CLAW - 11; // the raptor stands 22 studs past the claws
function faultCommon(tt, tHit) { // raptor + numbers for Fault Line
  const tReach = tHit + 11 / LSPEED;
  return tReach;
}
const VM = {};
// ===================== FAULT LINE =====================
const FA_X = Array.from({length: 17}, (_, i) => i === 0 ? 0 : (i % 2 ? 1 : -1) * (0.25 + ((i * 37) % 10) / 30));
VM.fault = {
  A: {name: "A · Molten Crack", sub: "claws stab in, one glowing crack races ahead", len: 2.6, timing: "rear 0.30 s · hit 0.45 s",
    ref: "Earth-split attacks: Monster Hunter's Brachydios slam, Overwatch Doomfist's Seismic Slam crack.",
    phases: [[0, PR, "Ready"], [PR, PR + 0.3, "Rears up, claws high"], [PR + 0.3, PR + 0.45, "Drives both claws into the ground"], [PR + 0.45, PR + 0.85, "The crack races 40 studs ahead"], [PR + 0.66, 2.6, "Hit · 15 · SLOWED 40%"]],
    notes: ["One clean read: a single hot line you can follow with your eye.", "Lightest on screen of the three."],
    update(tt) { const A0 = IDLE(tt), th = PR + 0.45; pose(AT(tt, [[PR, A0], [PR + 0.3, STAB_UP, sm2], [th, STAB_DN, easeIn], [PR + 0.75, STAB_DN], [PR + 1.4, A0, sm2]]));
      const d = clamp01((tt - th) * LSPEED / LINE) * LINE;
      for (let k = 0; k < 16; k++) { const za = Z_CLAW - LINE * k / 16, zb = Z_CLAW - LINE * (k + 1) / 16; if (Z_CLAW - zb > d) break;
        const a = V3(FA_X[k], 0, za), b = V3(FA_X[k + 1], 0, zb), age = tt - (th + (Z_CLAW - zb) / LSPEED);
        strip(P_CRACK, iCrack++, a, b, 1.0 - 0.3 * k / 16, 0.04, 0.02); strip(P_HOT, iHot++, a, b, 0.5, 0.05, 0.05, clamp01(1 - age / 0.7)); strip(P_CORE, iCore++, a, b, 0.2, 0.06, 0.07, clamp01(1 - age / 0.3));
        if (k % 3 === 0) sparks(b, age / 0.5, 4, 3, 0xffa040, k); }
      if (tt > th && d < LINE) glowBall(P_FLASH, iFlash++, V3(0, 0.3, Z_CLAW - d), 0.8, 0.95);
      if (tt > th) { ringAt(iRing++, V3(0, 0.05, Z_CLAW), 0.5 + 4 * easeOut(k01(tt, th, th + 0.4)), 0.8 * (1 - k01(tt, th, th + 0.4)), false, 0xffb060); puffs(V3(0, 0, Z_CLAW), k01(tt, th, th + 0.8), 2.5, 8); }
      const tr = th + 11 / LSPEED; raptorHit(RZ_F, tr, tt);
      pop(NUMS.d15, V3(0, 3, RZ_F), k01(tt, tr, tr + 1.1)); pop(NUMS.slow, V3(0, 4.4, RZ_F), k01(tt, tr + 0.1, tr + 1.3)); }},
  B: {name: "B · Rock Wave", sub: "forefeet stomp, rock slabs burst up down the line", len: 2.8, timing: "rear 0.32 s · stomp 0.45 s",
    ref: "Earth wave / Fissure: Dota's Earthshaker Fissure, Hearthstone-style rock wall bursts.",
    phases: [[0, PR, "Ready"], [PR, PR + 0.32, "Rears high"], [PR + 0.32, PR + 0.45, "Stamps both forefeet down"], [PR + 0.45, PR + 0.85, "Rock slabs burst up one after another, 40 studs"], [PR + 0.67, 2.8, "Hit · the raptor is popped up · 15 · SLOWED 40%"]],
    notes: ["The heaviest, most physical look: reads as a bruiser.", "Slabs block the view a little for a second (they sink back)."],
    update(tt) { const A0 = IDLE(tt), th = PR + 0.45; pose(AT(tt, [[PR, A0], [PR + 0.32, STOMP_UP, sm2], [th, STOMP_DN, easeIn], [th + 0.08, STOMP_BOUNCE, easeOut], [th + 0.22, STOMP_DN, sm2], [PR + 1.5, A0, sm2]]));
      for (let k = 0; k < 14; k++) { const dz = LINE * (k + 0.5) / 14, tk = th + dz / LSPEED, kk = (tt - tk) / 0.9;
        for (const s of [1, -1]) rockUp(V3(s * (1.1 + ((k * 13) % 5) / 10), 0, Z_CLAW - dz), 4.0 - 1.2 * k / 14, 1.6 + ((k * 7) % 4) / 8, kk, [0, 0, s * (0.25 + ((k * 3) % 4) / 20)], k * 1.7 + s);
        strip(P_CRACK, iCrack++, V3(0, 0, Z_CLAW - dz + 0.8), V3(0, 0, Z_CLAW - dz - 0.8), 0.7, 0.04, 0.02); if (kk > 0 && kk < 1) puffs(V3(0, 0, Z_CLAW - dz), kk, 1.5, 2); chunks(V3(0, 0.5, Z_CLAW - dz), kk * 1.4, 2, 3, k); }
      if (tt > th) { ringAt(iRing++, V3(0, 0.05, Z_CLAW + 0.5), 0.6 + 6 * easeOut(k01(tt, th, th + 0.5)), 0.7 * (1 - k01(tt, th, th + 0.5)), false, 0xffe0a0); puffs(V3(0, 0, Z_CLAW + 0.5), k01(tt, th, th + 0.9), 4, 10); }
      const tr = th + 11 / LSPEED; raptorHit(RZ_F, tr, tt, {lift: k => 1.6 * bump(k, 0, 0.5), push: 0.4});
      pop(NUMS.d15, V3(0, 3.5, RZ_F), k01(tt, tr, tr + 1.1)); pop(NUMS.slow, V3(0, 4.9, RZ_F), k01(tt, tr + 0.1, tr + 1.3)); }},
  C: {name: "C · Claw Rip", sub: "claws stab in and rip back, three molten furrows", len: 2.6, timing: "rear 0.28 s · stab 0.40 s · rip to 0.62 s",
    ref: "Wolverine / Monster Hunter Nargacuga claw rakes that leave burning ground.",
    phases: [[0, PR, "Ready"], [PR, PR + 0.28, "Rears up"], [PR + 0.28, PR + 0.4, "Stabs both claws in"], [PR + 0.4, PR + 0.62, "Rips them back: three furrows tear forward"], [PR + 0.67, 2.6, "Hit · 15 · SLOWED 40%"]],
    notes: ["Ties straight into the Claw Slam look (claws do everything).", "Three lines read as wider than one, though it hits the same strip."],
    update(tt) { const A0 = IDLE(tt), th = PR + 0.45; pose(AT(tt, [[PR, A0], [PR + 0.28, STAB_UP, sm2], [PR + 0.4, STAB_DN, easeIn], [PR + 0.62, RIP_PULL, sm2], [PR + 1.4, A0, sm2]]));
      rig.position.z = 0.4 * k01(tt, PR + 0.4, PR + 0.62) * (1 - k01(tt, PR + 1.0, PR + 1.4));
      const d = clamp01((tt - th) * LSPEED / LINE) * LINE;
      for (const lx of [-1.1, 0, 1.1]) for (let k = 0; k < 14; k++) { const za = Z_CLAW - LINE * k / 14, zb = Z_CLAW - LINE * (k + 1) / 14; if (Z_CLAW - zb > d) break;
        const wob = i => lx + Math.sin(i * 1.7 + lx * 3) * 0.08, a = V3(wob(k), 0, za), b = V3(wob(k + 1), 0, zb), age = tt - (th + (Z_CLAW - zb) / LSPEED), tp = 1 - 0.4 * k / 14;
        strip(P_CRACK, iCrack++, a, b, 0.8 * tp, 0.04, 0.02); strip(P_HOT, iHot++, a, b, 0.45 * tp, 0.05, 0.05, clamp01(1 - age / 1.0)); strip(P_CORE, iCore++, a, b, 0.18 * tp, 0.06, 0.07, clamp01(1 - age / 0.35));
        if (k % 4 === 1) sparks(b, age / 0.5, 3, 2.5, 0xff7a2a, k + lx); }
      if (tt > th) smoke(V3(0, 0.5, Z_CLAW - 6), V3(0, 1, 0), k01(tt, th + 0.2, th + 1.6), 6, 2);
      const tr = th + 11 / LSPEED; raptorHit(RZ_F, tr, tt);
      pop(NUMS.d15, V3(0, 3, RZ_F), k01(tt, tr, tr + 1.1)); pop(NUMS.slow, V3(0, 4.4, RZ_F), k01(tt, tr + 0.1, tr + 1.3)); }},
};
// ===================== SHOCK CLAWS =====================
const SW = 0.22, SS = 0.14, SR = 0.30, SL = SW + SS + SR, S1 = 1.05, S2 = 1.85; // two Claw Slams after the charge
function slamPose(tt, base) { let P = base;
  for (const s0 of [S1, S2]) if (tt >= s0 && tt < s0 + SL + 0.05) P = AT(tt, [[s0, base], [s0 + SW, CLAW_UP, sm2], [s0 + SW + SS, CLAW_DOWN, easeIn], [s0 + SW + SS + 0.06, mix({}, CLAW_DOWN, 0.9)], [s0 + SL, base, sm2]]);
  return P; }
function lungeZ(tt) { return -4 * (sm2(k01(tt, S1 + SW, S1 + SW + SS)) + sm2(k01(tt, S2 + SW, S2 + SW + SS))); }
const H1 = S1 + SW + SS, H2 = S2 + SW + SS, RZ_S = -10;
function shockRaptor(tt, extra) { const k1 = tt - H1, k2 = tt - H2; const push = (k1 > 0 ? Math.min(1, k1 * 8) : 0) * 2.2 + (k2 > 0 ? Math.min(1, k2 * 8) : 0) * 2.2;
  const jit = (k1 > 0 && k1 < 0.4) || (k2 > 0 && k2 < 0.4); raptorPose({pos: V3(0.4, extra || 0, RZ_S - push), yaw: Math.PI, run: tt * 3, runAmt: jit ? 0 : 0.12, flash: (k1 > 0 && k1 < 0.1) || (k2 > 0 && k2 < 0.1), color: ENEMY, spin: jit ? [Math.sin(tt * 70) * 0.08, 0, Math.sin(tt * 53) * 0.1] : undefined});
  return V3(0.4, 2.6, RZ_S - push); }
function shockNums(tt, chest) { pop(NUMS.d20, chest, k01(tt, H1, H1 + 1.0)); pop(NUMS.stun, chest.clone().add(V3(0, 1.3, 0)), k01(tt, H1 + 0.08, H1 + 1.0));
  pop(NUMS.d20b, chest, k01(tt, H2, H2 + 1.0)); pop(NUMS.stunb, chest.clone().add(V3(0, 1.3, 0)), k01(tt, H2 + 0.08, H2 + 1.0));
  const head = V3(0, 9.5, rig.position.z + 1); tag(NUMS.sh3, head, tt > PR + 0.35 && tt < H1); tag(NUMS.sh2, head, tt >= H1 && tt < H2); tag(NUMS.sh1, head, tt >= H2 && tt < 3.0); }
VM.shock = {
  A: {name: "A · Static Claws", sub: "sparks crawl over the hands, lightning into the target", len: 3.1, timing: "charge 0.45 s · then 3 shocked slams",
    ref: "Charged-fist buffs: Overwatch Brigitte's Inspire glow, Smash Bros Pikachu sparks.",
    phases: [[0, PR, "Ready"], [PR, PR + 0.45, "Flexes the claws: they charge with blue sparks · SHOCK x3"], [S1, H1, "Claw Slam"], [H1, H1 + 0.3, "Lightning from the claws into the target · 20 · STUNNED"], [S2, H2, "Next Claw Slam"], [H2, 3.1, "Shocked again · SHOCK x1 left"]],
    notes: ["Smallest change to the Teno itself: the effect lives on the claws.", "The sparks are small from the player camera; the bolts on hit are the big read."],
    update(tt) { const A0 = IDLE(tt); let P = AT(tt, [[PR, A0], [PR + 0.3, FLEX, sm2], [PR + 0.45, plus(FLEX, {ArmL: [8, 0, 0], ArmR: [8, 0, 0]})], [PR + 0.7, A0, sm2]]); pose(slamPose(tt, P)); rig.position.z = lungeZ(tt);
      const chest = shockRaptor(tt);
      if (tt > PR + 0.25) for (const s of ["L", "R"]) { const c = CLAW(s); glowBall(P_GLOW, iGlow++, c, 0.55 + 0.15 * Math.sin(tt * 40 + (s === "L" ? 0 : 2)), 0.85);
        for (let j = 0; j < 2; j++) bolt(c, c.clone().add(V3(Math.sin(tt * 31 + j * 3) * 0.9, 0.6 + 0.5 * Math.sin(tt * 23 + j), Math.cos(tt * 27 + j) * 0.7)), 3, 0.25, Math.floor(tt * 30) + j, 0.05); }
      for (const h of [H1, H2]) if (tt > h && tt < h + 0.22) { for (let j = 0; j < 3; j++) bolt(CLAW(j % 2 ? "R" : "L"), chest.clone().add(V3(0, (j - 1) * 0.4, 0)), 7, 0.7, Math.floor(tt * 40) + j, 0.12, true); glowBall(P_FLASH, iFlash++, chest, 2.0 * (1 - (tt - h) / 0.22), 0.8); }
      for (const h of [H1, H2]) sparks(chest, (tt - h) / 0.5, 8, 6, 0x7fe9ff, h * 10);
      shockNums(tt, chest.clone().add(V3(0, 1, 0))); }},
  B: {name: "B · Coil Gauntlets", sub: "3 coil rings per forearm light up; each hit spends one", len: 3.1, timing: "charge 0.45 s · then 3 shocked slams",
    ref: "Charge-meter-on-the-weapon: Monster Hunter Charge Blade phials, Titanfall Ion core rings.",
    phases: [[0, PR, "Ready"], [PR, PR + 0.45, "Crosses the forearms: 3 coils spin up and light one by one"], [S1, H1, "Claw Slam"], [H1, H1 + 0.3, "A coil discharges: a shock ring bursts round the target · 20 · STUNNED"], [S2, H2, "Next Claw Slam"], [H2, 3.1, "Another coil spent · 1 left"]],
    notes: ["The charges you have left are visible on the Teno itself, no UI needed.", "Adds a new look piece on the forearms (3 rings each)."],
    update(tt) { const A0 = IDLE(tt); let P = AT(tt, [[PR, A0], [PR + 0.25, CROSS, sm2], [PR + 0.45, CROSS], [PR + 0.7, A0, sm2]]); pose(slamPose(tt, P)); rig.position.z = lungeZ(tt);
      NEW_PARTS.coils = 1; NEW_PARTS.coilsLit = tt < PR + 0.15 ? 0 : tt < PR + 0.25 ? 1 : tt < PR + 0.35 ? 2 : tt < H1 ? 3 : tt < H2 ? 2 : 1;
      const chest = shockRaptor(tt);
      for (const h of [H1, H2]) { const k = (tt - h) / 0.45; if (k > 0 && k < 1) { ringAt(iRing++, V3(chest.x, 0.1, chest.z), 0.5 + 6 * easeOut(k), 0.95 * (1 - k), false, 0x7fe9ff); ringAt(iRing++, chest, 0.4 + 3.5 * easeOut(k), 0.9 * (1 - k), true, 0x7fe9ff);
        if (k < 0.5) for (let j = 0; j < 5; j++) { const a = j * 1.26 + h; bolt(chest, chest.clone().add(V3(Math.sin(a) * 2.6, Math.cos(a * 1.7) * 1.4, Math.cos(a) * 1.4)), 4, 0.45, Math.floor(tt * 30) + j, 0.08); }
        if (k < 0.3) { bolt(CLAW("L"), chest, 6, 0.6, Math.floor(tt * 40), 0.1, true); glowBall(P_FLASH, iFlash++, chest, 1.8 * (1 - k / 0.3), 0.8); } }
        sparks(chest, (tt - h) / 0.5, 8, 6, 0x7fe9ff, h * 10); }
      shockNums(tt, chest.clone().add(V3(0, 1, 0))); }},
  C: {name: "C · Thunder Clap", sub: "claps overhead; each hit calls lightning from the sky", len: 3.2, timing: "clap 0.30 s · then 3 shocked slams",
    ref: "Called strikes: Thor's hammer, Overwatch Zeus-style sky bolts, Smash Pikachu Thunder.",
    phases: [[0, PR, "Ready"], [PR, PR + 0.3, "Rears and claps the claws together overhead · a big flash"], [PR + 0.3, S1, "An arc stays strung between the claws"], [S1, H1, "Claw Slam"], [H1, H1 + 0.3, "Lightning strikes from the sky onto the target · 20 · STUNNED"], [S2, 3.2, "Again"]],
    notes: ["The loudest, most readable hit: you can see it across the map.", "The sky bolt is far from the claws, so it reads as magic more than mecha."],
    update(tt) { const A0 = IDLE(tt); let P = AT(tt, [[PR, A0], [PR + 0.22, plus(CLAP, {ArmL: [0, 0, 10], ArmR: [0, 0, -10]}), sm2], [PR + 0.3, CLAP, easeIn], [PR + 0.4, CLAP], [PR + 0.7, A0, sm2]]); pose(slamPose(tt, P)); rig.position.z = lungeZ(tt);
      const chest = shockRaptor(tt);
      const tc = PR + 0.3; if (tt > tc && tt < tc + 0.35) { const mid = CLAW("L").add(CLAW("R")).multiplyScalar(0.5), k = (tt - tc) / 0.35; glowBall(P_FLASH, iFlash++, mid, 2.8 * (1 - k), 0.9); ringAt(iRing++, mid, 0.4 + 4 * easeOut(k), 0.9 * (1 - k), true, 0x7fe9ff); sparks(mid, k, 10, 7, 0x9fe6ff, 3); }
      if (tt > tc && tt < H2 + 0.3) for (let j = 0; j < 2; j++) bolt(CLAW("L").add(V3(0, 0.2, 0)), CLAW("R").add(V3(0, 0.2, 0)), 6, 0.45, Math.floor(tt * 25) + j * 7, j ? 0.05 : 0.09, !j);
      for (const h of [H1, H2]) { const k = (tt - h) / 0.5; const g = V3(chest.x, 0.05, chest.z);
        if (k > -0.05 && k < 0.25) { bolt(g.clone().add(V3(1.5, 26, -1)), chest.clone().add(V3(0, 1.2, 0)), 10, 1.6, Math.floor(tt * 30), 0.28, true); bolt(g.clone().add(V3(1.5, 26, -1)).lerp(chest, 0.5), g.clone().add(V3(3, 0, 1)), 5, 0.8, Math.floor(tt * 30) + 5, 0.1); glowBall(P_FLASH, iFlash++, chest, 3 * (1 - clamp01(k / 0.25)), 0.85); }
        if (k > 0 && k < 1) { ringAt(iRing++, g, 0.5 + 6 * easeOut(k), 0.9 * (1 - k), false, 0x9fe6ff); }
        if (k > 0 && k < 2.5) { const d = take(P_DISC, iDisc++); d.visible = true; d.position.copy(g).setY(0.03); d.rotation.set(-Math.PI / 2, 0, 0); d.scale.setScalar(1.6); }
        sparks(chest, k, 10, 7, 0x9fe6ff, h * 10); }
      shockNums(tt, chest.clone().add(V3(0, 1, 0))); }},
};
// ===================== DRILL BURROW =====================
const DA = 0.35, DTD = 0.85, DUN = 0.9, DTS = DTD + DUN, DSPD = 37; // 74 studs/s
const T0 = PR; // the press
function dZ(t2) { if (t2 < DTD) return -5 * sm2(k01(t2, DA, DTD)); if (t2 < DTS) return -5 - DSPD * (t2 - DTD); return -5 - DSPD * DUN - 1 * sm2(k01(t2, DTS, DTS + 0.3)); }
const ZS = dZ(DTS + 1), RZ_D = ZS - 4;
function drillBase(tt, o) { // o: {hop, roll, bore}
  const t2 = tt - T0, A0 = IDLE(tt);
  NEW_PARTS.drill = 1;
  NEW_PARTS.drillU = t2 < 0 ? 0 : t2 < DA ? sm2(t2 / DA) : t2 < DTS + 0.3 ? 1 : 1 - sm2(k01(t2, DTS + 0.3, DTS + 0.6));
  NEW_PARTS.drillSpin = t2 > DA * 0.6 && t2 < DTS + 0.3 ? t2 * 40 : 0;
  rig.position.z = t2 < 0 ? 0 : dZ(t2);
  let y = 0;
  if (o.bore) y = t2 < DA ? 0 : t2 < DTD + 0.1 ? -4 * sm2(k01(t2, DA, DTD + 0.1)) : t2 < DTS ? -4 : -4 + 6 * easeOut(k01(t2, DTS, DTS + 0.2)) - 2 * sm2(k01(t2, DTS + 0.2, DTS + 0.45));
  else y = t2 < DA ? 0 : t2 < DTD ? 3.5 * Math.sin(Math.PI * k01(t2, DA, DTD + 0.12)) - 3 * easeIn(k01(t2, DTD - 0.1, DTD)) : t2 < DTS ? -4 : -4 + 6 * easeOut(k01(t2, DTS, DTS + 0.2)) - 2 * sm2(k01(t2, DTS + 0.2, DTS + 0.45));
  rig.position.y = y;
  if (o.roll) rig.rotation.z = t2 < DTS ? 4 * Math.PI * sm2(k01(t2, DA + 0.05, DTD + 0.05)) : 2 * Math.PI * sm2(k01(t2, DTS, DTS + 0.45));
  rig.visible = !(t2 > DTD + 0.06 && t2 < DTS);
  const go = o.bore ? BORE : DIVE;
  pose(AT(t2, [[0, A0], [DA, CHIN, sm2], [DTD, go, sm2], [DTS - 0.02, go], [DTS, BURST_UP], [DTS + 0.3, plus(BURST_UP, {RootJoint: [-20, 0, 0]}), sm2], [DTS + 0.9, A0, sm2]]));
  const under = t2 > DTD + 0.06 && t2 < DTS, zNow = rig.position.z;
  if (under) { tag(NUMS.imm, V3(0, 4.5, zNow - 2), true); if (t2 > DTS - 0.22) tag(NUMS.tap, V3(0, 6, zNow - 2), true); }
  return {t2, under, zNow};
}
function drillHit(tt, t2, lift) { const k = t2 - DTS; raptorPose({pos: V3(0.4, k > 0 ? lift(k) : 0, RZ_D - (k > 0 ? Math.min(1, k * 4) * 1.5 : 0)), yaw: Math.PI, run: tt * 3, runAmt: 0.12, flash: k > 0 && k < 0.1, color: ENEMY, spin: k > 0 && k < 0.8 ? [-k * 2.2, 0, 0] : undefined});
  pop(NUMS.d10, V3(0, 6, RZ_D), clamp01(k / 1.1)); pop(NUMS.up, V3(0, 7.5, RZ_D), clamp01((k - 0.1) / 1.1)); }
function surfaceFx(t2, z, big) { const k = (t2 - DTS) / 0.6; if (k <= 0 || k >= 1) return; ringAt(iRing++, V3(0, 0.08, z), 0.6 + (big ? 7 : 5) * easeOut(k), 0.85 * (1 - k), false, 0xffd08a); puffs(V3(0, 0, z), k, 3.5, 12); chunks(V3(0, 0.6, z), k, 10, 5, 2); glowBall(P_FLASH, iFlash++, V3(0, 1.5, z), 2.2 * (1 - k), 0.8); }
function diveFx(t2, z) { const k = (t2 - DTD) / 0.6; if (k <= 0 || k >= 1) return; ringAt(iRing++, V3(0, 0.08, z), 0.5 + 4 * easeOut(k), 0.8 * (1 - k), false, 0xffd08a); puffs(V3(0, 0, z), k, 2.5, 10); chunks(V3(0, 0.5, z), k, 8, 4, 5); }
function moundFx(t2, zNow, small) { if (!(t2 > DTD + 0.06 && t2 < DTS)) return; const m = take(P_MOUND, 0); m.visible = true; m.position.set(0, -0.15, zNow - 1.5); m.scale.set(small ? 1.8 : 2.4, small ? 0.9 : 1.1, small ? 2.6 : 3.4);
  const tp = take(P_TIP, 0); tp.visible = true; tp.position.set(0, 0.55, zNow - 3.4); tp.rotation.set(-Math.PI / 2 + 0.3, t2 * 40, 0);
  for (let i = 0; i < 18; i++) { const age = i * 0.05; if (t2 - age < DTD + 0.06) break; const zz = dZ(t2 - age); strip(P_FUR, iFur++, V3(0, 0, zz), V3(0, 0, zz - 1.9), 1.1 - i * 0.03, 0.04, 0.02); }
  puffs(V3(0, 0, zNow - 0.5), (t2 * 3) % 1, 1.8, 4); chunks(V3(0, 0.4, zNow - 2.5), (t2 * 2.5) % 1, 5, 3, Math.floor(t2 * 2.5)); }
VM.drill = {
  A: {name: "A · Nose Dive", sub: "drill locks on the snout, hop and dive, dirt mound", len: 3.2, timing: "lock 0.35 s · dive 0.85 s · up when tapped",
    ref: "Burrow moves: Pokémon Dig, Overwatch Sombra-style ground travel, Fortnite's burrow mound.",
    phases: [[0, PR, "Ready"], [PR, PR + DA, "The 3 pieces slide together into one spinning drill"], [PR + DA, PR + DTD, "Hops and dives nose-first"], [PR + DTD, PR + DTS, "Underground: a racing dirt mound, IMMUNE"], [PR + DTS, 3.2, "Tap again: bursts up · 10 · KNOCKED UP"]],
    notes: ["The clearest burrow read: the mound shows exactly where it is.", "Enemies can follow the mound with their eyes (and a tail slam on it pops you out)."],
    update(tt) { const b = drillBase(tt, {}); moundFx(b.t2, b.zNow); diveFx(b.t2, -5.5); surfaceFx(b.t2, ZS, false); drillHit(tt, b.t2, k => 4 * bump(k, 0, 0.7)); }},
  B: {name: "B · Corkscrew", sub: "the whole body spins like a drill bit, rock ring on the way up", len: 3.3, timing: "lock 0.35 s · spin-dive 0.85 s · up when tapped",
    ref: "Spin-burrow: Sonic's spin dash, Drill Man (Mega Man), Gurren Lagann drills.",
    phases: [[0, PR, "Ready"], [PR, PR + DA, "The 3 pieces lock into the drill"], [PR + DA, PR + DTD, "Corkscrews into the ground, spinning twice"], [PR + DTD, PR + DTS, "Underground: dirt clods whirl round the mound, IMMUNE"], [PR + DTS, 3.3, "Spins up out of a ring of rock slabs · 10 · KNOCKED UP"]],
    notes: ["The most 'drill' feeling: the body itself becomes the bit.", "The spin flips the camera view of the dino for half a second."],
    update(tt) { const b = drillBase(tt, {roll: true}); moundFx(b.t2, b.zNow, true);
      if (b.under) for (let j = 0; j < 8; j++) { const m = take(P_CHUNK, iChunk++); m.visible = true; const a = tt * 14 + j * Math.PI / 4; m.position.set(Math.cos(a) * 1.8, 0.3 + Math.sin(a) * 1.3, b.zNow - 1.5 + j * 0.35); m.scale.setScalar(0.35); m.rotation.set(a, a * 0.7, 0); }
      diveFx(b.t2, -5.5); surfaceFx(b.t2, ZS, true);
      for (let j = 0; j < 9; j++) { const a = j * Math.PI * 2 / 9 + 0.2; rockUp(V3(Math.sin(a) * 3.0, 0, ZS + Math.cos(a) * 3.0), 2.6, 1.1, (b.t2 - DTS) / 1.2, [Math.cos(a) * 0.4, 0, -Math.sin(a) * 0.4], a); }
      drillHit(tt, b.t2, k => 4 * bump(k, 0, 0.7)); }},
  C: {name: "C · Tunnel Bore", sub: "no hop: bores in at an angle, crack line, rock pillar", len: 3.3, timing: "lock 0.35 s · bore in 0.85 s · up when tapped",
    ref: "Tunneling: Dune sandworm ripples, Dota's Nyx Burrow, Overwatch Mauga-style ground cracks.",
    phases: [[0, PR, "Ready"], [PR, PR + DA, "The 3 pieces lock into the drill"], [PR + DA, PR + DTD, "Drops its head and bores in, leaving a hole"], [PR + DTD, PR + DTS, "Underground: only a crack line with dust geysers, IMMUNE"], [PR + DTS, 3.3, "A rock pillar launches the target · 10 · KNOCKED UP"]],
    notes: ["Hardest to track underground: just a crack and dust.", "The pillar makes the surfacing hit the biggest of the three."],
    update(tt) { const b = drillBase(tt, {bore: true}); diveFx(b.t2, -5.5);
      if (b.t2 > DA + 0.2) { const h = take(P_DISC, iDisc++); h.visible = true; h.position.set(0, 0.03, -5.8); h.rotation.set(-Math.PI / 2, 0, 0); h.scale.set(1.3, 1.7, 1); const r = take(P_RIM, 0); r.visible = true; r.position.set(0, 0.1, -5.8); r.rotation.set(-Math.PI / 2, 0, 0); r.scale.set(1, 1.3, 1); }
      if (b.under || (b.t2 > DTS && b.t2 < DTS + 0.8)) for (let i = 0; i < 26; i++) { const age = i * 0.04; const t3 = Math.min(b.t2, DTS) - age; if (t3 < DTD + 0.06) break; const zz = dZ(t3); strip(P_CRACK, iCrack++, V3(Math.sin(i * 1.9) * 0.2, 0, zz), V3(Math.sin(i * 1.9 + 1.9) * 0.2, 0, zz - 1.5), 0.45, 0.04, 0.03); }
      if (b.under) for (let g = 0; g < 4; g++) { const ag = ((b.t2 - DTD) * 4 + g * 0.25) % 1, zz = dZ(Math.max(DTD + 0.07, b.t2 - g * 0.12)); puffs(V3(0, 0, zz), ag, 0.8, 3); }
      const k = b.t2 - DTS; if (k > -0.02 && k < 1.2) { const p = P_PILLAR[0]; p.visible = true; const up = k < 0.12 ? easeOut(k / 0.12) : k < 0.8 ? 1 : 1 - easeIn((k - 0.8) / 0.4); p.scale.set(2.2, 6, 2.2); p.position.set(0.4, -3 + up * 5.2, RZ_D); }
      surfaceFx(b.t2, ZS, false); drillHit(tt, b.t2, kk => kk < 0.12 ? 5.2 * easeOut(kk / 0.12) + 1.5 * bump(kk, 0.12, 0.6) : (kk < 0.8 ? 5.2 + 1.5 * bump(kk, 0.12, 0.6) : 5.2 * (1 - easeIn((kk - 0.8) / 0.4)))); }},
};
const MOVE_META = {
  fault: {area: "attack", part: "Fault Line (claw spikes)", partWhy: "Both claws drive into the ground. The line runs 40 studs straight ahead at 100 studs/s: 15 damage and slowed 40% for 2 s to every enemy on it. Recharge 12 s.", focus: V3(0, 3, -9), side: 40, nums: "Same numbers in A / B / C: 15 damage · slowed 40% for 2 s · 40 studs · recharge 12 s. Upgrades: II 55 studs · III slow 3 s · ★ rubble 3 s."},
  shock: {area: "attack", part: "Shock Claws", partWhy: "Charge, then the next 3 Claw Slams within 8 s add +6 damage (14 + 6 = 20) and stun 0.4 s. Recharge 14 s.", focus: V3(0, 5, -7), side: 40, nums: "Same numbers in A / B / C: +6 damage · stun 0.4 s · 3 charges in 8 s · recharge 14 s. Upgrades: II 4 charges · III stun 0.6 s · ★ jumps to a 2nd enemy."},
  drill: {area: "speed", part: "Drill Burrow (3-piece drill: snout + both forearms)", partWhy: "The pieces lock into one drill; underground up to 4 s at 1.5x run (74 studs/s), immune. Tap again: 10 damage + knock-up within 10 studs. An enemy Teno's tail slam pops it out stunned 1 s. Recharge 14 s.", focus: V3(0, 4, -24), side: 62, nums: "Same numbers in A / B / C. The clips come up early (after 0.9 s, ~67 studs). Upgrades: II surfacing 15 in 14 studs · III 5 s · ★ surfacing stuns 0.5 s."},
};
const MOVES = [{id: "fault", name: "Fault Line", variants: ["A", "B", "C"]}, {id: "shock", name: "Shock Claws", variants: ["A", "B", "C"]}, {id: "drill", name: "Drill Burrow", variants: ["A", "B", "C"]}].map(m => Object.assign(m, MOVE_META[m.id]));
for (const id in VM) for (const k in VM[id]) { const v = VM[id][k], ph = v.phases, tm = v.timing, up = v.update; v.phases = () => ph; v.timing = () => tm;
  v.update = tt => { poolsReset(); NEW_PARTS.drill = 0; NEW_PARTS.coils = 0; rig.rotation.set(0, 0, 0); rig.visible = true; up(tt); }; }
