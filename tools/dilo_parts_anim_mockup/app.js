// Dilo parts animations mockup app v0.1 (Mecha Dino Arena). Kepu 2026-12-10 18:49 "Next" -> "Another dino's kit" -> Dilo,
// "Animations" -> "Parts (all 8)", "Too stiff / robotic, Not enough impact / weight".
// The real Dilo (DILO = DiloModelData 1.14 geometry, x2 like in game) wearing the real kit (KIT = DiloKitLooksV2 rows, the
// same pieces, rigs and builder rules as the game: C = a cylinder of the mean diameter, T = a ring of 10 blocks, S = a ball of
// the largest side). The kit rigs move like DiloKitV2FX 1.0 (barrels spin, the tube tips / kicks, barbs slide, the plunger
// primes / slams, the fins flare, the scope arm swings) and the hood pieces ride the hood plates (DiloKitV2Server mounts).
// The body runs like DiloPose: key poses through the same springs (SPR, sub-stepped at 300 Hz), root push spring (w 20,
// z 0.9), ground lock on the feet (+-3 studs), the frill growing out of its hub with the overshoot + rattle. "Now" = the
// tracks DiloPose 1.5 plays today, key for key. A / B / C add only things DiloPose can carry as data: more keys, roll / yaw,
// leg plant (legs counter the RootJoint pitch / roll so the feet stay put), oscillations (osc), per-shot pulses, a spin
// channel and root push on three axes (fwd / up / side). Every option keeps the server's timings (fire / blast / jolt ...).
// Units: studs (the rig is built at scale 2 like the game). Front = -Z, +X = the dino's L side.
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
  for (const s of DILO.segs) {
    roots[s.n] = cfm(s.root); const rootInv = roots[s.n].clone().invert(); segs[s.n] = [];
    for (const p of s.parts) {
      const m = new THREE.Mesh(new THREE.BoxGeometry(p.s[0], p.s[1], p.s[2]), mat(p.c)); m.matrixAutoUpdate = false; m.castShadow = true; g.add(m);
      const kind = p.n.includes("_frill") ? "frill" : p.n.includes("_fold") ? "fold" : p.n === "Jaw_sac" ? "sac" : "";
      const info = {name: p.n, seg: s.n, mesh: m, model: cfm(p.cf), local: rootInv.clone().multiply(cfm(p.cf)), size: p.s, kind};
      segs[s.n].push(info); parts.push(info);
    }
  }
  const joints = DILO.joints.map(j => ({n: j.n, p0: j.p0, p1: j.p1, c0: cfm(j.c0), c1inv: cfm(j.c1).invert()}));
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

// ---------- the kit (DiloKitLooksV2 rows; k = 0.5 puts the x2-space rows into the rig's unscaled space) ----------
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
const HOOD_MOUNT = rig => { let m = rig.match(/^DH_Spk([LR])(\d)$/); if (m) return `Neck_frill${m[1]}${m[2]}b`; m = rig.match(/^DS_Barb([LR])(\d)$/); if (m) return `Neck_frill${m[1]}rim${m[2]}`; return null; };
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
const KEYS_ALL = ["dgatling", "dmortar", "dhiss", "dspine", "dpump", "djets", "dover", "dscope"];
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

// ---------- pose maths (DiloPose / the kit mockup) ----------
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

// ---------- springs (DiloPose / the kit mockup SPR) ----------
const SPR = n => /^Arm/.test(n) ? [30, 0.55] : n === "RootJoint" ? [30, 0.85] : /^(Leg|Knee|Ankle)/.test(n) ? [36, 0.9]
  : n === "Neck" ? [26, 0.58] : n === "Head" ? [22, 0.55] : n === "Jaw" ? [34, 0.5] : /^Tail(\d)/.test(n) ? [18 - 2.2 * (+n.slice(4)), 0.42] : [24, 0.8];
const JN = DILO.joints.map(j => j.n);

// ---------- the moves (server timings, from DiloMovesServer) ----------
// GATLING_WINDUP 0.4, darts over DiloPartGatlingTime 1 (6 darts drawn, tier II), spin-down 0.8 (DiloKitV2FX);
// MORTAR_WINDUP 0.55 / 2 = 0.275 (DiloMortarFastEnabled), flight 1.15 / 2 ~ 0.38 (drawn 0.4);
// HISS_WINDUP 0.5; SPINE_WINDUP 0.42 (barbs hidden 1.2 s after); PUMP_WINDUP 0.62; Spring Jets instant, 0.25 s dash (~37 studs at 150);
// OVER_WINDUP 0.7 (then DiloPartOverTime 4 s: only the first 1.9 s are shown); Sniper Scope: hold (arm 0.2 s, charge 1 s), shot on release (1.6 here).
const TM = {gat: {wind: 0.4, fire: 1.0, n: 6}, mortar: {fire: 0.275, flight: 0.4}, hiss: {blast: 0.5}, spine: {burst: 0.42}, pump: {jolt: 0.62}, jets: {dash: 0.25, dist: 37}, over: {start: 0.7}, scope: {shot: 1.6}};
const READY = {};
// --- DiloPose 1.5 keys (copied) ---
const K = {};
K.A_WIND = BOTH({RootJoint: [10, 0, 0], Neck: [32, 0, 0], Head: [-22, 0, 0], Jaw: [-8, 0, 0], ArmL: [-14, 0, 0], LegL: [5, 0, 0], KneeL: [-8, 0, 0], Tail1: [7, 0, 0], Tail2: [4, 0, 0]});
K.GAT_BRACE = BOTH({RootJoint: [-4, 0, 0], Neck: [-6, 0, 0], Head: [2, 0, 0], ArmL: [-12, 0, 0], KneeL: [-16, 0, 0], AnkleL: [6, 0, 0], Tail1: [-4, 0, 0]}, {LegL: [14, 0, 0], LegR: [-6, 0, 0]});
K.MORTAR_KICK = plus(K.A_WIND, {RootJoint: [6, 0, 0]});
K.CURL = BOTH({RootJoint: [-4, 0, 0], Neck: [18, 0, 0], Head: [-18, 0, 0], Jaw: [-8, 0, 0], ArmL: [-26, 0, 0], LegL: [16, 0, 0], KneeL: [-30, 0, 0], AnkleL: [12, 0, 0], Tail1: [8, 0, 0], Tail2: [6, 0, 0]});
K.BURST = BOTH({RootJoint: [12, 0, 0], Neck: [28, 0, 0], Head: [-14, 0, 0], Jaw: [-36, 0, 0], ArmL: [-34, 0, -26], LegL: [-4, 0, 0], KneeL: [-6, 0, 0], Tail1: [-14, 0, 0], Tail2: [-8, 0, 0]});
K.HISS_WIND = plus(K.A_WIND, {Jaw: [-22, 0, 0], Head: [-4, 0, 0]});
K.ROAR = BOTH({RootJoint: [8, 0, 0], Neck: [22, 0, 0], Head: [8, 0, 0], Jaw: [-44, 0, 0], ArmL: [-24, 0, -14], Tail1: [-10, 0, 0], Tail2: [-6, 0, 0]});
K.SPIT_SET = BOTH({RootJoint: [2, 0, 0], Neck: [12, 0, 0], Head: [-10, 0, 0], Jaw: [-10, 0, 0], ArmL: [-12, 0, 0], KneeL: [-8, 0, 0]});
K.HISS_BLAST = BOTH({RootJoint: [-6, 0, 0], Neck: [-14, 0, 0], Head: [10, 0, 0], Jaw: [-46, 0, 0], ArmL: [-14, 0, 0], KneeL: [-8, 0, 0], Tail1: [-8, 0, 0], Tail2: [-4, 0, 0]});
K.PRIME = BOTH({RootJoint: [2, 0, 0], Neck: [6, 0, 0], Head: [-6, 0, 0], Jaw: [-4, 0, 0], ArmL: [-14, 0, 0], KneeL: [-12, 0, 0], LegL: [6, 0, 0], Tail1: [4, 0, 0]});
K.JOLT = BOTH({RootJoint: [14, 0, 0], Neck: [34, 0, 0], Head: [-24, 0, 0], Jaw: [-24, 0, 0], ArmL: [-24, 0, -20], Tail1: [-12, 0, 0], Tail2: [-8, 0, 0]});
K.PROUD = BOTH({RootJoint: [4, 0, 0], Neck: [10, 0, 0], Head: [-6, 0, 0], ArmL: [-6, 0, 0], Tail1: [-4, 0, 0]});
K.DASH_GO = BOTH({RootJoint: [-16, 0, 0], Neck: [-20, 0, 0], Head: [6, 0, 0], ArmL: [30, 0, 0], KneeL: [-8, 0, 0], Tail1: [-14, 0, 0], Tail2: [-8, 0, 0], Tail3: [-4, 0, 0]}, {LegL: [-26, 0, 0], LegR: [22, 0, 0], KneeR: [-26, 0, 0], AnkleL: [-12, 0, 0]});
K.DASH_SKID = BOTH({RootJoint: [10, 0, 0], Neck: [18, 0, 0], Head: [-8, 0, 0], ArmL: [-16, 0, 0], Tail1: [10, 0, 0], Tail2: [6, 0, 0]}, {LegL: [28, 0, 0], KneeL: [-30, 0, 0], AnkleL: [10, 0, 0], LegR: [8, 0, 0], KneeR: [-40, 0, 0], AnkleR: [16, 0, 0]});
const FWD = {A_WIND: -1.2, MORTAR_KICK: -2.4, BURST: -0.6, HISS_WIND: -1.2, ROAR: -0.4, HISS_BLAST: 0.6, JOLT: -0.8};
for (const k in FWD) K[k] = Object.assign({}, K[k], {root: {fwd: FWD[k] * SCALE / 2}});
const NOW = {
  gat: {keys: [[0, READY], [0.35, K.GAT_BRACE, "io"], [1.35, K.GAT_BRACE], [1.8, READY, "io"]], frill: [[0.1, 1.6]], osc: [{j: "Neck", a: 0, amp: 1.5, hz: 70 / (2 * Math.PI), t0: 0.4, t1: 1.4}]},
  mortar: {keys: [[0, READY], [0.45, K.A_WIND, "io"], [0.57, K.MORTAR_KICK, "out5"], [1.05, K.A_WIND, "io"], [1.55, READY, "io"]]},
  hiss: {keys: [[0, READY], [0.45, K.HISS_WIND, "io"], [0.55, K.HISS_BLAST, "out5"], [0.9, K.HISS_BLAST], [1.5, READY, "io"]], frill: [[0.15, 1.4]]},
  spine: {keys: [[0, READY], [0.35, K.CURL, "io"], [0.46, K.BURST, "out5"], [0.82, K.BURST], [1.52, READY, "io"]], frill: [[0.08, 1.22]], osc: [{j: "Neck", a: 0, amp: 1.6, hz: 80 / (2 * Math.PI), t0: 0.05, t1: 0.42}, {j: "Head", a: 0, amp: 1.6, hz: 80 / (2 * Math.PI), t0: 0.05, t1: 0.42}]},
  pump: {keys: [[0, READY], [0.5, K.PRIME, "io"], [0.62, K.JOLT, "out5"], [1.07, K.PROUD, "io"], [2.02, READY, "io"]]},
  jets: {keys: [[0, READY], [0.06, K.DASH_GO, "out5"], [0.32, K.DASH_GO], [0.54, K.DASH_SKID, "out"], [1.2, READY, "io"]]},
  over: {keys: [[0, READY], [0.55, K.HISS_WIND, "io"], [0.75, K.ROAR, "out5"], [1.2, K.ROAR], [1.55, K.SPIT_SET, "io"], [2.0, READY, "io"]], frill: [[0.6, 9]]},
  scope: {keys: [[0, READY], [2, READY]]},
};

// --- v0.1 new keys (A / B / C). Every key goes through plant() (legs counter the RootJoint pitch / roll). ---
const N = {};
// GATLING
N.G_SQUAT = P({RootJoint: [-6, 0, 0], Neck: [-10, 0, 0], Head: [6, 0, 0], Jaw: [-6, 0, 0], ArmL: [-18, 0, 0], LegL: [16, 0, 0], KneeL: [-30, 0, 0], AnkleL: [12, 0, 0], Tail1: [-6, 0, 0], Tail2: [-4, 0, 0]}, null, {fwd: -0.4});
N.G_KICK = {RootJoint: [3, 0, 0], Neck: [5, 0, 0], Head: [-3, 0, 0], Tail1: [3, 0, 0], root: {fwd: -0.5}}; // a per-dart pulse
N.G_OUT = P({RootJoint: [4, 0, 0], Neck: [12, 0, 0], Head: [-8, 0, 0], Jaw: [-4, 0, 0], ArmL: [-6, 0, 0], KneeL: [-8, 0, 0], Tail1: [6, 0, 0], Tail2: [4, 0, 0]});
N.G_SWEEP_SET = P({RootJoint: [-5, -14, 0], Neck: [-8, 8, 0], Head: [4, 4, 0], Jaw: [-6, 0, 0], ArmL: [-14, 0, 0], LegL: [12, 0, 0], KneeL: [-22, 0, 0], AnkleL: [8, 0, 0], Tail1: [-4, 14, 0], Tail2: [-2, 10, 0], Tail3: [0, 6, 0]});
N.G_SWEEP_END = P({RootJoint: [-5, 14, 0], Neck: [-8, -8, 0], Head: [4, -4, 0], Jaw: [-6, 0, 0], ArmL: [-14, 0, 0], LegL: [12, 0, 0], KneeL: [-22, 0, 0], AnkleL: [8, 0, 0], Tail1: [-4, -14, 0], Tail2: [-2, -10, 0], Tail3: [0, -6, 0]});
N.G_RATTLE_WIND = P({RootJoint: [6, 0, 0], Neck: [16, 0, 0], Head: [-12, 0, 0], Jaw: [-10, 0, 0], ArmL: [-16, 0, 0], KneeL: [-10, 0, 0], Tail1: [6, 0, 0]}, null, {fwd: -0.6});
N.G_RATTLE = P({RootJoint: [-10, 0, 0], Neck: [-16, 0, 0], Head: [10, 0, 0], Jaw: [-2, 0, 0], ArmL: [-24, 0, 0], LegL: [14, 0, 0], KneeL: [-34, 0, 0], AnkleL: [14, 0, 0], Tail1: [-10, 0, 0], Tail2: [-6, 0, 0], Tail3: [-4, 0, 0]}, null, {fwd: -0.8});
N.G_SLUMP = P({RootJoint: [-4, 0, 0], Neck: [-18, 0, 0], Head: [-6, 0, 0], Jaw: [-14, 0, 0], ArmL: [4, 0, 0], KneeL: [-18, 0, 0], AnkleL: [6, 0, 0], Tail1: [8, 0, 0], Tail2: [6, 0, 0]});
// MORTAR (the tube sits on the L shoulder)
N.M_DIP = P({RootJoint: [-8, 0, 0], Neck: [-6, 0, 0], Head: [10, 0, 0], Jaw: [-4, 0, 0], ArmL: [-10, 0, 0], KneeL: [-26, 0, 0], AnkleL: [10, 0, 0], LegL: [10, 0, 0], Tail1: [-6, 0, 0]}, null, {fwd: 0.4});
N.M_KICK = P({RootJoint: [12, 0, 0], Neck: [16, 0, 0], Head: [-10, 0, 0], Jaw: [-14, 0, 0], ArmL: [-24, 0, -12], LegL: [8, 0, 0], KneeL: [-30, 0, 0], AnkleL: [12, 0, 0], Tail1: [10, 0, 0], Tail2: [8, 0, 0], Tail3: [4, 0, 0]}, null, {fwd: -1.8, up: -0.3});
N.M_REBOUND = P({RootJoint: [-3, 0, 0], Neck: [-6, 0, 0], Head: [4, 0, 0], KneeL: [-10, 0, 0], Tail1: [-6, 0, 0], Tail2: [-4, 0, 0]}, null, {fwd: -0.6});
N.M_TWIST = P({RootJoint: [-4, 10, -6], Neck: [-4, -10, 0], Head: [8, -4, 0], ArmL: [-10, 0, 0], KneeL: [-18, 0, 0], AnkleL: [8, 0, 0], Tail1: [0, -10, 0], Tail2: [0, -6, 0]}, {KneeR: [-26, 0, 0], AnkleR: [10, 0, 0]}, {side: -0.4});
N.M_HEAVE = P({RootJoint: [8, -14, 9], Neck: [10, 12, 0], Head: [-6, 4, 0], Jaw: [-12, 0, 0], ArmL: [-22, 0, -14], KneeL: [-20, 0, 0], Tail1: [6, 16, 0], Tail2: [4, 10, 0], Tail3: [0, 6, 0]}, {KneeR: [-10, 0, 0]}, {fwd: -1.2, side: 0.6});
N.M_STEP = P({RootJoint: [2, -4, 3], Neck: [2, 4, 0], KneeL: [-14, 0, 0], Tail1: [0, 6, 0]}, {LegR: [24, 0, 0], KneeR: [-46, 0, 0], AnkleR: [20, 0, 0]}, {fwd: -0.6, side: 0.4});
N.M_LIFT = P({RootJoint: [4, 0, -6], Neck: [12, 0, 0], Head: [-8, 0, 0], ArmL: [-14, 0, 0], KneeL: [-6, 0, 0], Tail1: [6, 0, 0]}, {LegL: [32, 0, 0], KneeL: [-62, 0, 0], AnkleL: [26, 0, 0], KneeR: [-16, 0, 0], AnkleR: [6, 0, 0]}, {side: -0.3});
N.M_STAMP = P({RootJoint: [10, 0, 0], Neck: [14, 0, 0], Head: [-8, 0, 0], Jaw: [-16, 0, 0], ArmL: [-22, 0, 0], KneeL: [-28, 0, 0], AnkleL: [12, 0, 0], Tail1: [-12, 0, 0], Tail2: [-10, 0, 0], Tail3: [-6, 0, 0]}, {LegL: [-6, 0, 0], LegR: [-14, 0, 0]}, {fwd: -1.4, up: -0.5});
// HISS
N.H_INHALE = P({RootJoint: [12, 0, 0], Neck: [30, 0, 0], Head: [-20, 0, 0], Jaw: [-12, 0, 0], ArmL: [-18, 0, 0], KneeL: [-10, 0, 0], AnkleL: [4, 0, 0], Tail1: [8, 0, 0], Tail2: [4, 0, 0]}, null, {fwd: -1.2});
N.H_BLAST = P({RootJoint: [-10, 0, 0], Neck: [-22, 0, 0], Head: [12, 0, 0], Jaw: [-52, 0, 0], ArmL: [-26, 0, -10], LegL: [6, 0, 0], KneeL: [-18, 0, 0], AnkleL: [8, 0, 0], Tail1: [-12, 0, 0], Tail2: [-8, 0, 0], Tail3: [-4, 0, 0]}, null, {fwd: 1.6});
N.H_RECOIL = P({RootJoint: [-2, 0, 0], Neck: [-8, 0, 0], Head: [6, 0, 0], Jaw: [-30, 0, 0], ArmL: [-12, 0, 0], KneeL: [-10, 0, 0], Tail1: [-4, 0, 0]}, null, {fwd: 0.6});
N.H_RAISE = P({RootJoint: [6, 0, 0], Neck: [24, 0, 0], Head: [-18, 0, 0], Jaw: [-18, 0, 0], ArmL: [-14, 0, 0], KneeL: [-8, 0, 0], Tail1: [4, 0, 0]}, null, {fwd: -0.6});
N.H_STRIKE = P({RootJoint: [-12, 0, 0], Neck: [-26, 0, 0], Head: [14, 0, 0], Jaw: [-50, 0, 0], ArmL: [-20, 0, 0], LegL: [4, 0, 0], KneeL: [-14, 0, 0], Tail1: [-10, 0, 0], Tail2: [-6, 0, 0]}, null, {fwd: 2.0});
N.H_DROP = P({RootJoint: [-14, 0, 0], Neck: [-16, 0, 0], Head: [18, 0, 0], Jaw: [-18, 0, 0], ArmL: [-28, 0, 0], LegL: [14, 0, 0], KneeL: [-38, 0, 0], AnkleL: [16, 0, 0], Tail1: [-18, 0, 0], Tail2: [-12, 0, 0], Tail3: [-8, 0, 0]}, null, {fwd: -0.4, up: -0.6});
N.H_SHOVE = P({RootJoint: [-16, 0, 0], Neck: [-14, 0, 0], Head: [16, 0, 0], Jaw: [-54, 0, 0], ArmL: [-30, 0, 0], LegL: [-4, 0, 0], KneeL: [-24, 0, 0], AnkleL: [6, 0, 0], Tail1: [-22, 0, 0], Tail2: [-14, 0, 0], Tail3: [-10, 0, 0]}, null, {fwd: 2.4, up: -0.4});
// SPINE
N.S_CURL = P({RootJoint: [-6, 0, 0], Neck: [22, 0, 0], Head: [-22, 0, 0], Jaw: [-6, 0, 0], ArmL: [-30, 0, 0], LegL: [18, 0, 0], KneeL: [-38, 0, 0], AnkleL: [16, 0, 0], Tail1: [12, 0, 0], Tail2: [10, 0, 0], Tail3: [6, 0, 0]}, null, {up: -0.6});
N.S_BURST = P({RootJoint: [14, 0, 0], Neck: [30, 0, 0], Head: [-12, 0, 0], Jaw: [-40, 0, 0], ArmL: [-38, 0, -30], LegL: [-2, 0, 0], KneeL: [-4, 0, 0], AnkleL: [-6, 0, 0], Tail1: [-18, 0, 0], Tail2: [-12, 0, 0], Tail3: [-8, 0, 0]}, null, {up: 0.8, fwd: -0.4});
N.S_SETTLE = P({RootJoint: [2, 0, 0], Neck: [8, 0, 0], Head: [-6, 0, 0], Jaw: [-8, 0, 0], ArmL: [-8, 0, 0], KneeL: [-12, 0, 0], AnkleL: [4, 0, 0], Tail1: [-2, 0, 0]});
N.S_COIL = P({RootJoint: [-4, -30, 0], Neck: [12, 16, 0], Head: [-12, 8, 0], Jaw: [-6, 0, 0], ArmL: [-24, 0, 0], KneeL: [-30, 0, 0], AnkleL: [12, 0, 0], LegL: [10, 0, 0], Tail1: [4, 24, 0], Tail2: [2, 18, 0], Tail3: [0, 12, 0]}, null, {up: -0.4});
N.S_FLING = P({RootJoint: [6, -30, 0], Neck: [10, -10, 0], Head: [-8, -4, 0], Jaw: [-30, 0, 0], ArmL: [-34, 0, -26], KneeL: [-14, 0, 0], Tail1: [-10, -30, 0], Tail2: [-6, -24, 0], Tail3: [-4, -16, 0]}, null, {up: 0.4});
N.S_HUNCH = P({RootJoint: [-6, 0, 0], Neck: [-14, 0, 0], Head: [8, 0, 0], Jaw: [-6, 0, 0], ArmL: [-20, 0, 0], LegL: [12, 0, 0], KneeL: [-28, 0, 0], AnkleL: [12, 0, 0], Tail1: [-4, 0, 0]}, null, {up: -0.4});
N.S_SHAKE = P({RootJoint: [4, 0, 0], Neck: [10, 0, 0], Head: [-4, 0, 0], Jaw: [-26, 0, 0], ArmL: [-26, 0, -20], KneeL: [-14, 0, 0], AnkleL: [6, 0, 0], Tail1: [-8, 0, 0]});
// PUMP
N.U_BRACE = P({RootJoint: [-6, 0, 0], Neck: [-8, 0, 0], Head: [6, 0, 0], Jaw: [-4, 0, 0], ArmL: [-20, 0, 0], LegL: [8, 0, 0], KneeL: [-24, 0, 0], AnkleL: [10, 0, 0], Tail1: [-4, 0, 0]}, null, {up: -0.4});
N.U_JOLT = P({RootJoint: [16, 0, 0], Neck: [36, 0, 0], Head: [-26, 0, 0], Jaw: [-30, 0, 0], ArmL: [-30, 0, -24], KneeL: [-4, 0, 0], AnkleL: [-6, 0, 0], Tail1: [-14, 0, 0], Tail2: [-10, 0, 0], Tail3: [-6, 0, 0]}, null, {up: 0.9, fwd: -0.8});
N.U_PROUD = P({RootJoint: [6, 0, 0], Neck: [14, 0, 0], Head: [-8, 0, 0], Jaw: [-4, 0, 0], ArmL: [-8, 0, -6], KneeL: [-4, 0, 0], Tail1: [-6, 0, 0], Tail2: [-4, 0, 0]});
N.U_HUNCH = P({RootJoint: [-8, 0, 0], Neck: [-12, 0, 0], Head: [10, 0, 0], Jaw: [-6, 0, 0], ArmL: [-30, 0, 10], LegL: [10, 0, 0], KneeL: [-26, 0, 0], AnkleL: [10, 0, 0], Tail1: [4, 0, 0], Tail2: [4, 0, 0]}, null, {up: -0.5});
N.U_FLEX = P({RootJoint: [10, 0, 0], Neck: [18, 0, 0], Head: [-10, 0, 0], Jaw: [-20, 0, 0], ArmL: [-10, 0, -34], KneeL: [-2, 0, 0], Tail1: [-14, 0, 0], Tail2: [-10, 0, 0], Tail3: [-6, 0, 0]}, null, {up: 0.6});
N.U_WOOZY = P({RootJoint: [-2, 0, 0], Neck: [-12, 0, 0], Head: [-4, 0, 0], Jaw: [-12, 0, 0], ArmL: [2, 0, 0], KneeL: [-16, 0, 0], AnkleL: [6, 0, 0], Tail1: [6, 0, 0], Tail2: [6, 0, 0]}, null, {up: -0.3});
N.U_SNAP = P({RootJoint: [8, 0, 0], Neck: [20, 0, 0], Head: [-12, 0, 0], Jaw: [-20, 0, 0], ArmL: [-16, 0, -12], KneeL: [-4, 0, 0], Tail1: [-10, 0, 0], Tail2: [-6, 0, 0]}, null, {up: 0.4});
// JETS
N.J_STREAM = P({RootJoint: [-14, 0, 0], Neck: [-22, 0, 0], Head: [14, 0, 0], Jaw: [-6, 0, 0], ArmL: [36, 0, 0], KneeL: [-10, 0, 0], AnkleL: [-20, 0, 0], Tail1: [-10, 0, 0], Tail2: [-6, 0, 0], Tail3: [-4, 0, 0]}, {LegL: [-40, 0, 0], LegR: [-28, 0, 0]});
N.J_SKID = P({RootJoint: [12, 0, 0], Neck: [20, 0, 0], Head: [-10, 0, 0], Jaw: [-8, 0, 0], ArmL: [-18, 0, 0], KneeL: [-34, 0, 0], AnkleL: [14, 0, 0], Tail1: [14, 0, 0], Tail2: [10, 0, 0], Tail3: [4, 0, 0]}, {LegL: [30, 0, 0], LegR: [22, 0, 0]});
N.J_ABSORB = P({RootJoint: [-4, 0, 0], Neck: [6, 0, 0], Head: [-2, 0, 0], ArmL: [-6, 0, 0], LegL: [8, 0, 0], KneeL: [-26, 0, 0], AnkleL: [10, 0, 0], Tail1: [-8, 0, 0], Tail2: [-6, 0, 0]}, null, {up: -0.4});
N.J_TUCK = P({RootJoint: [-6, 0, 0], Neck: [24, 0, 0], Head: [-22, 0, 0], Jaw: [-10, 0, 0], ArmL: [-30, 0, 0], LegL: [40, 0, 0], KneeL: [-72, 0, 0], AnkleL: [34, 0, 0], Tail1: [-8, 0, 0], Tail2: [-4, 0, 0], Tail3: [-3, 0, 0]});
N.J_SLIDE = P({RootJoint: [-6, 0, 0], Neck: [10, 0, 0], Head: [-6, 0, 0], ArmL: [8, 0, 0], LegL: [28, 0, 0], KneeL: [-48, 0, 0], AnkleL: [20, 0, 0], Tail1: [8, 0, 0], Tail2: [4, 0, 0]}, null, {up: -0.5});
N.J_DRIFT = P({RootJoint: [6, 38, -10], Neck: [14, -16, 0], Head: [-8, -10, 0], Jaw: [-8, 0, 0], ArmL: [-14, 0, 0], KneeL: [-28, 0, 0], AnkleL: [10, 0, 0], Tail1: [6, -28, 0], Tail2: [4, -20, 0], Tail3: [2, -14, 0]}, {LegL: [22, 0, 0], LegR: [14, 0, 0]});
// OVERDRIVE
N.O_CHARGE = P({RootJoint: [-8, 0, 0], Neck: [-12, 0, 0], Head: [10, 0, 0], Jaw: [-8, 0, 0], ArmL: [-26, 0, 0], LegL: [12, 0, 0], KneeL: [-32, 0, 0], AnkleL: [14, 0, 0], Tail1: [6, 0, 0], Tail2: [4, 0, 0]}, null, {up: -0.6});
N.O_ROAR = P({RootJoint: [14, 0, 0], Neck: [26, 0, 0], Head: [-4, 0, 0], Jaw: [-46, 0, 0], ArmL: [-30, 0, -24], KneeL: [-6, 0, 0], Tail1: [-14, 0, 0], Tail2: [-10, 0, 0], Tail3: [-6, 0, 0]}, null, {up: 0.6, fwd: -0.6});
N.O_STANCE = P({RootJoint: [-4, 0, 0], Neck: [-6, 0, 0], Head: [6, 0, 0], Jaw: [-10, 0, 0], ArmL: [-18, 0, -8], LegL: [8, 0, 0], KneeL: [-18, 0, 0], AnkleL: [8, 0, 0], Tail1: [-6, 0, 0], Tail2: [-4, 0, 0]});
N.O_GATHER = P({RootJoint: [-6, 0, 0], Neck: [-14, 0, 0], Head: [-6, 0, 0], Jaw: [-4, 0, 0], ArmL: [-6, 0, 0], KneeL: [-24, 0, 0], AnkleL: [10, 0, 0], Tail1: [8, 0, 0], Tail2: [6, 0, 0]}, null, {up: -0.5});
N.O_SKY = P({RootJoint: [18, 0, 0], Neck: [46, 0, 0], Head: [26, 0, 0], Jaw: [-54, 0, 0], ArmL: [-36, 0, -30], KneeL: [-4, 0, 0], AnkleL: [-8, 0, 0], Tail1: [-6, 0, 0], Tail2: [-4, 0, 0]}, null, {up: 1.2});
N.O_STOMPL = P({RootJoint: [4, 0, -6], Neck: [8, 0, 0], Head: [-4, 0, 0], Jaw: [-10, 0, 0], ArmL: [-16, 0, 0], Tail1: [4, 0, 0]}, {LegL: [30, 0, 0], KneeL: [-58, 0, 0], AnkleL: [24, 0, 0], KneeR: [-14, 0, 0]}, {side: -0.3});
N.O_STOMPR = P({RootJoint: [4, 0, 6], Neck: [8, 0, 0], Head: [-4, 0, 0], Jaw: [-10, 0, 0], ArmL: [-16, 0, 0], Tail1: [4, 0, 0]}, {LegR: [30, 0, 0], KneeR: [-58, 0, 0], AnkleR: [24, 0, 0], KneeL: [-14, 0, 0]}, {side: 0.3});
N.O_PLANT = P({RootJoint: [6, 0, 0], Neck: [10, 0, 0], Head: [-6, 0, 0], Jaw: [-14, 0, 0], ArmL: [-20, 0, 0], KneeL: [-24, 0, 0], AnkleL: [10, 0, 0], Tail1: [-8, 0, 0], Tail2: [-6, 0, 0]}, null, {up: -0.5});
N.O_ROARF = P({RootJoint: [-10, 0, 0], Neck: [-14, 0, 0], Head: [12, 0, 0], Jaw: [-54, 0, 0], ArmL: [-30, 0, -20], LegL: [10, 0, 0], KneeL: [-26, 0, 0], AnkleL: [10, 0, 0], Tail1: [-16, 0, 0], Tail2: [-12, 0, 0], Tail3: [-6, 0, 0]}, null, {fwd: 1.2});
// SCOPE
N.C_CROUCH = P({RootJoint: [-6, 0, 0], Neck: [-12, 0, 0], Head: [14, 0, 0], Jaw: [-2, 0, 0], ArmL: [-22, 0, 0], LegL: [14, 0, 0], KneeL: [-30, 0, 0], AnkleL: [12, 0, 0], Tail1: [-4, 0, 0], Tail2: [-2, 0, 0]}, null, {up: -0.4});
N.C_KICK = P({RootJoint: [0, 0, 0], Neck: [-2, 0, 0], Head: [6, 0, 0], Jaw: [-14, 0, 0], ArmL: [-18, 0, 0], LegL: [12, 0, 0], KneeL: [-32, 0, 0], AnkleL: [12, 0, 0], Tail1: [2, 0, 0]}, null, {fwd: -1.0, up: -0.4});
N.C_TRIPOD = P({RootJoint: [8, 0, 0], Neck: [16, 0, 0], Head: [-16, 0, 0], Jaw: [-2, 0, 0], ArmL: [-14, 0, 0], KneeL: [-12, 0, 0], AnkleL: [4, 0, 0], Tail1: [16, 0, 0], Tail2: [14, 0, 0], Tail3: [10, 0, 0], Tail4: [6, 0, 0]});
N.C_TRIKICK = P({RootJoint: [14, 0, 0], Neck: [22, 0, 0], Head: [-18, 0, 0], Jaw: [-14, 0, 0], ArmL: [-18, 0, 0], KneeL: [-16, 0, 0], AnkleL: [6, 0, 0], Tail1: [20, 0, 0], Tail2: [16, 0, 0], Tail3: [12, 0, 0], Tail4: [8, 0, 0]}, null, {fwd: -0.6});
N.C_STALK = P({RootJoint: [-10, 0, 0], Neck: [-16, 0, 0], Head: [18, 0, 0], Jaw: [-2, 0, 0], ArmL: [-26, 0, 0], LegL: [16, 0, 0], KneeL: [-40, 0, 0], AnkleL: [16, 0, 0], Tail1: [-8, 0, 0], Tail2: [-6, 0, 0], Tail3: [-4, 0, 0]}, null, {up: -0.7});
N.C_WHIP = P({RootJoint: [-6, 0, 0], Neck: [-22, 0, 0], Head: [20, 0, 0], Jaw: [-24, 0, 0], ArmL: [-24, 0, 0], LegL: [12, 0, 0], KneeL: [-34, 0, 0], AnkleL: [14, 0, 0], Tail1: [-14, 0, 0], Tail2: [-10, 0, 0], Tail3: [-8, 0, 0]}, null, {fwd: 0.6, up: -0.6});

const osc = (j, a, amp, hz, t0, t1, ramp, fade, ph) => ({j, a, amp, hz, t0, t1, ramp: ramp || 0, fade: fade || 0, ph: ph || 0});
const gatShots = () => { const r = []; for (let i = 0; i < TM.gat.n; i++) r.push(TM.gat.wind + i * TM.gat.fire / (TM.gat.n - 1)); return r; };

// variants: {name, sub, keys, frill, osc, pulses: {times, pose, dur}, spin: [t0, t1, deg], len, notes, ref, phases}
let VM = {
  gat: {
    now: Object.assign({name: "Now", sub: "in game today", notes: ["Braces once and freezes for 1 s while 6 darts leave: nothing in the body reacts to a single shot.", "The 1.5° neck buzz is too small to read from the player camera."]}, NOW.gat),
    A: {name: "A · Braced turret", sub: "recoil per dart", keys: [[0, READY], [0.36, N.G_SQUAT, "io"], [1.42, N.G_SQUAT], [1.62, N.G_OUT, "out"], [2.1, READY, "io"]], frill: [[0.1, 1.6]],
      pulses: {times: gatShots(), pose: N.G_KICK, dur: 0.12},
      notes: ["Sinks into a wide squat in the wind-up, so the shots come from a planted base.", "Every dart kicks the chest and neck back a little: you feel 6 separate shots.", "Stands up with a neck lift when the barrels spin down."], ref: "Heavy-weapon recoil in shooters (each shot moves the body a bit, the base stays planted)."},
    B: {name: "B · Sweep", sub: "sprays left to right", keys: [[0, READY], [0.38, N.G_SWEEP_SET, "io"], [1.42, N.G_SWEEP_END, "io"], [1.7, N.G_OUT, "out"], [2.2, READY, "io"]], frill: [[0.1, 1.6]],
      pulses: {times: gatShots(), pose: {Neck: [3, 0, 0], Head: [-2, 0, 0], root: {fwd: -0.3}}, dur: 0.1},
      notes: ["The whole body swings across the cone while it fires, the tail swinging the other way.", "Reads as a spray, which is what the Venom Gatling is (a 25° cone).", "Cost: the head isn't aimed straight while firing (the darts still go where the game aims them)."], ref: "Minigun sweeps (Heavy in Team Fortress 2 turning while spun up)."},
    C: {name: "C · Rattle", sub: "heavy shake", keys: [[0, READY], [0.22, N.G_RATTLE_WIND, "io"], [0.42, N.G_RATTLE, "out5"], [1.42, N.G_RATTLE], [1.7, N.G_SLUMP, "out"], [2.3, READY, "io"]], frill: [[0.1, 1.6]],
      osc: [osc("RootJoint", 2, 2.2, 15, 0.42, 1.42, 0.08, 0.1), osc("Neck", 0, 3, 15, 0.42, 1.42, 0.08, 0.1, 1.3), osc("Tail2", 1, 4, 7.5, 0.42, 1.42, 0.08, 0.2)],
      notes: ["Rears back as the barrels spin up, then hunches low and the whole body shakes while it fires.", "A tired slump when it stops: the gun was heavy.", "The loudest of the three; can look busy if you fire it a lot."], ref: "Machine-gun mechs (Titanfall's Legion: the body shakes with the gun)."},
  },
  mortar: {
    now: Object.assign({name: "Now", sub: "in game today", notes: ["The kick lands at 0.57 s, but the canister actually leaves at 0.275 s (the mortar was made twice as fast): the body reacts a quarter second after the shot.", "Rears back then forward like the old glob spit: nothing says a heavy tube fired."]}, NOW.mortar),
    A: {name: "A · Kneel & fire", sub: "drop, then big recoil", keys: [[0, READY], [0.22, N.M_DIP, "io"], [0.275, N.M_DIP], [0.33, N.M_KICK, "out5"], [0.62, N.M_REBOUND, "io"], [1.2, READY, "io"]],
      osc: [osc("Tail3", 0, 6, 6, 0.3, 0.9, 0, 0.6)],
      notes: ["Dips the front and plants the knees in the wind-up.", "At the real fire time (0.275 s) the recoil throws the body back and down 1.8 studs; the knees and tail soak it up.", "Bounces back once, then settles."], ref: "Artillery kneel-and-fire (Horizon's Shellsnapper / tank recoil)."},
    B: {name: "B · Shoulder heave", sub: "twist and stagger step", keys: [[0, READY], [0.24, N.M_TWIST, "io"], [0.275, N.M_TWIST], [0.34, N.M_HEAVE, "out5"], [0.6, N.M_STEP, "io"], [0.85, N.M_STEP], [1.35, READY, "io"]],
      notes: ["Loads the left shoulder (where the tube sits) by twisting away.", "The fire shoves that shoulder back: the body twists the other way and leans.", "A catch step with the right leg, like the shot pushed it off balance."], ref: "Shoulder-mounted cannons (Horizon's Thunderjaw disc launchers, bazooka kick)."},
    C: {name: "C · Stomp launch", sub: "stamp fires it", keys: [[0, READY], [0.2, N.M_LIFT, "io"], [0.275, N.M_STAMP, "in2"], [0.55, N.M_STAMP, "out"], [1.15, READY, "io"]],
      osc: [osc("Tail2", 0, 10, 5, 0.3, 1.0, 0, 0.7), osc("Tail3", 0, 12, 5, 0.32, 1.0, 0, 0.7, 0.8)],
      notes: ["Lifts the left foot in the wind-up and stamps exactly when the canister leaves.", "The stamp and the shot land together: a big, readable beat.", "The tail whips up and down after the shot."], ref: "Stomp-triggered attacks (Monster Hunter's Tigrex stomp)."},
  },
  hiss: {
    now: Object.assign({name: "Now", sub: "in game today", notes: ["The blast pose lands at 0.55 s, a beat after the real blast (0.5 s).", "One forward move, then a long hold with the mouth open: it stops dead."]}, NOW.hiss),
    A: {name: "A · Inhale & blast", sub: "breathes in, blasts out", keys: [[0, READY], [0.44, N.H_INHALE, "io"], [0.5, N.H_BLAST, "out5"], [0.7, N.H_BLAST], [0.86, N.H_RECOIL, "io"], [1.4, READY, "io"]], frill: [[0.08, 1.3]], sac: [[0.05, 0.55]],
      osc: [osc("Neck", 1, 7, 13, 0.52, 0.9, 0, 0.38), osc("Head", 1, 5, 13, 0.52, 0.9, 0, 0.38, 0.6)],
      notes: ["Rears up and fills the throat sac (a clear tell before the knockback).", "Throws the whole body forward at the blast, mouth wide, then the head shakes with it.", "A small push back from its own blast before settling."], ref: "Roar attacks (Monster Hunter roars: wind-up breath, full-body shout)."},
    B: {name: "B · Cobra sway", sub: "sways, then strikes", keys: [[0, READY], [0.25, N.H_RAISE, "io"], [0.46, N.H_RAISE], [0.5, N.H_STRIKE, "out5"], [0.75, N.H_STRIKE], [1.35, READY, "io"]], frill: [[0.04, 1.3]],
      osc: [osc("RootJoint", 1, 9, 2.4, 0.04, 0.48, 0.25, 0.04), osc("Neck", 1, -7, 2.4, 0.04, 0.48, 0.25, 0.04), osc("Tail2", 1, 10, 2.4, 0.04, 0.5, 0.25, 0.1, 2.5)],
      notes: ["Hood up early and swaying side to side like a cobra: the hiss is coming.", "Snaps forward on the blast and holds the strike for a moment.", "The sway makes it the easiest of the three to see coming."], ref: "Cobra threat display (hood spread + sway before the strike)."},
    C: {name: "C · Ground hiss", sub: "low and shoving", keys: [[0, READY], [0.42, N.H_DROP, "io"], [0.5, N.H_SHOVE, "out5"], [0.78, N.H_SHOVE], [1.35, READY, "io"]], frill: [[0.08, 1.25]],
      osc: [osc("Tail3", 0, 10, 6, 0.5, 1.0, 0, 0.5), osc("Jaw", 0, 6, 16, 0.5, 0.85, 0, 0.35)],
      notes: ["Drops low with the tail high, like a dog about to bark.", "Shoves 2.4 studs forward on the blast with the jaw rattling: the blast looks like it comes from the whole body.", "Lowest profile of the three."], ref: "Ground shouts (Skyrim Unrelenting Force, low stance)."},
  },
  spine: {
    now: Object.assign({name: "Now", sub: "in game today", notes: ["Curls, then pops into one held pose for 0.4 s: no follow-through.", "The burst pose lands at 0.46 s, after the spines already left (0.42 s)."]}, NOW.spine),
    A: {name: "A · Curl & explode", sub: "tight curl, hard burst", keys: [[0, READY], [0.4, N.S_CURL, "io"], [0.42, N.S_CURL], [0.47, N.S_BURST, "out5"], [0.72, N.S_SETTLE, "io"], [1.4, READY, "io"]], frill: [[0.06, 1.2]],
      osc: [osc("RootJoint", 0, 2, 20, 0.05, 0.42, 0.37, 0), osc("RootJoint", 2, 4, 12, 0.47, 0.95, 0, 0.48), osc("Neck", 2, 6, 12, 0.47, 0.95, 0, 0.48, 0.5)],
      notes: ["Curls tighter than now and trembles harder as the barbs slide out.", "Bursts open at the real burst time with a small hop up.", "Shivers it off, then settles (no frozen hold)."], ref: "Spike-burst enemies (Horizon's Spikesnout / porcupine quill bursts)."},
    B: {name: "B · Spin", sub: "a full turn throws them", keys: [[0, READY], [0.38, N.S_COIL, "io"], [0.42, N.S_COIL], [0.62, N.S_FLING, "out"], [1.25, READY, "io"]], frill: [[0.06, 1.2]], spin: [0.42, 0.74, 360],
      notes: ["Winds up by turning 30° and coiling the tail.", "Spins a full turn as the spines fly: they go all round, and so does the dino.", "Cost: your view of the dino spins for 0.3 s (the camera and aim do not)."], ref: "Spin attacks (Crash Bandicoot spin, Monster Hunter tail spins)."},
    C: {name: "C · Shake off", sub: "wet-dog shake", keys: [[0, READY], [0.34, N.S_HUNCH, "io"], [0.42, N.S_SHAKE, "out"], [0.95, N.S_SHAKE], [1.4, READY, "io"]], frill: [[0.06, 1.2]],
      osc: [osc("Neck", 2, 18, 8, 0.36, 1.0, 0.06, 0.5), osc("Head", 2, 12, 8, 0.36, 1.0, 0.06, 0.5, 0.6), osc("RootJoint", 2, 8, 8, 0.36, 1.0, 0.06, 0.5, 1.2), osc("Tail1", 1, 12, 8, 0.36, 1.0, 0.06, 0.5, 1.8), osc("Tail3", 1, 16, 8, 0.36, 1.0, 0.06, 0.5, 2.6)],
      notes: ["Hunches, then shakes from the head down to the tail like a wet dog.", "The spines leave at the peak of the shake.", "Playful: the most character, the least \"weapon\"."], ref: "The wet-dog shake (animals shaking off water)."},
  },
  pump: {
    now: Object.assign({name: "Now", sub: "in game today", notes: ["A small prime, then a jolt and a slow 1 s settle: reads more as a stretch than an injection.", "Nothing shows the build-up before the plunger slams."]}, NOW.pump),
    A: {name: "A · Inject", sub: "shudder, then spasm", keys: [[0, READY], [0.55, N.U_BRACE, "io"], [0.62, N.U_BRACE], [0.67, N.U_JOLT, "out5"], [0.95, N.U_PROUD, "io"], [1.6, N.U_PROUD], [2.1, READY, "io"]],
      osc: [osc("RootJoint", 2, 3, 16, 0.05, 0.62, 0.57, 0), osc("Neck", 0, 3, 16, 0.05, 0.62, 0.57, 0, 1), osc("RootJoint", 2, 4, 11, 0.67, 1.1, 0, 0.43), osc("Tail2", 0, 8, 6, 0.67, 1.3, 0, 0.6)],
      notes: ["Shudders harder and harder while the plunger primes.", "The slam throws the body up and back with a full spasm, then a chest-out stance.", "Reads as \"I just cleared the poison\"."], ref: "Stim / adrenaline shots (Apex stim, Doom's berserk jolt)."},
    B: {name: "B · Flex", sub: "hunch, then stand tall", keys: [[0, READY], [0.55, N.U_HUNCH, "io"], [0.62, N.U_HUNCH], [0.72, N.U_FLEX, "out5"], [1.45, N.U_FLEX], [2.1, READY, "io"]], sac: [[0.72, 1.4]],
      osc: [osc("RootJoint", 0, 1.5, 1.6, 0.8, 1.45, 0.2, 0.3)],
      notes: ["Hunches small as it primes, then stands tall with the arms spread and the throat puffed.", "Holds the flex while the column glows (the immune window on the star tier).", "Slower and prouder than A."], ref: "Power-up flex poses (fighting-game buffs)."},
    C: {name: "C · Stagger & recover", sub: "woozy, then snaps out", keys: [[0, READY], [0.4, N.U_WOOZY, "io"], [0.62, N.U_WOOZY], [0.68, N.U_SNAP, "out5"], [1.2, N.U_PROUD, "io"], [1.9, READY, "io"]],
      osc: [osc("RootJoint", 2, 7, 2.6, 0.02, 0.62, 0.3, 0.05), osc("Neck", 1, 10, 1.8, 0.02, 0.62, 0.3, 0.05, 1), osc("Neck", 1, 12, 10, 0.68, 1.1, 0, 0.42), osc("Head", 1, 10, 10, 0.68, 1.1, 0, 0.42, 0.5)],
      notes: ["Sways like the venom is getting to it while it primes.", "Snaps straight at the jolt and shakes its head clear.", "Tells the story of the cleanse best; less heroic."], ref: "Shaking off a status effect (cartoon head shake after a hit)."},
  },
  jets: {
    now: Object.assign({name: "Now", sub: "in game today", notes: ["One stiff lean for the whole dash, then a skid pose that's held: the legs never move.", "No weight on landing."]}, NOW.jets),
    A: {name: "A · Streamline", sub: "flat out, then skid", keys: [[0, READY], [0.05, N.J_STREAM, "out5"], [0.25, N.J_STREAM], [0.34, N.J_SKID, "out"], [0.62, N.J_ABSORB, "io"], [1.1, READY, "io"]],
      osc: [osc("Tail3", 1, 10, 9, 0.0, 0.25, 0, 0), osc("Tail5", 1, 14, 9, 0.0, 0.3, 0, 0, 1)],
      notes: ["Goes flat like a missile with the legs trailing and the tail whipping in the thrust.", "Throws the legs forward to skid at the end, then the knees soak up the stop.", "Same speed and distance as now."], ref: "Boost dashes (Titanfall 2 / Apex Octane pad: flat body, skid stop)."},
    B: {name: "B · Rocket tuck", sub: "tucked hop", keys: [[0, READY], [0.05, N.J_TUCK, "out5"], [0.22, N.J_TUCK], [0.3, N.J_SLIDE, "out"], [0.7, N.J_SLIDE], [1.15, READY, "io"]], hop: [0.0, 0.27, 2.4],
      notes: ["Tucks the legs up and skims a short hop over the ground.", "Lands in a low slide.", "Looks lighter and faster; the hop is only how it looks (the game's dash stays on the ground)."], ref: "Rocket hops (Sonic boost / Ratchet's jet hop)."},
    C: {name: "C · Drift", sub: "skids round sideways", keys: [[0, READY], [0.05, N.J_STREAM, "out5"], [0.2, N.J_STREAM], [0.36, N.J_DRIFT, "out"], [0.7, N.J_DRIFT], [1.3, READY, "io"]],
      osc: [osc("Tail4", 1, 10, 6, 0.36, 1.0, 0, 0.6)],
      notes: ["Same flat dash as A, then the body kicks out 38° and leans into a sideways drift.", "The tail swings wide and settles.", "The most style; the body ends turned for a moment (the camera and facing do not)."], ref: "Drift stops (Mario Kart drift, skateboard power slide)."},
  },
  over: {
    now: Object.assign({name: "Now", sub: "in game today", notes: ["Borrows the old glob wind-up for the charge: it looks like a spit, not a power-up.", "One roar pose held, then back to normal."]}, NOW.over),
    A: {name: "A · Power up", sub: "charges, then roars", keys: [[0, READY], [0.62, N.O_CHARGE, "io"], [0.7, N.O_CHARGE], [0.78, N.O_ROAR, "out5"], [1.25, N.O_ROAR], [1.55, N.O_STANCE, "io"], [2.2, READY, "io"]], frill: [[0.6, 9]], sac: [[0.1, 0.7]],
      osc: [osc("RootJoint", 2, 3, 18, 0.05, 0.7, 0.65, 0), osc("Neck", 0, 3, 18, 0.05, 0.7, 0.65, 0, 1), osc("Jaw", 0, 6, 12, 0.78, 1.25, 0, 0.2), osc("Neck", 1, 5, 9, 0.78, 1.25, 0, 0.3)],
      notes: ["Crouches and trembles harder while the reactor charges (fins flaring).", "Rears up into a roar the moment Overdrive starts, the roar shaking the jaw and neck.", "Drops into a low, wider stance after."], ref: "Super-mode transformations (Dragon Ball power-up crouch and scream)."},
    B: {name: "B · Sky roar", sub: "head to the sky", keys: [[0, READY], [0.62, N.O_GATHER, "io"], [0.7, N.O_GATHER], [0.8, N.O_SKY, "out5"], [1.5, N.O_SKY], [2.2, READY, "io"]], frill: [[0.6, 9]], hop: [0.7, 1.0, 1.2],
      osc: [osc("Jaw", 0, 5, 12, 0.8, 1.5, 0, 0.3)],
      notes: ["Gathers low, then throws the head straight up with a small hop.", "Holds the roar to the sky for 0.7 s.", "The clearest silhouette from far away."], ref: "Howl / sky roar (Godzilla roar, wolves howling)."},
    C: {name: "C · Stomp & roar", sub: "left, right, roar", keys: [[0, READY], [0.18, N.O_STOMPL, "io"], [0.3, N.O_PLANT, "in2"], [0.46, N.O_STOMPR, "io"], [0.58, N.O_PLANT, "in2"], [0.78, N.O_ROARF, "out5"], [1.35, N.O_ROARF], [2.0, READY, "io"]], frill: [[0.6, 9]],
      osc: [osc("Jaw", 0, 6, 12, 0.78, 1.35, 0, 0.2), osc("Tail3", 0, 10, 6, 0.3, 1.2, 0, 0.6)],
      notes: ["Two heavy stamps, left then right, while the reactor charges.", "Roars forward at the target when Overdrive starts.", "Most aggressive; the stamps can be mistaken for a ground attack."], ref: "War stomps (gorilla chest-beat rhythm, Monster Hunter Rajang)."},
  },
  scope: {
    now: Object.assign({name: "Now", sub: "in game today", notes: ["No body animation at all: only the scope arm swings down.", "Other players can't tell you're aiming until the red glint."]}, NOW.scope),
    A: {name: "A · Hunter's crouch", sub: "low and still", keys: [[0, READY], [0.3, N.C_CROUCH, "io"], [1.6, N.C_CROUCH], [1.65, N.C_KICK, "out5"], [1.95, N.C_CROUCH, "io"], [2.5, READY, "io"]],
      osc: [osc("RootJoint", 0, 1.2, 0.8, 0.3, 1.6, 0.3, 0), osc("Neck", 0, -1.4, 0.8, 0.3, 1.6, 0.3, 0)],
      notes: ["Sinks low with the neck out level, breathing slowly while it aims.", "The shot snaps the head up and pushes the body back 1 stud.", "Easy to spot from far away (low and still = sniper)."], ref: "Sniper prone / crouch aim (a predator's stalk before the pounce)."},
    B: {name: "B · Tripod", sub: "tail braced", keys: [[0, READY], [0.35, N.C_TRIPOD, "io"], [1.6, N.C_TRIPOD], [1.66, N.C_TRIKICK, "out5"], [2.0, N.C_TRIPOD, "io"], [2.55, READY, "io"]],
      notes: ["Plants the tail on the ground and sits up tall: a tripod for the scope.", "The shot pushes it back onto the tail.", "Upright and visible; a big target while aiming."], ref: "Tripod snipers (kangaroo tail stand, mounted rifles)."},
    C: {name: "C · Stalk", sub: "low, tail flicking", keys: [[0, READY], [0.3, N.C_STALK, "io"], [1.6, N.C_STALK], [1.64, N.C_WHIP, "out5"], [1.95, N.C_STALK, "io"], [2.5, READY, "io"]],
      osc: [osc("RootJoint", 1, 3, 0.7, 0.3, 1.6, 0.3, 0), osc("Head", 1, -3, 0.7, 0.3, 1.6, 0.3, 0), osc("Tail4", 1, 12, 2, 0.3, 1.6, 0.3, 0), osc("Tail5", 1, 16, 2, 0.3, 1.6, 0.3, 0, 0.8)],
      notes: ["Lowest crouch, a slow body sway while the head stays locked on.", "The tail tip flicks like a cat about to pounce.", "The shot is a whip of the neck; the most \"alive\" while you wait."], ref: "Cats stalking (tail flick, head locked)."},
  },
};
let MOVES = [
  {id: "gat", key: "dgatling", name: "Venom Gatling", area: "attack", len: 2.8, part: "Twin Venom Repeaters (under the hood)", partWhy: "Wind-up 0.4 s (barrels spin up), 6 darts over 1 s (tier II), spin-down 0.8 s."},
  {id: "mortar", key: "dmortar", name: "Toxin Mortar", area: "attack", len: 2.0, part: "Shoulder Mortar (left shoulder)", partWhy: "Wind-up 0.275 s, then the canister flies ~0.4 s and bursts into the toxin cloud."},
  {id: "hiss", key: "dhiss", name: "Sonic Hiss", area: "attack", len: 2.0, part: "Speaker Hood (on the hood plates)", partWhy: "Wind-up 0.5 s (speakers flicker), then the blast knocks back and silences in the cone."},
  {id: "spine", key: "dspine", name: "Spine Burst", area: "defense", len: 2.0, part: "Barb Crown (on the hood rim)", partWhy: "Wind-up 0.42 s (barbs slide out), then the spines fly out all round; the barbs reload for 1.2 s."},
  {id: "pump", key: "dpump", name: "Antivenom Pump", area: "defense", len: 2.5, part: "Back Pump (on the back)", partWhy: "Wind-up 0.62 s (the plunger primes), then the jolt clears tags and heals."},
  {id: "jets", key: "djets", name: "Spring Jets", area: "speed", len: 1.8, part: "Tail Booster (at the tail base)", partWhy: "Instant dash, 0.25 s at 150 studs/s (~37 studs) drawn here."},
  {id: "over", key: "dover", name: "Venom Overdrive", area: "sig", len: 2.6, part: "Venom Reactor (on the back)", partWhy: "Wind-up 0.7 s (fins flare), then Overdrive runs 4 s (only the start is shown)."},
  {id: "scope", key: "dscope", name: "Sniper Scope", area: "attack", len: 2.6, part: "Head Scope (on the head)", partWhy: "Hold to aim (the arm swings down in 0.2 s, the charge fills in 1 s), let go to shoot: the shot is at 1.6 s here."},
];
const AREA = {attack: ["Attack", "#ff6b5b"], defense: ["Defense", "#4da3ff"], speed: ["Speed", "#7dff9a"], sig: ["Signature", "#c79bff"]};
for (const m of MOVES) for (const k in VM[m.id]) { const v = VM[m.id][k]; v.len = m.len; v.ref = v.ref || "What DiloPose 1.5 plays today."; }

// phases (chips): built from each move's server timings
let PH = {
  gat: [[0, 0.4, "Wind-up: barrels spin up"], [0.4, 1.4, "Fires 6 darts"], [1.4, 2.2, "Spin-down, recover"], [2.2, 2.8, "Back to ready"]],
  mortar: [[0, 0.275, "Wind-up: tube tips up"], [0.275, 0.68, "Fire: canister flies"], [0.68, 1.3, "Lands: toxin cloud"], [1.3, 2.0, "Recover"]],
  hiss: [[0, 0.5, "Wind-up: speakers charge"], [0.5, 0.9, "Blast"], [0.9, 2.0, "Recover"]],
  spine: [[0, 0.42, "Wind-up: barbs slide out"], [0.42, 0.9, "Burst: spines fly"], [0.9, 2.0, "Recover (barbs reload)"]],
  pump: [[0, 0.62, "Wind-up: plunger primes"], [0.62, 1.1, "Jolt: clears and heals"], [1.1, 2.5, "Recover"]],
  jets: [[0, 0.25, "Dash (instant)"], [0.25, 0.7, "Stop"], [0.7, 1.8, "Recover"]],
  over: [[0, 0.7, "Wind-up: reactor charges"], [0.7, 1.4, "Overdrive starts"], [1.4, 2.6, "Overdrive running"]],
  scope: [[0, 0.3, "Hold: scope arm swings down"], [0.3, 1.6, "Aiming (charge fills by 1.3 s)"], [1.6, 2.0, "Let go: shot"], [2.0, 2.6, "Recover"]],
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

// rig motion + glows + FX per part at time t (mirrors DiloKitV2FX 1.0; spin angles integrate from 0, so they are recomputed here)
function partFX(id, kit, t) {
  for (const R of Object.values(kit.rigs)) R.delta.identity();
  for (const p of kit.pieces) { p.hide = false; p.mat.color.copy(p.base); }
  if (id === "gat") {
    const Wd = TM.gat.wind, T = TM.gat.fire;
    // angle = integral of the rate (spin-up ease, hold, spin-down ease); integrated numerically
    let ang = 0; const st = 1 / 240; for (let x = 0; x < t; x += st) { let r = 0; if (x < Wd) r = 1440 * ease(x / Wd); else if (x < Wd + T) r = 1440; else if (x < Wd + T + 0.8) r = 1440 * (1 - ease((x - Wd - T) / 0.8)); ang += r * st; }
    kit.rigs.DG_SpinL.delta.makeRotationZ(rad(-ang)); kit.rigs.DG_SpinR.delta.makeRotationZ(rad(ang));
    let heat = t < Wd ? 0.6 * ease(t / Wd) : t < Wd + T ? 0.6 : t < Wd + T + 0.8 ? 0.6 * (1 - ease((t - Wd - T) / 0.8)) : 0;
    const shots = gatShots();
    shots.forEach((s, i) => { if (t >= s && t < s + 0.08) heat = 1; });
    glow(kit, ["DG_Collar", "DG_Lamp", "DG_DrumGlow"], HOT.green, heat);
    return () => { shots.forEach((s, i) => { const u = t - s; if (u < 0) return; const side = i % 2 === 0 ? "DG_BoreL" : "DG_BoreR"; const c = centre(kit, side); if (!c) return;
      if (u < 0.12) spr(COL.green, 3.2 * (1 - u / 0.12) + 1, 0.9, c);
      const dir = new THREE.Vector3(0, 10.5, -44).sub(c).normalize(); const d = u * 90; if (d < 44) { const m = fxMesh("dart", G_DART, COL.green, 1); m.position.copy(c).addScaledVector(dir, d); } }); };
  }
  if (id === "mortar") {
    const fire = TM.mortar.fire; let tilt = 0, kick = 0, heat = 0;
    if (t < fire) { tilt = ease(t / fire); heat = 0.7 * tilt; } else if (t < fire + 0.35) { tilt = 1; heat = 1 - (t - fire) / 0.35 * 0.3; } else if (t < fire + 0.65) { tilt = 1 - ease((t - fire - 0.35) / 0.3); heat = 0.7 * tilt; }
    const f = t - fire; if (f >= 0 && f < 0.3) kick = f < 0.04 ? f / 0.04 : 1 - ease((f - 0.04) / 0.26);
    kit.rigs.DM_Tube.delta.makeRotationX(rad(10 * tilt)).multiply(new THREE.Matrix4().makeTranslation(0, 0, 0.55 * KK * kick));
    glow(kit, ["DM_Band0", "DM_CanBand0", "DM_CanCap0"], HOT.yellow, heat);
    const gone = t >= fire && t < fire + 2.4; for (const p of kit.pieces) if (/^DM_Can(Band|Body|Cap)1/.test(p.name)) p.hide = gone;
    return () => { const bore = centre(kit, "DM_Bore"); if (!bore) return; if (f >= 0 && f < 0.25) spr(COL.yellow, 9 * (1 - f / 0.25) + 2, 0.9, bore);
      const land = new THREE.Vector3(0, 0, -44), u = f / TM.mortar.flight; if (u >= 0 && u < 1) { const p = bore.clone().lerp(land, u); p.y += Math.sin(Math.PI * u) * 16 * 1; const m = fxMesh("can", G_CAN, 0xffd21a, 1); m.position.copy(p); m.rotation.x = -Math.PI / 2 + u * 2; }
      if (u >= 1) { const w = Math.min(1, (u - 1) * TM.mortar.flight / 0.25); const c = fxMesh("cloud", G_BALL, 0x7fd84a, 0.4 * (1 - Math.max(0, (f - TM.mortar.flight - 0.8) / 0.6))); c.position.copy(land).setY(2); const r = 15 * w; c.scale.set(r, 3 + 2 * w, r); if (u * TM.mortar.flight - TM.mortar.flight < 0.15) spr(COL.yellow, 14, 0.9, land.clone().setY(3)); } };
  }
  if (id === "hiss") {
    const b = TM.hiss.blast; let heat = 0;
    if (t < b) heat = ease(t / b) * (0.65 + 0.35 * Math.sin(t * 52)); else if (t < b + 0.6) heat = t < b + 0.1 ? 1 : 1 - ease((t - b - 0.1) / 0.5);
    glow(kit, ["DH_Glow", "DH_Vent0", "DH_Vent2"], HOT.pink, heat);
    return () => { const u = t - b; if (u < 0 || u > 0.45) return; ["DH_CapL3", "DH_CapR3"].forEach(n => { const c = centre(kit, n); if (c && u < 0.25) spr(COL.pink, 7 * (1 - u / 0.25) + 1, 0.9, c); });
      const m = mouthNow(); for (let i = 0; i < 3; i++) { const uu = (u - i * 0.06) / 0.35; if (uu < 0 || uu > 1) continue; const r = fxMesh("ring", G_RING, COL.pink, 0.7 * (1 - uu)); r.position.copy(m).addScaledVector(fwdDir(), 2 + uu * 26); r.lookAt(r.position.clone().add(fwdDir())); const s = 3 + uu * 14; r.scale.set(s, s, s); } };
  }
  if (id === "spine") {
    const b = TM.spine.burst; let ext = 0, heat = 0;
    if (t < b) { ext = ease(t / b); heat = ext; } else if (t >= b + 1.2 && t < b + 1.7) heat = 1 - ease((t - b - 1.2) / 0.5);
    for (const name in kit.rigs) if (name.startsWith("DS_Barb")) kit.rigs[name].delta.makeTranslation(0, 0, -0.25 * KK * ext);
    glow(kit, ["DS_Tip", "DS_MagWin"], HOT.cyan, heat);
    const hidden = t >= b && t < b + 1.2; for (const p of kit.pieces) if (p.rig && p.rig.startsWith("DS_Barb")) p.hide = hidden;
    return () => { const u = t - b; if (u < 0 || u > 0.5) return; const c0 = new THREE.Vector3().setFromMatrixPosition(dino.TS).add(new THREE.Vector3(0, 6, 0)); const n = 8;
      for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2 + 0.2, dir = new THREE.Vector3(Math.sin(a), 0.05, Math.cos(a)); const m = fxMesh("spine", G_SPINE, COL.cyan, 1); m.position.copy(c0).addScaledVector(dir, 3 + u * 44); m.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), dir); }
      if (u < 0.2) spr(COL.cyan, 10 * (1 - u / 0.2) + 2, 0.8, c0); };
  }
  if (id === "pump") {
    const j = TM.pump.jolt; let up = 0, heat = 0;
    if (t < j) { const p = Math.min(1, t / (j - 0.06)); up = 0.55 * easeOut(p); if (t > j - 0.06) up = 0.55 * (1 - (t - (j - 0.06)) / 0.06); heat = 0.75 * ease(p); }
    else if (t < j + 0.3) { up = -0.12 * (1 - ease((t - j) / 0.3)); heat = 1 - 0.4 * ease((t - j) / 0.3); }
    kit.rigs.DP_Plunger.delta.makeTranslation(0, up * KK, 0);
    glow(kit, ["DP_Fluid", "DP_HandleGlow", "DP_GaugeNeedle"], HOT.blue, heat);
    return () => { const u = t - j; if (u < 0 || u > 0.6) return; const c = centre(kit, "DP_Fluid"); if (c && u < 0.3) spr(COL.blue, 10 * (1 - u / 0.3) + 2, 0.9, c);
      const base = new THREE.Vector3().setFromMatrixPosition(dino.TS).setY(0.3); const r = fxMesh("ring", G_RING, COL.blue, 0.6 * (1 - u / 0.6)); r.position.copy(base); r.rotation.x = -Math.PI / 2; const s = 4 + u * 22; r.scale.set(s, s, s); };
  }
  if (id === "jets") {
    const D = TM.jets.dash; let heat = t < D ? 1 : t < D + 0.5 ? 1 - ease((t - D) / 0.5) : 0;
    glow(kit, ["DJ_Glow", "DJ_Spring0", "DJ_Spring2"], HOT.orange, heat);
    return () => { if (t > D + 0.15) return; const c = centre(kit, "DJ_Glow"); if (!c) return; const back = fwdDir().multiplyScalar(-1); for (let i = 0; i < 5; i++) { const p = c.clone().addScaledVector(back, 1 + i * 1.6); spr(i < 2 ? 0xfff0c0 : COL.orange, (3.4 - i * 0.5) * (t < D ? 1 : 1 - (t - D) / 0.15), 0.85, p); } };
  }
  if (id === "over") {
    const s = TM.over.start, un = 9; const active = true;
    for (let i = 0; i < 3; i++) { let a = 0; if (t < s) a = ease((t - s * 0.15 * i) / (s * 0.7)); else a = 1; const flutter = t >= s ? 4 * Math.sin(t * 14 + i) : 0; kit.rigs["DO_Fin" + i].delta.makeRotationX(rad(-28 * a + flutter)); }
    const heat = t < s ? 0.7 * ease(t / s) : t < s + 0.15 ? 1 : 0.6 + 0.3 * Math.sin(t * 7);
    glow(kit, ["DO_Core", "DO_FinEdge", "DO_Line"], HOT.violet, heat);
    return () => { const c = centre(kit, "DO_Core"); if (c && t >= s && t < s + 0.3) spr(COL.violet, 12 * (1 - (t - s) / 0.3) + 2, 0.9, c);
      if (t >= s) { const base = new THREE.Vector3().setFromMatrixPosition(dino.TS); const a = fxMesh("aura", G_BALL, COL.violet, 0.12 + 0.05 * Math.sin(t * 7)); a.position.copy(base).setY(7); a.scale.set(13, 9, 16); } };
  }
  if (id === "scope") {
    const shot = TM.scope.shot, sw = Math.min(1, t / 0.2), back = t > shot ? Math.max(0, 1 - (t - shot - 0.25) / 0.2) : 1;
    kit.rigs.DC_Arm.delta.makeRotationZ(rad(-50 * ease(Math.min(sw, back))));
    let heat = t < shot ? 0.3 + 0.7 * ease(t / 1.3) : 0; if (t >= shot && t < shot + 0.2) heat = 1;
    glow(kit, ["DC_Lens", "DC_Dot"], HOT.red, 0.55 * heat * (t < shot ? 0.85 + 0.15 * Math.sin(t * 30) : 1));
    return () => { const c = centre(kit, "DC_Lens"); if (!c) return; if (t < shot) { const m = fxMesh("laser", G_LASER, COL.red, 0.5); const tgt = new THREE.Vector3(0, 10.5, -44); m.position.copy(c).lerp(tgt, 0.5); m.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), tgt.clone().sub(c).normalize()); m.scale.set(1, c.distanceTo(tgt), 1); }
      const u = t - shot; if (u >= 0 && u < 0.15) spr(COL.red, 4 * (1 - u / 0.15) + 1, 0.9, c);
      if (u >= 0 && u < 0.3) { const tgt = new THREE.Vector3(0, 10.5, -44), m = mouthNow(); const d = fxMesh("dart", G_DART, COL.green, 1); d.position.copy(m).lerp(tgt, Math.min(1, u / 0.25)); d.scale.set(1.6, 1.6, 1.6); } };
  }
  return () => {};
}

// ---------- frame: simulate, pose, kit, FX ----------
let cur = 0, variant = "A", playing = true, speed = 1, view = "side", tt = 0;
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
  if (m.id === "jets") { const u = Math.min(1, t / TM.jets.dash); base.z = 16 - TM.jets.dist * u; }
  if (window.HOOK_BASE) base = window.HOOK_BASE(m, v, t, base) || base; // v0.2: the rework page moves the dilo
  dino.yaw = 0;
  dino.pos.set(base.x - R.side.x, 0, base.z - R.fwd.x);
  dino.y = 0; poseDino(A);
  const lock = Math.max(-3, Math.min(3, restFeetY - feetMinY()));
  let hop = 0; if (v.hop) { const [a, b, h] = v.hop; const u = (t - a) / (b - a); if (u > 0 && u < 1) hop = 4 * h * u * (1 - u); }
  dino.y = -restFeetY + lock + Math.max(0, R.up.x) + hop; poseDino(A); // a lift only: a crouch comes from the knees + the ground lock
  // kit: only the selected part (the rest of the loadout is hidden to keep the picture clean)
  for (const k of KEYS_ALL) KIT_BY[k].g.visible = k === m.key;
  const kit = KIT_BY[m.key];
  fxOff();
  const after = (window.HOOK_FX && window.HOOK_FX(m, v, kit, t)) || partFX(m.id, kit, t);
  placeKit(kit);
  after();
  if (window.HOOK_AFTER) window.HOOK_AFTER(m, v, t);
  return v;
}

// ---------- camera ----------
// Player camera = ShoulderCam 1.10 on the x2 Dilo (its rules, measured on a x2 DiloModelData 1.14 in Studio Edit 2026-12-10:
// model top 7.97 studs above the HRP, width 6.60 -> focus HRP + 5.98, side 8.17, height 2.79; distance = CameraStartZoom
// 35 x 2 (GrowthServer scales it with the dino, as the Teno's 24 -> 48 measured in Play); FOV 70; pitch start -12 (-55..65),
// zoom 0.6..1.5, Q / button swaps the shoulder. The HRP sits 7.99 studs above the ground.
const PC = {yaw: 0, pitch: -12, zoom: 1, side: 1};
const SHOULDER = {focus: 5.975, side: 8.17, height: 2.788, dist: 70};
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
  } else if (view === "top") { goalPos = new THREE.Vector3(f.x, 95, f.z + 0.01); goalLook = f; }
  else if (view === "side") { goalPos = f.clone().add(new THREE.Vector3(62, 3, 0)); goalLook = f; }
  else { goalPos = f.clone().add(new THREE.Vector3(44, 20, -32)); goalLook = f; }
  const HC = view !== "game" && window.HOOK_CAM && window.HOOK_CAM(view); // v0.3: a page can frame a move its own way
  if (HC) { goalPos = HC[0]; goalLook = HC[1]; }
  const fov = view === "game" ? 70 : 34; if (cam.fov !== fov) { cam.fov = fov; cam.updateProjectionMatrix(); }
  const k = (snap || view === "game") ? 1 : 1 - Math.pow(0.002, dt);
  camPos.lerp(goalPos, k); camLook.lerp(goalLook, k); cam.position.copy(camPos); cam.lookAt(camLook);
}
function resize() { const w = cv.clientWidth, h = cv.clientHeight; if (cv.width !== Math.round(w * renderer.getPixelRatio()) || cv.height !== Math.round(h * renderer.getPixelRatio())) { renderer.setSize(w, h, false); cam.aspect = w / h; cam.updateProjectionMatrix(); } }

// ---------- UI ----------
function renderAll() {
  const VS = VM[M().id], v = VV(), AR = AREA[M().area];
  $("ver").textContent = window.PAGE_VER || "v0.1";
  $("moves").innerHTML = MOVES.map((m, i) => `<button class="tab" data-i="${i}" aria-pressed="${i === cur}">${m.name}<small style="color:${AREA[m.area][1]}">${PICKS[m.id] ? "picked " + PICKS[m.id] : AREA[m.area][0]}</small></button>`).join("");
  $("varRow").innerHTML = '<span class="lbl">Version</span>' + ["now", "A", "B", "C"].filter(k => VS[k]).map(k => `<button class="var" data-var="${k}" aria-pressed="${k === variant}">${VS[k].name}<small>${VS[k].sub}</small></button>`).join("") + (variant === "now" ? "" : '<button class="btn go" id="pickBtn" style="margin-left:8px">Pick ' + variant + ' for ' + M().name + '</button>') + '<span id="picks" class="lbl" style="margin-left:8px"></span>';
  const ph = PH[M().id];
  $("phases").innerHTML = ph.map(p => `<button class="ph" data-t="${p[0]}" aria-current="false"><i>${p[0].toFixed(2)}–${p[1].toFixed(2)} s</i>${p[2]}</button>`).join("");
  $("info").innerHTML = `<div class="kind" style="color:${AR[1]}">${AR[0]} · ${M().name} · ${v.name}</div><h2>${variant === "now" ? "What's off about it now" : "What changes"}</h2><ul>${v.notes.map(n => `<li>${n}</li>`).join("")}</ul><p class="note"><b>Borrowed from:</b> ${v.ref}</p>`;
  $("part").innerHTML = `<div class="kind" style="color:${AR[1]}">The part</div><h2>${M().part}</h2><p class="note">${M().partWhy}</p><p class="note">${window.PART_NOTE || "The kit, its moving bits and the timings are the game's (DiloKitLooksV2 / DiloKitV2FX / DiloMovesServer). Picking only changes the body animation (DiloPose)."}</p><p class="note">Picked so far: ${MOVES.map(m => m.name + " " + (PICKS[m.id] || "–")).join(" · ")}</p>`;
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
window.__dilo = {set(id, v, t, camv) { cur = MOVES.findIndex(m => m.id === id); variant = v; tt = t; playing = false; simV = null; if (camv) { view = camv; document.querySelector(".stage").classList.toggle("phone", view === "game"); document.querySelectorAll("[data-view]").forEach(x => x.setAttribute("aria-pressed", x.dataset.view === view)); pcHud(); } renderAll(); syncPlay(); },
  feet() { return {lock: dino.y + restFeetY, feetY: feetMinY()}; }, PICKS, VM, MOVES, ST};
renderAll(); syncPlay(); pcHud();
requestAnimationFrame(frame);
