// Troodon parts animations mockup app v0.1 (Mecha Dino Arena). Kepu 2026-12-11 14:09 "okay now to work on the troodon kit" ->
// "Same as the Dilo" + "New abilities for parts"; animations: "Not enough impact / weight", "Effects too weak".
// Engine copied from tools/dilo_parts_anim_mockup/app.js v0.1 (the Dilo page, not edited): the real Troodon (TROO =
// TroodonModelData geometry from tools/troodon_generator.py --look B --json, x2 like in game) wearing the real kit (KIT =
// TrooKitLooksV2 1.0 rows, same pieces, rigs and builder rules as the game). The kit rigs move like TrooKitV2FX 1.0 (rotor
// spins, lantern / pod / bud / puck / turret fly, plate stacks fling, tail rings spin). The body runs like TrooPose 1.7: key
// poses through the same springs (SPR, sub-stepped at 300 Hz), root push spring (w 20, z 0.9), ground lock on the feet.
// "Now" = the tracks TrooPose 1.7 plays today, key for key, and today's effects (TrooPartsFX / TrooSlotFX, simplified).
// A / B / C = new body tracks (more keys, roll / yaw, leg plant, oscillations, spin, hop, root push on three axes) plus
// stronger effects (fx 1: bigger flashes, impact rings, trails, scorch, numbers on the targets, camera shake on impacts).
// Every option keeps the server's timings. Units: studs (the rig is built at scale 2 like the game). Front = -Z, +X = L side.
const $ = id => document.getElementById(id);
const rad = THREE.MathUtils.degToRad;
const cv = $("cv");
const renderer = new THREE.WebGLRenderer({canvas: cv, antialias: true, preserveDrawingBuffer: true});
renderer.setPixelRatio(Math.min(2, window.devicePixelRatio || 1));
renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFSoftShadowMap;
const scene = new THREE.Scene();
const SKY = 0x8cc3e6;
scene.background = new THREE.Color(SKY); scene.fog = new THREE.Fog(SKY, 220, 520);
const cam = new THREE.PerspectiveCamera(34, 16 / 9, 0.5, 1200);
scene.add(new THREE.HemisphereLight(0xdfeeff, 0x4f6a33, 0.66));
const sun = new THREE.DirectionalLight(0xfff1d6, 0.82); sun.castShadow = true; sun.position.set(30, 60, 25);
sun.shadow.mapSize.set(2048, 2048); Object.assign(sun.shadow.camera, {left: -70, right: 70, top: 70, bottom: -70, near: 1, far: 200});
sun.shadow.bias = -0.0006; scene.add(sun); scene.add(sun.target);
const fillL = new THREE.DirectionalLight(0xbfd9ff, 0.3); fillL.position.set(-40, 20, -30); scene.add(fillL);

// ---------- ground (studded grass, the island) ----------
function noiseTex(base, spread, n) {
  const c = document.createElement("canvas"); c.width = c.height = 256; const x = c.getContext("2d");
  x.fillStyle = base; x.fillRect(0, 0, 256, 256);
  let sd = 1234567; const rnd = () => { sd |= 0; sd = sd + 0x6D2B79F5 | 0; let q = Math.imul(sd ^ sd >>> 15, 1 | sd); q = q + Math.imul(q ^ q >>> 7, 61 | q) ^ q; return ((q ^ q >>> 14) >>> 0) / 4294967296; };
  for (let i = 0; i < n; i++) { const v = (rnd() - .5) * spread; x.fillStyle = `rgba(${v > 0 ? 255 : 0},${v > 0 ? 255 : 0},${v > 0 ? 200 : 0},${Math.abs(v)})`; x.fillRect(rnd() * 256, rnd() * 256, 2 + rnd() * 6, 2 + rnd() * 6); }
  const t = new THREE.CanvasTexture(c); t.wrapS = t.wrapT = THREE.RepeatWrapping; return t;
}
const gTex = noiseTex("#5f9a40", 0.16, 2600); gTex.repeat.set(70, 70);
const ground = new THREE.Mesh(new THREE.PlaneGeometry(1200, 1200), new THREE.MeshLambertMaterial({map: gTex}));
ground.rotation.x = -Math.PI / 2; ground.receiveShadow = true; scene.add(ground);
const propMat = new THREE.MeshLambertMaterial({color: 0x8d8f99}), trunkMat = new THREE.MeshLambertMaterial({color: 0x8a6a45}), leafMat = new THREE.MeshLambertMaterial({color: 0x3f8f3a});
function box(w, h, d, m, x, y, z, ry) { const b = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), m); b.position.set(x, y, z); b.rotation.y = ry || 0; b.castShadow = b.receiveShadow = true; scene.add(b); return b; }
[[-80, -90, 14, 9], [75, -130, 18, 12], [-115, 30, 22, 15], [105, 25, 12, 8], [-30, -170, 26, 14], [40, 120, 16, 10], [130, -70, 20, 13]].forEach(([x, z, w, h], i) => { box(w, h, w * 0.8, propMat, x, h / 2, z, i); box(w * 0.6, h * 0.5, w * 0.5, propMat, x + w * 0.4, h * 0.25, z + 3, i + 1); });
[[-65, -125], [95, -50], [-110, -20], [60, 90], [-55, 95], [120, -150], [-140, -100]].forEach(([x, z]) => { box(2.4, 26, 2.4, trunkMat, x, 13, z); for (let k = 0; k < 4; k++) box(14, 1, 3.2, leafMat, x + Math.cos(k * 1.57) * 6, 26, z + Math.sin(k * 1.57) * 6, k * 1.57); });
// a target dummy (a training bot's spot) 40 studs ahead, so the shots have somewhere to go
const dummy = new THREE.Group(); scene.add(dummy);
{ const m = new THREE.MeshLambertMaterial({color: 0xb8a27a}), r = new THREE.MeshLambertMaterial({color: 0xc8362e});
  const post = new THREE.Mesh(new THREE.CylinderGeometry(0.8, 0.8, 9, 10), m); post.position.y = 4.5; post.castShadow = true; dummy.add(post);
  const body = new THREE.Mesh(new THREE.BoxGeometry(5, 6, 3), m); body.position.y = 10; body.castShadow = true; dummy.add(body);
  const ring = new THREE.Mesh(new THREE.TorusGeometry(1.8, 0.35, 8, 24), r); ring.position.set(0, 10, 1.6); dummy.add(ring);
  dummy.position.set(0, 0, -44); }

// ---------- rig (DinoModelBuilder layout: segments, joints, rest frames) ----------
function cfm(a) { const m = new THREE.Matrix4(); m.set(a[3], a[4], a[5], a[0], a[6], a[7], a[8], a[1], a[9], a[10], a[11], a[2], 0, 0, 0, 1); return m; }
const tmpE = new THREE.Euler();
function rot(p, y, r) { tmpE.set(rad(r), rad(y), rad(p), "ZYX"); return new THREE.Matrix4().makeRotationFromEuler(tmpE); }
const SCALE = 2;
const dino = (() => {
  const g = new THREE.Group(); scene.add(g);
  const cache = {}, mat = hex => cache[hex] || (cache[hex] = new THREE.MeshLambertMaterial({color: parseInt(hex, 16)}));
  const segs = {}, parts = [], roots = {};
  for (const s of TROO.segs) {
    roots[s.n] = cfm(s.root); const rootInv = roots[s.n].clone().invert(); segs[s.n] = [];
    for (const p of s.parts) {
      const m = new THREE.Mesh(new THREE.BoxGeometry(p.s[0], p.s[1], p.s[2]), mat(p.c)); m.matrixAutoUpdate = false; m.castShadow = true; g.add(m);
      const kind = p.n.includes("_frill") ? "frill" : p.n.includes("_fold") ? "fold" : p.n === "Jaw_sac" ? "sac" : "";
      const info = {name: p.n, seg: s.n, mesh: m, model: cfm(p.cf), local: rootInv.clone().multiply(cfm(p.cf)), size: p.s, kind};
      segs[s.n].push(info); parts.push(info);
    }
  }
  const joints = TROO.joints.map(j => ({n: j.n, p0: j.p0, p1: j.p1, c0: cfm(j.c0), c1inv: cfm(j.c1).invert()}));
  return {g, segs, parts, roots, joints, pos: new THREE.Vector3(), yaw: 0, y: 0, frillS: 0, frillM: new THREE.Matrix4(), sac: 1, W: {}, TS: new THREE.Matrix4()};
})();
const byName = n => dino.parts.find(p => p.name === n);
const feet = dino.parts.filter(p => p.seg.startsWith("Foot"));
const frillHub = (() => { const v = new THREE.Vector3(), q = new THREE.Vector3(); let n = 0; for (const p of dino.parts) if (p.kind === "frill" && /[LR]\da$/.test(p.name)) { q.setFromMatrixPosition(p.local); v.add(q); n++; } v.divideScalar(Math.max(1, n)); v.z = 0; return v; })();
const _c = new THREE.Vector3(), _sacM = new THREE.Matrix4();
function poseDino(A) {
  const W = {HRP: new THREE.Matrix4()};
  for (const j of dino.joints) { const v = A[j.n] || [0, 0, 0]; W[j.p1] = W[j.p0].clone().multiply(j.c0).multiply(rot(v[0], v[1], v[2])).multiply(j.c1inv); }
  const TS = dino.TS.makeTranslation(dino.pos.x, dino.y, dino.pos.z).multiply(new THREE.Matrix4().makeRotationY(dino.yaw)).multiply(new THREE.Matrix4().makeScale(SCALE, SCALE, SCALE));
  _sacM.makeScale(dino.sac, dino.sac, dino.sac);
  for (const p of dino.parts) {
    const m = p.mesh.matrix.copy(TS).multiply(W[p.seg]);
    if (p.kind === "frill") { p.mesh.visible = dino.frillS > 0; m.multiply(dino.frillM); }
    else if (p.kind === "fold") p.mesh.visible = !(dino.frillS > 0);
    m.multiply(p.local);
    if (p.kind === "sac" && dino.sac !== 1) m.multiply(_sacM);
  }
  dino.W = W;
}
// rest: lowest point of the body (the HRP height above the ground)
let restMinY = 0;
{ poseDino({}); let minY = Infinity; for (const p of dino.parts) { for (let i = 0; i < 8; i++) { _c.set((i & 1 ? .5 : -.5) * p.size[0], (i & 2 ? .5 : -.5) * p.size[1], (i & 4 ? .5 : -.5) * p.size[2]).applyMatrix4(p.mesh.matrix); minY = Math.min(minY, _c.y); } } restMinY = minY; }
function feetMinY() { let minY = Infinity; for (const p of feet) for (let i = 0; i < 8; i++) { _c.set((i & 1 ? .5 : -.5) * p.size[0], (i & 2 ? .5 : -.5) * p.size[1], (i & 4 ? .5 : -.5) * p.size[2]).applyMatrix4(p.mesh.matrix); minY = Math.min(minY, _c.y); } return minY; }
const restFeetY = (() => { dino.y = 0; poseDino({}); return feetMinY(); })();

// ---------- the kit (TrooKitLooksV2 rows; k = 0.5 puts the x2-space rows into the rig's unscaled space) ----------
// row: [key, name, shape, seg, rig|null, cf(3 or 12), rgb, mat, size, (C: ax, r0, r1)]
const KK = 0.5;
function cfOf(c) { const m = new THREE.Matrix4(); if (c.length === 3) return m.makeTranslation(c[0] * KK, c[1] * KK, c[2] * KK); m.set(c[3], c[4], c[5], c[0] * KK, c[6], c[7], c[8], c[1] * KK, c[9], c[10], c[11], c[2] * KK, 0, 0, 0, 1); return m; }
const KMAT = {};
function kitMat(rgb, m) {
  const key = rgb + m; if (KMAT[key]) return KMAT[key].clone();
  const col = new THREE.Color(rgb);
  let mt;
  if (m === "N") mt = new THREE.MeshBasicMaterial({color: col});
  else if (m === "M") mt = new THREE.MeshPhongMaterial({color: col, shininess: 70, specular: 0x666666});
  else if (m === "G") mt = new THREE.MeshPhongMaterial({color: col, transparent: true, opacity: 0.45, shininess: 90});
  else mt = new THREE.MeshLambertMaterial({color: col});
  KMAT[key] = mt; return mt.clone();
}
const HOOD_MOUNT = () => null; // the troodon has no hood
const KIT_BY = {};
function buildKit(key) {
  const rows = KIT.filter(r => r[0] === key);
  const g = new THREE.Group(); scene.add(g); g.visible = false;
  const rigs = {}, pieces = [];
  for (const r of rows) if (r[2] === "E") rigs[r[1]] = {name: r[1], seg: r[3], parent: r[4], frame: cfOf(r[5]), delta: new THREE.Matrix4(), mount: HOOD_MOUNT(r[1])};
  for (const r of rows) {
    const [, name, t, seg, rig, c, rgb, m, s] = r;
    if (t === "E") continue;
    const geoms = [];
    if (t === "B") geoms.push([new THREE.BoxGeometry(Math.max(0.02, s[0]) * KK, Math.max(0.02, s[1]) * KK, Math.max(0.02, s[2]) * KK), new THREE.Matrix4()]);
    else if (t === "S") { const d = Math.max(s[0], s[1], s[2]) * KK; geoms.push([new THREE.SphereGeometry(d / 2, 14, 10), new THREE.Matrix4()]); }
    else if (t === "C") {
      const ax = r[9], d = (r[10] + r[11]) * KK, len = s[ax] * KK;
      const geo = new THREE.CylinderGeometry(d / 2, d / 2, Math.max(0.02, len), 16); geo.rotateZ(-Math.PI / 2); // along X like a Roblox cylinder
      const align = ax === 0 ? new THREE.Matrix4() : ax === 1 ? new THREE.Matrix4().makeRotationY(Math.PI / 2) : new THREE.Matrix4().makeRotationZ(Math.PI / 2);
      geoms.push([geo, align]);
    } else if (t === "T") {
      const b = s, ai = (b[0] <= b[1] && b[0] <= b[2]) ? 0 : (b[1] <= b[2] ? 1 : 2);
      const tube = b[ai] / 2 * KK, outer = Math.max(b[0], b[1], b[2]) / 2 * KK, rr = outer - tube;
      const align = ai === 0 ? new THREE.Matrix4().makeRotationY(Math.PI / 2) : ai === 2 ? new THREE.Matrix4().makeRotationX(Math.PI / 2) : new THREE.Matrix4();
      const n = 10, seglen = 2 * Math.PI * rr / n;
      for (let i = 0; i < n; i++) { const a = i / n * 2 * Math.PI; geoms.push([new THREE.BoxGeometry(tube * 2, seglen * 1.08, tube * 2), align.clone().multiply(new THREE.Matrix4().makeRotationZ(a)).multiply(new THREE.Matrix4().makeTranslation(rr, 0, 0))]); }
    }
    const mt = kitMat(rgb, m);
    const base = mt.color.clone();
    for (const [geo, al] of geoms) {
      const mesh = new THREE.Mesh(geo, mt); mesh.matrixAutoUpdate = false; mesh.castShadow = m !== "N" && m !== "G"; g.add(mesh);
      pieces.push({name, seg, rig, mesh, model: cfOf(c).multiply(al), mat: mt, base});
    }
  }
  return {key, g, rigs, pieces};
}
const KEYS_ALL = ["omender", "olantern", "osapwall", "oshed", "oportal", "obloom", "oburst", "odome", "osleep", "osentry"];
KEYS_ALL.forEach(k => KIT_BY[k] = buildKit(k));
const _m1 = new THREE.Matrix4(), _m2 = new THREE.Matrix4(), _v1 = new THREE.Vector3();
// world matrix of a rig group now (segment now * rest^-1 * frame * delta), or riding its hood plate
function rigWorld(kit, name) {
  const R = kit.rigs[name];
  if (R.mount) {
    const plate = byName(R.mount);
    // the plate's rigid frame now: the folded hood hides it; open, it sits where the frill grow put it (no scaling of the kit)
    const noGrow = dino.TS.clone().multiply(dino.W.Neck).multiply(plate.local);
    _v1.setFromMatrixPosition(plate.mesh.matrix);
    noGrow.setPosition(_v1);
    return noGrow.multiply(plate.model.clone().invert()).multiply(R.frame).multiply(R.delta);
  }
  const parent = R.parent ? rigWorld(kit, R.parent).multiply(kit.rigs[R.parent].frame.clone().invert()) : dino.TS.clone().multiply(dino.W[R.seg]).multiply(dino.roots[R.seg].clone().invert());
  return parent.multiply(R.frame).multiply(R.delta);
}
function placeKit(kit) {
  const hoodOpen = dino.frillS > 0;
  const rw = {};
  for (const p of kit.pieces) {
    let m;
    if (p.rig) { if (!rw[p.rig]) rw[p.rig] = rigWorld(kit, p.rig).multiply(kit.rigs[p.rig].frame.clone().invert()); m = rw[p.rig].clone(); }
    else m = dino.TS.clone().multiply(dino.W[p.seg]).multiply(dino.roots[p.seg].clone().invert());
    p.mesh.matrix.copy(m.multiply(p.model));
    const onHood = p.rig && kit.rigs[p.rig] && kit.rigs[p.rig].mount;
    p.mesh.visible = !p.hide && (!onHood || hoodOpen);
  }
}
function glow(kit, prefixes, hot, u) {
  u = Math.max(0, Math.min(1, u));
  for (const p of kit.pieces) if (prefixes.some(x => p.name.startsWith(x))) p.mat.color.copy(p.base).lerp(hot, u);
}
const HOT = {green: new THREE.Color(0xe8ffce), yellow: new THREE.Color(0xfff8d2), pink: new THREE.Color(0xffdef8), cyan: new THREE.Color(0xe0fcff), blue: new THREE.Color(0xd6ecff), orange: new THREE.Color(0xffe2be), violet: new THREE.Color(0xf0e4ff), red: new THREE.Color(0xffcdc8)};
const COL = {green: 0x9cf05a, yellow: 0xffd21a, pink: 0xff4fd8, cyan: 0x5fe8ff, blue: 0x4da3ff, orange: 0xff7a1a, violet: 0xa66bff, red: 0xff3040};
const ease = u => { u = Math.max(0, Math.min(1, u)); return u * u * (3 - 2 * u); };
const easeOut = u => { u = Math.max(0, Math.min(1, u)); return 1 - (1 - u) * (1 - u); };
const centre = (kit, pre) => { const v = new THREE.Vector3(); let n = 0; for (const p of kit.pieces) if (p.name.startsWith(pre) && p.mesh.visible) { v.add(_v1.setFromMatrixPosition(p.mesh.matrix)); n++; } return n ? v.divideScalar(n) : null; };

// ---------- pose maths (TrooPose / DiloPose / the kit mockups) ----------
const E = {
  lin: u => u, io: u => u * u * (3 - 2 * u), out: u => 1 - Math.pow(1 - u, 3), out5: u => 1 - Math.pow(1 - u, 5),
  in: u => u * u * u, in2: u => u * u, back: u => { const c = 1.9; return 1 + (c + 1) * Math.pow(u - 1, 3) + c * Math.pow(u - 1, 2); },
};
function lerpPose(a, b, u) {
  const o = {}; const ks = new Set([...Object.keys(a), ...Object.keys(b)]);
  for (const k of ks) {
    if (k === "root") { const ra = a.root || {}, rb = b.root || {}; o.root = {}; for (const c of ["fwd", "up", "side"]) o.root[c] = (ra[c] || 0) + ((rb[c] || 0) - (ra[c] || 0)) * u; continue; }
    const va = a[k] || [0, 0, 0], vb = b[k] || [0, 0, 0]; o[k] = [0, 1, 2].map(i => va[i] + (vb[i] - va[i]) * u);
  }
  return o;
}
function sample(keys, t) {
  if (t <= keys[0][0]) return keys[0][1];
  for (let i = 1; i < keys.length; i++) if (t <= keys[i][0]) { const a = keys[i - 1], b = keys[i]; return lerpPose(a[1], b[1], (E[b[2] || "io"])((t - a[0]) / (b[0] - a[0]))); }
  return keys[keys.length - 1][1];
}
const BOTH = (o, extra) => { const r = Object.assign({}, o); for (const k in o) if (/L$/.test(k)) { const v = o[k]; r[k.slice(0, -1) + "R"] = [v[0], -v[1], -v[2]]; } return Object.assign(r, extra || {}); };
const plus = (a, b) => { const r = Object.assign({}, a); for (const k in b) { if (k === "root") { r.root = Object.assign({}, a.root || {}); for (const c in b.root) r.root[c] = (r.root[c] || 0) + b.root[c]; continue; } const o = r[k] || [0, 0, 0]; r[k] = [o[0] + b[k][0], o[1] + b[k][1], o[2] + b[k][2]]; } return r; };
// leg plant (v0.1, new for A / B / C): the legs hang from the hip axis the RootJoint turns about, so a body pitch / roll
// swings the feet; LegL / LegR take minus the RootJoint's pitch and roll (measured: root p +10 moves the feet 0.57 studs
// forward, LegL p -10 brings them back exactly; roll needs the same sign on both legs).
const plant = o => { const r = Object.assign({}, o), R = o.RootJoint || [0, 0, 0]; for (const L of ["LegL", "LegR"]) { const v = r[L] || [0, 0, 0]; r[L] = [v[0] - R[0], v[1], v[2] - R[2]]; } return r; };
const P = (o, extra, root) => { const r = plant(BOTH(o, extra)); if (root) r.root = root; return r; };

// ---------- springs (TrooPose sprK = the kit mockup SPR) ----------
const SPR = n => /^Arm/.test(n) ? [30, 0.55] : n === "RootJoint" ? [30, 0.85] : /^(Leg|Knee|Ankle)/.test(n) ? [36, 0.9]
  : n === "Neck" ? [26, 0.58] : n === "Head" ? [22, 0.55] : n === "Jaw" ? [34, 0.5] : /^Tail(\d)/.test(n) ? [18 - 2.2 * (+n.slice(4)), 0.42] : [24, 0.8];
const JN = TROO.joints.map(j => j.n);

// ---------- the moves (server timings, from TrooMovesServer 1.16 / TrooSlotServer 1.3 / TrooAttackServer) ----------
// Mender Drone: wind-up 0.45, flight 0.75, heals 4 / s; Arc Lantern: wind-up (release) 0.42, flight 0.55, zap at the landing,
// chain every 0.12 s, 1 s stun; Sap Wall: wind-up 0.34, flight 0.5, wall 100 wide x 30 tall (star); Feather Shed: burst 0.15,
// star shove 20 studs; Portal Rift: press 1 = end A under the feet, run (x1.25..1.55), press 2 = end B (drawn at 1.6 s);
// Bloom Tank (passive) = the Glow Pod Toss zone radius 27 (plain 20; release 0.34, flight 0.37, zone 3 s, star pulse at the end);
// Bloom Burst / Shield Dome / Sentry Pod: throw wind-up 0.34, flight 0.45 / 0.45 / 0.5 (dome opens 0.2 s later, grows
// 0.35 s; the sentry opens 0.15 s later, first shot +0.5 s, every 0.5 s); Sleep Dart: wind-up 0.3, dart 150 studs / s.
const TM = {mender: {go: 0.45, fly: 0.75}, lantern: {rel: 0.42, fly: 0.55, step: 0.12}, sap: {rel: 0.34, fly: 0.5},
  shed: {burst: 0.15}, portal: {press2: 1.6, run0: 0.05}, bloom: {rel: 0.34, fly: 0.37, zone: 3.0},
  burst: {rel: 0.34, fly: 0.45}, dome: {rel: 0.34, fly: 0.45, open: 0.2, grow: 0.35}, sleep: {rel: 0.3, speed: 150},
  sentry: {rel: 0.34, fly: 0.5, open: 0.15, first: 0.5, rate: 0.5}};
const READY = {};
// --- TrooPose 1.7 keys (copied, same numbers) ---
const K = {};
K.TA_WIND = BOTH({RootJoint: [9, 0, 0], Neck: [18, 0, 0], Head: [-14, 0, 0], Jaw: [-6, 0, 0], ArmL: [-48, 0, 0], LegL: [6, 0, 0], KneeL: [-12, 0, 0], AnkleL: [4, 0, 0], Tail1: [6, 0, 0], Tail2: [3, 0, 0]});
K.TA_HOLD = plus(K.TA_WIND, {ArmL: [-6, 0, 0], ArmR: [-6, 0, 0], Neck: [3, 0, 0]});
K.TA_THROW = BOTH({RootJoint: [-9, 0, 0], Neck: [-14, 0, 0], Head: [10, 0, 0], Jaw: [-14, 0, 0], ArmL: [88, 0, 0], KneeL: [-6, 0, 0], Tail1: [-10, 0, 0], Tail2: [-5, 0, 0]}, {LegL: [-6, 0, 0], LegR: [12, 0, 0], KneeR: [-16, 0, 0]});
K.TA_FOLLOW = BOTH({RootJoint: [-7, 0, 0], Neck: [-10, 0, 0], Head: [6, 0, 0], Jaw: [-6, 0, 0], ArmL: [62, 0, 0], KneeL: [-6, 0, 0], Tail1: [-8, 0, 0], Tail2: [-4, 0, 0]}, {LegL: [-6, 0, 0], LegR: [12, 0, 0], KneeR: [-16, 0, 0]});
K.TA_WIND_W = plus(K.TA_WIND, {ArmL: [0, 0, -12], ArmR: [0, 0, 12]});
K.TA_HOLD_W = plus(K.TA_HOLD, {ArmL: [0, 0, -12], ArmR: [0, 0, 12]});
K.TJ_LAND = BOTH({RootJoint: [-6, 0, 0], Neck: [8, 0, 0], Head: [-6, 0, 0], ArmL: [6, 0, 0], LegL: [24, 0, 0], KneeL: [-42, 0, 0], AnkleL: [18, 0, 0], Tail1: [6, 0, 0]});
K.MEND_SET = BOTH({RootJoint: [4, 0, 0], Neck: [10, 0, 0], Head: [-8, 0, 0], ArmL: [-12, 0, 0], Tail1: [3, 0, 0]});
K.MEND_GO = BOTH({RootJoint: [-3, 0, 0], Neck: [22, 0, 0], Head: [-20, 0, 0], Jaw: [-8, 0, 0], ArmL: [6, 0, 0], Tail1: [-4, 0, 0]});
K.LANT_GRAB_W = {RootJoint: [6, 0, -4], Neck: [10, 0, 0], Head: [-8, 0, 0], ArmL: [-62, 0, -21], ArmR: [-12, 0, 0], LegL: [4, 0, 0], KneeL: [-10, 0, 0], Tail1: [4, 0, 0]};
K.LANT_COCK_W = {RootJoint: [8, 0, 4], Neck: [16, 0, 0], Head: [-12, 0, 0], ArmL: [-82, 0, -33], ArmR: [-14, 0, 0], Tail1: [6, 0, 0]};
K.LANT_THROW = {RootJoint: [-8, 0, -2], Neck: [-12, 0, 0], Head: [8, 0, 0], ArmL: [105, 0, 10], ArmR: [18, 0, 0], LegL: [-6, 0, 0], LegR: [12, 0, 0], KneeR: [-16, 0, 0], Tail1: [-8, 0, 0]};
K.LANT_FOLLOW = {RootJoint: [-6, 0, 0], Neck: [-8, 0, 0], Head: [6, 0, 0], ArmL: [70, 0, 6], ArmR: [10, 0, 0], Tail1: [-6, 0, 0]};
K.PINNED = BOTH({RootJoint: [-12, 0, 0], Neck: [-24, 0, 0], Head: [12, 0, 0], Jaw: [-16, 0, 0], ArmL: [-34, 0, -16], LegL: [22, 0, 0], KneeL: [-44, 0, 0], AnkleL: [18, 0, 0], Tail1: [10, 0, 0], Tail2: [6, 0, 0]});
K.SHED_TENSE = plus(K.PINNED, {RootJoint: [4, 0, 0], Neck: [8, 0, 0], ArmL: [-10, 0, -10], ArmR: [-10, 0, 10]});
K.SHED_BURST = BOTH({RootJoint: [12, 0, 0], Neck: [26, 0, 0], Head: [-14, 0, 0], Jaw: [-30, 0, 0], ArmL: [-26, -20, -100], LegL: [-6, 0, 0], KneeL: [-10, 0, 0], Tail1: [-14, 0, 0], Tail2: [-8, 0, 0]});
K.SLEEP_COIL = {RootJoint: [6, 0, 0], Neck: [22, 0, 0], Head: [-18, 0, 0], Jaw: [-4, 0, 0], Tail1: [6, 0, 0]};
K.SLEEP_SNAP = {RootJoint: [-6, 0, 0], Neck: [-16, 0, 0], Head: [10, 0, 0], Jaw: [-10, 0, 0], Tail1: [-6, 0, 0]};
const FWD = {TA_WIND: -0.9, TA_HOLD: -0.9, TA_WIND_W: -0.9, TA_HOLD_W: -0.9, TA_THROW: 1.7, TA_FOLLOW: 2.0, LANT_GRAB_W: -0.6, LANT_COCK_W: -0.9, LANT_THROW: 1.4, LANT_FOLLOW: 1.6, SHED_BURST: -1};
for (const k in FWD) K[k] = Object.assign({}, K[k], {root: {fwd: FWD[k] * SCALE / 2}});
const THROW_W = [[0, READY], [0.2, K.TA_WIND_W, "io"], [0.27, K.TA_HOLD_W, "io"], [0.34, K.TA_THROW, "in2"], [0.52, K.TA_FOLLOW, "out"], [1.15, READY, "io"]];
// a plain run (the walk cycle IdleAnimation plays while the rift is being placed; drawn only for the rift)
const RUN = (t0, t1, hz, amp) => [osc("LegL", 0, amp, hz, t0, t1, 0.12, 0.15), osc("LegR", 0, amp, hz, t0, t1, 0.12, 0.15, Math.PI),
  osc("KneeL", 0, -amp * 0.8, hz, t0, t1, 0.12, 0.15, 1.2), osc("KneeR", 0, -amp * 0.8, hz, t0, t1, 0.12, 0.15, 1.2 + Math.PI),
  osc("Tail2", 1, 6, hz / 2, t0, t1, 0.2, 0.2), osc("Neck", 0, 3, hz * 2, t0, t1, 0.2, 0.2)];
const osc = (j, a, amp, hz, t0, t1, ramp, fade, ph) => ({j, a, amp, hz, t0, t1, ramp: ramp || 0, fade: fade || 0, ph: ph || 0});
const NOW = {
  mender: {keys: [[0, READY], [0.3, K.MEND_SET, "io"], [0.5, K.MEND_GO, "out"], [1.05, READY, "io"]]},
  lantern: {keys: [[0, READY], [0.3, K.LANT_GRAB_W, "io"], [0.36, K.LANT_COCK_W, "io"], [0.44, K.LANT_THROW, "in2"], [0.64, K.LANT_FOLLOW, "out"], [1.32, READY, "io"]]},
  sap: {keys: THROW_W},
  shed: {keys: [[0, K.PINNED], [0.13, K.SHED_TENSE, "io"], [0.21, K.SHED_BURST, "out5"], [0.5, K.SHED_BURST], [0.75, K.TJ_LAND, "io"], [1.4, READY, "io"]]},
  portal: {keys: [[0, READY], [3, READY]]},
  bloom: {keys: THROW_W},
  burst: {keys: THROW_W},
  dome: {keys: THROW_W},
  sleep: {keys: [[0, READY], [0.22, K.SLEEP_COIL, "io"], [0.3, K.SLEEP_SNAP, "in2"], [0.8, READY, "io"]]},
  sentry: {keys: THROW_W},
};
NOW.portal.osc = RUN(0.05, 1.6, 2.6, 26); NOW.portal.run0 = 0.05;

// --- v0.1 new keys (A / B / C). Every key goes through plant() (legs counter the RootJoint pitch / roll). ---
const N = {};
// MENDER DRONE (the drone sits on a saddle on the back)
N.MD_SQUAT = P({RootJoint: [-8, 0, 0], Neck: [-6, 0, 0], Head: [8, 0, 0], ArmL: [-20, 0, 0], LegL: [18, 0, 0], KneeL: [-38, 0, 0], AnkleL: [16, 0, 0], Tail1: [-8, 0, 0], Tail2: [-4, 0, 0]}, null, {up: -0.5});
N.MD_BUCK = P({RootJoint: [16, 0, 0], Neck: [30, 0, 0], Head: [-22, 0, 0], Jaw: [-14, 0, 0], ArmL: [-30, -10, -40], LegL: [-4, 0, 0], KneeL: [-6, 0, 0], AnkleL: [-6, 0, 0], Tail1: [-16, 0, 0], Tail2: [-10, 0, 0], Tail3: [-6, 0, 0]}, null, {up: 0.9, fwd: -0.6});
N.MD_WATCH = P({RootJoint: [4, 12, 0], Neck: [14, -8, 0], Head: [-10, -6, 0], ArmL: [-6, 0, 0], KneeL: [-8, 0, 0], Tail1: [0, -10, 0], Tail2: [0, -6, 0]});
N.MD_CALL = P({RootJoint: [8, 0, 0], Neck: [34, 0, 0], Head: [-4, 0, 0], Jaw: [-40, 0, 0], ArmL: [-12, 0, -24], KneeL: [-6, 0, 0], Tail1: [-6, 0, 0]}, null, {up: 0.3});
N.MD_POINT = P({RootJoint: [-2, 14, 0], Neck: [6, -14, 0], Head: [-4, -10, 0], Jaw: [-10, 0, 0], ArmL: [-8, 0, 0], KneeL: [-8, 0, 0], Tail1: [0, -12, 0]}, {ArmR: [70, 0, 18]});
N.MD_SCOOP = P({RootJoint: [-10, 0, 0], Neck: [-16, 0, 0], Head: [10, 0, 0], ArmL: [-40, 0, -10], LegL: [16, 0, 0], KneeL: [-34, 0, 0], AnkleL: [14, 0, 0], Tail1: [8, 0, 0], Tail2: [6, 0, 0]}, null, {fwd: -0.6, up: -0.4});
N.MD_TOSS = P({RootJoint: [10, 0, 0], Neck: [18, 0, 0], Head: [-12, 0, 0], Jaw: [-10, 0, 0], ArmL: [96, 0, 0], KneeL: [-8, 0, 0], Tail1: [-10, 0, 0], Tail2: [-6, 0, 0]}, {LegL: [-8, 0, 0], LegR: [14, 0, 0], KneeR: [-18, 0, 0]}, {fwd: 1.6, up: 0.4});
N.MD_REACH = P({RootJoint: [-4, 0, 0], Neck: [-4, 0, 0], Head: [2, 0, 0], ArmL: [70, 0, -6], KneeL: [-10, 0, 0], Tail1: [-6, 0, 0]}, null, {fwd: 1.4});
// ARC LANTERN (the lantern hangs at the left hip)
N.AL_REAR = P({RootJoint: [18, 0, 4], Neck: [26, 0, 0], Head: [-16, 0, 0], Jaw: [-8, 0, 0], ArmL: [-140, 0, -30], ArmR: [-20, 0, 10], KneeL: [-14, 0, 0], AnkleL: [6, 0, 0], Tail1: [10, 0, 0], Tail2: [6, 0, 0]}, {LegR: [10, 0, 0], KneeR: [-26, 0, 0]}, {fwd: -1.4, up: 0.4});
N.AL_SLAM = P({RootJoint: [-16, 0, -4], Neck: [-20, 0, 0], Head: [12, 0, 0], Jaw: [-20, 0, 0], ArmL: [120, 0, 6], ArmR: [20, 0, 0], KneeL: [-14, 0, 0], Tail1: [-16, 0, 0], Tail2: [-10, 0, 0], Tail3: [-6, 0, 0]}, {LegL: [-12, 0, 0], LegR: [22, 0, 0], KneeR: [-30, 0, 0], AnkleR: [12, 0, 0]}, {fwd: 2.6, up: -0.5});
N.AL_BRACE = P({RootJoint: [-6, 0, 0], Neck: [-4, 0, 0], Head: [4, 0, 0], ArmL: [40, 0, 0], KneeL: [-20, 0, 0], AnkleL: [8, 0, 0], Tail1: [-4, 0, 0]}, {LegR: [14, 0, 0], KneeR: [-22, 0, 0]}, {fwd: 1.8, up: -0.3});
N.AL_COIL = P({RootJoint: [2, 34, -6], Neck: [8, -24, 0], Head: [-6, -10, 0], ArmL: [-50, -20, -50], ArmR: [-10, 0, 0], LegL: [10, 0, 0], KneeL: [-26, 0, 0], AnkleL: [10, 0, 0], Tail1: [4, -30, 0], Tail2: [2, -22, 0], Tail3: [0, -14, 0]}, null, {up: -0.4});
N.AL_WHIP = P({RootJoint: [-6, -30, 4], Neck: [-10, 20, 0], Head: [6, 8, 0], Jaw: [-16, 0, 0], ArmL: [70, 30, 40], ArmR: [10, 0, 0], KneeL: [-18, 0, 0], Tail1: [-6, 34, 0], Tail2: [-4, 26, 0], Tail3: [-2, 16, 0]}, {LegR: [14, 0, 0], KneeR: [-20, 0, 0]}, {fwd: 1.4, side: -0.6});
N.AL_SPIN_SET = P({RootJoint: [4, 0, 0], Neck: [10, 0, 0], Head: [-6, 0, 0], ArmL: [-10, 0, -70], ArmR: [-10, 0, 40], LegL: [14, 0, 0], KneeL: [-30, 0, 0], AnkleL: [12, 0, 0], Tail1: [-4, 0, 0]}, null, {up: -0.4});
N.AL_SPIN_REL = P({RootJoint: [-10, 0, -10], Neck: [-14, 0, 0], Head: [8, 0, 0], Jaw: [-18, 0, 0], ArmL: [60, 0, -50], ArmR: [10, 0, 30], KneeL: [-14, 0, 0], Tail1: [-12, 0, 0], Tail2: [-8, 0, 0]}, {LegR: [16, 0, 0], KneeR: [-26, 0, 0]}, {fwd: 1.6});
// SAP WALL (the pod rides on the right shoulder)
N.SW_GATHER = P({RootJoint: [-10, 0, 0], Neck: [10, 0, 0], Head: [-6, 0, 0], ArmL: [-34, 0, 18], LegL: [20, 0, 0], KneeL: [-42, 0, 0], AnkleL: [18, 0, 0], Tail1: [10, 0, 0], Tail2: [8, 0, 0]}, null, {up: -0.7, fwd: -0.6});
N.SW_HEAVE = P({RootJoint: [14, 0, 0], Neck: [10, 0, 0], Head: [-6, 0, 0], Jaw: [-18, 0, 0], ArmL: [120, 0, 10], LegL: [-8, 0, 0], KneeL: [-4, 0, 0], AnkleL: [-8, 0, 0], Tail1: [-14, 0, 0], Tail2: [-10, 0, 0], Tail3: [-6, 0, 0]}, null, {up: 0.9, fwd: 1.2});
N.SW_PLANT = P({RootJoint: [-4, 0, 0], Neck: [-6, 0, 0], Head: [4, 0, 0], Jaw: [-6, 0, 0], ArmL: [30, 0, 0], KneeL: [-22, 0, 0], AnkleL: [8, 0, 0], Tail1: [-6, 0, 0]}, null, {fwd: 1.0, up: -0.3});
N.SW_SHRUG = P({RootJoint: [-6, 0, 8], Neck: [-4, 0, 0], Head: [6, 0, 0], ArmL: [-20, 0, 0], ArmR: [-30, 0, 10], LegL: [10, 0, 0], KneeL: [-28, 0, 0], AnkleL: [10, 0, 0], Tail1: [6, 0, 0]}, null, {up: -0.5, side: 0.3});
N.SW_BUCK = P({RootJoint: [14, -8, -14], Neck: [18, 10, 0], Head: [-10, 4, 0], Jaw: [-14, 0, 0], ArmL: [-10, 0, -20], ArmR: [-40, 0, 40], KneeL: [-6, 0, 0], Tail1: [-12, 10, 0], Tail2: [-8, 6, 0]}, null, {up: 0.8, side: -0.4});
N.SW_LIFT = P({RootJoint: [6, 0, -6], Neck: [10, 0, 0], Head: [-6, 0, 0], ArmL: [-10, 0, 0], KneeL: [-8, 0, 0], Tail1: [6, 0, 0]}, {LegL: [36, 0, 0], KneeL: [-70, 0, 0], AnkleL: [30, 0, 0], KneeR: [-18, 0, 0], AnkleR: [8, 0, 0]}, {side: -0.3});
N.SW_STOMP = P({RootJoint: [-8, 0, 0], Neck: [-10, 0, 0], Head: [6, 0, 0], Jaw: [-20, 0, 0], ArmL: [-24, 0, -20], KneeL: [-30, 0, 0], AnkleL: [12, 0, 0], Tail1: [-14, 0, 0], Tail2: [-10, 0, 0], Tail3: [-6, 0, 0]}, {LegL: [-4, 0, 0], LegR: [-12, 0, 0]}, {up: -0.7});
// FEATHER SHED
N.FS_CRUSH = plus(K.PINNED, {RootJoint: [-4, 0, 0], Neck: [-6, 0, 0], KneeL: [-10, 0, 0], KneeR: [-10, 0, 0], ArmL: [-6, 0, -6], ArmR: [-6, 0, 6], root: {up: -0.6}});
N.FS_STAR = P({RootJoint: [18, 0, 0], Neck: [36, 0, 0], Head: [-20, 0, 0], Jaw: [-40, 0, 0], ArmL: [-20, -30, -130], LegL: [-14, 0, -14], KneeL: [-4, 0, 0], AnkleL: [-10, 0, 0], Tail1: [-26, 0, 0], Tail2: [-18, 0, 0], Tail3: [-12, 0, 0]}, null, {up: 1.6, fwd: -0.8});
N.FS_DROP = P({RootJoint: [-6, 0, 0], Neck: [6, 0, 0], Head: [-4, 0, 0], Jaw: [-10, 0, 0], ArmL: [-10, 0, -30], LegL: [26, 0, 0], KneeL: [-50, 0, 0], AnkleL: [22, 0, 0], Tail1: [6, 0, 0]}, null, {up: -0.4});
N.FS_SHAKE = P({RootJoint: [6, 0, 0], Neck: [12, 0, 0], Head: [-6, 0, 0], Jaw: [-24, 0, 0], ArmL: [-14, 0, -50], KneeL: [-14, 0, 0], AnkleL: [6, 0, 0], Tail1: [-6, 0, 0]});
N.FS_SPIN = P({RootJoint: [4, 0, 0], Neck: [-4, 0, 0], Head: [2, 0, 0], Jaw: [-14, 0, 0], ArmL: [-10, 0, -96], LegL: [10, 0, 0], KneeL: [-22, 0, 0], AnkleL: [8, 0, 0], Tail1: [-6, 0, 0], Tail2: [-2, 0, 0]}, null, {up: 0.4});
// PORTAL RIFT (press 1 at 0, run, press 2 at 1.6)
N.PR_SLAP = P({RootJoint: [-10, 0, 0], Neck: [-8, 0, 0], Head: [8, 0, 0], ArmL: [-20, 0, 0], LegL: [14, 0, 0], KneeL: [-30, 0, 0], AnkleL: [12, 0, 0], Tail1: [16, 0, 0], Tail2: [18, 0, 0], Tail3: [12, 0, 0]}, null, {up: -0.4}); // tail down (+ = down)
N.PR_SPRINT = P({RootJoint: [-14, 0, 0], Neck: [-18, 0, 0], Head: [12, 0, 0], ArmL: [40, 0, 0], Tail1: [-8, 0, 0], Tail2: [-4, 0, 0], Tail3: [-2, 0, 0]});
N.PR_SKID = P({RootJoint: [12, 0, 0], Neck: [18, 0, 0], Head: [-10, 0, 0], Jaw: [-10, 0, 0], ArmL: [-20, 0, -14], KneeL: [-28, 0, 0], AnkleL: [12, 0, 0], Tail1: [-10, 0, 0], Tail2: [-8, 0, 0], Tail3: [-4, 0, 0]}, {LegL: [26, 0, 0], LegR: [18, 0, 0]}, {up: -0.3});
N.PR_CROUCH = P({RootJoint: [-6, 0, 0], Neck: [16, 0, 0], Head: [-12, 0, 0], ArmL: [-24, 0, 0], LegL: [30, 0, 0], KneeL: [-56, 0, 0], AnkleL: [24, 0, 0], Tail1: [6, 0, 0]}, null, {up: -0.5});
N.PR_LEAP = P({RootJoint: [6, 0, 0], Neck: [4, 0, 0], Head: [-2, 0, 0], ArmL: [-30, -25, -110], LegL: [-20, 0, 0], KneeL: [-30, 0, 0], AnkleL: [14, 0, 0], Tail1: [-10, 0, 0], Tail2: [-6, 0, 0]});
N.PR_HEADDOWN = P({RootJoint: [-18, 0, 0], Neck: [-24, 0, 0], Head: [16, 0, 0], ArmL: [-50, 0, 0], Tail1: [-6, 0, 0], Tail2: [-4, 0, 0]});
N.PR_TURN = P({RootJoint: [8, 40, -8], Neck: [12, -20, 0], Head: [-8, -10, 0], Jaw: [-12, 0, 0], ArmL: [-14, 0, -20], KneeL: [-26, 0, 0], AnkleL: [10, 0, 0], Tail1: [0, -30, 0], Tail2: [0, -22, 0]}, {LegL: [20, 0, 0], LegR: [12, 0, 0]}, {up: -0.3});
// GLOW POD TOSS with the Bloom Tank / BLOOM BURST / SHIELD DOME / SENTRY POD (all thrown)
N.TB_LOB_SET = P({RootJoint: [-8, 0, 0], Neck: [12, 0, 0], Head: [-8, 0, 0], ArmL: [-30, 0, 10], LegL: [16, 0, 0], KneeL: [-36, 0, 0], AnkleL: [14, 0, 0], Tail1: [8, 0, 0], Tail2: [6, 0, 0]}, null, {up: -0.6, fwd: -0.4});
N.TB_LOB = P({RootJoint: [12, 0, 0], Neck: [20, 0, 0], Head: [-12, 0, 0], Jaw: [-12, 0, 0], ArmL: [140, 0, 8], LegL: [-6, 0, 0], KneeL: [-4, 0, 0], AnkleL: [-6, 0, 0], Tail1: [-12, 0, 0], Tail2: [-8, 0, 0]}, null, {up: 0.7, fwd: 0.8});
N.TB_FAST_SET = P({RootJoint: [14, -16, 6], Neck: [20, 10, 0], Head: [-14, 6, 0], ArmL: [-120, 0, -30], ArmR: [-10, 0, 0], KneeL: [-18, 0, 0], AnkleL: [6, 0, 0], Tail1: [8, 16, 0], Tail2: [4, 10, 0]}, {LegR: [12, 0, 0], KneeR: [-28, 0, 0]}, {fwd: -1.2});
N.TB_FAST = P({RootJoint: [-16, 18, -4], Neck: [-18, -10, 0], Head: [12, -6, 0], Jaw: [-16, 0, 0], ArmL: [110, 0, 4], ArmR: [10, 0, 0], KneeL: [-12, 0, 0], Tail1: [-14, -18, 0], Tail2: [-8, -12, 0]}, {LegL: [-12, 0, 0], LegR: [22, 0, 0], KneeR: [-30, 0, 0], AnkleR: [12, 0, 0]}, {fwd: 2.4, up: -0.3});
N.TB_BOWL_SET = P({RootJoint: [-6, 0, 0], Neck: [-8, 0, 0], Head: [10, 0, 0], ArmL: [-70, 0, 0], LegL: [20, 0, 0], KneeL: [-44, 0, 0], AnkleL: [18, 0, 0], Tail1: [10, 0, 0], Tail2: [8, 0, 0]}, {LegR: [-10, 0, 0]}, {up: -0.7, fwd: -0.6});
N.TB_BOWL = P({RootJoint: [-18, 0, 0], Neck: [-20, 0, 0], Head: [16, 0, 0], Jaw: [-8, 0, 0], ArmL: [50, 0, 0], LegL: [28, 0, 0], KneeL: [-52, 0, 0], AnkleL: [22, 0, 0], Tail1: [12, 0, 0], Tail2: [10, 0, 0], Tail3: [6, 0, 0]}, {LegR: [-20, 0, 0], KneeR: [-10, 0, 0]}, {fwd: 2.0, up: -0.8});
N.TB_SPREAD = P({RootJoint: [10, 0, 0], Neck: [24, 0, 0], Head: [-10, 0, 0], Jaw: [-20, 0, 0], ArmL: [-10, -20, -110], KneeL: [-6, 0, 0], Tail1: [-12, 0, 0], Tail2: [-8, 0, 0]}, null, {up: 0.5});
N.TB_FLICK_SET = P({RootJoint: [2, 40, 4], Neck: [6, -26, 0], Head: [-4, -12, 0], ArmL: [-10, 60, -30], ArmR: [-10, 0, 0], LegL: [12, 0, 0], KneeL: [-26, 0, 0], AnkleL: [10, 0, 0], Tail1: [2, -30, 0], Tail2: [0, -22, 0]}, null, {up: -0.4});
N.TB_FLICK = P({RootJoint: [-6, -24, -4], Neck: [-8, 16, 0], Head: [6, 8, 0], Jaw: [-12, 0, 0], ArmL: [70, -40, 30], ArmR: [10, 0, 0], KneeL: [-14, 0, 0], Tail1: [-6, 26, 0], Tail2: [-4, 18, 0]}, {LegR: [14, 0, 0], KneeR: [-22, 0, 0]}, {fwd: 1.6});
N.TB_SPIKE_SET = P({RootJoint: [20, 0, 0], Neck: [30, 0, 0], Head: [-20, 0, 0], ArmL: [-150, 0, -10], KneeL: [-14, 0, 0], AnkleL: [6, 0, 0], Tail1: [10, 0, 0], Tail2: [6, 0, 0]}, null, {up: 0.6, fwd: -1.0});
N.TB_SPIKE = P({RootJoint: [-22, 0, 0], Neck: [-26, 0, 0], Head: [18, 0, 0], Jaw: [-18, 0, 0], ArmL: [90, 0, 0], LegL: [18, 0, 0], KneeL: [-40, 0, 0], AnkleL: [16, 0, 0], Tail1: [-18, 0, 0], Tail2: [-14, 0, 0], Tail3: [-8, 0, 0]}, null, {fwd: 2.0, up: -0.9});
N.TB_HEAVE_SET = P({RootJoint: [-12, 0, 0], Neck: [-4, 0, 0], Head: [4, 0, 0], ArmL: [-10, 0, 20], LegL: [24, 0, 0], KneeL: [-50, 0, 0], AnkleL: [20, 0, 0], Tail1: [12, 0, 0], Tail2: [10, 0, 0]}, null, {up: -0.9, fwd: -0.4});
N.TB_HEAVE = P({RootJoint: [18, 0, 0], Neck: [22, 0, 0], Head: [-12, 0, 0], Jaw: [-24, 0, 0], ArmL: [150, 0, 14], LegL: [-10, 0, 0], KneeL: [-2, 0, 0], AnkleL: [-10, 0, 0], Tail1: [-18, 0, 0], Tail2: [-12, 0, 0], Tail3: [-8, 0, 0]}, null, {up: 1.2, fwd: 0.6});
N.TB_SAG = P({RootJoint: [-6, 0, 0], Neck: [-14, 0, 0], Head: [-6, 0, 0], Jaw: [-16, 0, 0], ArmL: [6, 0, 0], KneeL: [-24, 0, 0], AnkleL: [10, 0, 0], Tail1: [8, 0, 0], Tail2: [6, 0, 0]}, null, {up: -0.5});
N.TB_SHOVE_SET = P({RootJoint: [4, -30, 8], Neck: [8, 20, 0], Head: [-6, 10, 0], ArmL: [-70, 0, -10], ArmR: [-20, 0, 10], LegL: [12, 0, 0], KneeL: [-30, 0, 0], AnkleL: [12, 0, 0], Tail1: [4, 24, 0], Tail2: [2, 16, 0]}, {LegR: [-8, 0, 0]}, {fwd: -0.8, up: -0.4});
N.TB_SHOVE = P({RootJoint: [-10, 26, -6], Neck: [-12, -16, 0], Head: [8, -8, 0], Jaw: [-14, 0, 0], ArmL: [96, 0, 0], ArmR: [10, 0, 0], KneeL: [-10, 0, 0], Tail1: [-10, -24, 0], Tail2: [-6, -16, 0]}, {LegL: [-10, 0, 0], LegR: [24, 0, 0], KneeR: [-32, 0, 0], AnkleR: [12, 0, 0]}, {fwd: 2.2});
N.TB_STAMP = P({RootJoint: [-8, 0, 0], Neck: [-10, 0, 0], Head: [6, 0, 0], Jaw: [-16, 0, 0], ArmL: [-20, 0, -10], KneeL: [-30, 0, 0], AnkleL: [12, 0, 0], Tail1: [-12, 0, 0], Tail2: [-8, 0, 0]}, {LegL: [-4, 0, 0], LegR: [-12, 0, 0]}, {up: -0.7});
// SLEEP DART (the dart tube on the head)
N.SD_INHALE = P({RootJoint: [10, 0, 0], Neck: [30, 0, 0], Head: [-22, 0, 0], Jaw: [-2, 0, 0], ArmL: [-14, 0, -16], KneeL: [-8, 0, 0], Tail1: [8, 0, 0], Tail2: [4, 0, 0]}, null, {fwd: -0.9, up: 0.3});
N.SD_PUFF = P({RootJoint: [-12, 0, 0], Neck: [-24, 0, 0], Head: [14, 0, 0], Jaw: [-6, 0, 0], ArmL: [-4, 0, 0], KneeL: [-14, 0, 0], AnkleL: [6, 0, 0], Tail1: [-10, 0, 0], Tail2: [-6, 0, 0]}, null, {fwd: 1.6});
N.SD_RECOIL = P({RootJoint: [4, 0, 0], Neck: [8, 0, 0], Head: [-12, 0, 0], ArmL: [-10, 0, 0], KneeL: [-10, 0, 0], Tail1: [2, 0, 0]}, null, {fwd: -0.6});
N.SD_AIM = P({RootJoint: [-10, 0, 0], Neck: [-14, 0, 0], Head: [16, 0, 0], ArmL: [-24, 0, 0], LegL: [18, 0, 0], KneeL: [-40, 0, 0], AnkleL: [16, 0, 0], Tail1: [-6, 0, 0], Tail2: [-4, 0, 0]}, null, {up: -0.6});
N.SD_KICK = P({RootJoint: [-6, 0, 0], Neck: [-4, 0, 0], Head: [2, 0, 0], ArmL: [-24, 0, 0], LegL: [18, 0, 0], KneeL: [-40, 0, 0], AnkleL: [16, 0, 0], Tail1: [-2, 0, 0]}, null, {fwd: -1.2, up: -0.6});
N.SD_COCK = P({RootJoint: [4, 26, 0], Neck: [10, 30, 0], Head: [-8, 14, 0], Jaw: [-4, 0, 0], ArmL: [-12, 0, 0], KneeL: [-14, 0, 0], AnkleL: [6, 0, 0], Tail1: [0, -24, 0], Tail2: [0, -16, 0]}, null, {up: -0.2});
N.SD_WHIP = P({RootJoint: [-6, -12, 0], Neck: [-14, -26, 0], Head: [10, -18, 0], Jaw: [-14, 0, 0], ArmL: [-8, 0, 0], KneeL: [-10, 0, 0], Tail1: [-4, 24, 0], Tail2: [-2, 18, 0]}, null, {fwd: 1.0});

// variants: {name, sub, keys, osc, pulses, spin, hop, fx (0 = today's effects, 1 = stronger), shake [[t, amp]], notes, ref}
let VM = {
  mender: {
    now: Object.assign({name: "Now", sub: "in game today", fx: 0, notes: ["A small lean back and a neck lift while the drone lifts off: almost nothing says \"I just sent help\".", "The drone leaves at 0.45 s but the body is already settling by then: no launch moment."]}, NOW.mender),
    A: {name: "A · Buck launch", sub: "throws it off the back", fx: 1, keys: [[0, READY], [0.36, N.MD_SQUAT, "io"], [0.45, N.MD_BUCK, "out5"], [0.8, N.MD_WATCH, "io"], [1.35, N.MD_WATCH], [1.9, READY, "io"]], shake: [[0.45, 0.25]],
      osc: [osc("RootJoint", 2, 2, 14, 0.05, 0.42, 0.37, 0)],
      notes: ["Squats with a shiver while the rotor spins up, then bucks up hard at 0.45 s and the drone is flung off the back.", "Turns its head to watch the drone fly to the squadmate.", "Effects: a downwash ring and dust at the launch, a green streak behind the drone, a heal column and +4 pops on the squadmate."], ref: "Pet launches (Overwatch Mercy's Valkyrie flick, falconers throwing a hawk off the arm)."},
    B: {name: "B · Call it", sub: "calls, points", fx: 1, keys: [[0, READY], [0.3, N.MD_CALL, "io"], [0.45, N.MD_CALL], [0.62, N.MD_POINT, "out"], [1.4, N.MD_POINT], [1.95, READY, "io"]],
      osc: [osc("Jaw", 0, 6, 14, 0.3, 0.5, 0, 0.1)],
      notes: ["Rears its head and calls (jaw open) as the drone lifts straight up.", "Points with the right arm at the squadmate it is sending the drone to, and holds it.", "Effects: a call ring from the mouth, a bright heal tether beam from the drone to the squadmate."], ref: "Commanding a companion (Horizon's Override, a shepherd's whistle and point)."},
    C: {name: "C · Toss", sub: "two-handed underhand", fx: 1, keys: [[0, READY], [0.3, N.MD_SCOOP, "io"], [0.45, N.MD_TOSS, "out5"], [0.75, N.MD_REACH, "io"], [1.3, READY, "io"]],
      notes: ["Scoops low as if lifting the drone off its back, then tosses it underhand with a step.", "The drone tumbles once in the air, then rights itself and flies on.", "Effects: a launch flash, a tumble trail, a heal burst ring on the squadmate when it arrives."], ref: "Underhand tosses (bowling a ball, throwing a grenade underhand)."},
  },
  lantern: {
    now: Object.assign({name: "Now", sub: "in game today", fx: 0, notes: ["Grab, cock, throw in 0.44 s: one arm moves, the body hardly does.", "When it lands the zap is a thin line and a small flash: the 1 s stun doesn't read from the player camera."]}, NOW.lantern),
    A: {name: "A · Overhand slam", sub: "rears, hurls down", fx: 1, keys: [[0, READY], [0.3, N.AL_REAR, "io"], [0.42, N.AL_REAR], [0.48, N.AL_SLAM, "out5"], [0.75, N.AL_BRACE, "io"], [1.5, READY, "io"]], shake: [[0.97, 0.5], [1.09, 0.3]],
      notes: ["Rears up on its back leg with the lantern high over its head.", "Hurls it down and forward at the release (0.42 s), stepping through with the right leg.", "Effects: thick forked bolts between the targets, a white impact flash and scorch at the landing, stun stars on each target, a camera kick on each zap."], ref: "Overhand grenade throws (Apex Legends Bangalore / a baseball pitcher's follow-through)."},
    B: {name: "B · Sidearm whip", sub: "twist and fling", fx: 1, keys: [[0, READY], [0.34, N.AL_COIL, "io"], [0.42, N.AL_COIL], [0.5, N.AL_WHIP, "out5"], [1.0, N.AL_WHIP], [1.55, READY, "io"]], shake: [[0.97, 0.35]],
      notes: ["Twists away 34° and coils the tail, the lantern swung low behind.", "Whips round at the release, the tail swinging the other way: the throw comes from the whole body.", "Effects: same bolts as A, plus a blue swing trail behind the lantern."], ref: "Sidearm throws (discus, skipping a stone)."},
    C: {name: "C · Spin hurl", sub: "a full turn, then let go", fx: 1, keys: [[0, READY], [0.12, N.AL_SPIN_SET, "io"], [0.42, N.AL_SPIN_SET], [0.48, N.AL_SPIN_REL, "out5"], [1.0, N.AL_SPIN_REL], [1.55, READY, "io"]], spin: [0.08, 0.42, 360], shake: [[0.97, 0.4]],
      notes: ["Spins once on the spot with the lantern held out on the long arm, like a hammer throw.", "Lets go at the end of the turn (0.42 s, the real release).", "Effects: same bolts as A, and a ring of blue sparks from the spin. Cost: your view of the dino spins for 0.3 s (the camera and aim do not)."], ref: "Hammer throw (athletics), spinning grenade throws."},
  },
  sap: {
    now: Object.assign({name: "Now", sub: "in game today", fx: 0, notes: ["The same quick throw as the Glow Pod Toss: nothing says this one builds a 100-stud wall.", "The wall just appears at the splat."]}, NOW.sap),
    A: {name: "A · Heave", sub: "big two-arm lob", fx: 1, keys: [[0, READY], [0.26, N.SW_GATHER, "io"], [0.34, N.SW_HEAVE, "out5"], [0.62, N.SW_PLANT, "io"], [1.4, READY, "io"]], shake: [[0.84, 0.45]],
      notes: ["Drops low and gathers, then heaves the pod up with both arms and a small hop.", "Lands planted, watching it fly.", "Effects: an amber splash and a shock ring at the splat; the wall rises from the ground over 0.25 s with sap dripping off the top."], ref: "Heavy lobs (shot put, throwing a sandbag)."},
    B: {name: "B · Shoulder buck", sub: "flings it off the shoulder", fx: 1, keys: [[0, READY], [0.26, N.SW_SHRUG, "io"], [0.34, N.SW_BUCK, "out5"], [0.7, N.SW_BUCK], [1.3, READY, "io"]], shake: [[0.84, 0.4]],
      notes: ["Hunches the right shoulder (where the pod sits), then bucks it up and flings the pod off.", "No hand throw: the pod launches straight off the mount.", "Effects: a burst at the mount, then the same splat and rising wall as A."], ref: "Shoulder launchers (Horizon's Shell-Walker, a mule kick)."},
    C: {name: "C · Stomp raise", sub: "throw, then stomp it up", fx: 1, keys: THROW_W.slice(0, 5).concat([[0.62, N.SW_LIFT, "io"], [0.84, N.SW_STOMP, "in2"], [1.2, N.SW_STOMP], [1.75, READY, "io"]]), shake: [[0.84, 0.6]],
      notes: ["Today's throw, then it lifts a foot and stamps exactly when the pod lands (0.84 s).", "The stamp and the wall go up together: it looks like the stamp raised it.", "Effects: a ripple runs along the ground from the foot to the wall, which bursts up out of the ground."], ref: "Earth-raising stomps (Avatar earthbending, Overwatch Reinhardt's shatter)."},
  },
  shed: {
    now: Object.assign({name: "Now", sub: "in game today", fx: 0, notes: ["Tenses for 0.13 s, then a pose with the arms up, held: the break-free is one frame of change.", "The plates just fall off; the 20-stud shove (star) has no ring."]}, NOW.shed),
    A: {name: "A · Explode out", sub: "crushed, then star jump", fx: 1, keys: [[0, N.FS_CRUSH], [0.13, N.FS_CRUSH], [0.17, N.FS_STAR, "out5"], [0.5, N.FS_STAR], [0.7, N.FS_DROP, "io"], [1.35, READY, "io"]], shake: [[0.15, 0.6]],
      osc: [osc("RootJoint", 2, 3, 20, 0, 0.15, 0, 0), osc("Neck", 2, 4, 20, 0, 0.15, 0, 0, 1)],
      notes: ["Starts crushed low and trembling (stunned or pinned).", "Bursts up into a star jump at 0.15 s with a small hop, arms and tail flung out.", "Effects: the plates fly out spinning with gold trails, a white shock ring out to 20 studs and a flash."], ref: "Break-free bursts (Monster Hunter's escape, Dark Souls' grab escape)."},
    B: {name: "B · Shake off", sub: "wet-dog shake", fx: 1, keys: [[0, K.PINNED], [0.12, N.FS_DROP, "io"], [0.15, N.FS_SHAKE, "out"], [0.75, N.FS_SHAKE], [1.3, READY, "io"]], shake: [[0.15, 0.4]],
      osc: [osc("Neck", 2, 16, 8, 0.15, 0.8, 0.04, 0.4), osc("Head", 2, 12, 8, 0.15, 0.8, 0.04, 0.4, 0.6), osc("RootJoint", 2, 8, 8, 0.15, 0.8, 0.04, 0.4, 1.2), osc("Tail1", 1, 12, 8, 0.15, 0.8, 0.04, 0.4, 1.8), osc("Tail3", 1, 16, 8, 0.15, 0.8, 0.04, 0.4, 2.6)],
      notes: ["Shakes from the head down to the tail like a wet dog.", "The plates are shaken off one after the other in a spiral.", "Effects: gold feather sparks and dust thrown off, the shock ring in time with the shake."], ref: "The wet-dog shake (animals shaking off water)."},
    C: {name: "C · Spin out", sub: "a full spin flings the plates", fx: 1, keys: [[0, K.PINNED], [0.12, N.FS_DROP, "io"], [0.16, N.FS_SPIN, "out"], [0.62, N.FS_SPIN], [1.2, READY, "io"]], spin: [0.15, 0.55, 360], shake: [[0.15, 0.45]],
      notes: ["Spins once with the arms out: the plates fly off like blades.", "Lands facing forward again.", "Effects: a gold spin ring, the plates flung outward, the shock ring. Cost: your view of the dino spins for 0.4 s (the camera does not)."], ref: "Spin breaks (Crash Bandicoot's spin, Sonic's spin dash)."},
  },
  portal: {
    now: Object.assign({name: "Now", sub: "in game today", fx: 0, notes: ["No body animation on either press: TrooPose plays nothing for the rift (only the old two-ring portal had a pose).", "The tail rings spin up and end A opens, then the run looks like any other run."]}, NOW.portal),
    A: {name: "A · Tail plant", sub: "slaps the ring down", fx: 1, keys: [[0, READY], [0.12, N.PR_SLAP, "out5"], [0.3, N.PR_SPRINT, "io"], [1.5, N.PR_SPRINT], [1.64, N.PR_SKID, "out"], [1.9, N.PR_SLAP, "out5"], [2.6, READY, "io"]], shake: [[0.12, 0.3], [1.9, 0.3]],
      osc: RUN(0.3, 1.5, 3.2, 32), run0: 0.3,
      notes: ["Slaps the tail down to drop end A, then a low, fast lean into the run.", "Skids at end B and slaps the tail down again to open it.", "Effects: a teal splash ring at each slap, a feather trail and the rift line laid along the path."], ref: "Planting a marker (Apex Legends Wraith's portal start / end)."},
    B: {name: "B · Leap off", sub: "jumps out, lands in", fx: 1, keys: [[0, READY], [0.1, N.PR_CROUCH, "io"], [0.22, N.PR_LEAP, "out5"], [0.5, N.PR_SPRINT, "io"], [1.45, N.PR_SPRINT], [1.6, N.PR_CROUCH, "out"], [2.3, READY, "io"]], hop: [0.2, 0.5, 2.2], shake: [[1.6, 0.35]],
      osc: RUN(0.5, 1.45, 3.2, 32), run0: 0.22,
      notes: ["Crouches and leaps out of end A with the arms spread like wings.", "Runs, then lands in a deep crouch to open end B.", "Effects: a teal burst under the leap, wing streaks, a landing ring at end B. The leap is only how it looks (no extra distance)."], ref: "Wing-assisted leaps (a bird taking off; the Troodon's own Flap & Glide)."},
    C: {name: "C · Skid turn", sub: "runs, turns back to it", fx: 1, keys: [[0, READY], [0.15, N.PR_HEADDOWN, "io"], [1.45, N.PR_HEADDOWN], [1.62, N.PR_TURN, "out"], [2.1, N.PR_TURN], [2.7, READY, "io"]], shake: [[1.62, 0.3]],
      osc: RUN(0.15, 1.45, 3.4, 34), run0: 0.15,
      notes: ["Head down and arms back from the first step: a sprint.", "Skids round sideways at end B to look back down the rift it drew.", "Effects: a thicker feather trail and sparks along the path, end B bursts open as it skids. The body ends turned for a moment (the camera and facing do not)."], ref: "Drift stops (skateboard power slide, Mario Kart drift)."},
  },
  bloom: {
    now: Object.assign({name: "Now", sub: "in game today", fx: 0, notes: ["Bloom Tank has no button: it makes every Glow Pod Toss zone bigger (radius 27 studs instead of 20), and at the star a heal / slow pulse when a zone ends.", "The toss is the same quick throw as every thrown part; the tank only glows on its pulse."]}, NOW.bloom),
    A: {name: "A · High lob", sub: "two-arm lob", fx: 1, keys: [[0, READY], [0.26, N.TB_LOB_SET, "io"], [0.34, N.TB_LOB, "out5"], [0.7, N.TB_LOB], [1.3, READY, "io"]], shake: [[0.71, 0.3]],
      notes: ["Dips and lobs the pod up with both arms and a lift of the body.", "Effects: the pod pours a mist trail from the tank, the zone splashes open with a ring and rising spores, and the end pulse throws a lime ring across the whole zone."], ref: "Lobbing a heavy ball (basketball granny shot)."},
    B: {name: "B · Fastball", sub: "overhand snap", fx: 1, keys: [[0, READY], [0.26, N.TB_FAST_SET, "io"], [0.34, N.TB_FAST, "out5"], [0.75, N.TB_FAST], [1.3, READY, "io"]], shake: [[0.71, 0.35]],
      notes: ["Rears and twists, then snaps the arm over the top with a big step through.", "Effects: same zone and pulse as A, plus a speed streak behind the pod."], ref: "Baseball pitch (wind-up, stride, snap)."},
    C: {name: "C · Bowl", sub: "low underhand", fx: 1, keys: [[0, READY], [0.26, N.TB_BOWL_SET, "io"], [0.34, N.TB_BOWL, "out5"], [0.8, N.TB_BOWL], [1.4, READY, "io"]], shake: [[0.71, 0.3]],
      notes: ["Drops on one knee and bowls the pod low along a flatter arc.", "Effects: same zone and pulse as A; the zone spreads out from where the pod skids."], ref: "Bowling / curling delivery."},
  },
  burst: {
    now: Object.assign({name: "Now", sub: "in game today", fx: 0, notes: ["The same quick throw as the Glow Pod Toss.", "The bud lands, the petals open and a ring shows: a heal of 20 for the squad reads small."]}, NOW.burst),
    A: {name: "A · Lob & bloom", sub: "lobs, then arms up", fx: 1, keys: [[0, READY], [0.26, N.TB_LOB_SET, "io"], [0.34, N.TB_LOB, "out5"], [0.62, N.TB_LOB], [0.79, N.TB_SPREAD, "out"], [1.5, N.TB_SPREAD], [2.0, READY, "io"]], shake: [[0.79, 0.25]],
      notes: ["Lobs the bud with both arms, then throws its arms open as the bud bursts (0.79 s), like the bloom.", "Effects: a pink flash, a heal ring out to 20 studs, petals flung out, motes rising, +20 on everyone healed."], ref: "Celebration / blessing poses (a healer's cast follow-through)."},
    B: {name: "B · Fastball", sub: "overhand snap", fx: 1, keys: [[0, READY], [0.26, N.TB_FAST_SET, "io"], [0.34, N.TB_FAST, "out5"], [0.75, N.TB_FAST], [1.3, READY, "io"]], shake: [[0.79, 0.3]],
      notes: ["Rears and snaps the bud over the top with a big step.", "Effects: same burst as A, plus a speed streak."], ref: "Baseball pitch."},
    C: {name: "C · Bowl", sub: "low underhand", fx: 1, keys: [[0, READY], [0.26, N.TB_BOWL_SET, "io"], [0.34, N.TB_BOWL, "out5"], [0.8, N.TB_BOWL], [1.4, READY, "io"]], shake: [[0.79, 0.25]],
      notes: ["Drops on one knee and bowls the bud on a flat arc.", "Effects: same burst as A."], ref: "Bowling delivery."},
  },
  dome: {
    now: Object.assign({name: "Now", sub: "in game today", fx: 0, notes: ["The same quick throw as the Glow Pod Toss.", "The dome grows smoothly with no impact: it doesn't feel like a shield slamming up."]}, NOW.dome),
    A: {name: "A · Frisbee", sub: "sidearm flick", fx: 1, keys: [[0, READY], [0.24, N.TB_FLICK_SET, "io"], [0.34, N.TB_FLICK, "out5"], [0.75, N.TB_FLICK], [1.35, READY, "io"]], shake: [[0.99, 0.4]],
      notes: ["Winds the arm across the body and flicks the puck out flat, spinning like a frisbee.", "Effects: the puck spins with a blue trail, slams down with a flash, and the dome punches up with a ripple and a bright rim."], ref: "Frisbee / shield throws (Captain America's shield)."},
    B: {name: "B · Spike", sub: "slams it down", fx: 1, keys: [[0, READY], [0.24, N.TB_SPIKE_SET, "io"], [0.34, N.TB_SPIKE, "out5"], [0.8, N.TB_SPIKE], [1.45, READY, "io"]], shake: [[0.99, 0.55]],
      notes: ["Rears with the arm high and spikes the puck down and forward.", "Effects: same dome as A; the puck lands hard with a dust ring."], ref: "Volleyball spike."},
    C: {name: "C · Plant", sub: "throws, then stamps", fx: 1, keys: THROW_W.slice(0, 5).concat([[0.7, N.SW_LIFT, "io"], [0.99, N.TB_STAMP, "in2"], [1.3, N.TB_STAMP], [1.85, READY, "io"]]), shake: [[0.99, 0.55]],
      notes: ["Today's throw, then a stamp exactly when the dome opens (0.99 s).", "Effects: a ground ripple from the foot to the dome as it punches up."], ref: "Stomp-triggered shields (Reinhardt-style plant)."},
  },
  sleep: {
    now: Object.assign({name: "Now", sub: "in game today", fx: 0, notes: ["A small neck coil and snap: the dart leaves at 0.3 s with a small flash.", "The target just stops; the sleep is hard to see."]}, NOW.sleep),
    A: {name: "A · Blowgun", sub: "inhale, puff", fx: 1, keys: [[0, READY], [0.26, N.SD_INHALE, "io"], [0.3, N.SD_PUFF, "out5"], [0.5, N.SD_RECOIL, "io"], [1.1, READY, "io"]], shake: [[0.3, 0.2]],
      notes: ["Rears and fills the chest, then thrusts the head forward with the shot like a blowgun.", "Effects: a violet puff ring at the muzzle, a bright dart trail, and on the target a violet flash, a drooping slump and floating Zs."], ref: "Blowgun / dart shot."},
    B: {name: "B · Sniper", sub: "crouch, still, snap", fx: 1, keys: [[0, READY], [0.22, N.SD_AIM, "io"], [0.3, N.SD_KICK, "out5"], [0.6, N.SD_AIM, "io"], [1.2, READY, "io"]], shake: [[0.3, 0.25]],
      notes: ["Drops into a low aim with the head level, then the shot kicks the body back.", "Effects: same dart and sleep look as A."], ref: "Sniper crouch (a predator's stalk)."},
    C: {name: "C · Head whip", sub: "cocks, whips", fx: 1, keys: [[0, READY], [0.24, N.SD_COCK, "io"], [0.3, N.SD_WHIP, "out5"], [0.6, N.SD_WHIP], [1.15, READY, "io"]], shake: [[0.3, 0.2]],
      notes: ["Cocks the head to the side, then whips it across: the dart is flung from the tube.", "Effects: same dart and sleep look as A, plus a swing streak."], ref: "A spitting cobra's head flick."},
  },
  sentry: {
    now: Object.assign({name: "Now", sub: "in game today", fx: 0, notes: ["The same quick throw as the Glow Pod Toss, though the turret is the heaviest thing it carries.", "The turret opens and fires small pods; nothing shakes."]}, NOW.sentry),
    A: {name: "A · Heave", sub: "two-arm overhead", fx: 1, keys: [[0, READY], [0.24, N.TB_HEAVE_SET, "io"], [0.34, N.TB_HEAVE, "out5"], [0.62, N.TB_SAG, "io"], [1.1, N.TB_SAG], [1.7, READY, "io"]], shake: [[0.84, 0.5]],
      notes: ["Squats deep and heaves the turret overhead with both arms, then sags: it was heavy.", "Effects: the turret slams down with dust and a ring, the legs stamp out, and each shot has a muzzle flash and a small kick."], ref: "Deploying heavy gear (Overwatch Torbjörn's turret throw)."},
    B: {name: "B · Shot put", sub: "shove from the shoulder", fx: 1, keys: [[0, READY], [0.24, N.TB_SHOVE_SET, "io"], [0.34, N.TB_SHOVE, "out5"], [0.8, N.TB_SHOVE], [1.4, READY, "io"]], shake: [[0.84, 0.4]],
      notes: ["Twists away, then shoves the turret from the shoulder with a big step.", "Effects: same landing and shots as A."], ref: "Shot put."},
    C: {name: "C · Plant", sub: "throw, then stamp", fx: 1, keys: THROW_W.slice(0, 5).concat([[0.6, N.SW_LIFT, "io"], [0.84, N.TB_STAMP, "in2"], [1.2, N.TB_STAMP], [1.75, READY, "io"]]), shake: [[0.84, 0.55]],
      notes: ["Today's throw, then a stamp as the turret lands (0.84 s).", "Effects: a ground ripple from the foot to the turret, which jolts open."], ref: "Stomp-triggered deploys."},
  },
};
let MOVES = [
  {id: "mender", key: "omender", name: "Mender Drone", area: "health", len: 2.6, part: "Mender Drone (dock on the back)", partWhy: "Wind-up 0.45 s (the rotor spins up), the drone flies 0.75 s to the most hurt squadmate within 40 studs and heals it 4 / s for 4 s."},
  {id: "lantern", key: "olantern", name: "Arc Lantern", area: "attack", len: 2.6, part: "Arc Lantern (left hip)", partWhy: "Wind-up 0.42 s, flight 0.55 s, zaps the target when it lands and chains every 0.12 s (12 each, 1 s stun)."},
  {id: "sap", key: "osapwall", name: "Sap Wall", area: "defense", len: 2.8, part: "Sap Pod (right shoulder)", partWhy: "Wind-up 0.34 s, flight 0.5 s, then a wall 100 studs wide and 30 tall (star) rises across the throw."},
  {id: "shed", key: "oshed", name: "Feather Shed", area: "defense", len: 2.0, part: "Plate stacks (both flanks)", partWhy: "Breaks a stun / pin / snare at once; burst 0.15 s; star: shoves enemies within 20 studs."},
  {id: "portal", key: "oportal", name: "Portal Rift", area: "speed", len: 3.0, part: "Tail rings (on the tail)", partWhy: "Press 1 opens end A under you, run (up to 1.55× faster), press 2 opens end B (drawn at 1.6 s)."},
  {id: "bloom", key: "obloom", name: "Bloom Tank", area: "health", len: 4.4, part: "Bloom Tank (passive, on the tail base)", partWhy: "No button: every Glow Pod Toss zone has a 27-stud radius (20 without it); star: a heal / slow pulse when the zone ends (shown at 3.7 s)."},
  {id: "burst", key: "oburst", name: "Bloom Burst", area: "health", len: 2.6, part: "Burst Bud (under the chest)", partWhy: "Wind-up 0.34 s, flight 0.45 s, heals 20 and boosts heals 50% for squadmates within 20 studs."},
  {id: "dome", key: "odome", name: "Shield Dome", area: "defense", len: 2.8, part: "Dome Puck (tail base)", partWhy: "Wind-up 0.34 s, flight 0.45 s, opens 0.2 s later and grows over 0.35 s to 15 studs; blocks shots from outside."},
  {id: "sleep", key: "osleep", name: "Sleep Dart", area: "attack", len: 2.2, part: "Dart tube (on the head)", partWhy: "Wind-up 0.3 s, a dart at 150 studs / s; the target sleeps 2.5 s or until hit."},
  {id: "sentry", key: "osentry", name: "Sentry Pod", area: "attack", len: 3.2, part: "Back Turret (on the back)", partWhy: "Wind-up 0.34 s, flight 0.5 s, opens 0.15 s later, first shot 0.5 s after, then every 0.5 s (20 damage in all)."},
];
const AREA = {attack: ["Attack", "#ff6b5b"], defense: ["Defense", "#4da3ff"], speed: ["Speed", "#7dff9a"], health: ["Health", "#6dffa8"]};
for (const m of MOVES) for (const k in VM[m.id]) { const v = VM[m.id][k]; v.len = m.len; v.ref = v.ref || "What TrooPose 1.7 plays today."; }

let PH = {
  mender: [[0, 0.45, "Wind-up: rotor spins up"], [0.45, 1.2, "Drone flies to the squadmate"], [1.2, 2.6, "Heals 4 / s"]],
  lantern: [[0, 0.42, "Wind-up: grab the lantern"], [0.42, 0.97, "Thrown"], [0.97, 1.4, "Lands: zap + chain, 1 s stun"], [1.4, 2.6, "Recover"]],
  sap: [[0, 0.34, "Wind-up"], [0.34, 0.84, "Pod flies"], [0.84, 1.4, "Splat: the wall rises"], [1.4, 2.8, "Recover"]],
  shed: [[0, 0.15, "Stunned / pinned: press"], [0.15, 0.6, "Burst: free, plates fly"], [0.6, 2.0, "Recover"]],
  portal: [[0, 0.3, "Press 1: end A opens"], [0.3, 1.6, "Run (placing the rift)"], [1.6, 2.2, "Press 2: end B opens"], [2.2, 3.0, "The rift is open"]],
  bloom: [[0, 0.34, "Glow Pod Toss: wind-up"], [0.34, 0.71, "Pod flies"], [0.71, 3.71, "Zone (radius 27, 3 s)"], [3.71, 4.4, "Star: end pulse"]],
  burst: [[0, 0.34, "Wind-up"], [0.34, 0.79, "Bud flies"], [0.79, 1.5, "Burst: heal 20 + boost"], [1.5, 2.6, "Recover"]],
  dome: [[0, 0.34, "Wind-up"], [0.34, 0.79, "Puck flies"], [0.79, 1.34, "Opens and grows"], [1.34, 2.8, "Dome up (5 s)"]],
  sleep: [[0, 0.3, "Wind-up"], [0.3, 0.6, "Dart flies"], [0.6, 2.2, "Target asleep"]],
  sentry: [[0, 0.34, "Wind-up"], [0.34, 0.84, "Turret flies"], [0.84, 1.49, "Lands and opens"], [1.49, 3.2, "Fires every 0.5 s"]],
};

// ---------- simulation (deterministic: re-run from 0 when the time jumps) ----------
const ST = {};
function resetSim() {
  ST.t = 0; ST.spr = {}; for (const n of JN) ST.spr[n] = {x: [0, 0, 0], v: [0, 0, 0], k: SPR(n)};
  ST.root = {fwd: {x: 0, v: 0}, up: {x: 0, v: 0}, side: {x: 0, v: 0}}; ST.frill = {open: false, t: 1}; ST.spinAng = 0; ST.fx = [];
  ST.from = null;
}
function target(v, t) {
  const tg = sample(v.keys, t);
  const out = {}; for (const n of JN) out[n] = (tg[n] || [0, 0, 0]).slice();
  const root = Object.assign({fwd: 0, up: 0, side: 0}, tg.root || {});
  for (const o of v.osc || []) {
    if (t < o.t0 || t > o.t1) continue;
    let w = 1; if (o.ramp > 0) w *= Math.min(1, (t - o.t0) / o.ramp); if (o.fade > 0) w *= Math.min(1, (o.t1 - t) / o.fade);
    out[o.j][o.a] += o.amp * w * Math.sin(2 * Math.PI * o.hz * (t - o.t0) + o.ph);
  }
  if (v.pulses) for (const s of v.pulses.times) { const u = (t - s) / v.pulses.dur; if (u < 0 || u > 1) continue; const w = u < 0.25 ? u / 0.25 : 1 - (u - 0.25) / 0.75; for (const n in v.pulses.pose) { if (n === "root") { for (const c in v.pulses.pose.root) root[c] += v.pulses.pose.root[c] * w; continue; } for (let i = 0; i < 3; i++) out[n][i] += v.pulses.pose[n][i] * w; } }
  return {out, root};
}
function stepSim(v, dt) {
  const n = Math.max(1, Math.ceil(dt * 300)), h = dt / n;
  for (let s = 0; s < n; s++) {
    ST.t += h;
    const {out, root} = target(v, ST.t);
    for (const j of JN) { const S = ST.spr[j], [w, z] = S.k; for (let i = 0; i < 3; i++) { const a = w * w * (out[j][i] - S.x[i]) - 2 * z * w * S.v[i]; S.v[i] += a * h; S.x[i] += S.v[i] * h; } }
    for (const c of ["fwd", "up", "side"]) { const R = ST.root[c]; R.v += (400 * (root[c] - R.x) - 2 * 0.9 * 20 * R.v) * h; R.x += R.v * h; }
  }
  const want = (v.frill || []).some(([a, b]) => ST.t >= a && ST.t < b);
  if (want !== ST.frill.open) { ST.frill.open = want; ST.frill.t = 0; }
  ST.frill.t += dt;
}
function simTo(v, t) { resetSim(); const dt = 1 / 120; while (ST.t + 1e-9 < t) stepSim(v, Math.min(dt, t - ST.t)); }
function frillScale() {
  const f = ST.frill;
  if (f.open) { const u = Math.min(1, f.t / 0.13); let s = 0.2 + 0.8 * E.back(u); if (f.t < 0.3) s += Math.sin(f.t * 95) * 0.035 * (1 - f.t / 0.3); return s; }
  return f.t < 0.1 ? 1 - 0.75 * (f.t / 0.1) : 0;
}

// ---------- FX (flashes, darts, canister + cloud, sound rings, spines, flames, aura, laser) ----------
const fxGroup = new THREE.Group(); scene.add(fxGroup);
function radialTex(inner, outer) { const c = document.createElement("canvas"); c.width = c.height = 64; const x = c.getContext("2d"); const g = x.createRadialGradient(32, 32, 0, 32, 32, 32); g.addColorStop(0, inner); g.addColorStop(1, outer); x.fillStyle = g; x.fillRect(0, 0, 64, 64); return new THREE.CanvasTexture(c); }
const T_FLASH = radialTex("rgba(255,255,255,1)", "rgba(255,255,255,0)");
const pool = [];
function spr(color, size, op, pos) { let s = pool.find(p => !p.visible); if (!s) { s = new THREE.Sprite(new THREE.SpriteMaterial({map: T_FLASH, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending})); fxGroup.add(s); pool.push(s); } s.visible = true; s.material.color.set(color); s.material.opacity = op; s.scale.set(size, size, 1); s.position.copy(pos); return s; }
const meshPool = {};
function fxMesh(kind, geo, color, op) { const L = meshPool[kind] || (meshPool[kind] = []); let m = L.find(p => !p.visible); if (!m) { m = new THREE.Mesh(geo, new THREE.MeshBasicMaterial({color, transparent: true, depthWrite: false})); fxGroup.add(m); L.push(m); } m.visible = true; m.material.color.set(color); m.material.opacity = op; m.scale.set(1, 1, 1); m.rotation.set(0, 0, 0); return m; }
const G_LASER = new THREE.CylinderGeometry(0.06, 0.06, 1, 6), G_DART = new THREE.SphereGeometry(0.45, 10, 8), G_RING = new THREE.RingGeometry(0.85, 1, 48), G_SPINE = new THREE.ConeGeometry(0.22, 1.8, 6), G_CAN = new THREE.CylinderGeometry(0.5, 0.5, 1.4, 10), G_BALL = new THREE.SphereGeometry(1, 16, 12);
function fxOff() { pool.forEach(s => s.visible = false); for (const k in meshPool) meshPool[k].forEach(m => m.visible = false); }
const fwdDir = () => new THREE.Vector3(0, 0, -1).applyAxisAngle(new THREE.Vector3(0, 1, 0), dino.yaw);
function mouthNow() { const tip = byName("Head_tip"), jaw = byName("Jaw_lower") || tip; return _v1.setFromMatrixPosition(tip.mesh.matrix).clone().lerp(new THREE.Vector3().setFromMatrixPosition(jaw.mesh.matrix), 0.35); }

// ---------- targets: enemy dummies (raptor bots' spots) and one squadmate post ----------
const DUMMIES = [];
function makeDummy(x, z, col, ring) {
  const g = new THREE.Group(); scene.add(g);
  const m = new THREE.MeshLambertMaterial({color: col}), r = new THREE.MeshLambertMaterial({color: ring});
  const post = new THREE.Mesh(new THREE.CylinderGeometry(0.8, 0.8, 9, 10), m); post.position.y = 4.5; post.castShadow = true; g.add(post);
  const body = new THREE.Mesh(new THREE.BoxGeometry(5, 6, 3), m); body.position.y = 10; body.castShadow = true; g.add(body);
  const rg = new THREE.Mesh(new THREE.TorusGeometry(1.8, 0.35, 8, 24), r); rg.position.set(0, 10, 1.6); g.add(rg);
  g.position.set(x, 0, z); const d = {g, body, home: new THREE.Vector3(x, 0, z), mat: m, base: new THREE.Color(col)}; DUMMIES.push(d); return d;
}
dummy.visible = false; // the Dilo page's single dummy: replaced by these
const EN = [makeDummy(0, -44, 0xb8a27a, 0xc8362e), makeDummy(-14, -60, 0xb8a27a, 0xc8362e), makeDummy(13, -66, 0xb8a27a, 0xc8362e)];
const ALLY = makeDummy(-22, -22, 0x7f9ec4, 0x4da3ff);
const topOf = d => d.g.position.clone().add(new THREE.Vector3(0, 13.5, 0));
const midOf = d => d.g.position.clone().add(new THREE.Vector3(0, 10, 0));

// ---------- more FX helpers ----------
const G_COL = new THREE.CylinderGeometry(1, 1, 1, 28, 1, true), G_BOX = new THREE.BoxGeometry(1, 1, 1), G_DOME = new THREE.SphereGeometry(1, 36, 18, 0, Math.PI * 2, 0, Math.PI / 2), G_DISC = new THREE.CircleGeometry(1, 48);
function gring(color, c, r, op, w) { const m = fxMesh("gring", G_RING, color, op); m.position.copy(c); m.position.y = Math.max(0.15, c.y); m.rotation.x = -Math.PI / 2; m.scale.set(r, r, 1); return m; }
function disc(color, c, r, op) { const m = fxMesh("disc", G_DISC, color, op); m.position.copy(c); m.position.y = 0.12; m.rotation.x = -Math.PI / 2; m.scale.set(r, r, 1); return m; }
function column(color, c, r, h, op) { const m = fxMesh("col", G_COL, color, op); m.position.set(c.x, h / 2, c.z); m.scale.set(r, h, r); return m; }
function seg(color, a, b, w, op) { const m = fxMesh("seg", G_LASER, color, op); m.position.copy(a).lerp(b, 0.5); m.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), b.clone().sub(a).normalize()); const L = a.distanceTo(b); m.scale.set(w / 0.06, L, w / 0.06); return m; }
function rnd(s) { s = Math.sin(s * 127.1 + 311.7) * 43758.5453; return s - Math.floor(s); }
function bolt(color, a, b, w, op, seed, jag) { const n = 7, pts = [a.clone()]; for (let i = 1; i < n; i++) { const p = a.clone().lerp(b, i / n); p.x += (rnd(seed + i * 3.1) - 0.5) * jag; p.y += (rnd(seed + i * 7.7) - 0.5) * jag; p.z += (rnd(seed + i * 5.3) - 0.5) * jag; pts.push(p); } pts.push(b.clone()); for (let i = 0; i < n; i++) seg(color, pts[i], pts[i + 1], w, op); }
const arcP = (a, b, u, h) => { const p = a.clone().lerp(b, u); p.y += 4 * h * u * (1 - u); return p; };
const TXT = {};
function txt(s, color, pos, size, op) { const key = s + color; let tex = TXT[key]; if (!tex) { const c = document.createElement("canvas"); c.width = 256; c.height = 128; const x = c.getContext("2d"); x.font = "800 84px Nunito, sans-serif"; x.textAlign = "center"; x.textBaseline = "middle"; x.lineWidth = 12; x.strokeStyle = "rgba(10,12,18,.9)"; x.strokeText(s, 128, 64); x.fillStyle = color; x.fillText(s, 128, 64); tex = TXT[key] = new THREE.CanvasTexture(c); }
  const L = meshPool.txt || (meshPool.txt = []); let m = L.find(p => !p.visible); if (!m) { m = new THREE.Sprite(new THREE.SpriteMaterial({transparent: true, depthWrite: false, depthTest: false})); fxGroup.add(m); L.push(m); }
  m.visible = true; m.material.map = tex; m.material.opacity = op; m.material.needsUpdate = true; m.position.copy(pos); m.scale.set(size * 2, size, 1); return m; }
const handsNow = () => { const a = byName("ArmL_hand"), b = byName("ArmR_hand"); return new THREE.Vector3().setFromMatrixPosition(a.mesh.matrix).lerp(new THREE.Vector3().setFromMatrixPosition(b.mesh.matrix), 0.5); };
const rootNow = () => new THREE.Vector3().setFromMatrixPosition(dino.TS);
// a kit rig flying in the world: delta = (base * frame)^-1 * T(pos) R(q) S(scale)
function rigBase(kit, name) { const R = kit.rigs[name]; return R.parent ? rigWorld(kit, R.parent).multiply(kit.rigs[R.parent].frame.clone().invert()) : dino.TS.clone().multiply(dino.W[R.seg]).multiply(dino.roots[R.seg].clone().invert()); }
function flyRig(kit, name, pos, quat, s) { const R = kit.rigs[name]; const want = new THREE.Matrix4().compose(pos, quat || new THREE.Quaternion(), new THREE.Vector3(s || SCALE, s || SCALE, s || SCALE)); R.delta.copy(rigBase(kit, name).multiply(R.frame).invert().multiply(want)); }
const rigPos = (kit, name) => new THREE.Vector3().setFromMatrixPosition(rigWorld(kit, name));
const Q = (x, y, z) => new THREE.Quaternion().setFromEuler(new THREE.Euler(x, y, z, "YXZ"));
// dummy reactions (drawn after the FX): hits [{d, t, s, push}], sleeps [{d, t0, t1}], stuns [{d, t0, t1}]
let REACT = {hits: [], sleep: [], stun: [], heal: []};
function reactDummies(t) {
  for (const d of DUMMIES) { d.g.position.copy(d.home); d.g.rotation.set(0, 0, 0); d.mat.color.copy(d.base); }
  for (const h of REACT.hits) { const u = t - h.t; if (u < 0) continue; const d = h.d; const away = d.home.clone().sub(new THREE.Vector3(0, 0, 0)).setY(0).normalize();
    d.g.rotation.x += -h.s * 0.5 * Math.exp(-u * 5) * Math.sin(u * 22) * (away.z < 0 ? 1 : -1);
    if (h.push) d.g.position.addScaledVector(away, h.push * easeOut(Math.min(1, u / 0.3)));
    if (u < 0.12) d.mat.color.lerp(new THREE.Color(0xffffff), 1 - u / 0.12); }
  for (const s of REACT.sleep) { if (t < s.t0 || t > s.t1) continue; const u = Math.min(1, (t - s.t0) / 0.3); s.d.g.rotation.x += 0.35 * ease(u); s.d.mat.color.lerp(new THREE.Color(0xb88cff), 0.35 * u); }
}
function stars(d, t, t0, t1, color) { if (t < t0 || t > t1) return; const c = topOf(d); for (let i = 0; i < 4; i++) { const a = t * 5 + i * Math.PI / 2; spr(color || 0xffe27a, 1.6, 0.95, c.clone().add(new THREE.Vector3(Math.cos(a) * 3, 0.6 * Math.sin(a * 2), Math.sin(a) * 3))); } }
// camera shake (stronger effects only): [[t, amp]] -> an offset (studs)
let SHAKE = [];
function shakeAt(t) { const o = new THREE.Vector3(); for (const [s, a] of SHAKE) { const u = t - s; if (u < 0 || u > 0.4) continue; const k = a * Math.exp(-u * 9); o.x += k * Math.sin(u * 61); o.y += k * Math.sin(u * 47 + 1); o.z += k * 0.5 * Math.sin(u * 53 + 2); } return o; }

// ---------- part FX: kit rig motion (TrooKitV2FX 1.0), the part's effect (TrooPartsFX / TrooSlotFX, simplified), and the
// stronger effects for A / B / C (L = 1) ----------
const PIDX = {};
function partFX(id, kit, t, v) {
  for (const R of Object.values(kit.rigs)) R.delta.identity();
  for (const p of kit.pieces) { p.hide = false; p.mat.color.copy(p.base); }
  const L = v.fx || 0;
  REACT = {hits: [], sleep: [], stun: [], heal: []};
  SHAKE = L ? (v.shake || []) : [];
  if (id === "mender") {
    const go = TM.mender.go, fly = TM.mender.fly, arrive = go + fly;
    let ang = 0; { const st = 1 / 240; for (let x = 0; x < t; x += st) ang += (x < go ? 1440 * ease(x / go) : 1440) * st; }
    const heat = t < go ? ease(t / go) : 1;
    glow(kit, ["OM_Core", "OM_Lens", "OM_Guard", "OM_Lamp"], HOT.green, heat);
    // flight (after the release): from the dock, up and over to the squadmate, hovering there
    let dronePos = null;
    if (t >= go) {
      kit.rigs.OM_Drone.delta.identity(); const start = rigPos(kit, "OM_Drone"); const tgt = topOf(ALLY).add(new THREE.Vector3(0, 4, 0));
      const u = Math.min(1, (t - go) / fly); let p;
      if (L && v.name.startsWith("C")) { p = arcP(start, tgt, easeOut(u), 9); }
      else if (L && v.name.startsWith("B")) { const up = start.clone().add(new THREE.Vector3(0, 10, 0)); p = u < 0.35 ? start.clone().lerp(up, ease(u / 0.35)) : up.clone().lerp(tgt, ease((u - 0.35) / 0.65)); }
      else p = arcP(start, tgt, ease(u), L ? 7 : 4);
      if (t > arrive) p = tgt.clone().add(new THREE.Vector3(Math.sin(t * 3) * 0.6, Math.sin(t * 5) * 0.4, 0));
      const tumble = L && v.name.startsWith("C") && u < 0.5 ? (u / 0.5) * Math.PI * 2 : 0;
      flyRig(kit, "OM_Drone", p, Q(tumble, 0, 0)); dronePos = p;
    }
    kit.rigs.OM_Rotor.delta.makeRotationY(rad(ang % 360)); // the rotor turns about its local Y (TrooKitV2FX)
    return () => {
      if (t >= go && t < go + 0.25) { const u = (t - go) / 0.25; spr(COL.green, (L ? 8 : 4) * (1 - u) + 1, 0.9, rigPos(kit, "OM_Rotor")); if (L) gring(0xd8ffe8, rootNow().setY(0.2), 3 + u * 10, 0.7 * (1 - u)); }
      if (L && t >= go && t < arrive) { const c = rigPos(kit, "OM_Drone"); for (let i = 1; i < 6; i++) spr(COL.green, 1.6 - i * 0.2, 0.6 - i * 0.09, c.clone().add(new THREE.Vector3(0, -i * 0.15, i * 0.9).applyAxisAngle(new THREE.Vector3(0, 1, 0), Math.atan2(ALLY.home.x, -ALLY.home.z)))); }
      if (L && v.name.startsWith("B") && t >= 0.3 && t < 0.75) { const u = (t - 0.3) / 0.45; const r = fxMesh("ring", G_RING, COL.green, 0.6 * (1 - u)); r.position.copy(mouthNow()); r.lookAt(r.position.clone().add(fwdDir())); const s = 1 + u * 6; r.scale.set(s, s, s); }
      if (t >= arrive) { const c = ALLY.home.clone(); const u = (t - arrive);
        column(COL.green, c, L ? 4.5 : 3, L ? 22 : 14, (L ? 0.28 : 0.16) * (0.8 + 0.2 * Math.sin(t * 9)));
        if (L && u < 0.35) gring(COL.green, c.clone().setY(0.2), 2 + u * 24, 0.7 * (1 - u / 0.35));
        for (let k = 0; k < 4; k++) { const tp = arrive + k * 0.25, w = t - tp; if (w >= 0 && w < 0.6) txt("+4", "#7dffb0", topOf(ALLY).add(new THREE.Vector3(1.5 * (k % 2 ? 1 : -1), 1 + w * 5, 0)), L ? 3 : 2.2, 1 - w / 0.6); }
        if (L && dronePos && (v.name.startsWith("B") || v.name.startsWith("C"))) seg(COL.green, dronePos, topOf(ALLY).add(new THREE.Vector3(0, -2, 0)), L ? 0.25 : 0.1, 0.6 + 0.3 * Math.sin(t * 20)); }
    };
  }
  if (id === "lantern") {
    const rel = TM.lantern.rel, fly = TM.lantern.fly, land = rel + fly, step = TM.lantern.step;
    const heat = t < rel ? ease(t / rel) * (0.7 + 0.3 * Math.sin(t * 60)) : 1;
    glow(kit, ["OL_Core", "OL_Coil1"], HOT.blue, heat);
    const tgts = [EN[0], EN[1], EN[2]].slice(0, L ? 3 : 2);
    if (t >= rel) { kit.rigs.OL_Lantern.delta.identity(); const start = rigPos(kit, "OL_Lantern"); const to = EN[0].home.clone().add(new THREE.Vector3(0, 1, 3));
      const u = Math.min(1, (t - rel) / fly); const p = t < land ? arcP(start, to, u, L ? 10 : 7) : to; flyRig(kit, "OL_Lantern", p, Q(u * 9, 0, u * 3)); }
    tgts.forEach((d, i) => { REACT.hits.push({d, t: land + i * step, s: L ? 1 : 0.5}); });
    return () => {
      if (L && t >= rel - 0.05 && t < land) { const c = rigPos(kit, "OL_Lantern"); for (let i = 1; i < 5; i++) spr(COL.blue, 1.8 - i * 0.3, 0.55 - i * 0.1, c.clone().add(new THREE.Vector3(0, 0.6 * i, 1.6 * i))); }
      if (L && v.name.startsWith("C") && t > 0.08 && t < 0.45) { const c = handsNow(); spr(0xcfeeff, 2.4, 0.7, c); gring(COL.blue, rootNow().setY(0.2), 6 + 2 * Math.sin(t * 20), 0.35); }
      const u = t - land; if (u < 0) return;
      const pts = [EN[0].home.clone().setY(2)].concat(tgts.map(midOf));
      for (let i = 0; i < tgts.length; i++) { const z0 = land + i * step; const w = t - z0; if (w < 0 || w > (L ? 0.45 : 0.18)) continue; const fl = Math.floor(t / 0.04);
        bolt(L ? 0xe8f7ff : COL.blue, pts[i], pts[i + 1], L ? 0.32 : 0.12, 0.95, fl * 13 + i, L ? 3.2 : 1.6); if (L) { bolt(COL.blue, pts[i], pts[i + 1], 0.14, 0.8, fl * 17 + i + 50, 4.2); spr(0xe8f7ff, 9 * (1 - w / 0.45) + 2, 0.9, pts[i + 1]); } else spr(COL.blue, 3, 0.8, pts[i + 1]); }
      if (u < 0.3) spr(L ? 0xffffff : COL.blue, (L ? 16 : 6) * (1 - u / 0.3) + 2, 0.9, pts[0].clone().setY(3));
      if (L && u < 1.6) disc(0x24303c, pts[0], 6, 0.45 * (1 - Math.max(0, u - 1) / 0.6));
      if (L) tgts.forEach((d, i) => stars(d, t, land + i * step, land + i * step + 1, 0xbfe8ff));
      if (L) tgts.forEach((d, i) => { const w = t - (land + i * step); if (w > 0 && w < 0.7) txt("12", "#ffe27a", topOf(d).add(new THREE.Vector3(0, 1 + w * 4, 0)), 3, 1 - w / 0.7); });
    };
  }
  if (id === "sap") {
    const rel = TM.sap.rel, fly = TM.sap.fly, splat = rel + fly;
    glow(kit, ["OS_Sap"], HOT.orange, t < rel ? ease(t / rel) : 0);
    const to = new THREE.Vector3(0, 0, -30);
    if (t >= rel) { kit.rigs.OS_Pod.delta.identity(); const start = rigPos(kit, "OS_Pod"); const u = Math.min(1, (t - rel) / fly); flyRig(kit, "OS_Pod", t < splat ? arcP(start, to, u, L && v.name.startsWith("A") ? 14 : 8) : to.clone().setY(-50), Q(u * 6, 0, 0)); }
    return () => {
      if (L && v.name.startsWith("B") && t >= rel && t < rel + 0.2) spr(0xffd9a0, 6 * (1 - (t - rel) / 0.2) + 1, 0.9, centre(kit, "OS_Mount") || rootNow());
      const u = t - splat; if (u < 0) return;
      const rise = L ? easeOut(Math.min(1, u / 0.25)) : Math.min(1, u / 0.08);
      const w = fxMesh("wall", G_BOX, 0xffb43a, 0.72); w.scale.set(100, Math.max(0.1, 30 * rise), 2); w.position.set(to.x, w.scale.y / 2, to.z); // 100 x 30 studs (star)
      if (u < 0.3) spr(0xffd9a0, (L ? 22 : 8) * (1 - u / 0.3) + 2, 0.9, to.clone().setY(3));
      if (L && u < 0.5) gring(0xffc46a, to.clone().setY(0.2), 4 + u * 50, 0.6 * (1 - u / 0.5));
      if (L) for (let k = 0; k < 14; k++) { const x = -46 + k * 7.1, ph = (t * 1.3 + k * 0.37) % 1; spr(0xffb43a, 1.2, 0.8 * (1 - ph), new THREE.Vector3(x, w.scale.y - ph * 6, to.z + 1.2)); }
      if (L && v.name.startsWith("C")) { const r0 = rootNow(); const q = (t - (splat - 0.05)) / 0.3; if (q > 0 && q < 1) { const p = r0.clone().lerp(to, q); gring(0xffc46a, p.setY(0.2), 3, 0.8); spr(0xffd9a0, 4, 0.8, p.clone().setY(1)); } }
    };
  }
  if (id === "shed") {
    const b = TM.shed.burst;
    glow(kit, ["OF_Edge"], HOT.yellow, t < b ? ease(t / b) * (0.6 + 0.4 * Math.sin(t * 80)) : 0);
    const gone = t >= b;
    ["OF_StackL", "OF_StackR"].forEach((n, i) => { if (!gone) return; kit.rigs[n].delta.identity(); const start = rigPos(kit, n); const side = i === 0 ? 1 : -1; const u = Math.min(1, (t - b) / 0.7);
      const out = new THREE.Vector3(side * (L ? 14 : 6), L ? 6 : 2, -2); const p = start.clone().addScaledVector(out, easeOut(u)); p.y = Math.max(0.5, p.y - 10 * u * u);
      flyRig(kit, n, u < 1 ? p : p.setY(-60), Q(u * (L ? 14 : 5), u * 6 * side, 0)); });
    return () => {
      const u = t - b; if (u < 0) { if (L) stars({g: {position: rootNow().setY(-6)}}, t, 0, b, 0xffe27a); return; }
      if (u < 0.25) spr(L ? 0xffffff : COL.yellow, (L ? 14 : 5) * (1 - u / 0.25) + 1, 0.9, rootNow().add(new THREE.Vector3(0, 7, 0)));
      if (L && u < 0.45) { gring(0xffffff, rootNow().setY(0.25), 2 + 20 * easeOut(u / 0.45), 0.8 * (1 - u / 0.45)); gring(COL.yellow, rootNow().setY(0.3), 1 + 16 * easeOut(u / 0.45), 0.6 * (1 - u / 0.45)); }
      if (L) for (let k = 0; k < 12; k++) { const a = k / 12 * Math.PI * 2 + (v.name.startsWith("B") ? u * 6 : 0), d = 3 + u * 18; if (u < 0.6) spr(COL.yellow, 1.1, 0.9 * (1 - u / 0.6), rootNow().add(new THREE.Vector3(Math.cos(a) * d, 7 - u * 6, Math.sin(a) * d))); }
      if (L && v.name.startsWith("C") && u < 0.45) { const c = rootNow().setY(7); gring(COL.yellow, c, 8 + 3 * u, 0.5); }
    };
  }
  if (id === "portal") {
    const p2 = TM.portal.press2;
    let spinA = 0; { const st = 1 / 240; for (let x = 0; x < t; x += st) spinA += (x < 0.3 ? 900 * ease(x / 0.3) : 900) * st; }
    kit.rigs.OP_RingA.delta.makeRotationZ(rad(spinA)); kit.rigs.OP_RingB.delta.makeRotationZ(rad(-spinA * 1.2));
    glow(kit, ["OP_Glow"], HOT.cyan, Math.min(1, t / 0.3));
    for (const p of kit.pieces) if (p.rig === "OP_RingA") p.hide = t >= 0.15; for (const p of kit.pieces) if (p.rig === "OP_RingB") p.hide = t >= p2 + 0.1;
    const A = new THREE.Vector3(0, 0, 16), B = new THREE.Vector3(0, 0, 16 - PORTAL_RUN);
    return () => {
      const ring = (c, u, big) => { const r = fxMesh("portal", G_RING, COL.cyan, 0.9); r.position.copy(c).setY(6); const s = 6 * easeOut(Math.min(1, u / 0.35)); r.scale.set(s, s * 1.3, s); r.rotation.set(0, 0, 0); spr(0xd7fffa, s * 1.6, 0.35, c.clone().setY(6)); if (big && u < 0.35) gring(COL.cyan, c.clone().setY(0.2), 2 + u * 40, 0.7 * (1 - u / 0.35)); };
      if (t >= 0.15) ring(A, t - 0.15, L);
      if (t >= p2 + 0.1) ring(B, t - p2 - 0.1, L);
      // the line along the path (drawn as it is walked; opens fully at end B)
      const zNow = Math.min(rootNow().z, A.z); const op = t >= p2 + 0.1 ? 0.95 : 0.35; seg(COL.cyan, new THREE.Vector3(0, 0.5, A.z), new THREE.Vector3(0, 0.5, t >= p2 + 0.1 ? B.z : zNow), L ? 0.5 : 0.25, op);
      if (t > 0.2 && t < p2) { const c = rootNow(); for (let i = 1; i < (L ? 9 : 4); i++) spr(COL.cyan, (L ? 1.6 : 1) - i * 0.1, 0.6 - i * 0.05, c.clone().add(new THREE.Vector3(Math.sin(i * 2.1) * 1.2, 5 + Math.sin(i + t * 9), i * 2.2))); }
      if (L && v.name.startsWith("B") && t > 0.2 && t < 0.5) spr(0xd7fffa, 8 * (1 - (t - 0.2) / 0.3), 0.6, A.clone().setY(2));
    };
  }
  if (id === "bloom") {
    const rel = TM.bloom.rel, fly = TM.bloom.fly, land = rel + fly, end = land + TM.bloom.zone;
    const pulse = t >= end && t < end + 0.3;
    glow(kit, ["OB_Fluid", "OB_Wheel"], HOT.green, pulse ? 1 : 0.35 + (L ? 0.25 * Math.sin(t * 4) : 0));
    const to = EN[0].home.clone().add(new THREE.Vector3(0, 0, 6));
    return () => {
      const u = (t - rel) / fly;
      if (u >= 0 && u < 1) { const p = arcP(handsNow(), to, u, v.name.startsWith("C") ? 4 : v.name.startsWith("A") ? 14 : 8); spr(0xffc35a, 2.3, 1, p); spr(0xffe2a0, 4, 0.4, p); if (L) for (let i = 1; i < 6; i++) spr(0xa8ff3c, 1.4 - i * 0.18, 0.5 - i * 0.08, arcP(handsNow(), to, Math.max(0, u - i * 0.05), 10)); }
      const z = t - land; if (z < 0) return;
      const R = 27 * (z < 0.25 ? easeOut(z / 0.25) : 1); // Bloom Tank I: zone radius 27 studs (the plain zone is 20)
      if (t < end) { disc(0x2fe6c8, to, R, 0.32 + (L ? 0.08 * Math.sin(t * 6) : 0)); gring(0x8ffff0, to.clone().setY(0.25), R, 0.8); }
      if (z < 0.25) spr(0xffe2a0, (L ? 18 : 11) * (1 - z / 0.25) + 2, 0.9, to.clone().setY(2));
      if (L && t < end) for (let k = 0; k < 10; k++) { const ph = (t * 0.7 + k * 0.13) % 1, a = k * 2.4; spr(0xa8ff3c, 0.9, 0.8 * (1 - ph), to.clone().add(new THREE.Vector3(Math.cos(a) * R * 0.7, 0.5 + ph * 8, Math.sin(a) * R * 0.7))); }
      const q = t - end; if (q >= 0 && q < 0.6) { gring(0xa8ff3c, to.clone().setY(0.3), R * (0.4 + 0.6 * easeOut(q / 0.6)) + (L ? q * 6 : 0), (L ? 0.9 : 0.6) * (1 - q / 0.6)); if (L) spr(0xd8ffb0, 12 * (1 - q / 0.6), 0.6, to.clone().setY(2)); }
      if (pulse) spr(0xa8ff3c, 3, 0.9, centre(kit, "OB_Nozzle") || rootNow());
      if (z < 0.2) REACT.hits.push({d: EN[0], t: land, s: 0.4});
    };
  }
  if (id === "burst") {
    const rel = TM.burst.rel, fly = TM.burst.fly, land = rel + fly;
    glow(kit, ["OU_Core", "OU_Vein"], HOT.pink, t < rel ? ease(t / rel) : 0);
    const to = new THREE.Vector3(-10, 0, -12); // the squadmate and the troodon both inside the 20-stud radius
    if (t >= rel) { kit.rigs.OU_Bud.delta.identity(); const start = rigPos(kit, "OU_Bud"); const u = Math.min(1, (t - rel) / fly);
      const p = u < 1 ? arcP(start, to, u, v.name.startsWith("C") ? 3 : v.name.startsWith("A") ? 12 : 7) : to.clone().setY(0.6); flyRig(kit, "OU_Bud", p, Q(u < 1 ? u * 8 : 0, 0, 0));
      const open = t >= land ? easeOut(Math.min(1, (t - land) / 0.2)) : 0; for (let i = 0; i < 4; i++) kit.rigs["OU_Petal" + i].delta.makeRotationZ(rad(-75 * open)); }
    return () => {
      const z = t - land; if (z < 0) return;
      if (z < 0.25) spr(0xff6fae, (L ? 16 : 7) * (1 - z / 0.25) + 2, 0.9, to.clone().setY(2));
      const R = 20; if (z < 0.5) gring(0xff9ac8, to.clone().setY(0.25), R * easeOut(z / 0.5) + (L ? z * 4 : 0), (L ? 0.9 : 0.6) * (1 - z / 0.5));
      if (L && z < 1.2) disc(0xff6fae, to, R, 0.18 * (1 - z / 1.2));
      if (L) for (let k = 0; k < 12; k++) { const ph = (z * 0.9 + k * 0.09) % 1, a = k * 2.4; if (z < 1.6) spr(0xffc0dc, 0.9, 0.8 * (1 - ph), to.clone().add(new THREE.Vector3(Math.cos(a) * 6, 0.5 + ph * 9, Math.sin(a) * 6))); }
      for (const d of [ALLY]) { const w = z - 0.05; if (w > 0 && w < 0.8) txt("+20", "#7dffb0", topOf(d).add(new THREE.Vector3(0, 1 + w * 4, 0)), L ? 3.2 : 2.4, 1 - w / 0.8); }
      const w = z - 0.05; if (w > 0 && w < 0.8) txt("+20", "#7dffb0", rootNow().add(new THREE.Vector3(0, 12 + w * 4, 0)), L ? 3.2 : 2.4, 1 - w / 0.8);
      if (L && z < 1.0) column(0xff9ac8, ALLY.home, 3.5, 16, 0.2 * (1 - z));
    };
  }
  if (id === "dome") {
    const rel = TM.dome.rel, fly = TM.dome.fly, land = rel + fly, open = land + TM.dome.open, grown = open + TM.dome.grow;
    glow(kit, ["OD_Lens"], HOT.blue, t < rel ? ease(t / rel) : 0);
    const to = new THREE.Vector3(0, 0, -22);
    if (t >= rel) { kit.rigs.OD_Puck.delta.identity(); const start = rigPos(kit, "OD_Puck"); const u = Math.min(1, (t - rel) / fly);
      const flat = v.name.startsWith("A") && L; const p = u < 1 ? arcP(start, to, u, flat ? 2 : v.name.startsWith("B") && L ? 4 : 7) : to.clone().setY(0.4);
      flyRig(kit, "OD_Puck", p, flat ? Q(0, u * 30, 0) : Q(u < 1 ? u * Math.PI / 2 : Math.PI / 2, 0, 0)); }
    return () => {
      if (L && v.name.startsWith("A") && t >= rel && t < land) { const c = rigPos(kit, "OD_Puck"); for (let i = 1; i < 5; i++) spr(COL.blue, 1.4 - i * 0.2, 0.5 - i * 0.1, c.clone().add(new THREE.Vector3(0, 0, i * 1.4))); }
      if (t >= land && t < land + 0.2) { const u = (t - land) / 0.2; spr(COL.blue, (L ? 9 : 3) * (1 - u) + 1, 0.9, to.clone().setY(1)); if (L) gring(0xd6ecff, to.clone().setY(0.2), 2 + u * 8, 0.7 * (1 - u)); }
      if (t < open) return;
      const r = 15 * (t < grown ? (L ? E.back(Math.min(1, (t - open) / TM.dome.grow)) : ease((t - open) / TM.dome.grow)) : 1);
      const d = fxMesh("dome", G_DOME, 0x5aa8ff, 0.22 + (L ? 0.06 * Math.sin(t * 5) : 0)); d.position.copy(to); d.scale.set(r, r, r);
      gring(0xd6ecff, to.clone().setY(0.25), r, L ? 0.9 : 0.5);
      if (L && t - open < 0.5) { const q = (t - open) / 0.5; const d2 = fxMesh("dome", G_DOME, 0xffffff, 0.35 * (1 - q)); d2.position.copy(to); const rr = r * (1 + 0.15 * q); d2.scale.set(rr, rr, rr); gring(0x5aa8ff, to.clone().setY(0.2), r + q * 10, 0.6 * (1 - q)); }
      if (L && v.name.startsWith("C")) { const q = (t - (open - 0.05)) / 0.3; if (q > 0 && q < 1) gring(0xd6ecff, rootNow().lerp(to, q).setY(0.2), 3, 0.8); }
    };
  }
  if (id === "sleep") {
    const rel = TM.sleep.rel; const d = EN[0]; const tip = () => centre(kit, "OZ_Muzzle") || mouthNow();
    glow(kit, ["OZ_Band", "OZ_Sight", "OZ_DartTip"], HOT.violet, t < rel ? ease(t / rel) : 0);
    const gone = t >= rel && t < rel + 0.8; for (const p of kit.pieces) if (p.rig === "OZ_Dart") p.hide = gone;
    let arrive = rel + 0.3;
    REACT.sleep.push({d, t0: arrive, t1: 99});
    REACT.hits.push({d, t: arrive, s: L ? 0.5 : 0.25});
    return () => {
      const from = tip(); const to = midOf(d); arrive = rel + from.distanceTo(to) / TM.sleep.speed; // 150 studs / s (v0.1 drew it at half speed)
      const u = (t - rel) / (arrive - rel);
      if (t >= rel && t < rel + 0.12) { spr(COL.violet, (L ? 6 : 3) * (1 - (t - rel) / 0.12) + 1, 0.9, from); if (L) { const r = fxMesh("ring", G_RING, COL.violet, 0.7); r.position.copy(from); r.lookAt(r.position.clone().add(fwdDir())); const s = 1 + (t - rel) * 20; r.scale.set(s, s, s); } }
      if (u >= 0 && u < 1) { const p = from.clone().lerp(to, u); const m = fxMesh("dart", G_DART, COL.violet, 1); m.position.copy(p); m.scale.set(0.6, 0.6, 0.6); if (L) seg(COL.violet, from.clone().lerp(to, Math.max(0, u - 0.25)), p, 0.18, 0.7); }
      if (t >= arrive) { const w = t - arrive; if (w < 0.25) spr(COL.violet, (L ? 10 : 4) * (1 - w / 0.25) + 1, 0.9, to);
        const n = L ? 3 : 1; for (let k = 0; k < n; k++) { const ph = (w * 0.6 + k / n) % 1; txt("z", "#d9c4ff", topOf(d).add(new THREE.Vector3(1 + ph * 3, ph * 5, 0)), (L ? 2.6 : 1.8) * (0.6 + ph), 1 - ph); } }
    };
  }
  if (id === "sentry") {
    const rel = TM.sentry.rel, fly = TM.sentry.fly, land = rel + fly, open = land + TM.sentry.open, first = open + TM.sentry.first, rate = TM.sentry.rate;
    glow(kit, ["OT_Visor", "OT_DrumGlow", "OT_BaseGlow"], HOT.orange, t < rel ? ease(t / rel) : t >= land ? 0.7 : 0);
    const to = new THREE.Vector3(-8, 0, -18);
    const shots = []; for (let s = first; s < v.len; s += rate) shots.push(s);
    if (t >= rel) { kit.rigs.OT_Turret.delta.identity(); const start = rigPos(kit, "OT_Turret"); const u = Math.min(1, (t - rel) / fly);
      const p = u < 1 ? arcP(start, to, u, v.name.startsWith("A") && L ? 13 : 7) : to.clone().setY(2.6 + (L && t < land + 0.12 ? -0.8 * Math.sin((t - land) / 0.12 * Math.PI) : 0));
      const aim = Math.atan2(-(EN[0].home.x - to.x), -(EN[0].home.z - to.z));
      flyRig(kit, "OT_Turret", p, Q(u < 1 ? u * Math.PI * 2 : 0, t >= land ? aim : 0, 0), SCALE * 3.5);
      const unfold = t >= open ? easeOut(Math.min(1, (t - open) / 0.15)) : 0; for (let i = 0; i < 3; i++) kit.rigs["OT_LegPiv" + i].delta.makeRotationX(rad(-70 * unfold));
      shots.forEach(s => { const w = t - s; if (w >= 0 && w < 0.12) kit.rigs.OT_Head.delta.makeTranslation(0, 0, 0.15 * (1 - w / 0.12)); }); }
    shots.forEach(s => REACT.hits.push({d: EN[0], t: s + 0.12, s: L ? 0.45 : 0.25}));
    return () => {
      if (t >= land && t < land + 0.3) { const u = (t - land) / 0.3; spr(COL.orange, (L ? 9 : 3) * (1 - u) + 1, 0.8, to.clone().setY(1)); if (L) gring(0xffe2c0, to.clone().setY(0.2), 2 + u * 12, 0.7 * (1 - u)); }
      shots.forEach(s => { const w = t - s; if (w < 0) return; const from = (centre(kit, "OT_BarrelL") || to.clone().setY(5)); const tg = midOf(EN[0]); const fl = from.distanceTo(tg) / 220; // TrooSlot_sentryShotSpeed 220 (v0.1 drew 110)
        if (w < 0.08) spr(COL.orange, L ? 4 : 2, 0.9, from);
        if (w < fl) { const m = fxMesh("dart", G_DART, 0xffc35a, 1); m.position.copy(from).lerp(tg, w / fl); m.scale.set(0.7, 0.7, 0.7); if (L) seg(0xffc35a, from.clone().lerp(tg, Math.max(0, w / fl - 0.2)), m.position, 0.14, 0.8); }
        else if (w < fl + 0.15) spr(0xffe2a0, L ? 5 : 2.5, 0.9, tg); });
    };
  }
  return () => {};
}
const PORTAL_RUN = 52; // studs run from end A to end B in the drawing (1.55 s at ~34 studs / s)

// ---------- frame: simulate, pose, kit, FX ----------
let cur = 0, variant = "A", playing = true, speed = 1, view = "side", tt = 0, LAST_POSE = null;
const M = () => MOVES[cur], VV = () => VM[M().id][variant];
let simV = null;
function render(t) {
  const v = VV(), m = M();
  if (simV !== v || t < ST.t - 1e-6 || t - ST.t > 0.25) { simTo(v, t); simV = v; }
  else { while (ST.t + 1e-9 < t) stepSim(v, Math.min(1 / 120, t - ST.t)); }
  const A = {}; for (const j of JN) A[j] = ST.spr[j].x.slice();
  if (v.spin) { const [a, b, d] = v.spin; const u = Math.max(0, Math.min(1, (t - a) / (b - a))); A.RootJoint[1] += d * E.out(u); }
  dino.frillS = frillScale(); const fs = Math.max(0.001, dino.frillS);
  dino.frillM.makeTranslation(frillHub.x, frillHub.y, frillHub.z).multiply(new THREE.Matrix4().makeScale(fs, fs, fs)).multiply(new THREE.Matrix4().makeTranslation(-frillHub.x, -frillHub.y, -frillHub.z));
  const sacOn = (v.sac || []).some(([a, b]) => t >= a && t < b);
  dino.sac = 1 + 0.55 * (sacOn ? 1 : 0);
  // body place: the dash moves the HRP (Spring Jets), root push on three axes (local), then ground lock on the feet
  const R = ST.root; let base = new THREE.Vector3(0, 0, 0);
  if (m.id === "portal") { const r0 = v.run0 || 0.05, u = Math.max(0, Math.min(1, (t - r0) / (TM.portal.press2 - r0))); base.z = 16 - PORTAL_RUN * (u < 0.15 ? 0.5 * u * u / 0.15 : u - 0.075) / 0.925; }
  if (window.HOOK_BASE) base = window.HOOK_BASE(m, v, t, base) || base; // a later page can move the troodon
  dino.yaw = 0;
  dino.pos.set(base.x - R.side.x, 0, base.z - R.fwd.x);
  dino.y = 0; poseDino(A);
  const lock = Math.max(-3, Math.min(3, restFeetY - feetMinY()));
  let hop = 0; if (v.hop) { const [a, b, h] = v.hop; const u = (t - a) / (b - a); if (u > 0 && u < 1) hop = 4 * h * u * (1 - u); }
  dino.y = -restFeetY + lock + Math.max(0, R.up.x) + hop; poseDino(A); // a lift only: a crouch comes from the knees + the ground lock
  LAST_POSE = {A, pos: [dino.pos.x, dino.y, dino.pos.z]}; // v0.2: the film export reads the drawn pose
  // kit: only the selected part (the rest of the loadout is hidden to keep the picture clean)
  for (const k of KEYS_ALL) KIT_BY[k].g.visible = k === m.key;
  const kit = KIT_BY[m.key];
  fxOff();
  const after = (window.HOOK_FX && window.HOOK_FX(m, v, kit, t)) || partFX(m.id, kit, t, v); // v0.2: the VFX page draws its own
  placeKit(kit);
  after();
  reactDummies(t);
  if (window.HOOK_AFTER) window.HOOK_AFTER(m, v, t);
  return v;
}

// ---------- camera ----------
// Player camera = ShoulderCam 1.10's rules on the x2 Troodon, computed here from the model (not measured in Play): top = the
// highest block above the HRP, width = the X extent; focus = 0.75 x top, side = max(0.6 x width, 0.9 x top + 1), height =
// 0.35 x top; distance = CameraStartZoom 35 (TroodonModelData) x 2 (GrowthServer scales it with the dino); FOV 70; pitch
// start -12 (-55..65), zoom 0.6..1.5, Q / button swaps the shoulder.
const PC = {yaw: 0, pitch: -12, zoom: 1, side: 1};
const SHOULDER = (() => { dino.y = 0; poseDino({}); let top = -Infinity, x0 = Infinity, x1 = -Infinity; for (const p of dino.parts) for (let i = 0; i < 8; i++) { _c.set((i & 1 ? .5 : -.5) * p.size[0], (i & 2 ? .5 : -.5) * p.size[1], (i & 4 ? .5 : -.5) * p.size[2]).applyMatrix4(p.mesh.matrix); top = Math.max(top, _c.y); x0 = Math.min(x0, _c.x); x1 = Math.max(x1, _c.x); }
  const w = x1 - x0; return {focus: 0.75 * top, side: Math.max(0.6 * w, 0.9 * top + 1), height: 0.35 * top, dist: 70, top, w}; })();
function pcHud() { const on = view === "game"; $("pcReset").hidden = !on; $("pcSwap").hidden = !on; }
{ let drag = null; const pts = new Map(); let pinch0 = null;
  cv.addEventListener("pointerdown", e => { if (view !== "game") return; pts.set(e.pointerId, {x: e.clientX, y: e.clientY}); cv.setPointerCapture(e.pointerId); drag = {x: e.clientX, y: e.clientY, touch: e.pointerType === "touch"}; if (pts.size === 2) { const [a, b] = [...pts.values()]; pinch0 = {d: Math.hypot(a.x - b.x, a.y - b.y), z: PC.zoom}; } });
  cv.addEventListener("pointermove", e => { if (view !== "game" || !pts.has(e.pointerId)) return; pts.set(e.pointerId, {x: e.clientX, y: e.clientY});
    if (pts.size === 2 && pinch0) { const [a, b] = [...pts.values()]; const d = Math.hypot(a.x - b.x, a.y - b.y); PC.zoom = Math.min(1.5, Math.max(0.6, pinch0.z * pinch0.d / Math.max(1, d))); return; }
    if (!drag) return; const k = drag.touch ? 0.35 : 0.25; PC.yaw -= (e.clientX - drag.x) * k; PC.pitch = Math.min(65, Math.max(-55, PC.pitch - (e.clientY - drag.y) * k)); drag.x = e.clientX; drag.y = e.clientY; });
  const up = e => { pts.delete(e.pointerId); if (pts.size < 2) pinch0 = null; if (pts.size === 0) drag = null; };
  cv.addEventListener("pointerup", up); cv.addEventListener("pointercancel", up);
  cv.addEventListener("wheel", e => { if (view !== "game") return; e.preventDefault(); PC.zoom = Math.min(1.5, Math.max(0.6, PC.zoom + Math.sign(e.deltaY) * 0.1)); }, {passive: false});
  document.addEventListener("keydown", e => { if (view === "game" && (e.key === "q" || e.key === "Q")) PC.side = -PC.side; });
  $("pcReset").addEventListener("click", () => { PC.yaw = 0; PC.pitch = -12; PC.zoom = 1; PC.side = 1; });
  $("pcSwap").addEventListener("click", () => { PC.side = -PC.side; });
}
// framing per part: [x, z, extra span] of where the part acts
const FOCUS = {mender: [-22, -22, 26], lantern: [0, -52, 30], sap: [0, -30, 80], shed: null, portal: [0, -20, 30], bloom: [0, -38, 50], burst: [-10, -12, 34], dome: [0, -22, 34], sleep: [0, -44, 26], sentry: [-4, -30, 30]};
let camPos = new THREE.Vector3(60, 14, 0), camLook = new THREE.Vector3(0, 6, 0);
function placeCam(dt, snap) {
  const hrp = new THREE.Vector3(dino.pos.x, -restMinY, dino.pos.z);
  const f = new THREE.Vector3(dino.pos.x, 7, dino.pos.z - 4);
  let goalPos, goalLook;
  if (view === "game") {
    const h = dino.yaw + rad(PC.yaw), pit = rad(PC.pitch);
    const rm = new THREE.Matrix4().makeRotationY(h).multiply(new THREE.Matrix4().makeRotationX(pit));
    const focus = hrp.clone().add(new THREE.Vector3(0, SHOULDER.focus, 0));
    goalPos = focus.clone().add(new THREE.Vector3(SHOULDER.side * PC.side, SHOULDER.height, SHOULDER.dist * PC.zoom).applyMatrix4(rm));
    goalLook = goalPos.clone().add(new THREE.Vector3(0, 0, -1).applyMatrix4(rm));
  } else {
    // the other views frame the dino AND where the part acts (the squadmate, the targets, the wall, the zone): look between them
    const fo = FOCUS[M().id], a = new THREE.Vector3(dino.pos.x, 6, dino.pos.z), look = fo ? a.clone().lerp(new THREE.Vector3(fo[0], 6, fo[1]), 0.5) : a.clone().setZ(a.z - 4);
    const span = (fo ? Math.hypot(fo[0] - a.x, fo[1] - a.z) : 0) + (fo && fo[2] ? fo[2] : 26);
    goalLook = look;
    if (view === "fx" && fo) { const fd = (window.FX_DIST && window.FX_DIST[M().id]) || 34; goalLook = new THREE.Vector3(fo[0], (window.FX_Y && window.FX_Y[M().id]) || 6, fo[1]); goalPos = goalLook.clone().add(new THREE.Vector3(fd * 0.72, fd * 0.42, fd * 0.82)); } // v0.2: the effect close-up
    else if (view === "top") goalPos = look.clone().add(new THREE.Vector3(0, span * 2.1, 0.01));
    else if (view === "side") goalPos = look.clone().add(new THREE.Vector3(span * 1.7, span * 0.22, 0));
    else goalPos = look.clone().add(new THREE.Vector3(span * 1.0, span * 0.62, span * 1.15));
  }
  const fov = view === "game" ? 70 : 34; if (cam.fov !== fov) { cam.fov = fov; cam.updateProjectionMatrix(); }
  const k = (snap || view === "game") ? 1 : 1 - Math.pow(0.002, dt);
  camPos.lerp(goalPos, k); camLook.lerp(goalLook, k); const sh = shakeAt(tt); cam.position.copy(camPos).add(sh); cam.lookAt(camLook.clone().add(sh.multiplyScalar(0.5)));
}
function resize() { const w = cv.clientWidth, h = cv.clientHeight; if (cv.width !== Math.round(w * renderer.getPixelRatio()) || cv.height !== Math.round(h * renderer.getPixelRatio())) { renderer.setSize(w, h, false); cam.aspect = w / h; cam.updateProjectionMatrix(); } }

// ---------- UI ----------
function renderAll() {
  const VS = VM[M().id], v = VV(), AR = AREA[M().area];
  $("ver").textContent = "v0.1";
  $("moves").innerHTML = MOVES.map((m, i) => `<button class="tab" data-i="${i}" aria-pressed="${i === cur}">${m.name}<small style="color:${AREA[m.area][1]}">${PICKS[m.id] ? "picked " + PICKS[m.id] : AREA[m.area][0]}</small></button>`).join("");
  $("varRow").innerHTML = '<span class="lbl">Version</span>' + ["now", "A", "B", "C"].filter(k => VS[k]).map(k => `<button class="var" data-var="${k}" aria-pressed="${k === variant}">${VS[k].name}<small>${VS[k].sub}</small></button>`).join("") + (variant === "now" ? "" : '<button class="btn go" id="pickBtn" style="margin-left:8px">Pick ' + variant + ' for ' + M().name + '</button>') + '<span id="picks" class="lbl" style="margin-left:8px"></span>';
  const ph = PH[M().id];
  $("phases").innerHTML = ph.map(p => `<button class="ph" data-t="${p[0]}" aria-current="false"><i>${p[0].toFixed(2)}–${p[1].toFixed(2)} s</i>${p[2]}</button>`).join("");
  $("info").innerHTML = `<div class="kind" style="color:${AR[1]}">${AR[0]} · ${M().name} · ${v.name}</div><h2>${variant === "now" ? "What's off about it now" : "What changes"}</h2><ul>${v.notes.map(n => `<li>${n}</li>`).join("")}</ul><p class="note"><b>Borrowed from:</b> ${v.ref}</p>`;
  $("part").innerHTML = `<div class="kind" style="color:${AR[1]}">The part</div><h2>${M().part}</h2><p class="note">${M().partWhy}</p><p class="note">The kit, its moving bits and the timings are the game's (TrooKitLooksV2 / TrooKitV2FX / TrooMovesServer / TrooSlotServer). A pick changes the body animation (TrooPose) and makes the effects stronger (TrooPartsFX / TrooSlotFX / TrooKitV2FX); the ability and its numbers stay the same.</p><p class="note">Picked so far: ${MOVES.map(m => m.name + " " + (PICKS[m.id] || "–")).join(" · ")}</p>`;
  const el = $("picks"); if (el) el.textContent = PICKS[M().id] ? "Picked: " + PICKS[M().id] : "";
}
const PICKS = {};
$("moves").addEventListener("click", e => { const b = e.target.closest("[data-i]"); if (!b) return; cur = +b.dataset.i; variant = "A"; tt = 0; simV = null; renderAll(); });
$("varRow").addEventListener("click", e => { if (e.target.id === "pickBtn") { PICKS[M().id] = variant; renderAll(); const txt = MOVES.map(m => m.name + ": " + (PICKS[m.id] ? PICKS[m.id] + " " + VM[m.id][PICKS[m.id]].name.split(" · ")[1] : "no pick")).join("\n"); try { navigator.clipboard.writeText(txt).catch(() => {}); } catch (_) {} return; }
  const b = e.target.closest("[data-var]"); if (!b) return; variant = b.dataset.var; tt = 0; simV = null; renderAll(); });
$("phases").addEventListener("click", e => { const b = e.target.closest("[data-t]"); if (!b) return; tt = +b.dataset.t + 0.06; playing = false; syncPlay(); });
$("play").onclick = () => { playing = !playing; syncPlay(); };
function syncPlay() { $("play").textContent = playing ? "Pause" : "Play"; $("play").setAttribute("aria-pressed", playing); }
document.querySelectorAll("[data-speed]").forEach(b => b.onclick = () => { speed = +b.dataset.speed; document.querySelectorAll("[data-speed]").forEach(x => x.setAttribute("aria-pressed", x === b)); });
document.querySelectorAll("[data-view]").forEach(b => b.onclick = () => { view = b.dataset.view; document.querySelector(".stage").classList.toggle("phone", view === "game"); document.querySelectorAll("[data-view]").forEach(x => x.setAttribute("aria-pressed", x === b)); pcHud(); });
$("scrub").addEventListener("input", e => { tt = +e.target.value / 1000 * VV().len; playing = false; syncPlay(); });

let last = performance.now(), first = true;
function frame(now) {
  const dt = Math.min(0.05, (now - last) / 1000); last = now;
  const v = VV();
  if (playing) { tt += dt * speed; if (tt > v.len) { tt = 0; simV = null; } }
  render(tt);
  $("scrub").value = Math.round(tt / v.len * 1000);
  $("clock").textContent = `${tt.toFixed(2)} s${speed !== 1 ? " · 0.3×" : ""}`;
  const ph = PH[M().id].find(p => tt >= p[0] && tt < p[1]);
  $("cap").textContent = ph ? ph[2] : "Ready";
  document.querySelectorAll(".ph").forEach(b => b.setAttribute("aria-current", !!(ph && +b.dataset.t === ph[0])));
  resize(); placeCam(dt, first); first = false;
  renderer.render(scene, cam);
  requestAnimationFrame(frame);
}
// test hooks (Playwright): set a frame and read numbers
window.__troo = {set(id, v, t, camv) { cur = MOVES.findIndex(m => m.id === id); variant = v; tt = t; playing = false; simV = null; if (camv) { view = camv; document.querySelector(".stage").classList.toggle("phone", view === "game"); document.querySelectorAll("[data-view]").forEach(x => x.setAttribute("aria-pressed", x.dataset.view === view)); pcHud(); } renderAll(); syncPlay(); },
  feet() { return {lock: dino.y + restFeetY, feetY: feetMinY()}; }, pose(id, v, t) { this.set(id, v, t); render(t); return LAST_POSE; }, PICKS, get VM() { return VM; }, get MOVES() { return MOVES; }, ST};
renderAll(); syncPlay(); pcHud();
requestAnimationFrame(frame);
