// ===================== Teno Parts v0.3: Fault Line, Shock Claws, Drill Burrow (3 options each) =====================
// Units: 1 = 2 studs (GAME_SCALE 2). The Teno faces -Z. Poses use the game's TenoPose joint names and rot() convention.
const PARTS_VERSION = "0.5";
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
const STAMP_UP = {RootJoint: [12, 0, 0], Neck: [-6, 0, 0], Head: [-4, 0, 0], ArmR: [62, 0, 8], ArmL: [62, 0, -8], LegL: [-6, 0, 0], LegR: [-6, 0, 0], KneeL: [4, 0, 0], KneeR: [4, 0, 0], Tail1: [-4, 0, 0]};
const STAMP_DN = {RootJoint: [-12, 0, 0], Neck: [-10, 0, 0], Head: [6, 0, 0], ArmR: [-34, 0, -4], ArmL: [-34, 0, 4], LegL: [14, 0, 0], LegR: [8, 0, 0], KneeL: [-16, 0, 0], KneeR: [-18, 0, 0], AnkleL: [6, 0, 0], AnkleR: [8, 0, 0], Tail1: [8, 0, 0], Tail2: [6, 0, 0]};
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
const P_CRACK = pool(70, BOX, M_CRACK), P_HOT = pool(120, BOX, GLOWM(0xff6a1a)), P_CORE = pool(90, BOX, GLOWM(0xffd08a));
const ROCKG = new THREE.DodecahedronGeometry(1, 0), P_ROCK = pool(110, BOX, M_ROCK), P_CHUNK = pool(160, ROCKG, M_ROCK);
const P_SPARK = pool(220, BOX, GLOWM(0xffb050)), P_BOLT = pool(160, CYL, GLOWM(0x9fe6ff)), P_BOLTC = pool(80, CYL, GLOWM(0xffffff));
const P_GLOW = pool(6, BALL, GLOWM(0x6fd6ff, 0.9)), P_FLASH = pool(12, BALL, GLOWM(0xfff1c8, 0.9));
const RING = (c) => { const m = mk(new THREE.RingGeometry(0.85, 1, 56), GLOWM(c, 0.9)); m.material.side = THREE.DoubleSide; return m; };
const P_RING = [RING(0xffb060), RING(0x7fe9ff), RING(0x7fe9ff), RING(0xffe0a0), ...Array.from({length: 26}, () => RING(0xffe0a0))];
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
  B: {name: "B · Rock Wave", sub: "low forefoot stamp, rock slabs burst up down the line", len: 2.8, timing: "rear 0.32 s · stomp 0.45 s",
    ref: "Earth wave / Fissure: Dota's Earthshaker Fissure, Hearthstone-style rock wall bursts.",
    phases: [[0, PR, "Ready"], [PR, PR + 0.32, "Lifts both forefeet (no rear-up)"], [PR + 0.32, PR + 0.45, "Stamps them down"], [PR + 0.45, PR + 0.85, "Rock slabs burst up one after another, 40 studs"], [PR + 0.67, 2.8, "Hit · the raptor is popped up · 15 · SLOWED 40%"]],
    notes: ["The heaviest, most physical look: reads as a bruiser.", "Slabs block the view a little for a second (they sink back)."],
    update(tt) { const A0 = IDLE(tt), th = PR + 0.45; pose(AT(tt, [[PR, A0], [PR + 0.32, STAMP_UP, sm2], [th, STAMP_DN, easeIn], [th + 0.08, plus(STAMP_DN, {RootJoint: [5, 0, 0], KneeL: [-8, 0, 0], KneeR: [-8, 0, 0]}), easeOut], [th + 0.22, STAMP_DN, sm2], [PR + 1.5, A0, sm2]]));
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
// ===================== 3RD MOVE (v0.4: replaces Shock Claws; no rear-ups) =====================
const NUMS3 = {c12a: label("12", "#ffd23c"), c12b: label("12", "#ffd23c"), c12c: label("12", "#ffd23c"), kb: label("KNOCKED BACK", "#ffd23c", 448),
  r16: label("16", "#ffd23c"), shove: label("SHOVED 20", "#ffd23c", 384), s10a: label("10", "#ffd23c"), s10b: label("10", "#ffd23c")};
const P_SWOOSH = pool(60, CYL, GLOWM(0xfff1c8, 0.8)), P_SWOOSH2 = pool(60, CYL, GLOWM(0xffb050, 0.6)), P_SKID = pool(30, BOX, M_CRACK);
const rnd01 = i => ((i * 9301 + 49297) % 233280) / 233280;
// ---- Saw Claw look piece: a buzz saw on the right forearm
const SAW = new THREE.Group(); { const disc = new THREE.Mesh(new THREE.CylinderGeometry(1.0, 1.0, 0.1, 32), M_STEEL); SAW.add(disc);
  const hub = new THREE.Mesh(new THREE.CylinderGeometry(0.32, 0.32, 0.2, 16), M_DARK); SAW.add(hub);
  for (let i = 0; i < 14; i++) { const a = i * Math.PI * 2 / 14, tooth = new THREE.Mesh(new THREE.BoxGeometry(0.22, 0.08, 0.3), M_DARK); tooth.position.set(Math.cos(a) * 1.05, 0, Math.sin(a) * 1.05); tooth.rotation.y = -a + 0.6; SAW.add(tooth); }
  const hot = new THREE.Mesh(new THREE.TorusGeometry(1.02, 0.07, 6, 40), GLOWM(0xff8a2b, 0.95)); hot.rotation.x = Math.PI / 2; SAW.add(hot); SAW.userData.hot = hot;
  SAW.visible = false; scene.add(SAW); }
NEW_PARTS.saw = 0; NEW_PARTS.sawFly = null; NEW_PARTS.sawSpin = 0; NEW_PARTS.sawHot = 0;
function placeSaw() { SAW.visible = NEW_PARTS.saw > 0 && rig.visible; if (!SAW.visible) return;
  if (NEW_PARTS.sawFly) { SAW.position.copy(NEW_PARTS.sawFly); SAW.rotation.set(0.35, NEW_PARTS.sawSpin, 0.2); SAW.scale.setScalar(1.7); }
  else { const a = PP("ArmR_fore"), b = PP("ArmR_hand"), d = b.clone().sub(a).normalize(), out = a.clone().sub(PP("Torso_chest")).setY(0).normalize();
    SAW.position.copy(a).lerp(b, 0.4).addScaledVector(out, 0.95); SAW.quaternion.setFromUnitVectors(UP, out); SAW.rotateY(NEW_PARTS.sawSpin); SAW.scale.setScalar(1.05); }
  SAW.userData.hot.material.opacity = 0.35 + 0.6 * NEW_PARTS.sawHot; }
const _ae = window.afterEquip; window.afterEquip = () => { _ae(); placeSaw(); };
function faceYaw(p) { return Math.atan2(p.x, p.z); } // a raptor at p turned to face the Teno
// ---- A: Tail Cyclone
const CY_W = PR + 0.22, CY_S = CY_W + 0.08, CY_E = CY_S + 0.5, CY_WIND = 0.6; // wind-up yaw +0.6, spin to -2pi
const CY_FOES = [V3(5.2, 0, -4.4), V3(-6.4, 0, 0.6), V3(1.2, 0, 6.6)];
function cyYaw(tt) { if (tt < PR) return 0; if (tt < CY_S) return CY_WIND * sm2(k01(tt, PR, CY_S)); if (tt < CY_E) { const u = k01(tt, CY_S, CY_E); return CY_WIND + (-2 * Math.PI - 0.35 - CY_WIND) * (u < 0.15 ? 0.5 * u * u / 0.15 / 0.85 : (u - 0.075) / 0.925); }
  return -2 * Math.PI - 0.35 + 0.35 * sm2(k01(tt, CY_E, CY_E + 0.35)); }
const wrapYaw = y => { let a = y % (Math.PI * 2); if (a > 0) a -= Math.PI * 2; return a; };
const CY_HIT = CY_FOES.map(p => { const target = faceYaw(p) > 0 ? faceYaw(p) - Math.PI * 2 : faceYaw(p); for (let t2 = CY_S; t2 < CY_E; t2 += 0.002) if (cyYaw(t2) <= target) return t2; return CY_E; });
const CROUCH = {RootJoint: [-6, 0, 0], Neck: [-10, 0, 0], Head: [-4, 0, 0], LegL: [26, 0, 0], LegR: [26, 0, 0], KneeL: [-34, 0, 0], KneeR: [-34, 0, 0], AnkleL: [10, 0, 0], AnkleR: [10, 0, 0], ArmL: [10, 0, 0], ArmR: [10, 0, 0], Tail1: [-10, 0, 0], Tail2: [-4, 0, 0], Tail3: [0, 0, 0], Tail4: [0, 0, 0], Tail5: [0, 0, 0]};
// ---- B: Ram Charge
const RC_W = PR + 0.45, RC_E = RC_W + 0.5, RC_LEN = 17.5, RZ_R = -11; // 35 studs in 0.5 s
const RAM = {RootJoint: [-10, 0, 0], Neck: [-30, 0, 0], Head: [-16, 0, 0], LegL: [16, 0, 0], LegR: [16, 0, 0], KneeL: [-20, 0, 0], KneeR: [-20, 0, 0], ArmL: [-8, 0, 0], ArmR: [-8, 0, 0], Tail1: [-6, 0, 0], Tail2: [-4, 0, 0]};
let RC_HO = null, RC_HIT = null;
function rcZ(tt) { if (tt < RC_W) return 0.6 * sm2(k01(tt, PR + 0.1, RC_W)); const u = k01(tt, RC_W, RC_E); const z = 0.6 - (RC_LEN + 0.6) * (u * u * (3 - 2 * u) * 0.35 + u * 0.65);
  if (RC_HIT !== null && tt > RC_HIT) { const zh = rcZ0(RC_HIT); return zh - 2.4 * easeOut(k01(tt, RC_HIT, RC_HIT + 0.28)); } return z; }
function rcZ0(tt) { const u = k01(tt, RC_W, RC_E); return 0.6 - (RC_LEN + 0.6) * (u * u * (3 - 2 * u) * 0.35 + u * 0.65); }
function gallop(tt, amp) { const ph = tt * 22; return {ArmL: [amp * 34 * Math.sin(ph), 0, 0], ArmR: [amp * 34 * Math.sin(ph + 0.6), 0, 0], LegL: [amp * 30 * Math.sin(ph + Math.PI), 0, 0], LegR: [amp * 30 * Math.sin(ph + Math.PI + 0.6), 0, 0],
  KneeL: [-amp * 24 * Math.max(0, Math.cos(ph + Math.PI)), 0, 0], KneeR: [-amp * 24 * Math.max(0, Math.cos(ph + Math.PI + 0.6)), 0, 0], RootJoint: [amp * 4 * Math.sin(ph * 2), 0, 0]}; }
// ---- C: Saw Claw
const SC_W = PR + 0.28, SC_R = SC_W + 0.1, SC_OUT = 0.5, SC_HOV = 0.2, SC_BACK = 0.5, SC_C = SC_R + SC_OUT + SC_HOV + SC_BACK, RZ_C = -14;
const SC_P0 = V3(1.6, 2.6, -3.2), SC_P1 = V3(0.8, 2.4, -25);
const SAW_WIND = {RootJoint: [4, 0, 0], Neck: [-6, 14, 0], Head: [0, 8, 0], ArmR: [-40, 0, 46], ArmL: [6, 0, 0], LegL: [10, 0, 0], LegR: [-6, 0, 0], KneeL: [-14, 0, 0]};
const SAW_THROW = {RootJoint: [-6, 0, 0], Neck: [-10, -10, 0], Head: [-4, -6, 0], ArmR: [72, 0, -24], ArmL: [-8, 0, 0], LegL: [-4, 0, 0], LegR: [18, 0, 0], KneeR: [-18, 0, 0]};
const SAW_CATCH = {RootJoint: [4, 0, 0], Neck: [-4, 4, 0], ArmR: [46, 0, 18], ArmL: [0, 0, 0]};
function scPos(tt) { if (tt < SC_R) return null; const a = tt - SC_R;
  if (a < SC_OUT) { const u = easeOut(a / SC_OUT); return SC_P0.clone().lerp(SC_P1, u).add(V3(3.2 * Math.sin(Math.PI * u), 0.6 * Math.sin(Math.PI * u), 0)); }
  if (a < SC_OUT + SC_HOV) return SC_P1.clone().add(V3(0, 0.15 * Math.sin(a * 30), 0));
  if (a < SC_OUT + SC_HOV + SC_BACK) { const u = easeIn((a - SC_OUT - SC_HOV) / SC_BACK); return SC_P1.clone().lerp(SC_P0, u).add(V3(-3.2 * Math.sin(Math.PI * u), 0.6 * Math.sin(Math.PI * u), 0)); }
  return null; }
const SC_HITS = (() => { const h = []; let prev = null; for (let t2 = SC_R; t2 < SC_C; t2 += 0.002) { const p = scPos(t2); if (p && prev && (prev.z - RZ_C) * (p.z - RZ_C) <= 0) h.push(t2); prev = p; } return h; })();

VM.third = {
  A: {name: "A · Tail Cyclone", sub: "crouches, whips one full turn, the tail clears a 16-stud circle", len: 2.6, timing: "crouch 0.22 s · spin 0.5 s",
    ref: "Spin sweeps: Monster Hunter's Barroth / Uragaan tail spin, Smash Bros Bowser's Whirling Fortress.",
    phases: [[0, PR, "Ready · 3 raptors around you"], [PR, CY_S, "Crouches and winds the tail back"], [CY_S, CY_E, "One full turn: the tail sweeps a 16-stud circle"], [CY_HIT[0], 2.6, "Every raptor it passes: 12 · KNOCKED BACK 20"]],
    notes: ["The only move in the kit that hits all round you: good when raptors swarm.", "It spins like the Tail Grab does, but it is low and fast and never grabs: the swoosh ring is the read."],
    update(tt) { const A0 = IDLE(tt); let P = AT(tt, [[PR, A0], [CY_S, CROUCH, sm2], [CY_E, CROUCH], [CY_E + 0.45, A0, sm2]]);
      if (tt > CY_S && tt < CY_E + 0.2) P = plus(P, {Tail2: [0, 10, 0], Tail3: [0, 12, 0], Tail4: [0, 14, 0], Tail5: [0, 14, 0], Neck: [0, -16, 0], Head: [0, -10, 0]});
      pose(P); rig.rotation.y = cyYaw(tt); rig.position.y = -0.25 * bump(tt, PR, CY_E + 0.4 - PR);
      const spinning = tt > CY_S && tt < CY_E;
      ringAt(iRing++, V3(0, 0.06, 0), 8, tt > PR && tt < CY_E + 0.2 ? 0.25 * Math.min(1, (tt - PR) * 6) : 0, false, 0xffffff);
      if (tt > CY_S - 0.02 && tt < CY_E + 0.25) { const tip = PP("Tail5_main"), mid = PP("Tail3_main"), c = V3(rig.position.x, 0, rig.position.z); const rt = tip.clone().sub(c), rm = mid.clone().sub(c);
        const fade = tt < CY_E ? 1 : 1 - k01(tt, CY_E, CY_E + 0.25);
        for (let i = 0; i < 22; i++) { const back = i * 0.11, w = 1 - i / 22; if (!spinning && i > 22 * fade) break;
          const pa = rt.clone().applyAxisAngle(UP, back).add(c), pb = rt.clone().applyAxisAngle(UP, back + 0.11).add(c), qa = rm.clone().applyAxisAngle(UP, back).add(c), qb = rm.clone().applyAxisAngle(UP, back + 0.11).add(c);
          const s1 = take(P_SWOOSH, i); setSeg(s1, pa, pb, 0.7 * w * fade); s1.material.opacity = 0.9 * w * fade; const s2 = take(P_SWOOSH2, i); setSeg(s2, qa, qb, 1.2 * w * fade); s2.material.opacity = 0.55 * w * fade; const s3 = take(P_SWOOSH2, 30 + i); setSeg(s3, pa.clone().lerp(qa, 0.5), pb.clone().lerp(qb, 0.5), 0.9 * w * fade); s3.material.opacity = 0.4 * w * fade; }
        if (spinning) { puffs(V3(0, 0, 0), ((tt - CY_S) * 3) % 1, 7, 10); speedLines(tip, rt.clone().cross(UP).normalize(), 1); } }
      if (tt > CY_E - 0.1) { const k = k01(tt, CY_E - 0.1, CY_E + 0.5); ringAt(iRing++, V3(0, 0.1, 0), 2 + 8 * easeOut(k), 0.7 * (1 - k), false, 0xffe0a0); }
      CY_FOES.forEach((p0, i) => { const R = [raptor, raptor2, raptor3][i], th = CY_HIT[i], k = tt - th, out = p0.clone().setY(0).normalize();
        const d = k > 0 ? 10 * easeOut(Math.min(1, k / 0.55)) : 0, y = k > 0 ? 2.6 * bump(k, 0, 0.55) : 0, pos = p0.clone().addScaledVector(out, d).setY(y);
        raptorPose({R, pos, yaw: faceYaw(p0), run: tt * 3, runAmt: k > 0 ? 0 : 0.12, flash: k > 0 && k < 0.1, color: ENEMY, spin: k > 0 && k < 0.9 ? [-k * 3, 0, k * 1.5 * (i % 2 ? 1 : -1)] : undefined, lie: k > 0.55 ? Math.min(1, (k - 0.55) * 5) * (1 - k01(k, 1.0, 1.3)) : 0});
        if (k > 0 && k < 0.5) { sparks(p0.clone().setY(2), k / 0.5, 8, 6, 0xffd08a, i * 3); glowBall(P_FLASH, iFlash++, p0.clone().setY(2.4), 1.6 * (1 - k / 0.5), 0.8); }
        if (k > 0 && k < 0.9) puffs(pos.clone().setY(0), k / 0.9, 1.6, 3);
        pop([NUMS3.c12a, NUMS3.c12b, NUMS3.c12c][i], pos.clone().setY(2.6), k01(tt, th, th + 1.1)); });
      pop(NUMS3.kb, CY_FOES[0].clone().addScaledVector(CY_FOES[0].clone().normalize(), 10).setY(4.2), k01(tt, CY_HIT[0] + 0.1, CY_HIT[0] + 1.3)); }},
  B: {name: "B · Ram Charge", sub: "paws the ground, head down, gallops 35 studs and bowls the raptor over", len: 2.6, timing: "paw 0.45 s · charge 0.5 s",
    ref: "Bull charges: Monster Hunter Diablos, Overwatch Reinhardt's Charge, Pachy headbutt (our own).",
    phases: [[0, PR, "Ready · a raptor 22 studs ahead"], [PR, RC_W, "Paws the ground twice, head drops, frill forward"], [RC_W, RC_E, "Gallops 35 studs, dust and speed lines"], [RC_W + 0.2, 2.6, "First dino hit: 16 · SHOVED 20 · the charge stops there"]],
    notes: ["A gap-closer: the Teno's first real burst of speed toward a target.", "Open for the plan: does the charge stop at the first dino (shown) or plough on through?"],
    update(tt) { const A0 = IDLE(tt);
      if (RC_HO === null) { pose(RAM); rig.position.set(0, 0, 0); RC_HO = PP("Head_beak").z - 0.3; for (let t2 = RC_W; t2 < RC_E; t2 += 0.002) if (rcZ0(t2) + RC_HO <= RZ_R + 1.0) { RC_HIT = t2; break; } if (RC_HIT === null) RC_HIT = RC_E; }
      const paw = tt > PR && tt < RC_W ? {ArmR: [-34 * Math.sin(Math.PI * 2 * k01(tt, PR + 0.05, RC_W - 0.05)), 0, 0]} : {};
      const amp = tt > RC_W && tt < RC_HIT + 0.1 ? Math.min(1, (tt - RC_W) * 10) : 0;
      let P = AT(tt, [[PR, A0], [PR + 0.2, plus(RAM, {RootJoint: [6, 0, 0]}), sm2], [RC_W, RAM, sm2], [RC_HIT, RAM], [RC_HIT + 0.08, plus(RAM, {RootJoint: [10, 0, 0], Neck: [14, 0, 0], ArmL: [24, 0, 0], ArmR: [24, 0, 0]}), easeOut], [RC_HIT + 0.3, plus(RAM, {LegL: [-14, 0, 0], LegR: [-14, 0, 0], ArmL: [-26, 0, 0], ArmR: [-26, 0, 0]}), sm2], [RC_HIT + 0.9, A0, sm2]]);
      P = plus(plus(P, paw), gallop(tt, amp)); pose(P);
      rig.position.z = rcZ(tt); rig.position.y = amp * 0.25 * Math.abs(Math.sin(tt * 22));
      if (tt > PR && tt < RC_W) { const h = CLAW("R"); puffs(h.clone().setY(0), (k01(tt, PR + 0.05, RC_W - 0.05) * 2) % 1, 1.2, 3); smoke(PP("Head_beak"), V3(0, -0.3, 0.6), k01(tt, RC_W - 0.3, RC_W + 0.2), 3, 0.6); }
      if (tt > RC_W && tt < RC_HIT + 0.3) { const head = PP("Head_beak"); speedLines(head.clone().add(V3(0, 0.5, 2)), V3(0, 0, -1), Math.min(1, (tt - RC_W) * 8) * (tt < RC_HIT ? 1 : 1 - k01(tt, RC_HIT, RC_HIT + 0.3)));
        for (let j = 0; j < 5; j++) { const tj = tt - j * 0.06; if (tj < RC_W) break; puffs(V3(0, 0, rcZ(tj) + 2.5), k01(tt, tj, tj + 0.6), 2, 3); } }
      if (tt > RC_HIT) { const zs = rcZ0(RC_HIT), ze = rcZ(tt); for (const x of [-1.1, 1.1]) strip(P_SKID, iCrack++ + (x > 0 ? 15 : 0), V3(x, 0, zs + 1.5), V3(x, 0, ze + 1.5), 0.35, 0.03, 0.025);
        puffs(V3(0, 0, ze - 0.5), k01(tt, RC_HIT, RC_HIT + 0.8), 3, 8); }
      const k = tt - RC_HIT, zr = k > 0 ? RZ_R - 10 * easeOut(Math.min(1, k / 0.6)) : RZ_R;
      raptorPose({pos: V3(0.4, k > 0 ? 3.2 * bump(k, 0, 0.6) : 0, zr), yaw: Math.PI, run: tt * 3, runAmt: k > 0 ? 0 : 0.12, flash: k > 0 && k < 0.1, color: ENEMY, spin: k > 0 && k < 0.75 ? [-k * 6, 0, 0] : undefined, lie: k > 0.6 ? Math.min(1, (k - 0.6) * 5) : 0});
      if (k > 0 && k < 0.35) { const imp = V3(0.2, 2.6, RZ_R + 0.6); glowBall(P_FLASH, iFlash++, imp, 2.4 * (1 - k / 0.35), 0.85); ringAt(iRing++, imp, 0.5 + 4 * easeOut(k / 0.35), 0.9 * (1 - k / 0.35), true, 0xffe0a0); sparks(imp, k / 0.35, 12, 7, 0xffd08a, 4); }
      if (k > 0 && k < 1) chunks(V3(0.4, 0.4, zr), k, 6, 3, 9);
      pop(NUMS3.r16, V3(0.4, 3.2, zr), k01(tt, RC_HIT, RC_HIT + 1.1)); pop(NUMS3.shove, V3(0.4, 4.6, zr), k01(tt, RC_HIT + 0.1, RC_HIT + 1.3)); }},
  C: {name: "C · Saw Claw", sub: "a buzz saw on the right forearm, thrown 50 studs and caught on the way back", len: 2.9, timing: "wind 0.28 s · out 0.5 s · back 0.5 s",
    ref: "Boomerang throws: God of War's Leviathan Axe recall, Zelda boomerang, Overwatch Junker Queen's knife.",
    phases: [[0, PR, "Ready · a raptor 28 studs ahead"], [PR, SC_W, "Winds the right forearm back, the saw spins up and glows"], [SC_W, SC_R, "Flings it side-arm"], [SC_R, SC_R + SC_OUT, "The saw curves out 50 studs: 10"], [SC_R + SC_OUT, SC_R + SC_OUT + SC_HOV, "Hangs spinning at 50 studs for 0.2 s"], [SC_R + SC_OUT + SC_HOV, 2.9, "Curves back for a 2nd hit: 10 · caught"]],
    notes: ["The kit's only ranged hit that isn't the Mortar: low arc, straight line, two hits.", "Adds a new look piece: a saw blade on the right forearm."],
    update(tt) { const A0 = IDLE(tt); NEW_PARTS.saw = 1;
      pose(AT(tt, [[PR, A0], [SC_W, SAW_WIND, sm2], [SC_R, SAW_THROW, easeIn], [SC_R + 0.35, plus(SAW_THROW, {ArmR: [-20, 0, 0]}), sm2], [SC_R + 0.6, A0, sm2], [SC_C - 0.2, SAW_CATCH, sm2], [SC_C + 0.06, plus(SAW_CATCH, {ArmR: [-16, 0, 0], RootJoint: [-4, 0, 0]}), easeOut], [SC_C + 0.5, A0, sm2]]));
      const p = scPos(tt); NEW_PARTS.sawFly = p; NEW_PARTS.sawSpin = tt > PR ? tt * (p ? 40 : 30 * Math.min(1, (tt - PR) * 3)) : 0; NEW_PARTS.sawHot = tt > PR && tt < SC_C + 0.4 ? 1 : 0;
      if (tt > PR && tt < SC_R) { const c = CLAW("R"); sparks(c, ((tt - PR) * 5) % 1, 4, 3, 0xffb050, Math.floor(tt * 5)); }
      if (p) { const back = tt - SC_R > SC_OUT + SC_HOV;
        for (let i = 1; i < 14; i++) { const q0 = scPos(tt - (i - 1) * 0.025), q1 = scPos(tt - i * 0.025); if (!q0 || !q1) break; const w = 1 - i / 14; const s1 = take(P_SWOOSH2, i); setSeg(s1, q0, q1, 0.9 * w); s1.material.opacity = 0.55 * w; const s2 = take(P_SWOOSH, i); setSeg(s2, q0, q1, 0.3 * w); s2.material.opacity = 0.8 * w; }
        if (tt - SC_R < 0.15) glowBall(P_FLASH, iFlash++, SC_P0, 1.4 * (1 - (tt - SC_R) / 0.15), 0.8);
        if (!back && tt - SC_R > SC_OUT - 0.05) sparks(V3(p.x, 0.2, p.z), ((tt - SC_R) * 4) % 1, 5, 4, 0xffb050, 7); }
      if (tt > SC_C && tt < SC_C + 0.25) { const c = CLAW("R"); glowBall(P_FLASH, iFlash++, c, 1.6 * (1 - (tt - SC_C) / 0.25), 0.8); sparks(c, (tt - SC_C) / 0.25, 8, 4, 0xffd08a, 11); }
      const h1 = SC_HITS[0], h2 = SC_HITS[1] || SC_C, k1 = tt - h1, k2 = tt - h2;
      const push = (k1 > 0 ? Math.min(1, k1 * 6) : 0) * 1.2 - (k2 > 0 ? Math.min(1, k2 * 6) : 0) * 0.8;
      raptorPose({pos: V3(0.6, 0, RZ_C - push), yaw: Math.PI, run: tt * 3, runAmt: 0.12, flash: (k1 > 0 && k1 < 0.1) || (k2 > 0 && k2 < 0.1), color: ENEMY,
        spin: (k1 > 0 && k1 < 0.4) || (k2 > 0 && k2 < 0.4) ? [Math.sin(tt * 60) * 0.06, (k2 > 0 ? -1 : 1) * 0.5 * Math.sin(Math.PI * Math.min(1, (k2 > 0 ? k2 : k1) / 0.4)), Math.sin(tt * 47) * 0.08] : undefined});
      for (const h of [h1, h2]) { const k = (tt - h) / 0.45; if (k > 0 && k < 1) { const c = V3(0.6, 2.4, RZ_C - push); sparks(c, k, 12, 6, 0xffd08a, h * 10); glowBall(P_FLASH, iFlash++, c, 1.6 * (1 - k), 0.8); for (let j = 0; j < 3; j++) { const sl = take(P_SWOOSH, 30 + j + (h === h2 ? 3 : 0)); const a = c.clone().add(V3(-1.4, 0.8 - j * 0.6, 0.2)), b = c.clone().add(V3(1.4, 0.4 - j * 0.6, -0.2)); setSeg(sl, a, b, 0.12); sl.material.opacity = 0.9 * (1 - k); } } }
      pop(NUMS3.s10a, V3(0.6, 3, RZ_C), k01(tt, h1, h1 + 1.0)); pop(NUMS3.s10b, V3(0.6, 3, RZ_C), k01(tt, h2, h2 + 1.0)); }},
};
// ===================== v0.5 BEEF: heavier VFX on the picked moves =====================
const P_SAWGLOW = pool(4, BALL, GLOWM(0xff8a2b, 0.7)), P_EMBER = pool(80, BOX, GLOWM(0xff6a1a));
function embers(center, k, n, speed, seed, up) { if (k <= 0 || k >= 1) return; for (let i = 0; i < n; i++) { const m = take(P_EMBER, iSpark++); m.visible = true;
  const a = (i * 2.399 + seed) % (Math.PI * 2), sp = speed * (0.5 + rnd01(i + seed * 7) * 0.8), t2 = k * 0.8;
  m.position.set(center.x + Math.cos(a) * sp * t2 * 0.6, center.y + (up || 7) * t2 - 9 * t2 * t2 + 0.2, center.z + Math.sin(a) * sp * t2 * 0.6); m.scale.setScalar(0.16 * (1 - k) + 0.05); m.material.opacity = 1 - k; } }
function column(center, k, n, h, seed) { if (k <= 0 || k >= 1) return; for (let i = 0; i < n; i++) { const m = take(P_CHUNK, iChunk++); m.visible = true; const a = i * 2.4 + seed, r = 0.4 + (i % 4) * 0.35, t2 = k;
  m.position.set(center.x + Math.cos(a) * r * (1 + t2 * 2), Math.max(0.2, h * (1.2 * t2 - t2 * t2) * (0.6 + (i % 5) * 0.12)), center.z + Math.sin(a) * r * (1 + t2 * 2)); m.scale.setScalar(0.3 + (i % 3) * 0.14); m.rotation.set(t2 * 8 + i, t2 * 6, 0); } }
function bigHit(pos, k, color, s) { if (k <= 0 || k >= 1) return; s = s || 1; glowBall(P_FLASH, iFlash++, pos, 3.2 * s * (1 - k), 0.9 * (1 - k * 0.5));
  ringAt(iRing++, pos, 0.5 + 5 * s * easeOut(k), 0.95 * (1 - k), true, color); ringAt(iRing++, V3(pos.x, 0.1, pos.z), 0.6 + 7 * s * easeOut(k), 0.85 * (1 - k), false, color); }
// ---- Fault Line B: Rock Wave
{ const ob = VM.fault.B.update; VM.fault.B.update = function (tt) { ob(tt); const th = PR + 0.45;
  if (tt > th) { const k = k01(tt, th, th + 0.6); bigHit(V3(0, 1.2, Z_CLAW + 0.5), k, 0xffb060, 1.3); chunks(V3(0, 0.8, Z_CLAW), k, 16, 8, 3); embers(V3(0, 0.5, Z_CLAW), k, 18, 7, 1);
    ringAt(iRing++, V3(0, 0.08, Z_CLAW + 0.5), 1 + 13 * easeOut(k01(tt, th, th + 0.8)), 0.5 * (1 - k01(tt, th, th + 0.8)), false, 0xffffff); }
  const d = clamp01((tt - th) * LSPEED / LINE) * LINE;
  for (let k = 0; k < 14; k++) { const dz = LINE * (k + 0.5) / 14, tk = th + dz / LSPEED, kk = (tt - tk) / 0.9, z = Z_CLAW - dz;
    for (const s of [1, -1]) rockUp(V3(s * (2.6 + ((k * 7) % 4) / 10), 0, z + 0.4), 2.6 - 0.6 * k / 14, 1.2 + ((k * 5) % 3) / 6, kk - 0.04, [0, 0, s * 0.45], k * 2.3 - s);
    if (kk > 0 && kk < 1) { const a = V3(0, 0, z + 0.8), b = V3(0, 0, z - 0.8); strip(P_HOT, iHot++, a, b, 1.0, 0.05, 0.05, clamp01(1 - kk * 1.3)); strip(P_CORE, iCore++, a, b, 0.4, 0.06, 0.07, clamp01(1 - kk * 2.2));
      puffs(V3(0, 0, z), kk, 3, 4); embers(V3(0, 0.3, z), kk * 1.3, 4, 5, k); if (kk < 0.35) ringAt(iRing++, V3(0, 0.1, z), 1 + 4 * easeOut(kk / 0.35), 0.6 * (1 - kk / 0.35), false, 0xffd08a); } }
  if (tt > th && d < LINE) { const fz = Z_CLAW - d; glowBall(P_FLASH, iFlash++, V3(0, 0.6, fz), 1.6, 0.9); sparks(V3(0, 0, fz), ((tt - th) * 6) % 1, 8, 5, 0xffb050, Math.floor(tt * 6)); }
  const tr = th + 11 / LSPEED, kr = k01(tt, tr, tr + 0.6); if (tt > tr) { bigHit(V3(0.4, 2.4, RZ_F), kr, 0xffd08a, 0.9); chunks(V3(0.4, 1, RZ_F), kr, 10, 6, 8); embers(V3(0.4, 1.5, RZ_F), kr, 12, 6, 4); } }; }
// ---- Drill Burrow A: Nose Dive
{ const ob = VM.drill.A.update; VM.drill.A.update = function (tt) { ob(tt); const t2 = tt - T0;
  if (t2 > DA - 0.05 && t2 < DA + 0.3) { const tip = PP("Head_beak").addScaledVector(headDir(), 1.6), k = k01(t2, DA - 0.05, DA + 0.3); glowBall(P_FLASH, iFlash++, tip, 2.2 * (1 - k), 0.9); sparks(tip, k, 14, 6, 0xffb050, 2); ringAt(iRing++, tip, 0.4 + 3 * easeOut(k), 0.9 * (1 - k), true, 0xff8a2b); }
  if (t2 > DA && t2 < DTD + 0.06) { const tip = PP("Head_beak").addScaledVector(headDir(), 1.6); glowBall(P_SAWGLOW, 0, tip, 1.0 + 0.2 * Math.sin(tt * 50), 0.7); for (let j = 0; j < 2; j++) bolt(tip, tip.clone().add(V3(Math.sin(tt * 37 + j * 2) * 0.8, 0.4 + Math.cos(tt * 29 + j), Math.cos(tt * 31 + j) * 0.8)), 3, 0.25, Math.floor(tt * 30) + j, 0.04); }
  if (t2 > DTD) { const k = k01(t2, DTD, DTD + 0.7); bigHit(V3(0, 1.2, -5.5), k, 0xffd08a, 1.1); column(V3(0, 0, -5.5), k, 16, 9, 1); embers(V3(0, 0.5, -5.5), k, 14, 6, 3); }
  const under = t2 > DTD + 0.06 && t2 < DTS; if (under) { const z = rig.position.z;
    for (const s of [1, -1]) chunks(V3(s * 1.2, 0.5, z - 1), ((t2 * 4) + (s > 0 ? 0 : 0.5)) % 1, 4, 4, Math.floor(t2 * 4) + s);
    embers(V3(0, 0.3, z - 3.2), (t2 * 5) % 1, 6, 4, Math.floor(t2 * 5), 4);
    for (let i = 0; i < 20; i++) { const age = i * 0.045; if (t2 - age < DTD + 0.06) break; const zz = dZ(t2 - age); strip(P_HOT, iHot++, V3(0, 0, zz), V3(0, 0, zz - 1.7), 0.3, 0.05, 0.045, 0.7 * (1 - i / 20)); }
    ringAt(iRing++, V3(0, 0.1, z - 2), 2.2 + 0.4 * Math.sin(tt * 30), 0.35, false, 0xffd08a); }
  if (t2 > DTS) { const k = k01(t2, DTS, DTS + 0.9); bigHit(V3(0, 1.8, ZS), k, 0xffd08a, 1.5); column(V3(0, 0, ZS), k, 26, 14, 4); embers(V3(0, 0.6, ZS), k, 24, 8, 6, 9);
    ringAt(iRing++, V3(0, 0.08, ZS), 1 + 16 * easeOut(k01(t2, DTS, DTS + 1.0)), 0.55 * (1 - k01(t2, DTS, DTS + 1.0)), false, 0xffffff);
    for (let j = 0; j < 8; j++) { const a = j * Math.PI / 4 + 0.3; rockUp(V3(Math.sin(a) * 3.4, 0, ZS + Math.cos(a) * 3.4), 2.4, 1.0, (t2 - DTS) / 1.3, [Math.cos(a) * 0.5, 0, -Math.sin(a) * 0.5], a); }
    smoke(V3(0, 1, ZS), V3(0, 1, 0), k01(t2, DTS + 0.05, DTS + 1.6), 6, 2.5);
    const kr = k01(t2, DTS, DTS + 0.6); bigHit(V3(0.4, 2.6, RZ_D), kr, 0xffe0a0, 0.7); } }; }
// ---- 3rd move C: Saw Claw
{ const ob = VM.third.C.update; VM.third.C.update = function (tt) { ob(tt); const p = scPos(tt);
  if (tt > PR && tt < SC_R) { const c = PP("ArmR_fore").lerp(PP("ArmR_hand"), 0.4), k = k01(tt, PR, SC_R); glowBall(P_SAWGLOW, 0, c, 0.8 + 1.2 * k + 0.15 * Math.sin(tt * 60), 0.5 + 0.4 * k); embers(c, (tt * 6) % 1, 6, 4, Math.floor(tt * 6), 3); }
  if (tt > SC_R && tt < SC_R + 0.3) { const k = k01(tt, SC_R, SC_R + 0.3); bigHit(SC_P0, k, 0xff8a2b, 0.8); sparks(SC_P0, k, 14, 7, 0xffb050, 5); }
  if (p) { glowBall(P_SAWGLOW, 1, p, 2.4 + 0.3 * Math.sin(tt * 70), 0.6); glowBall(P_FLASH, iFlash++, p, 1.2, 0.5);
    for (let i = 1; i < 18; i++) { const q0 = scPos(tt - (i - 1) * 0.022), q1 = scPos(tt - i * 0.022); if (!q0 || !q1) break; const w = 1 - i / 18; const s1 = take(P_SWOOSH2, 40 + i); setSeg(s1, q0, q1, 1.8 * w); s1.material.opacity = 0.5 * w; }
    sparks(V3(p.x, 0.1, p.z), (tt * 9) % 1, 6, 4, 0xffb050, Math.floor(tt * 9)); strip(P_CRACK, iCrack++, V3(p.x, 0, p.z + 0.6), V3(p.x, 0, p.z - 0.6), 0.25, 0.03, 0.02);
    for (let i = 0; i < 16; i++) { const q = scPos(tt - i * 0.03); if (!q) break; strip(P_HOT, iHot++, V3(q.x, 0, q.z + 0.4), V3(q.x, 0, q.z - 0.4), 0.22, 0.04, 0.04, 0.8 * (1 - i / 16)); } }
  const h1 = SC_HITS[0], h2 = SC_HITS[1] || SC_C;
  for (const h of [h1, h2]) { const k = k01(tt, h, h + 0.55); if (tt > h && k < 1) { const c = V3(0.6, 2.4, RZ_C - (h === h2 ? 0.4 : 1.2)); bigHit(c, k, 0xff8a2b, 0.9); sparks(c, k, 22, 9, 0xffd08a, h * 7); embers(c, k, 14, 7, h * 3);
    for (let j = 0; j < 4; j++) { const sl = take(P_SWOOSH, 40 + j + (h === h2 ? 4 : 0)); const a = c.clone().add(V3(-2.2, 1.2 - j * 0.55, 0.3)), b = c.clone().add(V3(2.2, 0.6 - j * 0.55, -0.3)); setSeg(sl, a, b, 0.22); sl.material.opacity = 0.95 * (1 - k); } } }
  if (tt > SC_C && tt < SC_C + 0.4) { const c = CLAW("R"), k = k01(tt, SC_C, SC_C + 0.4); bigHit(c, k, 0xff8a2b, 0.6); embers(c, k, 10, 5, 9); } }; }
const MOVE_META = {
  fault: {area: "attack", part: "Fault Line (claw spikes)", partWhy: "Both claws drive into the ground. The line runs 40 studs straight ahead at 100 studs/s: 15 damage and slowed 40% for 2 s to every enemy on it. Recharge 12 s.", focus: V3(0, 3, -9), side: 40, nums: "Same numbers in A / B / C: 15 damage · slowed 40% for 2 s · 40 studs · recharge 12 s. Upgrades: II 55 studs · III slow 3 s · ★ rubble 3 s."},
  shock: {area: "attack", part: "Shock Claws", partWhy: "Charge, then the next 3 Claw Slams within 8 s add +6 damage (14 + 6 = 20) and stun 0.4 s. Recharge 14 s.", focus: V3(0, 5, -7), side: 40, nums: "Same numbers in A / B / C: +6 damage · stun 0.4 s · 3 charges in 8 s · recharge 14 s. Upgrades: II 4 charges · III stun 0.6 s · ★ jumps to a 2nd enemy."},
  third: {area: "attack", part: "3rd move (replaces Shock Claws)", partWhy: "Three different moves for the slot, none of them a rear-up. Numbers from the 20-option list: Tail Cyclone 12 dmg, knockback 20, 16-stud circle, recharge 10 s · Ram Charge 16 dmg, 35-stud charge, shove 20, recharge 10 s · Saw Claw 10 + 10, 50 studs out and back, recharge 9 s.", focus: V3(0, 3, -6), side: 46, nums: "Each option here is a different move with its own numbers (from the 20-option list). Pick the move; its upgrades come in the plan."},
  drill: {area: "speed", part: "Drill Burrow (3-piece drill: snout + both forearms)", partWhy: "The pieces lock into one drill; underground up to 4 s at 1.5x run (74 studs/s), immune. Tap again: 10 damage + knock-up within 10 studs. An enemy Teno's tail slam pops it out stunned 1 s. Recharge 14 s.", focus: V3(0, 4, -24), side: 62, nums: "Same numbers in A / B / C. The clips come up early (after 0.9 s, ~67 studs). Upgrades: II surfacing 15 in 14 studs · III 5 s · ★ surfacing stuns 0.5 s."},
};
const MOVES = [{id: "fault", name: "Fault Line", variants: ["A", "B", "C"]}, {id: "third", name: "3rd Move", variants: ["A", "B", "C"]}, {id: "drill", name: "Drill Burrow", variants: ["A", "B", "C"]}].map(m => Object.assign(m, MOVE_META[m.id]));
for (const id in VM) for (const k in VM[id]) { const v = VM[id][k], ph = v.phases, tm = v.timing, up = v.update; v.phases = () => ph; v.timing = () => tm;
  v.update = tt => { poolsReset(); NEW_PARTS.drill = 0; NEW_PARTS.coils = 0; NEW_PARTS.saw = 0; NEW_PARTS.sawFly = null; rig.rotation.set(0, 0, 0); rig.visible = true; up(tt); }; }
