// Dilo parts rework: animation + VFX options v0.1 (Mecha Dino Arena), appended after app.js + rework.js (same engine: the real
// Dilo + kit, springs, ground lock, the game's cameras, raptor targets). MDA-639. Kepu 2026-12-10 19:19 picks "Spine Burst: B
// Barb Nova / Antivenom Pump: C Antidote Blast / Spring Jets: B Venom Wake" + "Now let's work on proper animations for these.
// They need to be quality animations as well as proper vfx."
// The ability and its timings are fixed (the picks): Barb Nova rings at 0.42 / 0.82 s, Antidote Blast at 0.62 s, Venom Wake a
// 0.25 s dash + a 5 s trail. A / B / C change the body animation and the VFX only.
// VFX are built only from things Roblox draws: Neon / glass parts (rings, domes, spikes, debris), ParticleEmitter-style sprites
// (here: deterministic particles, each one's path computed from its spawn time, so the scrubber works), Beams and Trails.
window.PAGE_VER = "v0.1";
window.PART_NOTE = "Picked abilities (MDA-639). A / B / C are animation + VFX packages; the ability, its numbers and timings stay the same in all three.";

// ---------- deterministic particles ----------
const hash = n => { let x = Math.sin(n * 127.1 + 311.7) * 43758.5453; return x - Math.floor(x); };
const T_SOFT = radialTex("rgba(255,255,255,1)", "rgba(255,255,255,0)");
const T_PLUS = (() => { const c = document.createElement("canvas"); c.width = c.height = 64; const x = c.getContext("2d"); x.fillStyle = "#fff"; x.shadowColor = "#fff"; x.shadowBlur = 8; x.fillRect(26, 10, 12, 44); x.fillRect(10, 26, 44, 12); return new THREE.CanvasTexture(c); })();
const T_STAR = (() => { const c = document.createElement("canvas"); c.width = c.height = 64; const x = c.getContext("2d"); x.fillStyle = "#fff"; x.beginPath(); for (let i = 0; i < 10; i++) { const a = i / 10 * Math.PI * 2 - Math.PI / 2, r = i % 2 ? 12 : 30; x.lineTo(32 + Math.cos(a) * r, 32 + Math.sin(a) * r); } x.fill(); return new THREE.CanvasTexture(c); })();
const T_SMOKE = radialTex("rgba(255,255,255,0.7)", "rgba(255,255,255,0)");
const pPool = {};
function psprite(tex, blend) { const k = tex.uuid + blend; const L = pPool[k] || (pPool[k] = []); let s = L.find(p => !p.visible); if (!s) { s = new THREE.Sprite(new THREE.SpriteMaterial({map: tex, transparent: true, depthWrite: false, blending: blend ? THREE.AdditiveBlending : THREE.NormalBlending})); fxGroup.add(s); L.push(s); } s.visible = true; return s; }
const _fxOff = fxOff;
fxOff = function () { _fxOff(); for (const k in pPool) pPool[k].forEach(s => s.visible = false); };
// emit n particles at t0 from origin; o: {dir(i) -> unit vec, speed:[a,b], life:[a,b], grav, size:[s0,s1], color, op, tex, add, drag, spread}
function emit(key, t0, t, n, origin, o) {
  const age0 = t - t0; if (age0 < 0) return;
  for (let i = 0; i < n; i++) {
    const r1 = hash(key * 977 + i), r2 = hash(key * 613 + i * 7.1), r3 = hash(key * 251 + i * 3.3), r4 = hash(key * 89 + i * 11.7);
    const delay = (o.stagger || 0) * r4, age = age0 - delay; if (age < 0) continue;
    const life = o.life[0] + (o.life[1] - o.life[0]) * r3; if (age > life) continue;
    const u = age / life, sp = o.speed[0] + (o.speed[1] - o.speed[0]) * r2;
    const d = o.dir(i, r1, r2, r3);
    const k = o.drag ? (1 - Math.exp(-o.drag * age)) / o.drag : age;
    const p = origin.clone().addScaledVector(d, sp * k); p.y += -0.5 * (o.grav || 0) * age * age + (o.rise || 0) * age;
    if (o.floor !== undefined && p.y < o.floor) p.y = o.floor;
    const s = psprite(o.tex || T_SOFT, o.add !== false);
    s.position.copy(p); const sz = o.size[0] + (o.size[1] - o.size[0]) * u; s.scale.set(sz, sz, 1);
    s.material.color.set(typeof o.color === "function" ? o.color(u, i) : o.color);
    s.material.opacity = (o.op || 1) * (u < 0.1 ? u / 0.1 : 1) * (1 - Math.pow(u, o.fadePow || 2));
    s.material.rotation = (o.spin || 0) * age + r1 * 6;
  }
}
const dirSphere = (i, a, b) => { const th = a * Math.PI * 2, ph = Math.acos(2 * b - 1); return new THREE.Vector3(Math.sin(ph) * Math.cos(th), Math.abs(Math.cos(ph)) * 0.8 + 0.2, Math.sin(ph) * Math.sin(th)).normalize(); };
const dirFlat = (i, a) => { const th = a * Math.PI * 2; return new THREE.Vector3(Math.cos(th), 0.15, Math.sin(th)).normalize(); };
const dirUp = cone => (i, a, b) => { const th = a * Math.PI * 2, r = b * cone; return new THREE.Vector3(Math.cos(th) * r, 1, Math.sin(th) * r).normalize(); };
// meshes
const G_WALL = new THREE.CylinderGeometry(1, 1, 1, 48, 1, true), G_DOME = new THREE.SphereGeometry(1, 32, 16, 0, Math.PI * 2, 0, Math.PI / 2), G_BOX1 = new THREE.BoxGeometry(1, 1, 1), G_CRACK = new THREE.BoxGeometry(0.35, 0.06, 1), G_COLUMN = new THREE.CylinderGeometry(1, 1, 1, 20, 1, true);
function wall(c, r, h, col, op) { const m = fxMesh("wall", G_WALL, col, op); m.material.side = THREE.DoubleSide; m.position.set(c.x, h / 2, c.z); m.scale.set(r, h, r); return m; }
function dome(c, r, col, op, ys) { const m = fxMesh("dome", G_DOME, col, op); m.material.side = THREE.DoubleSide; m.position.set(c.x, 0, c.z); m.scale.set(r, r * (ys || 1), r); return m; }
function cracks(key, c, n, len, op, col) { for (let i = 0; i < n; i++) { const a = hash(key + i) * Math.PI * 2, l = len * (0.6 + 0.4 * hash(key * 3 + i)); const m = fxMesh("crack", G_CRACK, col || 0x2a2f22, op); m.position.set(c.x + Math.sin(a) * (3 + l / 2), 0.12, c.z + Math.cos(a) * (3 + l / 2)); m.rotation.y = a; m.scale.set(1, 1, l); } }
function debris(key, t0, t, n, c, col) { const age = t - t0; if (age < 0 || age > 1.4) return; for (let i = 0; i < n; i++) { const a = hash(key + i) * Math.PI * 2, sp = 10 + 14 * hash(key * 5 + i), up = 10 + 10 * hash(key * 7 + i); const p = new THREE.Vector3(c.x + Math.sin(a) * (2 + sp * age), Math.max(0.3, up * age - 22 * age * age), c.z + Math.cos(a) * (2 + sp * age)); const m = fxMesh("debris", G_BOX1, col || 0x6b5a3a, 1 - Math.max(0, (age - 1) / 0.4)); m.position.copy(p); const s = 0.5 + 0.7 * hash(key * 11 + i); m.scale.set(s, s, s); m.rotation.set(age * 6 + i, age * 4, 0); } }
function streak(from, dir, d, len, col, op, w) { const a = from.clone().addScaledVector(dir, Math.max(0, d - len)), b = from.clone().addScaledVector(dir, d); return beam(a, b, col, op, w); }

// ---------- enemies: knock-up tumble, daze stars, slow frost, venom drips ----------
enemyAt = function (E, t) {
  const P = E.path; let i = 0; while (i < P.length - 1 && t > P[i + 1][0]) i++;
  let x, z, yaw, run;
  if (t <= P[0][0] || P.length === 1) [, x, z, yaw, run] = P[0];
  else if (i >= P.length - 1) { [, x, z, yaw] = P[P.length - 1]; run = 0; }
  else { const a = P[i], b = P[i + 1], u = (t - a[0]) / (b[0] - a[0]); x = a[1] + (b[1] - a[1]) * u; z = a[2] + (b[2] - a[2]) * u; yaw = a[3] + (b[3] - a[3]) * Math.min(1, u * 2); run = b[4] != null ? b[4] : a[4]; }
  let px = 0, pz = 0, flinch = 0, flash = 0, lift = 0, roll = 0;
  for (const h of E.hits || []) { const u = t - h.t; if (u < 0) continue;
    if (h.push) { const T = h.pushTime || 0.45, k = 1 - Math.pow(1 - Math.min(1, u / T), 3); px += h.push[0] * k; pz += h.push[1] * k; if (u < T) { const q = u / T; lift = Math.max(lift, 4 * (h.lift || 3) * q * (1 - q)); roll = Math.max(roll, Math.sin(q * Math.PI) * (h.roll || 40)); } }
    flinch = Math.max(flinch, Math.max(0, 1 - u / 0.45)); if (u < 0.1) flash = 1; }
  return {x: x + px, z: z + pz, yaw, run, flinch, flash, lift, roll};
};
drawEnemies = function (v, t) {
  const L = v.enemies || [];
  RAPS.forEach((R, i) => { const E = L[i]; R.g.visible = !!E; if (!E) return;
    const s = enemyAt(E, t), stun = inW(E.stunned, t), slow = inW(E.slowed, t), ven = inW(E.venom, t);
    const run = stun ? 0 : s.run * (slow ? 0.6 : 1), ph = t * 15 * (slow ? 0.6 : 1), sn = Math.sin(ph), cs = Math.cos(ph), f = s.flinch;
    const A = {RootJoint: [10 * f - 6 * run + (stun ? -10 : 0), 0, s.roll + (stun ? 10 * Math.sin(t * 4) : 0)], Neck: [12 * f - 4 * run + (stun ? -14 : 0), stun ? 18 * Math.sin(t * 3) : 0, 0], Head: [10 * f, stun ? 10 * Math.sin(t * 3 + 1) : 0, 0], Jaw: [-22 * f - (stun ? 14 : 0), 0, 0],
      ArmL: [-25 * f - 20 * (s.lift > 0.2 ? 1 : 0), 0, 0], ArmR: [-25 * f - 20 * (s.lift > 0.2 ? 1 : 0), 0, 0], Tail1: [-10 * f, Math.sin(t * 1.3) * 4, 0], Tail2: [0, Math.sin(t * 1.3 - .7) * 5, 0],
      LegL: [-8 * f + 34 * sn * run + (s.lift > 0.2 ? 20 : 0), 0, 0], LegR: [-8 * f - 34 * sn * run + (s.lift > 0.2 ? 30 : 0), 0, 0], KneeL: [-10 * f - (18 + 22 * Math.max(0, cs)) * run - (s.lift > 0.2 ? 40 : 0), 0, 0], KneeR: [-10 * f - (18 + 22 * Math.max(0, -cs)) * run - (s.lift > 0.2 ? 50 : 0), 0, 0]};
    R.pose(A, new THREE.Vector3(s.x, 0, s.z), rad(s.yaw), R.rest + s.lift - (stun ? 0.8 : 0) + Math.abs(cs) * 1.0 * run);
    const g = ven ? 0.12 + 0.06 * Math.sin(t * 9) : 0;
    R.mats.forEach(m => { if (s.flash) m.emissive.setRGB(0.42, 0.42, 0.38); else if (slow) m.emissive.setRGB(0.05, 0.14, 0.32); else m.emissive.setRGB(g * 0.25, g, g * 0.1); });
    if (E.ally) R.mats.forEach(m => m.emissive.lerp(ALLY_COL, 0.22));
    const head = new THREE.Vector3(s.x, 14 + s.lift, s.z);
    if (stun) for (let k = 0; k < 3; k++) { const a = t * 6 + k * 2.1, st = psprite(T_STAR, true); st.position.set(head.x + Math.cos(a) * 2.6, head.y + 1, head.z + Math.sin(a) * 2.6); st.scale.set(1.6, 1.6, 1); st.material.color.set(0xffd21a); st.material.opacity = 1; }
    if (slow) emit(900 + i, E.slowed[0][0], t, 10, new THREE.Vector3(s.x, 4, s.z), {dir: dirSphere, speed: [1, 3], life: [0.5, 0.9], size: [1.1, 0.2], color: 0xbfe6ff, rise: 3, stagger: Math.max(0.01, E.slowed[0][1] - E.slowed[0][0] - 0.9), op: 0.8});
    if (ven) emit(800 + i, E.venom[0][0], t, 14, new THREE.Vector3(s.x, 9, s.z), {dir: dirSphere, speed: [1, 3], life: [0.4, 0.8], size: [0.9, 0.4], color: 0x9cf05a, grav: 30, stagger: Math.max(0.01, E.venom[0][1] - E.venom[0][0] - 0.8), op: 0.9});
    if (s.lift > 0.3) emit(700 + i, 0, t, 0, head, {dir: dirSphere, speed: [0, 0], life: [1, 1], size: [1, 1], color: 0xffffff});
  });
};

// ---------- body keys ----------
const KA = {};
// Barb Nova A · Double Pulse
KA.NV_SINK = P({RootJoint: [-3, 0, 0], Neck: [6, 0, 0], Head: [-6, 0, 0], ArmL: [-10, 0, 0], LegL: [8, 0, 0], KneeL: [-18, 0, 0], AnkleL: [8, 0, 0], Tail1: [4, 0, 0]});
KA.NV_CURL = P({RootJoint: [-8, 0, 0], Neck: [26, 0, 0], Head: [-26, 0, 0], Jaw: [-4, 0, 0], ArmL: [-34, 0, 8], LegL: [22, 0, 0], KneeL: [-46, 0, 0], AnkleL: [20, 0, 0], Tail1: [14, 0, 0], Tail2: [12, 0, 0], Tail3: [8, 0, 0], Tail4: [6, 0, 0]});
KA.NV_POP = P({RootJoint: [16, 0, 0], Neck: [32, 0, 0], Head: [-10, 0, 0], Jaw: [-44, 0, 0], ArmL: [-40, 0, -34], LegL: [-4, 0, 0], KneeL: [-2, 0, 0], AnkleL: [-10, 0, 0], Tail1: [-22, 0, 0], Tail2: [-16, 0, 0], Tail3: [-10, 0, 0], Tail4: [-6, 0, 0]}, null, {up: 1.1});
KA.NV_RECURL = P({RootJoint: [-4, 0, 0], Neck: [18, 0, 0], Head: [-18, 0, 0], Jaw: [-8, 0, 0], ArmL: [-26, 0, 4], LegL: [14, 0, 0], KneeL: [-32, 0, 0], AnkleL: [14, 0, 0], Tail1: [10, 0, 0], Tail2: [8, 0, 0]});
KA.NV_POP2 = P({RootJoint: [12, 22, 0], Neck: [26, -10, 0], Head: [-8, -6, 0], Jaw: [-40, 0, 0], ArmL: [-38, 0, -30], KneeL: [-6, 0, 0], AnkleL: [-6, 0, 0], Tail1: [-18, -24, 0], Tail2: [-12, -18, 0], Tail3: [-8, -12, 0]}, null, {up: 0.8});
KA.NV_SETTLE = P({RootJoint: [2, 6, 0], Neck: [8, -2, 0], Head: [-6, 0, 0], Jaw: [-10, 0, 0], ArmL: [-10, 0, 0], KneeL: [-14, 0, 0], AnkleL: [6, 0, 0], Tail1: [-2, 8, 0], Tail2: [0, 6, 0]});
// Barb Nova B · Hood Cannon
KA.HC_REAR = P({RootJoint: [14, 0, 0], Neck: [30, 0, 0], Head: [-22, 0, 0], Jaw: [-18, 0, 0], ArmL: [-22, 0, -10], KneeL: [-14, 0, 0], AnkleL: [6, 0, 0], Tail1: [10, 0, 0], Tail2: [8, 0, 0]}, null, {fwd: -0.8});
KA.HC_FIRE = P({RootJoint: [-6, 0, 0], Neck: [-4, 0, 0], Head: [6, 0, 0], Jaw: [-30, 0, 0], ArmL: [-14, 0, 0], LegL: [8, 0, 0], KneeL: [-30, 0, 0], AnkleL: [12, 0, 0], Tail1: [-16, 0, 0], Tail2: [-10, 0, 0]}, null, {fwd: -1.2});
KA.HC_REAR2 = P({RootJoint: [8, 0, 0], Neck: [22, 0, 0], Head: [-16, 0, 0], Jaw: [-14, 0, 0], ArmL: [-18, 0, -6], KneeL: [-16, 0, 0], AnkleL: [6, 0, 0], Tail1: [6, 0, 0]});
KA.HC_SPINFIRE = P({RootJoint: [-2, 0, 0], Neck: [8, 0, 0], Head: [-4, 0, 0], Jaw: [-34, 0, 0], ArmL: [-30, 0, -26], KneeL: [-24, 0, 0], AnkleL: [10, 0, 0], Tail1: [-10, 0, 0], Tail2: [-8, 0, 0], Tail3: [-6, 0, 0]});
// Barb Nova C · Quake Spines
KA.QS_LIFTL = P({RootJoint: [6, 0, -8], Neck: [16, 0, 0], Head: [-12, 0, 0], Jaw: [-14, 0, 0], ArmL: [-18, 0, 0], Tail1: [6, 0, 0], Tail2: [4, 0, 0]}, {LegL: [34, 0, 0], KneeL: [-66, 0, 0], AnkleL: [28, 0, 0], KneeR: [-18, 0, 0], AnkleR: [8, 0, 0]}, {side: -0.4});
KA.QS_STAMP = P({RootJoint: [-10, 0, 2], Neck: [-10, 0, 0], Head: [14, 0, 0], Jaw: [-34, 0, 0], ArmL: [-26, 0, -12], KneeL: [-34, 0, 0], AnkleL: [14, 0, 0], Tail1: [-18, 0, 0], Tail2: [-14, 0, 0], Tail3: [-10, 0, 0]}, {LegL: [-2, 0, 0], LegR: [14, 0, 0]}, {up: 0});
KA.QS_LIFTR = P({RootJoint: [6, 0, 8], Neck: [14, 0, 0], Head: [-10, 0, 0], Jaw: [-14, 0, 0], ArmL: [-18, 0, 0], Tail1: [6, 0, 0]}, {LegR: [34, 0, 0], KneeR: [-66, 0, 0], AnkleR: [28, 0, 0], KneeL: [-18, 0, 0], AnkleL: [8, 0, 0]}, {side: 0.4});
KA.QS_STAMP2 = P({RootJoint: [-10, 0, -2], Neck: [-10, 0, 0], Head: [14, 0, 0], Jaw: [-36, 0, 0], ArmL: [-26, 0, -12], KneeL: [-34, 0, 0], AnkleL: [14, 0, 0], Tail1: [-18, 0, 0], Tail2: [-14, 0, 0], Tail3: [-10, 0, 0]}, {LegR: [-2, 0, 0], LegL: [14, 0, 0]});
// Antidote Blast A · Plunge
KA.AB_COIL = P({RootJoint: [-8, 0, 0], Neck: [-14, 0, 0], Head: [12, 0, 0], Jaw: [-6, 0, 0], ArmL: [-34, 0, 14], LegL: [14, 0, 0], KneeL: [-36, 0, 0], AnkleL: [14, 0, 0], Tail1: [6, 0, 0], Tail2: [6, 0, 0], Tail3: [4, 0, 0]});
KA.AB_POP = P({RootJoint: [14, 0, 0], Neck: [28, 0, 0], Head: [-14, 0, 0], Jaw: [-34, 0, 0], ArmL: [-14, 0, -44], LegL: [-2, 0, 0], KneeL: [-2, 0, 0], AnkleL: [-8, 0, 0], Tail1: [-18, 0, 0], Tail2: [-14, 0, 0], Tail3: [-8, 0, 0]}, null, {up: 1.0});
KA.AB_PROUD = P({RootJoint: [6, 0, 0], Neck: [14, 0, 0], Head: [-8, 0, 0], Jaw: [-8, 0, 0], ArmL: [-10, 0, -16], KneeL: [-6, 0, 0], AnkleL: [2, 0, 0], Tail1: [-8, 0, 0], Tail2: [-6, 0, 0]});
// Antidote Blast B · Geyser
KA.GY_REAR = P({RootJoint: [16, 0, 0], Neck: [26, 0, 0], Head: [-18, 0, 0], Jaw: [-20, 0, 0], ArmL: [-30, 0, -20], KneeL: [-14, 0, 0], AnkleL: [6, 0, 0], Tail1: [12, 0, 0], Tail2: [10, 0, 0], Tail3: [6, 0, 0]}, null, {fwd: -0.8});
KA.GY_SLAM = P({RootJoint: [-14, 0, 0], Neck: [-12, 0, 0], Head: [16, 0, 0], Jaw: [-30, 0, 0], ArmL: [-6, 0, -8], LegL: [10, 0, 0], KneeL: [-38, 0, 0], AnkleL: [16, 0, 0], Tail1: [-20, 0, 0], Tail2: [-16, 0, 0], Tail3: [-10, 0, 0]}, null, {fwd: 0.8});
KA.GY_LOOK = P({RootJoint: [2, 0, 0], Neck: [16, 0, 0], Head: [-4, 0, 0], Jaw: [-10, 0, 0], ArmL: [-12, 0, -8], KneeL: [-12, 0, 0], AnkleL: [4, 0, 0], Tail1: [-4, 0, 0]});
// Antidote Blast C · Heartbeat
KA.HB_IN = P({RootJoint: [-4, 0, 0], Neck: [-4, 0, 0], Head: [4, 0, 0], Jaw: [-4, 0, 0], ArmL: [-24, 0, 8], KneeL: [-20, 0, 0], AnkleL: [8, 0, 0], Tail1: [4, 0, 0]});
KA.HB_BEAT = P({RootJoint: [4, 0, 0], Neck: [8, 0, 0], Head: [-4, 0, 0], Jaw: [-12, 0, 0], ArmL: [-18, 0, -12], KneeL: [-12, 0, 0], AnkleL: [4, 0, 0], Tail1: [-4, 0, 0]}, null, {up: 0.3});
KA.HB_BIG = P({RootJoint: [12, 0, 0], Neck: [22, 0, 0], Head: [-6, 0, 0], Jaw: [-38, 0, 0], ArmL: [-20, 0, -40], KneeL: [-4, 0, 0], AnkleL: [-4, 0, 0], Tail1: [-14, 0, 0], Tail2: [-10, 0, 0]}, null, {up: 0.9});
// Venom Wake
KA.VW_SLITHER = P({RootJoint: [-12, 0, 0], Neck: [-20, 0, 0], Head: [16, 0, 0], Jaw: [-8, 0, 0], ArmL: [20, 0, 0], KneeL: [-40, 0, 0], AnkleL: [12, 0, 0], LegL: [-10, 0, 0], Tail1: [-6, 0, 0], Tail2: [-4, 0, 0]}, null, {up: 0});
KA.VW_STOP = P({RootJoint: [8, -10, 4], Neck: [16, 8, 0], Head: [-8, 4, 0], Jaw: [-12, 0, 0], ArmL: [-14, 0, 0], KneeL: [-30, 0, 0], AnkleL: [12, 0, 0], Tail1: [8, 16, 0], Tail2: [6, 12, 0], Tail3: [4, 8, 0]}, {LegL: [26, 0, 0], LegR: [16, 0, 0]});

// ---------- the options ----------
const RING1 = 0.42, RING2 = 0.82, BLAST = 0.62;
// enemies shared per part (the same fight in every option)
const NOVA_EN = [{path: [[0, 8, -36, 172, 1], [0.42, 6, -22, 176, 1], [3, 6, -22, 176, 0]], hits: [{t: 0.5, dmg: 7, push: [3, -14], lift: 3.5, roll: 50}, {t: 0.92, dmg: 7, tag: "slow", text: "7 SLOW"}], slowed: [[0.92, 2.42]]},
  {path: [[0, -24, -26, 130, 0]], hits: [{t: 0.97, dmg: 7, tag: "slow", text: "7 SLOW"}], slowed: [[0.97, 2.47]]}];
const BLAST_EN = [{path: [[0, 8, -24, 175, 1], [0.62, 6, -16, 175, 1]], hits: [{t: 0.7, dmg: 0, tag: "stun", push: [4, -16], lift: 4, roll: 60, text: "PUSHED"}], stunned: [[1.0, 1.5]]},
  {ally: true, path: [[0, -22, -10, 80, 0]], hits: [{t: 0.8, dmg: 0, heal: true, text: "+20"}]}];
const WAKE_EN = [{path: [[0, 26, -6, 270, 1], [1.1, 4, -6, 270, 1], [3.4, -12, -6, 270, 1]], hits: [{t: 1.12, dmg: 3, tag: "venom", text: "SLOWED"}], slowed: [[1.12, 2.6]], venom: [[1.12, 3.6]]}];
VM = {
  nova: {
    A: {name: "A · Double Pulse", sub: "pop, re-curl, pop", keys: [[0, READY], [0.12, KA.NV_SINK, "io"], [0.38, KA.NV_CURL, "io"], [0.42, KA.NV_CURL], [0.47, KA.NV_POP, "out5"], [0.62, KA.NV_RECURL, "io"], [0.82, KA.NV_RECURL], [0.87, KA.NV_POP2, "out5"], [1.15, KA.NV_SETTLE, "io"], [1.9, READY, "io"]], frill: [[0.08, 1.5]],
      osc: [osc("RootJoint", 2, 2.5, 22, 0.12, 0.42, 0.3, 0), osc("Neck", 0, 2, 22, 0.12, 0.42, 0.3, 0, 1), osc("RootJoint", 2, 4, 11, 0.47, 0.62, 0, 0.1), osc("Tail3", 1, 14, 6, 0.87, 1.6, 0, 0.6), osc("Tail5", 1, 18, 6, 0.87, 1.7, 0, 0.6, 0.9)],
      enemies: NOVA_EN, fx: "nova_a",
      notes: ["Wind-up: sinks, then curls into a tight ball and trembles harder while the barbs slide out and cyan light pulls into the hood.", "Ring 1: pops open with a hop. A white-cyan flash, a shockwave ring and wall on the ground, 12 spines with streaks, dust kicked up, cracks in the ground. The close raptor is thrown and tumbles.", "Ring 2: a quick re-curl, then a second pop with a twist. A blue ring and frost mist; whatever it hits frosts over (slowed).", "Settles with the tail swinging back."], ref: "Pokémon's Pin Missile / Horizon Spikesnout bursts (curl, then explode)."},
    B: {name: "B · Hood Cannon", sub: "the hood fires them", keys: [[0, READY], [0.34, KA.HC_REAR, "io"], [0.42, KA.HC_REAR], [0.46, KA.HC_FIRE, "out5"], [0.66, KA.HC_REAR2, "io"], [0.82, KA.HC_REAR2], [0.86, KA.HC_SPINFIRE, "out5"], [1.25, KA.NV_SETTLE, "io"], [1.9, READY, "io"]], frill: [[0.05, 1.6]], spin: [0.82, 1.18, 360],
      osc: [osc("Jaw", 0, 6, 14, 0.1, 0.42, 0.3, 0), osc("Tail4", 1, 14, 5, 0.46, 1.4, 0, 0.6)],
      enemies: NOVA_EN, fx: "nova_b",
      notes: ["Wind-up: rears up with the hood fully open, the barbs glow hotter on the rim (a clear tell).", "Ring 1: slams forward and the hood fires all 12 barbs like cannons: a muzzle flash at each barb, long glowing tracers, a dome-shaped shockwave.", "Ring 2: spins a full turn while firing, so the second ring sprays out in a spiral with blue tracers.", "The most \"weapon\" of the three."], ref: "Zoids / Gundam funnels (barrels around the head firing at once) + a spin shot."},
    C: {name: "C · Quake Spines", sub: "stamps, spikes erupt", keys: [[0, READY], [0.3, KA.QS_LIFTL, "io"], [0.42, KA.QS_STAMP, "in2"], [0.6, KA.QS_LIFTR, "io"], [0.82, KA.QS_STAMP2, "in2"], [1.2, KA.NV_SETTLE, "io"], [1.9, READY, "io"]], frill: [[0.05, 1.5]],
      osc: [osc("Tail3", 0, 12, 6, 0.42, 1.4, 0, 0.6), osc("Tail4", 0, 16, 6, 0.44, 1.5, 0, 0.6, 0.7)],
      enemies: NOVA_EN, fx: "nova_c",
      notes: ["Lifts the left foot, then stamps on ring 1: a wave of crystal spikes erupts out of the ground to 14 studs with rock debris and a dust ring, and the 12 spines skim out low.", "Lifts the right foot and stamps again on ring 2: a blue frost spike wave and blue spines.", "Heavy and grounded: you feel both rings through the floor.", "Cost: the ground spikes are extra parts to spawn (still light, they sink after 0.5 s)."], ref: "Monster Hunter's stomp quakes / Pokémon's Spikes."},
  },
  blast: {
    A: {name: "A · Plunge", sub: "coil, then burst open", keys: [[0, READY], [0.45, KA.AB_COIL, "io"], [0.62, KA.AB_COIL], [0.67, KA.AB_POP, "out5"], [0.95, KA.AB_PROUD, "io"], [1.6, KA.AB_PROUD], [2.2, READY, "io"]], frill: [[0.62, 1.7]], sac: [[0.4, 0.66]],
      osc: [osc("RootJoint", 2, 2.5, 18, 0.2, 0.62, 0.4, 0), osc("Tail2", 0, 8, 6, 0.67, 1.4, 0, 0.6)],
      enemies: BLAST_EN, fx: "blast_a",
      notes: ["Wind-up: coils small, trembling, while the plunger primes and antidote bubbles rise out of the pump.", "Blast: bursts open tall with the arms flung out. Antidote splashes out of the pump, a double blue shockwave rolls out, and a green healing dome flashes to 25 studs.", "Green + signs rise off you and every squadmate it heals; the raptor in range is thrown back and dazed (stars).", "Holds a proud stance, then settles."], ref: "Overwatch Ana's Biotic Grenade / Lúcio's Sound Barrier burst."},
    B: {name: "B · Geyser", sub: "slam, antidote rains", keys: [[0, READY], [0.42, KA.GY_REAR, "io"], [0.62, KA.GY_REAR], [0.67, KA.GY_SLAM, "in2"], [0.95, KA.GY_SLAM], [1.3, KA.GY_LOOK, "io"], [2.3, READY, "io"]], frill: [[0.62, 1.6]],
      osc: [osc("Tail3", 0, 12, 5, 0.67, 1.5, 0, 0.6)],
      enemies: BLAST_EN, fx: "blast_b",
      notes: ["Wind-up: rears up high.", "Blast: slams the front down (the shockwave), and a geyser of antidote shoots out of the back pump into the air.", "It rains down over 25 studs for half a second: splashes where it lands, + signs on the healed.", "The heal is easy to see from far away (the column)."], ref: "World of Warcraft's Healing Rain / a geyser."},
    C: {name: "C · Heartbeat", sub: "two beats, then the big one", keys: [[0, READY], [0.12, KA.HB_IN, "io"], [0.18, KA.HB_BEAT, "out5"], [0.3, KA.HB_IN, "io"], [0.38, KA.HB_BEAT, "out5"], [0.55, KA.HB_IN, "io"], [0.62, KA.HB_IN], [0.67, KA.HB_BIG, "out5"], [1.2, KA.AB_PROUD, "io"], [2.0, READY, "io"]], frill: [[0.62, 1.5]], sac: [[0.16, 0.26], [0.36, 0.46], [0.62, 0.9]],
      enemies: BLAST_EN, fx: "blast_c",
      notes: ["Wind-up: the pump beats twice like a heart: the chest pulses, a small blue ring and a glow on each beat.", "Blast: the third beat is the big one: a bright core flash, a big shockwave, and glowing heal links from you to each squadmate.", "+ signs on everyone healed; the raptor is thrown and dazed.", "The wind-up has a rhythm players learn to read."], ref: "Heartbeat pulses (Dead by Daylight terror radius, defibrillator charge)."},
  },
  wake: {
    A: {name: "A · Jet Streak", sub: "exhaust + bubbling trail", keys: [[0, READY], [0.05, N.J_STREAM, "out5"], [0.25, N.J_STREAM], [0.34, N.J_SKID, "out"], [0.62, N.J_ABSORB, "io"], [1.1, READY, "io"]], dash: [0, 0.25, 0, 14, 0, -24],
      osc: [osc("Tail3", 1, 10, 9, 0.0, 0.25, 0, 0), osc("Tail5", 1, 14, 9, 0.0, 0.3, 0, 0, 1)],
      enemies: WAKE_EN, fx: "wake_a",
      notes: ["Goes flat out like a missile, legs trailing; the tail booster blasts green-orange exhaust.", "Skids to a stop with a spray of dust, then the knees soak it up.", "The trail: bubbling toxic puddles with a glowing edge and green mist rising off them for 5 s.", "A raptor running through it frosts green-blue (slowed + venom) with drips."], ref: "Octane's jump-pad boost (Apex) + Singed's poison trail (League)."},
    B: {name: "B · Slither", sub: "a snake-like S dash", keys: [[0, READY], [0.05, KA.VW_SLITHER, "out5"], [0.25, KA.VW_SLITHER], [0.36, KA.VW_STOP, "out"], [0.9, READY, "io"]], dash: [0, 0.25, 0, 14, 0, -24],
      osc: [osc("Neck", 1, 18, 5, 0.03, 0.3, 0.05, 0.05), osc("Tail1", 1, -18, 5, 0.03, 0.3, 0.05, 0.05, 0.6), osc("Tail3", 1, -24, 5, 0.03, 0.3, 0.05, 0.05, 1.2), osc("RootJoint", 1, 10, 5, 0.03, 0.3, 0.05, 0.05, 0.3)],
      enemies: WAKE_EN, fx: "wake_b", wave: true,
      notes: ["Drops low and slithers forward in an S like a cobra: the neck, body and tail wave.", "Stops with a body twist, the tail curling round.", "The trail is a wavy ribbon of venom goo that follows the S, dripping and bubbling for 5 s.", "Same distance and speed; only the look snakes."], ref: "A cobra / sidewinder."},
    C: {name: "C · Rocket Skim", sub: "a burning green line", keys: [[0, READY], [0.04, N.J_TUCK, "out5"], [0.22, N.J_TUCK], [0.3, N.J_SLIDE, "out"], [0.7, N.J_SLIDE], [1.15, READY, "io"]], hop: [0.0, 0.27, 1.6], dash: [0, 0.25, 0, 14, 0, -24],
      enemies: WAKE_EN, fx: "wake_c",
      notes: ["Tucks and skims just over the ground on the booster.", "Lands in a low slide with green sparks.", "The trail is a line of green venom fire with dark smoke rising for 5 s.", "Reads as \"don't walk there\" the clearest; the fire is the most particles of the three."], ref: "Ratchet & Clank / Crash's burning trails."},
  },
};
MOVES = [
  {id: "nova", key: "dspine", name: "Barb Nova", area: "defense", len: 2.6, part: "Barb Crown (on the hood rim)", partWhy: "Picked: two rings of 12 spines, 0.4 s apart, 7 each. Ring 1 knocks back 14 studs (within 14); ring 2 slows 30% 1.5 s. Wind-up 0.42 s."},
  {id: "blast", key: "dpump", name: "Antidote Blast", area: "defense", len: 2.6, part: "Back Pump (on the back)", partWhy: "Picked: at the jolt (0.62 s) heal 20 + cleanse you and squadmates within 25 studs; a shockwave throws enemies within 14 studs back 16 and dazes 0.5 s."},
  {id: "wake", key: "djets", name: "Venom Wake", area: "speed", len: 3.4, part: "Tail Booster (at the tail base)", partWhy: "Picked: every dash leaves a 5 s poison trail, 4 studs wide: venom + 30% slow while on it + 1 s. Dash as now (40-65 studs)."},
];
for (const m of MOVES) for (const k in VM[m.id]) { const v = VM[m.id][k]; v.len = m.len; }
PHV.nova = {A: [[0, 0.42, "Wind-up: curl, barbs slide out"], [0.42, 0.62, "Ring 1: knock back"], [0.62, 0.82, "Re-curl"], [0.82, 1.2, "Ring 2: slow"], [1.2, 2.6, "Settle"]],
  B: [[0, 0.42, "Wind-up: rear, hood glows"], [0.42, 0.66, "Ring 1: the hood fires"], [0.66, 0.82, "Rear again"], [0.82, 1.2, "Ring 2: spin fire"], [1.2, 2.6, "Settle"]],
  C: [[0, 0.42, "Wind-up: lift left foot"], [0.42, 0.6, "Stamp: ring 1 + spikes"], [0.6, 0.82, "Lift right foot"], [0.82, 1.2, "Stamp: ring 2 frost"], [1.2, 2.6, "Settle"]]};
PHV.blast = {A: [[0, 0.62, "Wind-up: coil, bubbles"], [0.62, 1.0, "Blast: splash + shockwave + heal"], [1.0, 2.6, "Recover"]], B: [[0, 0.62, "Wind-up: rear up"], [0.62, 0.95, "Slam + geyser"], [0.95, 1.6, "Antidote rain heals"], [1.6, 2.6, "Recover"]], C: [[0, 0.62, "Two heartbeats"], [0.62, 1.1, "Big beat: blast + heal links"], [1.1, 2.6, "Recover"]]};
PHV.wake = {A: [[0, 0.25, "Dash: exhaust"], [0.25, 0.7, "Skid stop"], [0.7, 3.4, "Trail: raptor runs through"]], B: [[0, 0.25, "Slither dash"], [0.25, 0.9, "Twist stop"], [0.9, 3.4, "Trail: raptor runs through"]], C: [[0, 0.25, "Skim dash"], [0.25, 0.7, "Slide"], [0.7, 3.4, "Trail: raptor runs through"]]};
PH_BASE.nova = PHV.nova.A; PH_BASE.blast = PHV.blast.A; PH_BASE.wake = PHV.wake.A;

// ---------- the kit on the picked timings (DiloKitV2FX moves, re-timed for two rings) ----------
function novaKit(kit, t) {
  for (const R of Object.values(kit.rigs)) R.delta.identity();
  for (const p of kit.pieces) { p.hide = false; p.mat.color.copy(p.base); }
  let ext = 0, heat = 0, hidden = false;
  if (t < RING1) { ext = ease(t / RING1); heat = ext; } else if (t < RING1 + 0.2) hidden = true; else if (t < RING2) { ext = ease((t - RING1 - 0.2) / (RING2 - RING1 - 0.2)); heat = ext; } else if (t < RING2 + 1.2) hidden = true; else if (t < RING2 + 1.7) heat = 1 - ease((t - RING2 - 1.2) / 0.5);
  for (const name in kit.rigs) if (name.startsWith("DS_Barb")) kit.rigs[name].delta.makeTranslation(0, 0, -0.25 * KK * ext);
  glow(kit, ["DS_Tip", "DS_MagWin"], t > RING1 + 0.2 && t < RING2 + 0.1 ? HOT.blue : HOT.cyan, heat);
  for (const p of kit.pieces) if (p.rig && p.rig.startsWith("DS_Barb")) p.hide = hidden;
}
const hoodC = () => { const k = KIT_BY.dspine; return centre(k, "DS_Tip") || dPos().add(new THREE.Vector3(0, 14, -6)); };
const CYAN = 0x5fe8ff, ICE = 0x9fd8ff, BLUE = 0x4da3ff, GREEN = 0x9cf05a, HEAL = 0x7dff9a;
const FX = {
  nova_a(v, kit, t) {
    const c = dPos(), h = hoodC();
    if (t < RING1) emit(11, 0.05, t, 26, h, {dir: dirSphere, speed: [-9, -6], life: [0.3, 0.45], size: [1.4, 0.3], color: CYAN, stagger: 0.3, op: 0.9}); // light pulled into the hood
    [[RING1, CYAN, 0xe8ffff, 21], [RING2, BLUE, ICE, 22]].forEach(([r, col, hot, key], k) => { const u = t - r; if (u < 0 || u > 1.6) return;
      if (u < 0.12) spr(hot, 18 * (1 - u / 0.12) + 4, 1, h);
      if (u < 0.5) { ring(c, 2 + 30 * E.out(u / 0.5), col, 0.75 * (1 - u / 0.5)); wall(c, 2 + 28 * E.out(u / 0.5), 6 * (1 - u / 0.5) + 0.5, col, 0.35 * (1 - u / 0.5)); }
      if (u < 0.5) { const dir0 = k * 0.26; for (let i = 0; i < 12; i++) { const a = dir0 + i / 12 * Math.PI * 2, o = h.clone(), d = new THREE.Vector3(Math.sin(a), (7 - o.y) / 30, Math.cos(a)).normalize(); const dist = 3 + u * 90; if (dist > 46) continue; const m = fxMesh("spine", G_SPINE, hot, 1); m.position.copy(o).addScaledVector(d, dist); m.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), d); streak(o, d, dist, 8, col, 0.55, 0.8); } }
      if (k === 0) { emit(31, r, t, 30, c.clone().setY(0.6), {dir: dirFlat, speed: [14, 24], life: [0.6, 1.1], size: [2.5, 6], color: 0xc9b58a, add: false, tex: T_SMOKE, op: 0.55, drag: 2.5}); cracks(41, c, 9, 7, 0.8 * (1 - Math.max(0, (u - 1.0) / 0.6)), 0x29321f); }
      else { if (u < 1.2) disc(c, 15, ICE, 0.18 * (1 - u / 1.2)); emit(32, r, t, 36, c.clone().setY(1), {dir: dirFlat, speed: [6, 14], life: [0.8, 1.4], size: [2.5, 5], color: 0xdff3ff, add: false, tex: T_SMOKE, op: 0.45, drag: 1.5, rise: 2}); }
    });
  },
  nova_b(v, kit, t) {
    const c = dPos(), h = hoodC();
    if (t < RING1) { emit(12, 0.0, t, 18, h, {dir: dirSphere, speed: [1, 3], life: [0.2, 0.35], size: [1.2, 0.2], color: CYAN, stagger: 0.38, op: 1}); spr(CYAN, 5 + 6 * (t / RING1), 0.5 * (t / RING1), h); }
    [[RING1, CYAN, 0xe8ffff, 0], [RING2, BLUE, ICE, 1]].forEach(([r, col, hot, k]) => { const u = t - r; if (u < 0 || u > 1.0) return;
      const spinA = k === 1 ? (Math.PI * 2) * E.out(Math.min(1, u / 0.36)) : 0;
      if (u < 0.45) for (let i = 0; i < 12; i++) { const launch = k === 1 ? i * 0.03 : 0, uu = u - launch; if (uu < 0) continue; const a = i / 12 * Math.PI * 2 + (k === 1 ? i * 0.52 : 0), d = new THREE.Vector3(Math.sin(a), (7 - h.y) / 32, Math.cos(a)).normalize(); const dist = 3 + uu * 110; if (dist > 44) continue; const o = h.clone().addScaledVector(d, 2.5); if (uu < 0.07) spr(hot, 3.2, 1, o);
        const m = fxMesh("spine", G_SPINE, hot, 1); m.position.copy(o).addScaledVector(d, dist); m.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), d); m.scale.set(1.2, 1.6, 1.2); streak(o, d, dist, 20, col, 0.7 * (1 - uu / 0.45), 0.9); }
      if (u < 0.55) dome(c, 3 + 26 * E.out(u / 0.55), col, 0.22 * (1 - u / 0.55), 0.5);
      if (u < 0.14) spr(hot, 22 * (1 - u / 0.14) + 4, 1, h);
      if (u < 1.0) ring(c, 15, 0x1a1a1a, 0.18 * (1 - u)); // scorch
    });
  },
  nova_c(v, kit, t) {
    const c = dPos();
    [[RING1, CYAN, 0xe8ffff, 0, 0x8ff0ff], [RING2, BLUE, ICE, 1, 0xcfeaff]].forEach(([r, col, hot, k, spikeCol]) => { const u = t - r; if (u < 0 || u > 1.4) return;
      const foot = c.clone().add(new THREE.Vector3(k ? -2.8 : 2.8, 0, -1));
      if (u < 0.12) spr(hot, 16, 1 - u / 0.12, foot.clone().setY(1));
      // spike wave: 3 rows of spikes rising at the wave front and sinking behind it
      for (let row = 0; row < 3; row++) { const rr = 4 + row * 4.5, tt0 = row * 0.07, uu = u - tt0; if (uu < 0 || uu > 0.6) continue; const hgt = Math.sin(Math.min(1, uu / 0.6) * Math.PI) * (3.4 - row * 0.5); const n = 10 + row * 6;
        for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2 + row * 0.3 + k * 0.2; const m = fxMesh("gspike", G_SPIKE, spikeCol, 0.95); m.position.set(c.x + Math.sin(a) * rr, hgt * 0.5, c.z + Math.cos(a) * rr); m.scale.set(1.3, Math.max(0.05, hgt / 3.2) * 1.6, 1.3); m.rotation.set(Math.sin(a) * 0.35, 0, -Math.cos(a) * 0.35); } }
      debris(51 + k * 40, r, t, 14, foot, k ? 0x8ea4b0 : 0x6b5a3a);
      emit(61 + k, r, t, 26, c.clone().setY(0.8), {dir: dirFlat, speed: [10, 18], life: [0.7, 1.2], size: [3, 7], color: k ? 0xdfefff : 0xc9b58a, add: false, tex: T_SMOKE, op: 0.5, drag: 2});
      if (u < 0.5) { for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2 + k * 0.26, d = new THREE.Vector3(Math.sin(a), 0, Math.cos(a)); const dist = 4 + u * 90; if (dist > 44) continue; const m = fxMesh("spine", G_SPINE, hot, 1); m.position.copy(c).setY(2.2).addScaledVector(d, dist); m.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), d); streak(c.clone().setY(2.2), d, dist, 7, col, 0.5, 0.7); } }
      if (u < 0.5) ring(c, 2 + 26 * E.out(u / 0.5), col, 0.6 * (1 - u / 0.5));
    });
  },
  blast_a(v, kit, t) {
    const c = dPos(), pump = centre(kit, "DP_Fluid") || c.clone().setY(16);
    if (t < BLAST) emit(71, 0.05, t, 22, pump, {dir: dirUp(0.4), speed: [3, 6], life: [0.4, 0.7], size: [0.7, 0.2], color: 0x7fe0ff, stagger: 0.5, op: 0.9});
    const u = t - BLAST; if (u < 0) return;
    if (u < 0.14) spr(0xe8fbff, 24 * (1 - u / 0.14) + 4, 1, pump);
    emit(72, BLAST, t, 40, pump, {dir: dirUp(1.1), speed: [12, 22], life: [0.6, 1.0], size: [1.2, 0.5], color: (q, i) => i % 3 ? 0x6fd8ff : HEAL, grav: 40, op: 1, floor: 0.4});
    [0, 0.12].forEach((d, j) => { const uu = u - d; if (uu < 0 || uu > 0.55) return; ring(c, 2 + 30 * E.out(uu / 0.55), j ? 0xbfe6ff : BLUE, 0.8 * (1 - uu / 0.55)); wall(c, 2 + 28 * E.out(uu / 0.55), 5 * (1 - uu / 0.55) + 0.4, BLUE, 0.3 * (1 - uu / 0.55)); });
    if (u < 0.6) dome(c, 25 * E.out(Math.min(1, u / 0.3)), HEAL, 0.16 * (1 - u / 0.6));
    healPlus(v, t, c);
  },
  blast_b(v, kit, t) {
    const c = dPos(), pump = centre(kit, "DP_Fluid") || c.clone().setY(16);
    const u = t - BLAST; if (u < 0) return;
    if (u < 0.12) spr(0xffffff, 16, 1 - u / 0.12, c.clone().setY(1));
    if (u < 0.5) { ring(c, 2 + 30 * E.out(u / 0.5), BLUE, 0.75 * (1 - u / 0.5)); wall(c, 2 + 28 * E.out(u / 0.5), 4 * (1 - u / 0.5) + 0.4, BLUE, 0.3 * (1 - u / 0.5)); }
    emit(81, BLAST, t, 24, c.clone().setY(0.6), {dir: dirFlat, speed: [12, 20], life: [0.6, 1.0], size: [3, 6], color: 0xc9b58a, add: false, tex: T_SMOKE, op: 0.5, drag: 2.5});
    // the geyser column out of the pump, then rain over 25 studs
    if (u < 0.6) { const hgt = 34 * E.out(Math.min(1, u / 0.25)) , op = u < 0.4 ? 0.55 : 0.55 * (1 - (u - 0.4) / 0.2); const m = fxMesh("column", G_COLUMN, 0xbff6ff, Math.min(1, op * 1.5)); m.position.set(pump.x, pump.y + hgt / 2, pump.z); m.scale.set(2, hgt, 2); const m2 = fxMesh("column", G_COLUMN, 0x6fd8ff, op); m2.position.copy(m.position); m2.scale.set(3.2, hgt * 0.9, 3.2); if (u < 0.5) spr(0xe8fbff, 10, 0.8, pump.clone().setY(pump.y + hgt)); emit(82, BLAST, t, 30, pump, {dir: dirUp(0.12), speed: [40, 55], life: [0.5, 0.7], size: [1.4, 0.6], color: 0xbff3ff, grav: 40, op: 1}); }
    for (let i = 0; i < 90; i++) { const t0 = BLAST + 0.35 + hash(i * 3.1) * 0.55, uu = t - t0; if (uu < 0 || uu > 0.6) continue; const a = hash(i) * Math.PI * 2, r = Math.sqrt(hash(i * 7)) * 25; const x = c.x + Math.sin(a) * r, z = c.z + Math.cos(a) * r; const fallT = 0.35;
      if (uu < fallT) { const s = psprite(T_SOFT, true); s.position.set(x, 36 * (1 - uu / fallT) + 0.5, z); s.scale.set(1.1, 3.0, 1); s.material.color.set(0xdffaff); s.material.opacity = 0.9; }
      else { const q = (uu - fallT) / (0.6 - fallT); const m = ring(new THREE.Vector3(x, 0, z), 0.4 + 2.2 * q, HEAL, 0.7 * (1 - q)); } }
    if (u > 0.3 && u < 1.6) disc(c, 25, HEAL, 0.08 * Math.min(1, (u - 0.3) / 0.2) * (1 - Math.max(0, (u - 1.2) / 0.4)));
    healPlus(v, t, c, 0.3);
  },
  blast_c(v, kit, t) {
    const c = dPos(), pump = centre(kit, "DP_Fluid") || c.clone().setY(16);
    [0.18, 0.38].forEach(b => { const u = t - b; if (u < 0 || u > 0.4) return; ring(c, 2 + 9 * E.out(u / 0.4), BLUE, 0.6 * (1 - u / 0.4)); spr(0x8fd0ff, 8 * (1 - u / 0.4) + 3, 0.8 * (1 - u / 0.4), pump); });
    const u = t - BLAST; if (u < 0) return;
    if (u < 0.18) spr(0xffffff, 26 * (1 - u / 0.18) + 4, 1, pump);
    if (u < 0.55) { ring(c, 2 + 30 * E.out(u / 0.55), BLUE, 0.85 * (1 - u / 0.55)); dome(c, 2 + 26 * E.out(u / 0.55), BLUE, 0.2 * (1 - u / 0.55), 0.6); }
    emit(91, BLAST, t, 30, pump, {dir: dirSphere, speed: [8, 16], life: [0.4, 0.8], size: [1.4, 0.3], color: 0xbfe6ff, op: 1, drag: 3});
    // heal links: pulses travel from the dilo to each squadmate
    (v.enemies || []).forEach(E => { if (!E.ally) return; const s = enemyAt(E, t); const to = new THREE.Vector3(s.x, 8, s.z); if (u < 0.9) { beam(pump, to, HEAL, 0.65 * (1 - u / 0.9), 1.2); for (let k = 0; k < 3; k++) { const q = ((u * 2.5) + k / 3) % 1; spr(HEAL, 2.6, 0.9 * (1 - u / 0.9), pump.clone().lerp(to, q)); } } });
    healPlus(v, t, c);
  },
  wake_a(v, kit, t) { wakeBase(v, t, "a"); },
  wake_b(v, kit, t) { wakeBase(v, t, "b"); },
  wake_c(v, kit, t) { wakeBase(v, t, "c"); },
};
function healPlus(v, t, c, d0) {
  const t0 = BLAST + 0.12 + (d0 || 0);
  emit(101, t0, t, 14, c.clone().setY(6), {dir: dirUp(1.4), speed: [1.5, 3], life: [0.8, 1.2], size: [1.6, 1.2], color: HEAL, tex: T_PLUS, rise: 6, stagger: 0.4, op: 1});
  (v.enemies || []).forEach((E, i) => { if (!E.ally) return; const s = enemyAt(E, t); emit(111 + i, t0 + 0.08, t, 10, new THREE.Vector3(s.x, 6, s.z), {dir: dirUp(1.4), speed: [1.5, 3], life: [0.8, 1.2], size: [1.5, 1.1], color: HEAL, tex: T_PLUS, rise: 6, stagger: 0.4, op: 1}); if (t - t0 > 0 && t - t0 < 0.5) ring(new THREE.Vector3(s.x, 0, s.z), 3 + 4 * (t - t0), HEAL, 0.6 * (1 - (t - t0) / 0.5)); });
}
function wakeBase(v, t, style) {
  const [a, b, x0, z0, x1, z1] = v.dash, c = dPos();
  const dashU = Math.min(1, Math.max(0, (t - a) / (b - a)));
  const T0 = 0.25, T1 = 5.25, back = new THREE.Vector3(x0 - x1, 0, z0 - z1).normalize(), side = new THREE.Vector3(-back.z, 0, back.x);
  const tail = centre(KIT_BY.djets, "DJ_Glow") || c.clone().setY(9);
  const len = Math.hypot(x1 - x0, z1 - z0), n = Math.round(len / 2.2);
  const op = t < T0 ? 1 : Math.min(1, (T1 - t) / 0.6);
  // the dash itself
  if (t < b + 0.05) {
    if (style === "a") for (let i = 0; i < 6; i++) spr(i < 2 ? 0xfff0c0 : (i % 2 ? 0xff8a2a : GREEN), 4 - i * 0.5, 0.9, tail.clone().addScaledVector(back, 1 + i * 1.8));
    if (style === "c") { for (let i = 0; i < 5; i++) spr(i < 2 ? 0xeaffd0 : GREEN, 3.6 - i * 0.5, 0.9, tail.clone().addScaledVector(back, 1 + i * 1.6)); }
    if (style === "b") emit(121, 0, t, 18, c.clone().setY(1), {dir: dirSphere, speed: [2, 5], life: [0.3, 0.5], size: [1, 0.3], color: GREEN, grav: 20, stagger: 0.25, op: 0.9});
  }
  // stop: dust / sparks
  if (style === "a") emit(131, b, t, 22, c.clone().setY(0.6), {dir: (i, q, r) => new THREE.Vector3(-back.x + (q - .5) * 1.2, 0.35, -back.z + (r - .5) * 1.2).normalize(), speed: [10, 18], life: [0.5, 0.9], size: [2.5, 5.5], color: 0xc9b58a, add: false, tex: T_SMOKE, op: 0.55, drag: 2.5});
  if (style === "c") emit(132, b, t, 26, c.clone().setY(0.6), {dir: dirSphere, speed: [6, 12], life: [0.25, 0.5], size: [0.8, 0.2], color: 0xd8ff9a, grav: 30, op: 1});
  if (style === "b") emit(133, b, t, 16, c.clone().setY(0.6), {dir: dirFlat, speed: [6, 10], life: [0.5, 0.8], size: [2, 4], color: 0xa8c98a, add: false, tex: T_SMOKE, op: 0.45, drag: 2.5});
  // the trail (laid as the dash passes each point)
  if (t >= T1) return;
  for (let i = 0; i <= n; i++) { const q = i / n; if (q > dashU) break; const wv = style === "b" ? Math.sin(q * Math.PI * 4) * 2.4 : 0;
    const p = new THREE.Vector3(x0 + (x1 - x0) * q, 0, z0 + (z1 - z0) * q).addScaledVector(side, wv);
    const age = t - (a + q * (b - a)), born = Math.min(1, age / 0.15);
    if (style === "a") { disc(p, (2.2 + 0.4 * Math.sin(t * 3 + i)) * born, 0x5fbf2e, 0.55 * op); ring(p, 2.4 * born, 0xb8ff6a, 0.35 * op); if (i % 2 === 0) emit(200 + i, a + q * (b - a), t, 4, p.clone().setY(0.5), {dir: dirUp(0.3), speed: [1, 2], life: [0.9, 1.4], size: [1.6, 3.2], color: 0x9ce06a, add: false, tex: T_SMOKE, rise: 3, stagger: Math.max(0.05, T1 - t + 0.1) > 4 ? 3.6 : 3.6, op: 0.35 * op}); if (i % 3 === 0) { const bb = (t * 1.7 + hash(i)) % 1; const s = psprite(T_SOFT, true); s.position.copy(p).setY(0.4 + bb * 0.6); s.scale.set(0.9 * (1 - bb), 0.9 * (1 - bb), 1); s.material.color.set(0xd8ff9a); s.material.opacity = 0.8 * op; } }
    if (style === "b") { disc(p, 2.0 * born, 0x4f9e22, 0.6 * op); if (i % 2 === 0) { const bb = (t * 1.3 + hash(i * 3)) % 1; const s = psprite(T_SOFT, true); s.position.copy(p).setY(0.4 + bb * 0.9); s.scale.set(0.8 * (1 - bb), 0.8 * (1 - bb), 1); s.material.color.set(0xc8ff7a); s.material.opacity = 0.8 * op; } }
    if (style === "c") { const fl = 0.7 + 0.3 * Math.sin(t * 23 + i * 1.7); for (let k = 0; k < 2; k++) { const s = psprite(T_SOFT, true); s.position.copy(p).setY(1.2 + k * 1.3 + 0.4 * Math.sin(t * 17 + i)); s.scale.set(2.6 - k * 0.9, (3.2 - k) * fl * born, 1); s.material.color.set(k ? 0xeaffb0 : 0x7fe03a); s.material.opacity = 0.75 * op; } disc(p, 1.6 * born, 0x2a3a1a, 0.4 * op); if (i % 3 === 0) emit(300 + i, a + q * (b - a), t, 4, p.clone().setY(3), {dir: dirUp(0.2), speed: [2, 3], life: [1.0, 1.6], size: [2, 4.5], color: 0x3a4030, add: false, tex: T_SMOKE, rise: 4, stagger: 3.6, op: 0.3 * op}); }
  }
}
window.HOOK_FX = (m, v, kit, t) => {
  if (m.id === "nova") novaKit(kit, t);
  const after0 = m.id === "nova" ? () => {} : partFX(m.id === "blast" ? "pump" : "jets", kit, t);
  return () => { after0(); FX[v.fx] && FX[v.fx](v, kit, t); };
};
window.HOOK_CAM = view => { // Venom Wake: frame the whole trail (it lies behind the dilo)
  if (M().id !== "wake") return null; const f = new THREE.Vector3(-2, 3, -4);
  if (view === "three") return [f.clone().add(new THREE.Vector3(46, 34, 30)), f]; if (view === "side") return [f.clone().add(new THREE.Vector3(66, 8, 0)), f]; if (view === "top") return [new THREE.Vector3(f.x, 95, f.z + 0.01), f]; return null; };
window.__dilo.MOVES = MOVES; window.__dilo.VM = VM;
for (const k in PICKS) delete PICKS[k];
cur = 0; variant = "A"; tt = 0; simV = null;
// "Now" is gone on this page (new abilities): renderAll lists only the versions a part has
renderAll();
