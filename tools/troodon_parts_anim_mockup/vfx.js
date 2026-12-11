// ===== vfx.js (Troodon VFX page v0.1) =====
// Kepu 2026-12-11 14:30: animation picks (Mender B, Lantern B, Sap A, Shed A, Portal A, Bloom Tank C, Burst B, Dome C, Sleep A,
// Sentry B) and "the actual vfx for the abilities portal rift, bloom tank, bloom burst, sleep dart, sentry pod, sap wall, and
// lantern arc. they need to be more dramatic and detailed". This page: those 7, each on the picked animation; Now = today's
// animation + today's effects; A / B / C = the picked animation + a new effects package. Every effect is drawn from things
// Roblox can draw: ParticleEmitters (sprites with size / colour / transparency over life, speed, drag, acceleration), Beams
// and Trails (segments / ribbons), Neon parts (rings, discs, walls, domes, petals, columns), PointLights (flashes) and
// camera shake. Timings and numbers are the server's (unchanged).
const PICK = {lantern: "B", sap: "A", portal: "A", bloom: "C", burst: "B", sleep: "A", sentry: "B"};
const ANIM = VM; // the animation page's versions (keys, osc, spin, hop, run0, shake)

// ---------- particle textures (ParticleEmitter Texture stand-ins) ----------
function cvTex(draw) { const c = document.createElement("canvas"); c.width = c.height = 64; draw(c.getContext("2d")); return new THREE.CanvasTexture(c); }
const TEX = {
  glow: T_FLASH,
  smoke: cvTex(x => { const g = x.createRadialGradient(32, 32, 2, 32, 32, 31); g.addColorStop(0, "rgba(255,255,255,.9)"); g.addColorStop(0.6, "rgba(255,255,255,.35)"); g.addColorStop(1, "rgba(255,255,255,0)"); x.fillStyle = g; x.beginPath(); for (let i = 0; i < 9; i++) { const a = i / 9 * Math.PI * 2; x.moveTo(32, 32); x.arc(32 + Math.cos(a) * 8, 32 + Math.sin(a) * 8, 20, 0, Math.PI * 2); } x.fill(); }),
  spark: cvTex(x => { const g = x.createRadialGradient(32, 32, 0, 32, 32, 14); g.addColorStop(0, "rgba(255,255,255,1)"); g.addColorStop(1, "rgba(255,255,255,0)"); x.fillStyle = g; x.fillRect(0, 0, 64, 64); }),
  star: cvTex(x => { x.fillStyle = "#fff"; x.beginPath(); for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2, r = i % 2 ? 6 : 30; x.lineTo(32 + Math.cos(a) * r, 32 + Math.sin(a) * r); } x.fill(); }),
  feather: cvTex(x => { x.translate(32, 32); x.rotate(-0.6); x.fillStyle = "#fff"; x.beginPath(); x.ellipse(0, 0, 9, 27, 0, 0, Math.PI * 2); x.fill(); x.strokeStyle = "rgba(0,60,60,.55)"; x.lineWidth = 2; x.beginPath(); x.moveTo(0, -26); x.lineTo(0, 28); x.stroke(); for (let k = -20; k < 20; k += 6) { x.beginPath(); x.moveTo(0, k); x.lineTo(8, k - 6); x.moveTo(0, k); x.lineTo(-8, k - 6); x.stroke(); } }),
  petal: cvTex(x => { const g = x.createLinearGradient(0, 4, 0, 60); g.addColorStop(0, "#fff"); g.addColorStop(1, "rgba(255,255,255,.55)"); x.fillStyle = g; x.beginPath(); x.moveTo(32, 60); x.bezierCurveTo(4, 40, 10, 8, 32, 4); x.bezierCurveTo(54, 8, 60, 40, 32, 60); x.fill(); }),
  ring: cvTex(x => { x.strokeStyle = "#fff"; x.lineWidth = 6; x.beginPath(); x.arc(32, 32, 24, 0, Math.PI * 2); x.stroke(); }),
  bubble: cvTex(x => { x.strokeStyle = "rgba(255,255,255,.95)"; x.lineWidth = 4; x.beginPath(); x.arc(32, 32, 24, 0, Math.PI * 2); x.stroke(); x.fillStyle = "rgba(255,255,255,.25)"; x.fill(); x.fillStyle = "#fff"; x.beginPath(); x.arc(24, 22, 5, 0, Math.PI * 2); x.fill(); }),
  hex: cvTex(x => { x.strokeStyle = "#fff"; x.lineWidth = 4; x.fillStyle = "rgba(255,255,255,.35)"; x.beginPath(); for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2; x.lineTo(32 + Math.cos(a) * 26, 32 + Math.sin(a) * 26); } x.closePath(); x.fill(); x.stroke(); }),
  plus: cvTex(x => { x.fillStyle = "#fff"; x.fillRect(24, 8, 16, 48); x.fillRect(8, 24, 48, 16); }),
  note: cvTex(x => { x.fillStyle = "#fff"; x.beginPath(); x.ellipse(24, 46, 11, 8, -0.4, 0, Math.PI * 2); x.fill(); x.fillRect(32, 10, 5, 36); x.fillRect(32, 10, 18, 6); }),
};
const SPOOL = {};
function sp(tex, add, color, size, op, pos, rot) {
  const key = tex + (add ? "+" : "-"), L = meshPool["sp_" + key] || (meshPool["sp_" + key] = []);
  let s = L.find(p => !p.visible);
  if (!s) { s = new THREE.Sprite(new THREE.SpriteMaterial({map: TEX[tex], transparent: true, depthWrite: false, blending: add ? THREE.AdditiveBlending : THREE.NormalBlending})); fxGroup.add(s); L.push(s); }
  s.visible = true; s.material.color.set(color); s.material.opacity = Math.max(0, Math.min(1, op)); s.material.rotation = rot || 0; s.scale.set(size, size, 1); s.position.copy(pos); return s;
}
// additive meshes (Neon): rings, discs, columns, beams
const ADD = {};
function am(kind, geo, color, op) { const L = meshPool["am_" + kind] || (meshPool["am_" + kind] = []); let m = L.find(p => !p.visible); if (!m) { m = new THREE.Mesh(geo, new THREE.MeshBasicMaterial({color, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide})); fxGroup.add(m); L.push(m); } m.visible = true; m.material.color.set(color); m.material.opacity = Math.max(0, Math.min(1, op)); m.scale.set(1, 1, 1); m.rotation.set(0, 0, 0); m.quaternion.identity(); return m; }
function solid(kind, geo, color, op) { const L = meshPool["so_" + kind] || (meshPool["so_" + kind] = []); let m = L.find(p => !p.visible); if (!m) { m = new THREE.Mesh(geo, new THREE.MeshLambertMaterial({color, transparent: true, side: THREE.DoubleSide, emissive: 0x000000})); fxGroup.add(m); L.push(m); } m.visible = true; m.material.color.set(color); m.material.opacity = op; m.material.emissive.set(color).multiplyScalar(0.35); m.scale.set(1, 1, 1); m.rotation.set(0, 0, 0); m.quaternion.identity(); return m; }
const G_EDGE = new THREE.RingGeometry(0.965, 1, 72), G_TUBE = new THREE.CylinderGeometry(1, 1, 1, 8, 1, true), G_PETAL = (() => { const g = new THREE.SphereGeometry(1, 12, 8); g.scale(0.45, 0.08, 1); g.translate(0, 0, 1); return g; })(), G_CONE = new THREE.ConeGeometry(1, 1, 16, 1, true), G_TORUS = new THREE.TorusGeometry(1, 0.06, 6, 48), G_SPH = new THREE.SphereGeometry(1, 20, 14), G_HEXP = new THREE.CylinderGeometry(1, 1, 0.2, 6);
function ringA(color, c, r, op, axis, w) { const m = am("ring" + (w || ""), w === "thick" ? new THREE.RingGeometry(0.7, 1, 64) : G_RING, color, op); m.position.copy(c); if (!axis || axis === "y") m.rotation.x = -Math.PI / 2; else m.lookAt(c.clone().add(axis)); m.scale.set(r, r, r); return m; }
function discA(color, c, r, op) { const m = am("disc", G_DISC, color, op); m.position.copy(c); m.rotation.x = -Math.PI / 2; m.scale.set(r, r, 1); return m; }
function beamA(color, a, b, w, op) { const m = am("beam", G_TUBE, color, op); m.position.copy(a).lerp(b, 0.5); m.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), b.clone().sub(a).normalize()); m.scale.set(w, a.distanceTo(b), w); return m; }
function boltA(color, a, b, w, op, seed, jag, branch) { const n = 8, pts = [a.clone()]; for (let i = 1; i < n; i++) { const p = a.clone().lerp(b, i / n); const k = Math.sin(Math.PI * i / n); p.x += (rnd(seed + i * 3.1) - 0.5) * jag * k; p.y += (rnd(seed + i * 7.7) - 0.5) * jag * k; p.z += (rnd(seed + i * 5.3) - 0.5) * jag * k; pts.push(p); } pts.push(b.clone());
  for (let i = 0; i < n; i++) { beamA(color, pts[i], pts[i + 1], w, op); beamA(0xffffff, pts[i], pts[i + 1], w * 0.35, op); }
  if (branch) for (let j = 0; j < branch; j++) { const i = 1 + Math.floor(rnd(seed + j * 9.1) * (n - 2)); const d = new THREE.Vector3(rnd(seed + j) - 0.5, rnd(seed + j + 1) - 0.3, rnd(seed + j + 2) - 0.5).multiplyScalar(jag * 1.6); boltA(color, pts[i], pts[i].clone().add(d), w * 0.5, op * 0.8, seed + j * 31, jag * 0.5, 0); }
  return pts; }
const V = (x, y, z) => new THREE.Vector3(x, y, z);
const lerpC = (a, b, u) => new THREE.Color(a).lerp(new THREE.Color(b), Math.max(0, Math.min(1, u)));
// a ParticleEmitter evaluated in closed form at time t (so scrubbing works): spawns at ts (burst: all at tb; stream: rate / s)
function emit(t, o) {
  const life = o.life || [0.6, 1], n = o.n || 0, seed = o.seed || 1;
  const draw = (i, ts) => {
    const r = k => rnd(seed * 91.7 + i * 13.37 + k * 7.1); const L = life[0] + (life[1] - life[0]) * r(1); const u = t - ts; if (u < 0 || u > L) return; const q = u / L;
    const o0 = o.o instanceof Function ? o.o(ts, i, r) : o.o; if (!o0) return;
    let dir; if (o.dir) { dir = o.dir instanceof Function ? o.dir(ts, i, r) : o.dir.clone(); if (o.cone) { dir.x += (r(2) - 0.5) * o.cone; dir.y += (r(3) - 0.5) * o.cone; dir.z += (r(4) - 0.5) * o.cone; } dir.normalize(); }
    else { const a = r(2) * Math.PI * 2, z = o.flat ? (r(3) - 0.5) * 0.3 : r(3) * 2 - 1; const s = Math.sqrt(1 - z * z); dir = o.flat ? V(Math.cos(a), z, Math.sin(a)).normalize() : V(s * Math.cos(a), z, s * Math.sin(a)); if (o.up) dir.y = Math.abs(dir.y) * o.up; }
    const spd = (o.spd || [4, 8])[0] + ((o.spd || [4, 8])[1] - (o.spd || [4, 8])[0]) * r(5), dr = o.drag || 0;
    const travel = dr > 0 ? (1 - Math.exp(-dr * u)) / dr : u;
    const p = o0.clone().addScaledVector(dir, spd * travel); if (o.g) p.y -= 0.5 * o.g * u * u; if (o.acc) p.addScaledVector(o.acc, 0.5 * u * u);
    if (o.swirl) { const c = o.swirl.c, ang = o.swirl.w * u + r(6) * 6.28, rr = o.swirl.r0 + (o.swirl.r1 - o.swirl.r0) * q; p.set(c.x + Math.cos(ang) * rr, p.y, c.z + Math.sin(ang) * rr); }
    if (o.floor !== undefined && p.y < o.floor) p.y = o.floor;
    const sz = (o.s0 || 1) + ((o.s1 === undefined ? o.s0 || 1 : o.s1) - (o.s0 || 1)) * q;
    const op = (o.op || 1) * (o.fadeIn ? Math.min(1, q / o.fadeIn) : 1) * (1 - Math.pow(q, o.fadePow || 1.5));
    sp(o.tex || "glow", o.add !== false, o.c1 ? lerpC(o.c0, o.c1, q) : o.c0, sz * (0.75 + 0.5 * r(8)), op, p, o.spin ? r(9) * 6 + u * o.spin * (r(10) - 0.5) : 0);
  };
  if (o.tb !== undefined) { for (let i = 0; i < n; i++) draw(i, o.tb + (o.stagger ? rnd(seed + i * 3.3) * o.stagger : 0)); return; }
  const rate = o.rate, t0 = o.t0, t1 = Math.min(o.t1, t); if (t1 < t0) return;
  const k0 = Math.max(0, Math.floor((t - life[1] - t0) * rate)), k1 = Math.floor((t1 - t0) * rate);
  for (let k = k0; k <= k1; k++) draw(k, t0 + k / rate);
}
const flash = (c, pos, s, op) => { sp("glow", true, c, s, op, pos); sp("glow", true, 0xffffff, s * 0.45, op, pos); };
const lightPulse = (c, pos, r, op) => discA(c, pos.clone().setY(0.15), r * 0.6, 0.07 * op); // a PointLight on the ground (kept faint: additive on green grass reads green)

// ---------- the 7 effects packages ----------
const PKG = {
  lantern: {
    A: {name: "A · Tesla tower", sub: "unfolds into a coil"},
    B: {name: "B · EMP burst", sub: "shockwave and lingering arcs"},
    C: {name: "C · Sky strike", sub: "lightning from above"},
  },
  sap: {A: {name: "A · Amber surge", sub: "geyser, rising segments"}, B: {name: "B · Resin crystal", sub: "hardens into facets"}, C: {name: "C · Sap roots", sub: "tendrils weave the wall"}},
  portal: {A: {name: "A · Feather vortex", sub: "swirling gates, flowing path"}, B: {name: "B · Space tear", sub: "jagged rips, dark core"}, C: {name: "C · Aurora gate", sub: "light curtains and ribbon"}},
  bloom: {A: {name: "A · Spore garden", sub: "glow flowers sprout"}, B: {name: "B · Bubbling pool", sub: "boiling lime pool"}, C: {name: "C · Pollen storm", sub: "swirling vortex"}},
  burst: {A: {name: "A · Giant flower", sub: "a big bloom opens"}, B: {name: "B · Petal storm", sub: "petals home to allies"}, C: {name: "C · Light bloom", sub: "rays and a pink dome"}},
  sleep: {A: {name: "A · Dream mist", sub: "violet cloud, swirling Zs"}, B: {name: "B · Lullaby", sub: "notes and hypnotic rings"}, C: {name: "C · Nightfall", sub: "a pocket of night sky"}},
  sentry: {A: {name: "A · Heavy deploy", sub: "slam, tracers, casings"}, B: {name: "B · Plasma sentry", sub: "shield, charged bolts"}, C: {name: "C · Laser sentry", sub: "scanning fan, beams"}},
};
const NOTES = {
  lantern: {
    A: ["In flight the lantern crackles with arcs and leaves a blue trail.", "It lands and a coil spike rises out of it (0.25 s); a ball of lightning flashes on top.", "Forked bolts with side branches jump to each target in turn (0.12 s apart); each hit throws a spark shower and a blue light pulse.", "Scorch mark with glowing cracks under the tower; stunned targets crackle with arcs and stars for the 1 s stun."],
    B: ["The lantern pulses brighter and brighter in flight.", "At the landing it bursts: a flat blue shockwave ring and a white flash.", "The chain bolts stay lit for 0.3 s after each jump, so you can see the whole chain at once; sparks and smoke at each hit.", "Stunned targets get small orbiting arcs and stars for 1 s."],
    C: ["The lantern flies with a spinning spark trail.", "At the landing a thick bolt strikes down from the sky onto it (with a flash and a camera kick), then the chain jumps sideways to the targets.", "A smoking crater and a ring of debris at the strike; stunned targets crackle for 1 s.", "The loudest of the three."],
  },
  sap: {
    A: ["The pod trails amber drops in flight.", "At the splat a sap geyser bursts up and the wall rises in 5 segments from the centre out (staggered 0.05 s).", "The wall wobbles as it sets, drips run down its face and bubbles glow inside it.", "Honey splash all along its foot."],
    B: ["The pod splashes and the wall rises as liquid sap, then a frost-like sweep runs from the centre to the ends and hardens it into hexagonal facets.", "Glints flash across the facets; shards fall at the ends.", "Reads as solid and hard, not sticky."],
    C: ["Sap tendrils shoot up out of the ground in a wave from the centre out and weave together into the wall.", "Glowing veins run up the tendrils; drips and spores fall from the top.", "The most organic of the three; fits the troodon's plants (Bloom Tank, Bloom Burst)."],
  },
  portal: {
    A: ["Each end is a teal vortex: a ring with a swirling inner disc and feathers spiralling into it, and a light pillar.", "While you run, a feather trail and the rift ribbon are laid behind you with chevrons flowing towards end B.", "End B opens with a burst of feathers and a ground ring."],
    B: ["Each end is a jagged tear in space: a dark core with a bright teal edge that crackles.", "A distortion ring pulses round each end; the path is a dashed energy line with sparks.", "Darker and more \"rift\" than A."],
    C: ["Each end is a tall aurora curtain (rippling bands of teal and green light) over a ring.", "The path is a waving aurora ribbon with motes rising from it.", "The softest and brightest; reads from far away."],
  },
  bloom: {
    A: ["The pod splats and glowing lime flowers pop up across the zone (each with a stem and a bloom), spores drifting up.", "A ring of petals marks the edge (radius 27).", "End pulse (star): every flower bursts into petals and a lime ring sweeps out."],
    B: ["The zone is a bubbling lime pool: bubbles rise and pop, ripples run out, vapour hangs over it.", "The edge glows; drips splash when it opens.", "End pulse (star): the whole pool splashes up in a wave."],
    C: ["A pollen storm swirls over the zone: two rings of pollen turning opposite ways and a soft column of light.", "The edge is a turning dashed ring.", "End pulse (star): the storm blows outward in a radial gust."],
  },
  burst: {
    A: ["The bud lands and a big pink flower opens out of it: 8 neon petals growing over 0.3 s.", "A pollen shockwave rings out to 20 studs; heal pluses spiral up to every squadmate inside.", "Healed dinos get a pink heal column and a boost ring at their feet (the heal boost, 4 s)."],
    B: ["The bud bursts into a spiral of petals that fly out, then curve in to each squadmate.", "Each petal that reaches a squadmate flashes; +20 pops over them.", "A pink ring marks the 20-stud reach."],
    C: ["Light rays shoot out of the bud in every direction, then a pink dome of light swells to 20 studs and fades.", "Healed dinos sparkle and get the boost ring at their feet.", "Brightest and simplest."],
  },
  sleep: {
    A: ["The dart flies with a spiralling violet trail.", "On the hit a violet mist cloud puffs out around the target's head and drifts; Zs swirl up out of it.", "Small stars orbit slowly while it sleeps (2.5 s or until hit)."],
    B: ["Music notes trail the dart.", "On the hit hypnotic violet rings pulse out round the target, slowly, while notes drift up.", "The most playful of the three."],
    C: ["On the hit a small pocket of night forms round the target's head: a dark violet bubble with twinkling stars inside and a crescent moon.", "Zs rise out of it; it fades when the sleep ends."],
  },
  sentry: {
    A: ["The turret slams down with a dust ring and the three legs stamp out with sparks; a light on top boots up.", "Each shot: a big muzzle flash, a tracer streak, a smoking casing ejected to the side; hits spark and puff smoke.", "Heaviest and most mechanical."],
    B: ["The turret lands inside a hex shield ring that flickers on.", "It charges each shot (a glow growing in the barrel) and fires glowing plasma bolts with trails; hits burst in orange.", "Reads as high-tech."],
    C: ["The turret sweeps a fan of red laser light while it looks for a target.", "Each shot is a laser beam that stays lit 0.12 s with a hot dot and sparks on the target.", "Cleanest to read: you always see what it's aiming at."],
  },
};
// effects closures: (t, kit, v) -> draw
const DRAW = {};
DRAW.lantern = (t, kit, pk) => {
  const rel = TM.lantern.rel, land = rel + TM.lantern.fly, step = TM.lantern.step;
  const tgts = [EN[0], EN[1], EN[2]]; const L0 = EN[0].home.clone().add(V(0, 0, 3));
  const lant = () => rigPos(kit, "OL_Lantern");
  // flight
  if (t >= rel - 0.1 && t < land) {
    const c = lant(); flash(0x8fd8ff, c, pk === "B" ? 3 + 5 * (t - rel) / TM.lantern.fly : 3, 0.7);
    emit(t, {o: () => lant(), t0: rel, t1: land, rate: 90, life: [0.2, 0.4], spd: [0.5, 2], s0: 1.2, s1: 0.2, c0: pk === "C" ? 0xffffff : 0x8fd8ff, seed: 11});
    if (pk !== "B") { const fl = Math.floor(t / 0.03); for (let k = 0; k < 3; k++) boltA(0x8fd8ff, c, c.clone().add(V(rnd(fl + k) * 6 - 3, rnd(fl + k + 5) * 4 - 2, rnd(fl + k + 9) * 6 - 3)), 0.08, 0.9, fl * 7 + k, 1, 0); }
  }
  const u = t - land; if (u < 0) return;
  const top = L0.clone().setY(pk === "A" ? 1 + 7 * easeOut(Math.min(1, u / 0.25)) : 1.5);
  if (pk === "A") { const sp1 = solid("spike", G_CONE, 0x8e9aa8, 1); sp1.position.copy(L0).setY(top.y / 2); sp1.scale.set(1.2, top.y, 1.2); flash(0xbfe8ff, top, 5 + Math.sin(t * 40), 0.9); ringA(0x8fd8ff, top, 1.6 + 0.3 * Math.sin(t * 30), 0.8, V(0, 0, 1)); }
  if (pk === "C" && u < 0.25) { const fl = Math.floor(t / 0.03); boltA(0xe8f7ff, L0.clone().setY(80), L0.clone().setY(0.5), 1.1, 1 - u / 0.25, fl * 3, 10, 4); flash(0xffffff, L0.clone().setY(3), 40 * (1 - u / 0.25), 1); }
  if (u < 0.3) { flash(0xbfe8ff, L0.clone().setY(3), (pk === "B" ? 30 : 18) * (1 - u / 0.3), 1); lightPulse(0x8fd8ff, L0, 30 * (1 - u / 0.3), 1); }
  if (pk === "B" && u < 0.5) { ringA(0x8fd8ff, L0.clone().setY(1.2), 4 + 44 * easeOut(u / 0.5), 0.9 * (1 - u / 0.5), null, "thick"); ringA(0xffffff, L0.clone().setY(1.0), 2 + 36 * easeOut(u / 0.5), 0.7 * (1 - u / 0.5)); }
  emit(t, {tb: land, n: pk === "C" ? 60 : 36, o: L0.clone().setY(1), up: 1, spd: [10, 26], g: 30, drag: 1.5, life: [0.4, 0.9], s0: 0.9, s1: 0.2, c0: 0xffffff, c1: 0x5ab8ff, seed: 21, tex: "spark", floor: 0.2});
  emit(t, {tb: land + 0.05, n: 14, o: L0.clone().setY(1), up: 0.6, spd: [2, 5], drag: 1, acc: V(0, 3, 0), life: [1.0, 1.8], s0: 3, s1: 7, c0: 0x56606e, c1: 0x9aa3ad, add: false, op: 0.55, tex: "smoke", seed: 22, fadeIn: 0.15});
  // scorch + cracks
  discA(0x0a0f18, L0.clone(), pk === "C" ? 9 : 6, 0); const sc = solid("scorch", G_DISC, 0x1b1f26, 0.75 * Math.max(0, 1 - Math.max(0, u - 1.4) / 0.6)); sc.position.copy(L0).setY(0.13); sc.rotation.x = -Math.PI / 2; sc.scale.set(pk === "C" ? 9 : 6, pk === "C" ? 9 : 6, 1);
  for (let k = 0; k < 7; k++) { const a = k / 7 * 6.28 + 0.4, l = (pk === "C" ? 10 : 7) * (0.6 + 0.4 * rnd(k)); beamA(0x8fd8ff, L0.clone().setY(0.2), L0.clone().add(V(Math.cos(a) * l, 0.2, Math.sin(a) * l)), 0.12, 0.8 * Math.max(0, 1 - u / 1.4)); }
  // the chain
  const pts = [top].concat(tgts.map(midOf)); const fl = Math.floor(t / 0.035);
  for (let i = 0; i < tgts.length; i++) { const z0 = land + i * step, w = t - z0; const hold = pk === "B" ? 0.5 : 0.28; if (w < 0) continue;
    if (w < hold) { boltA(0xbfe8ff, pts[i], pts[i + 1], pk === "B" ? 0.35 : 0.45, 1 - 0.6 * w / hold, fl * 11 + i, pk === "A" ? 4 : 3, pk === "A" ? 3 : 1); boltA(0x5ab8ff, pts[i], pts[i + 1], 0.25, 0.8, fl * 13 + i + 40, 5, 0); }
    if (w < 0.3) { flash(0xffffff, pts[i + 1], 12 * (1 - w / 0.3), 1); lightPulse(0x8fd8ff, tgts[i].home, 14, 1 - w / 0.3); }
    emit(t, {tb: z0, n: 26, o: pts[i + 1], spd: [8, 18], g: 26, drag: 1.2, life: [0.3, 0.7], s0: 0.8, s1: 0.15, c0: 0xffffff, c1: 0x5ab8ff, seed: 30 + i, tex: "spark", floor: 0.2});
    if (w < 1) { const c = topOf(tgts[i]); for (let k = 0; k < 4; k++) { const a = t * 5 + k * 1.57; sp("star", true, 0xffe27a, 1.8, 0.95, c.clone().add(V(Math.cos(a) * 3, 0.5 * Math.sin(a * 2), Math.sin(a) * 3)), t * 3); }
      const m = midOf(tgts[i]); for (let k = 0; k < 2; k++) boltA(0x8fd8ff, m.clone().add(V(rnd(fl + k) * 4 - 2, rnd(fl + k + 3) * 6 - 3, 1.8)), m.clone().add(V(rnd(fl + k + 6) * 4 - 2, rnd(fl + k + 8) * 6 - 3, 1.8)), 0.08, 0.9, fl * 5 + k + i * 50, 1.5, 0);
      if (pk === "B") for (let k = 0; k < 3; k++) { const a = t * 9 + k * 2.1; flash(0x8fd8ff, m.clone().add(V(Math.cos(a) * 4, Math.sin(a * 1.3) * 2, Math.sin(a) * 4)), 1.6, 0.9); }
      if (w < 0.7) txt("12", "#ffe27a", topOf(tgts[i]).add(V(0, 1 + w * 4, 0)), 3, 1 - w / 0.7); } }
};
DRAW.sap = (t, kit, pk) => {
  const rel = TM.sap.rel, splat = rel + TM.sap.fly, to = V(0, 0, -30);
  if (t >= rel && t < splat) { const c = rigPos(kit, "OS_Pod"); flash(0xffb43a, c, 3, 0.6); emit(t, {o: () => rigPos(kit, "OS_Pod"), t0: rel, t1: splat, rate: 60, life: [0.4, 0.7], spd: [0, 1], g: 20, s0: 0.8, s1: 0.4, c0: 0xffb43a, add: false, op: 0.95, tex: "spark", seed: 41}); }
  const u = t - splat; if (u < 0) return;
  const W = 100, H = 30, segs = 5, SW = W / segs;
  if (u < 0.35) { flash(0xffd9a0, to.clone().setY(4), 30 * (1 - u / 0.35), 1); ringA(0xffc46a, to.clone().setY(0.4), 4 + 50 * easeOut(u / 0.35), 0.8 * (1 - u / 0.35), null, "thick"); }
  emit(t, {tb: splat, n: 50, o: to.clone().setY(1), up: 1, spd: [12, 30], g: 40, drag: 0.6, life: [0.6, 1.1], s0: 1.6, s1: 0.6, c0: 0xffc046, c1: 0xd47a10, add: false, op: 0.95, tex: "spark", seed: 42, floor: 0.3});
  for (let i = 0; i < segs; i++) {
    const x = -W / 2 + SW * (i + 0.5), d = Math.abs(i - (segs - 1) / 2);
    const s0 = pk === "C" ? d * 0.07 : d * 0.05, k = Math.max(0, Math.min(1, (u - s0) / (pk === "C" ? 0.35 : 0.25)));
    let h = H * (pk === "A" ? E.back(k) : easeOut(k)); if (pk === "A" && u > s0 + 0.25) h = H * (1 + 0.04 * Math.exp(-(u - s0 - 0.25) * 6) * Math.sin((u - s0) * 30));
    if (h <= 0.05) continue;
    if (pk === "C") { // tendrils: 6 per segment, woven
      for (let j = 0; j < 6; j++) { const xx = x - SW / 2 + SW * (j + 0.5) / 6, hh = h * (0.9 + 0.1 * rnd(i * 7 + j)); const m = solid("tend", G_TUBE, 0xc27a1a, 0.95); m.position.set(xx + Math.sin(u * 2 + j) * 0.4, hh / 2, to.z + (j % 2 ? 0.5 : -0.5)); m.scale.set(1.2, hh, 1.2); m.rotation.z = (j % 2 ? 0.06 : -0.06);
        beamA(0xffd46a, V(xx, 0.5, to.z + 1.3), V(xx, hh * Math.min(1, (u - s0) / 0.6), to.z + 1.3), 0.18, 0.8); }
      const f = solid("wallC", G_BOX, 0xffb43a, 0.55); f.scale.set(SW, h * 0.9, 1.4); f.position.set(x, h * 0.45, to.z);
    } else {
      const col = pk === "B" ? lerpC(0xffb43a, 0xffe0a0, Math.max(0, Math.min(1, (u - 0.5 - d * 0.12) / 0.3))) : new THREE.Color(0xffb43a);
      const f = solid("wall", G_BOX, col, pk === "B" ? 0.8 : 0.7); f.scale.set(SW - 0.3, h, 2); f.position.set(x, h / 2, to.z);
      if (pk === "B") { const fr = Math.max(0, Math.min(1, (u - 0.5 - d * 0.12) / 0.3)); if (fr > 0) for (let a = 0; a < 3; a++) for (let b = 0; b < 4; b++) { const hx = sp("hex", true, 0xfff0c8, 6.5 * fr, 0.55 * fr, V(x - SW / 2 + 3.5 + a * 6.5 + (b % 2) * 3.2, 3.5 + b * 7, to.z + 1.2)); }
        if (fr > 0 && fr < 1) beamA(0xffffff, V(x - SW / 2, 0.5, to.z + 1.3), V(x - SW / 2, h, to.z + 1.3), 0.5, 0.9); }
    }
    // the top edge glow and drips
    beamA(0xffd46a, V(x - SW / 2, h, to.z + 1.1), V(x + SW / 2, h, to.z + 1.1), 0.3, 0.8);
    if (pk !== "B") emit(t, {o: (ts, n, r) => V(x - SW / 2 + r(11) * SW, h, to.z + 1.1), t0: splat + s0 + 0.2, t1: 99, rate: 6, life: [0.8, 1.4], dir: V(0, -1, 0), spd: [2, 6], g: 12, s0: 0.8, s1: 0.5, c0: 0xffb43a, add: false, op: 0.95, tex: "spark", seed: 50 + i, floor: 0.3});
    if (pk === "A") emit(t, {o: (ts, n, r) => V(x - SW / 2 + r(11) * SW, 1 + r(12) * h * 0.8, to.z + 0.3), t0: splat + s0, t1: 99, rate: 5, life: [1, 1.6], dir: V(0, 1, 0), spd: [1, 3], s0: 0.5, s1: 1.4, c0: 0xffe8b0, op: 0.7, tex: "bubble", seed: 60 + i});
    if (pk === "C") emit(t, {o: (ts, n, r) => V(x - SW / 2 + r(11) * SW, h, to.z), t0: splat + s0 + 0.3, t1: 99, rate: 4, life: [1.2, 2], dir: V(0, -1, 0), spd: [0.5, 2], s0: 0.6, c0: 0xc8ff6a, op: 0.8, tex: "glow", seed: 70 + i});
  }
  if (pk === "B") emit(t, {tb: splat + 0.9, n: 30, o: (ts, i, r) => V((i % 2 ? -1 : 1) * (W / 2 - 1), 4 + r(13) * 22, to.z), dir: (ts, i) => V(i % 2 ? -1 : 1, 0.3, 0), cone: 1.2, spd: [3, 8], g: 30, life: [0.5, 1], s0: 1.4, s1: 0.4, c0: 0xfff0c8, tex: "star", seed: 80, floor: 0.2, spin: 8});
  emit(t, {tb: splat + 0.05, n: 40, o: (ts, i, r) => V(-W / 2 + r(14) * W, 0.4, to.z + (r(15) - 0.5) * 3), up: 1, spd: [3, 9], g: 30, life: [0.4, 0.8], s0: 1, s1: 0.3, c0: 0xffc046, add: false, tex: "spark", seed: 81, floor: 0.2});
};
DRAW.portal = (t, kit, pk) => {
  const p2 = TM.portal.press2, A = V(0, 0, 16), B = V(0, 0, 16 - PORTAL_RUN), oA = 0.15, oB = p2 + 0.1;
  const gate = (c, u, seed) => { if (u < 0) return; const g = easeOut(Math.min(1, u / 0.35)), cy = 6.5;
    if (pk === "A") { ringA(0x40f0d8, c.clone().setY(cy), 6 * g, 1, V(0, 0, 1), "thick"); ringA(0xd7fffa, c.clone().setY(cy), 6.6 * g, 0.7, V(0, 0, 1));
      const d = am("gdisc", G_DISC, 0x1a8f86, 0.55 * g); d.position.copy(c).setY(cy); d.scale.set(5.6 * g, 5.6 * g, 1); d.rotation.z = t * 3;
      emit(t, {o: c.clone().setY(cy), t0: c === A ? oA : oB, t1: 99, rate: 26, life: [0.8, 1.2], swirl: {c: c, w: 4, r0: 9, r1: 0.5}, dir: V(0, 0, 0.01), spd: [0, 0], s0: 1.6, s1: 0.4, c0: 0xd7fffa, c1: 0x40f0d8, tex: "feather", add: false, op: 0.95, spin: 6, seed: seed});
      beamA(0x40f0d8, c.clone().setY(0), c.clone().setY(30 * g), 2.4, 0.18); }
    if (pk === "B") { const fl = Math.floor(t / 0.05); const pts = []; for (let k = 0; k < 14; k++) { const a = k / 14 * 6.28, r = (5 + rnd(seed + k * 3 + fl * 0.01) * 1.6) * g; pts.push(c.clone().add(V(Math.cos(a) * r * 0.7, cy + Math.sin(a) * r * 1.1, 0))); }
      const core = am("tear", G_DISC, 0x000000, 1); core.material.blending = THREE.NormalBlending; core.material.color.set(0x0a1424); core.material.opacity = 0.9; core.position.copy(c).setY(cy); core.scale.set(3.4 * g, 5.4 * g, 1);
      for (let k = 0; k < 14; k++) beamA(0x40f0d8, pts[k], pts[(k + 1) % 14], 0.35, 1);
      for (let k = 0; k < 3; k++) boltA(0xd7fffa, pts[(fl + k * 5) % 14], pts[(fl + k * 5) % 14].clone().add(V(rnd(fl + k) * 4 - 2, rnd(fl + k + 2) * 4 - 2, 0)), 0.1, 0.9, fl * 3 + k + seed, 1.2, 0);
      const q = (u * 1.2) % 1; ringA(0x40f0d8, c.clone().setY(cy), 6 + q * 8, 0.5 * (1 - q), V(0, 0, 1)); }
    if (pk === "C") { for (let k = 0; k < 7; k++) { const x = (k - 3) * 1.6; const h = 16 * g * (0.75 + 0.25 * Math.sin(t * 3 + k)); const m = am("aur", G_BOX, k % 2 ? 0x40f0d8 : 0x8cff9a, 0.32); m.position.set(c.x + x, h / 2 + 0.5, c.z + Math.sin(t * 2 + k) * 0.8); m.scale.set(1.5, h, 0.2); }
      ringA(0x8cff9a, c.clone().setY(0.3), 7 * g, 0.9, null, "thick"); flash(0xd7fffa, c.clone().setY(9), 10 * g, 0.4); }
    if (u < 0.4) { flash(0xd7fffa, c.clone().setY(6), 22 * (1 - u / 0.4), 1); ringA(0x40f0d8, c.clone().setY(0.3), 2 + 26 * easeOut(u / 0.4), 0.9 * (1 - u / 0.4), null, "thick");
      emit(t, {tb: c === A ? oA : oB, n: 40, o: c.clone().setY(1), up: 1, spd: [8, 18], g: 14, drag: 1, life: [0.6, 1.2], s0: 1.6, s1: 0.6, c0: 0xd7fffa, c1: 0x40f0d8, tex: "feather", add: false, spin: 8, seed: seed + 5, floor: 0.2}); }
    lightPulse(0x40f0d8, c, 12 * g, 0.8);
  };
  gate(A, t - oA, 101); gate(B, t - oB, 202);
  // the path
  const zEnd = t >= oB ? B.z : Math.min(rootNow().z, A.z), open = t >= oB ? 1 : 0.45;
  if (zEnd < A.z) {
    if (pk === "A") { beamA(0x40f0d8, V(0, 0.4, A.z), V(0, 0.4, zEnd), 1.0, 0.5 * open); for (let k = 0; k < 14; k++) { const z = A.z - ((k * 4 + t * 18) % (A.z - zEnd + 0.01)); const m = am("chev", G_RING, 0xd7fffa, 0.8 * open); m.position.set(0, 0.5, z); m.rotation.x = -Math.PI / 2; m.scale.set(1.4, 1.4, 1); } }
    if (pk === "B") for (let z = A.z; z > zEnd; z -= 3) beamA(0x40f0d8, V(0, 0.5, z), V(0, 0.5, Math.max(zEnd, z - 1.8)), 0.35, 0.9 * open);
    if (pk === "C") { let prev = null; for (let z = A.z; z >= zEnd; z -= 1.5) { const p = V(Math.sin(z * 0.25 + t * 3) * 1.2, 1 + Math.sin(z * 0.4 + t * 2) * 0.6, z); if (prev) { beamA(0x8cff9a, prev, p, 0.8, 0.45 * open); beamA(0x40f0d8, prev.clone().setY(prev.y + 0.6), p.clone().setY(p.y + 0.6), 0.5, 0.4 * open); } prev = p; } }
    emit(t, {o: (ts, i, r) => V((r(16) - 0.5) * 2, 0.5, A.z - r(17) * (A.z - zEnd)), t0: 0.2, t1: 99, rate: 30, life: [0.8, 1.4], dir: V(0, 1, 0), spd: [1.5, 3.5], s0: pk === "A" ? 1.1 : 0.6, s1: 0.2, c0: 0xd7fffa, tex: pk === "A" ? "feather" : "spark", add: pk !== "A", spin: 4, seed: 300});
  }
  if (t > 0.2 && t < p2) emit(t, {o: () => rootNow().setY(5), t0: 0.2, t1: p2, rate: 40, life: [0.6, 1.0], spd: [0.5, 2], g: 3, s0: 1.4, s1: 0.4, c0: 0xd7fffa, c1: 0x40f0d8, tex: "feather", add: false, spin: 6, seed: 310});
};
DRAW.bloom = (t, kit, pk) => {
  const rel = TM.bloom.rel, land = rel + TM.bloom.fly, end = land + TM.bloom.zone, to = EN[0].home.clone().add(V(0, 0, 6)), R = 27;
  const u = (t - rel) / TM.bloom.fly;
  if (u >= 0 && u < 1) { const p = arcP(handsNow(), to, u, 4); flash(0xffc35a, p, 3, 0.9); emit(t, {o: () => arcP(handsNow(), to, Math.max(0, Math.min(1, (t - rel) / TM.bloom.fly)), 4), t0: rel, t1: land, rate: 70, life: [0.3, 0.6], spd: [0, 1], s0: 1.2, s1: 0.2, c0: 0xa8ff3c, seed: 400}); }
  const z = t - land; if (z < 0) return;
  const g = easeOut(Math.min(1, z / 0.3)), live = t < end;
  if (z < 0.3) { flash(0xe8ffb0, to.clone().setY(2), 26 * (1 - z / 0.3), 1); ringA(0xa8ff3c, to.clone().setY(0.4), R * easeOut(z / 0.3), 1, null, "thick"); }
  if (live) {
    lightPulse(0x2fe6c8, to, R, 1.3);
    if (pk === "A") { discA(0x2fe6c8, to.clone().setY(0.14), R * g, 0.16);
      for (let k = 0; k < 26; k++) { const a = rnd(k * 3.1) * 6.28, rr = Math.sqrt(rnd(k * 5.7)) * R * 0.92, p = to.clone().add(V(Math.cos(a) * rr, 0, Math.sin(a) * rr)); const gr = easeOut(Math.max(0, Math.min(1, (z - rr / R * 0.4) / 0.3))); if (gr <= 0) continue;
        const h = 2.5 * gr; beamA(0x58c83a, p.clone().setY(0), p.clone().setY(h), 0.15, 0.9); sp("petal", true, k % 3 ? 0xa8ff3c : 0x2fe6c8, 2.2 * gr * (1 + 0.1 * Math.sin(t * 4 + k)), 0.95, p.clone().setY(h + 0.6), t * 0.5 + k); sp("glow", true, 0xe8ffb0, 1.2 * gr, 0.8, p.clone().setY(h + 0.6)); }
      for (let k = 0; k < 36; k++) { const a = k / 36 * 6.28; sp("petal", true, 0xa8ff3c, 1.6 * g, 0.85, to.clone().add(V(Math.cos(a) * R, 0.4, Math.sin(a) * R)), a); }
      emit(t, {o: (ts, i, r) => { const a = r(18) * 6.28, rr = Math.sqrt(r(19)) * R; return to.clone().add(V(Math.cos(a) * rr, 0.5, Math.sin(a) * rr)); }, t0: land, t1: end, rate: 40, life: [1.2, 2], dir: V(0, 1, 0), cone: 0.4, spd: [1.5, 3.5], s0: 0.6, s1: 0.2, c0: 0xe8ffb0, seed: 410}); }
    if (pk === "B") { const d = solid("pool", G_DISC, 0x3f9a12, 0.8); d.position.copy(to).setY(0.16); d.rotation.x = -Math.PI / 2; d.scale.set(R * g, R * g, 1); const d2 = solid("pool2", G_DISC, 0x62c21f, 0.6); d2.position.copy(to).setY(0.18); d2.rotation.x = -Math.PI / 2; d2.scale.set(R * g * 0.8, R * g * 0.8, 1); const ed = solid("poolEdge", G_EDGE, 0xb4f04a, 0.95); ed.position.copy(to).setY(0.3); ed.rotation.x = -Math.PI / 2; ed.scale.set(R * g, R * g, 1);
      for (let k = 0; k < 3; k++) { const q = ((z * 0.6 + k / 3) % 1); ringA(0xe8ffb0, to.clone().setY(0.25), R * 0.8 * q, 0.35 * (1 - q)); }
      emit(t, {o: (ts, i, r) => { const a = r(18) * 6.28, rr = Math.sqrt(r(19)) * R * 0.95; return to.clone().add(V(Math.cos(a) * rr, 0.3, Math.sin(a) * rr)); }, t0: land, t1: end, rate: 45, life: [0.6, 1.1], dir: V(0, 1, 0), spd: [0.5, 1.5], s0: 0.6, s1: 1.6, c0: 0xe8ffb0, tex: "bubble", add: false, op: 0.9, seed: 420});
      emit(t, {o: (ts, i, r) => { const a = r(18) * 6.28, rr = Math.sqrt(r(19)) * R; return to.clone().add(V(Math.cos(a) * rr, 1, Math.sin(a) * rr)); }, t0: land, t1: end, rate: 10, life: [1.5, 2.2], dir: V(0, 1, 0), spd: [0.5, 1], s0: 5, s1: 9, c0: 0xc8ff6a, tex: "smoke", add: false, op: 0.22, seed: 421, fadeIn: 0.3}); }
    if (pk === "C") { discA(0x2fe6c8, to.clone().setY(0.14), R * g, 0.12); for (let k = 0; k < 24; k++) { const a = k / 24 * 6.28 + t * 0.8; beamA(0xa8ff3c, to.clone().add(V(Math.cos(a) * R, 0.3, Math.sin(a) * R)), to.clone().add(V(Math.cos(a + 0.12) * R, 0.3, Math.sin(a + 0.12) * R)), 0.3, 0.9 * g); }
      beamA(0xe8ffb0, to.clone().setY(0), to.clone().setY(22 * g), R * 0.35, 0.08);
      emit(t, {o: to.clone().setY(2), t0: land, t1: end, rate: 70, life: [1.4, 2], swirl: {c: to, w: 2.2, r0: R * 0.95, r1: R * 0.3}, dir: V(0, 1, 0), spd: [3, 7], s0: 0.8, s1: 0.4, c0: 0xffe86a, c1: 0xa8ff3c, tex: "spark", seed: 430});
      emit(t, {o: to.clone().setY(1), t0: land, t1: end, rate: 40, life: [1.2, 1.8], swirl: {c: to, w: -1.6, r0: R * 0.6, r1: R * 0.9}, dir: V(0, 1, 0), spd: [1, 3], s0: 0.7, c0: 0xe8ffb0, tex: "glow", seed: 431}); }
  }
  const q = t - end; if (q >= 0 && q < 0.7) { const e = easeOut(q / 0.7); ringA(0xa8ff3c, to.clone().setY(0.5), R * (0.3 + 0.9 * e), 1 - q / 0.7, null, "thick"); flash(0xd8ffb0, to.clone().setY(3), 30 * (1 - q / 0.7), 0.9);
    emit(t, {tb: end, n: 60, o: (ts, i, r) => { const a = r(18) * 6.28, rr = Math.sqrt(r(19)) * R; return to.clone().add(V(Math.cos(a) * rr, 1, Math.sin(a) * rr)); }, dir: (ts, i, r) => V(r(20) - 0.5, 0.2, r(21) - 0.5), up: 1, spd: [8, 16], g: 6, drag: 1.5, life: [0.5, 0.9], s0: pk === "A" ? 1.8 : 1, s1: 0.3, c0: 0xc8ff6a, tex: pk === "A" ? "petal" : pk === "B" ? "bubble" : "spark", add: pk !== "B", spin: 6, seed: 440}); }
};
DRAW.burst = (t, kit, pk) => {
  const rel = TM.burst.rel, land = rel + TM.burst.fly, to = V(-10, 0, -12), R = 20;
  if (t >= rel && t < land) { emit(t, {o: () => rigPos(kit, "OU_Bud"), t0: rel, t1: land, rate: 70, life: [0.25, 0.5], spd: [0, 1], s0: 1.3, s1: 0.2, c0: 0xff9ac8, seed: 500}); for (let i = 1; i < 6; i++) beamA(0xffc0dc, rigPos(kit, "OU_Bud"), rigPos(kit, "OU_Bud").add(V(0, 0.2 * i, 1.8 * i)), 0.3 - i * 0.04, 0.4); }
  const z = t - land; if (z < 0) return;
  const healed = [ALLY, {home: V(0, 0, 0), g: {position: rootNow().setY(0)}}];
  if (z < 0.3) { flash(0xffd0e6, to.clone().setY(3), 26 * (1 - z / 0.3), 1); lightPulse(0xff6fae, to, R, 1 - z / 0.3); }
  if (pk === "A") { const g = E.back(Math.min(1, z / 0.3)), fade = Math.max(0, 1 - Math.max(0, z - 1.2) / 0.5); if (fade > 0) for (let k = 0; k < 8; k++) { const m = solid("petal3", G_PETAL, k % 2 ? 0xff4f9e : 0xff86bd, 0.92 * fade); m.position.copy(to).setY(0.8); m.rotation.set(-0.5 + 0.2 * Math.sin(t * 3), k / 8 * 6.28 + z * 0.4, 0, "YXZ"); m.scale.setScalar(5 * g); }
    if (fade > 0) flash(0xffe0ee, to.clone().setY(1.5), 5 * g, fade);
    if (z < 0.5) ringA(0xffc0dc, to.clone().setY(0.6), R * easeOut(z / 0.5), 1 - z / 0.5, null, "thick");
    emit(t, {tb: land, n: 36, o: to.clone().setY(1.5), up: 0.6, flat: true, spd: [14, 22], drag: 2, life: [0.6, 1.0], s0: 1.2, s1: 0.4, c0: 0xffe86a, tex: "glow", seed: 510});
    healed.forEach((d, j) => { const c = d.g.position.clone(); emit(t, {tb: land + 0.1, n: 10, o: to.clone().setY(2), swirl: {c, w: 6, r0: 4, r1: 1}, dir: V(0, 1, 0), spd: [5, 9], life: [0.8, 1.2], s0: 1.6, s1: 0.8, c0: 0x7dffb0, tex: "plus", seed: 520 + j, stagger: 0.4}); }); }
  if (pk === "B") { healed.forEach((d, j) => { const c = d.g.position.clone().setY(9); for (let k = 0; k < 14; k++) { const ts = land + k * 0.02, u = (t - ts) / 0.7; if (u < 0 || u > 1) continue; const a = k / 14 * 6.28 + j, out = to.clone().add(V(Math.cos(a) * 9, 4, Math.sin(a) * 9)); const p = u < 0.4 ? to.clone().setY(1).lerp(out, easeOut(u / 0.4)) : out.clone().lerp(c, ease((u - 0.4) / 0.6)); sp("petal", true, k % 2 ? 0xff6fae : 0xffc0dc, 1.8, 0.95, p, a + t * 6); if (u > 0.92) flash(0xffc0dc, c, 4, 0.9); } });
    if (z < 0.5) ringA(0xff9ac8, to.clone().setY(0.4), R * easeOut(z / 0.5), 0.9 * (1 - z / 0.5), null, "thick"); }
  if (pk === "C") { if (z < 0.4) for (let k = 0; k < 16; k++) { const a = k / 16 * 6.28, el = (k % 3) * 0.35; beamA(0xffd0e6, to.clone().setY(1), to.clone().add(V(Math.cos(a) * Math.cos(el) * 30, 1 + Math.sin(el) * 30, Math.sin(a) * Math.cos(el) * 30)), 0.5 * (1 - z / 0.4), 0.8 * (1 - z / 0.4)); }
    if (z < 1.4) { const r = R * easeOut(Math.min(1, z / 0.4)); const d = am("bdome", G_DOME, 0xff6fae, 0.3 * (1 - Math.max(0, z - 0.6) / 0.8)); d.position.copy(to); d.scale.set(r, r, r); }
    healed.forEach((d, j) => emit(t, {o: d.g.position.clone().setY(3), t0: land + 0.2, t1: land + 1.4, rate: 20, life: [0.6, 1], dir: V(0, 1, 0), cone: 1.5, spd: [3, 6], s0: 1.2, c0: 0xffe0ee, tex: "star", seed: 530 + j, spin: 6})); }
  healed.forEach(d => { const c = d.g.position.clone(); if (z > 0.3 && z < 4.5) ringA(0xff6fae, c.clone().setY(0.4), 4 + 0.3 * Math.sin(t * 6), 0.8, null, "thick"); if (pk !== "C" && z > 0.2 && z < 1.4) beamA(0xff9ac8, c.clone().setY(0), c.clone().setY(16), 4.5, 0.1 * (1 - (z - 0.2) / 1.2));
    const w = z - 0.3; if (w > 0 && w < 0.8) txt("+20", "#7dffb0", c.clone().setY(14 + w * 4), 3.2, 1 - w / 0.8); });
};
DRAW.sleep = (t, kit, pk) => {
  const rel = TM.sleep.rel, d = EN[0], from = centre(kit, "OZ_Muzzle") || mouthNow(), to = midOf(d), arrive = rel + from.distanceTo(to) / TM.sleep.speed, head = topOf(d).add(V(0, -1.5, 0));
  if (t >= rel && t < rel + 0.15) { flash(0xb88cff, from, 6, 0.9); ringA(0xd9c4ff, from, 1 + (t - rel) * 20, 0.8 * (1 - (t - rel) / 0.15), fwdDir()); }
  const u = (t - rel) / (arrive - rel);
  if (u >= 0 && u < 1.2) { const p = from.clone().lerp(to, Math.min(1, u)); if (u < 1) { flash(0xd9c4ff, p, 2.2, 1); }
    for (let k = 0; k < 24; k++) { const uu = Math.min(1, u) - k * 0.025; if (uu < 0) break; const q = from.clone().lerp(to, uu), a = uu * 40 + (pk === "A" ? 0 : 0); const off = pk === "A" ? V(Math.cos(a) * 0.7, Math.sin(a) * 0.7, 0) : V(0, 0, 0); sp(pk === "B" && k % 5 === 0 ? "note" : "glow", pk !== "B" || k % 5, 0xb88cff, (pk === "B" && k % 5 === 0 ? 1.8 : 1.2) * (1 - k / 24), 0.9 * (1 - k / 24), q.add(off)); } }
  const w = t - arrive; if (w < 0) return;
  if (w < 0.3) { flash(0xd9c4ff, to, 14 * (1 - w / 0.3), 1); lightPulse(0xb88cff, d.home, 10, 1 - w / 0.3); }
  if (pk === "A") { emit(t, {tb: arrive, n: 22, o: head, spd: [3, 6], drag: 2.5, acc: V(0.6, 0.4, 0), life: [1.6, 2.4], s0: 2.5, s1: 6, c0: 0xb88cff, c1: 0x7a5ad8, tex: "smoke", add: false, op: 0.55, seed: 600, fadeIn: 0.1});
    for (let k = 0; k < 4; k++) { const ph = (w * 0.5 + k / 4) % 1, a = ph * 6 + k; txt("Z", "#e8dcff", head.clone().add(V(Math.cos(a) * 2 + ph * 2, 2 + ph * 7, Math.sin(a) * 2)), 1.6 + ph * 2.2, Math.min(1, ph * 4) * (1 - ph)); }
    for (let k = 0; k < 3; k++) { const a = t * 1.5 + k * 2.09; sp("star", true, 0xffe8a0, 1.4, 0.9, head.clone().add(V(Math.cos(a) * 3.5, 1.5, Math.sin(a) * 3.5)), t); } }
  if (pk === "B") { for (let k = 0; k < 3; k++) { const q = (w * 0.5 + k / 3) % 1; ringA(0xb88cff, to.clone(), 2 + q * 10, 0.8 * (1 - q), V(1, 0, 0.3)); ringA(0xd9c4ff, d.home.clone().setY(0.4), 2 + q * 9, 0.6 * (1 - q)); }
    emit(t, {o: head, t0: arrive, t1: 99, rate: 3, life: [1.6, 2.2], dir: V(0.3, 1, 0), cone: 0.6, spd: [2, 3], s0: 2, s1: 2.6, c0: 0xd9c4ff, tex: "note", add: false, op: 0.95, seed: 610}); }
  if (pk === "C") { const g = easeOut(Math.min(1, w / 0.3)); const b = am("night", G_SPH, 0x000000, 1); b.material.blending = THREE.NormalBlending; b.material.color.set(0x1a1040); b.material.opacity = 0.72; b.position.copy(head); b.scale.setScalar(4.5 * g);
    for (let k = 0; k < 10; k++) { const p = head.clone().add(V(rnd(k) * 6 - 3, rnd(k + 9) * 5 - 2.5, rnd(k + 4) * 6 - 3).multiplyScalar(g * 0.75)); sp("star", true, 0xffffff, 0.8 * (0.6 + 0.4 * Math.sin(t * 6 + k)), 0.95, p, t); }
    const moon = sp("glow", true, 0xfff2b0, 2.4 * g, 0.95, head.clone().add(V(2, 2.5, 1)));
    for (let k = 0; k < 3; k++) { const ph = (w * 0.45 + k / 3) % 1; txt("Z", "#e8dcff", head.clone().add(V(3 + ph * 2, 3 + ph * 6, 0)), 1.8 + ph * 2, Math.min(1, ph * 4) * (1 - ph)); } }
};
DRAW.sentry = (t, kit, pk) => {
  const rel = TM.sentry.rel, land = rel + TM.sentry.fly, open = land + TM.sentry.open, first = open + TM.sentry.first, rate = TM.sentry.rate, to = V(-8, 0, -18);
  const shots = []; for (let s = first; s < 3.4; s += rate) shots.push(s);
  if (t >= rel && t < land) emit(t, {o: () => rigPos(kit, "OT_Turret"), t0: rel, t1: land, rate: 40, life: [0.3, 0.5], spd: [0, 1], s0: 1.2, s1: 0.3, c0: 0xff8a2a, seed: 700});
  const z = t - land; if (z < 0) return;
  if (z < 0.3) { flash(0xffe2c0, to.clone().setY(2), 16 * (1 - z / 0.3), 1); ringA(0xffe2c0, to.clone().setY(0.3), 2 + 16 * easeOut(z / 0.3), 0.9 * (1 - z / 0.3), null, "thick"); }
  emit(t, {tb: land, n: 20, o: to.clone().setY(0.6), up: 0.4, flat: true, spd: [6, 12], drag: 2, acc: V(0, 1.5, 0), life: [0.8, 1.4], s0: 2.5, s1: 5, c0: 0xb8a888, add: false, op: 0.55, tex: "smoke", seed: 701});
  if (pk === "A") { emit(t, {tb: open, n: 24, o: to.clone().setY(0.5), flat: true, up: 1, spd: [6, 12], g: 30, life: [0.3, 0.6], s0: 0.7, s1: 0.2, c0: 0xffe2a0, tex: "spark", seed: 702, floor: 0.2}); if (t > open + 0.2) flash(Math.floor(t * 3) % 2 ? 0x7dff9a : 0xff8a2a, rigPos(kit, "OT_Head").add(V(0, 1.6, 0)), 1.6, 0.9); }
  if (pk === "B" && t > open) { const g = easeOut(Math.min(1, (t - open) / 0.25)); for (let k = 0; k < 6; k++) { const a = k / 6 * 6.28 + 0.5, b = (k + 1) / 6 * 6.28 + 0.5, r = 6 * g; beamA(0x5aa8ff, to.clone().add(V(Math.cos(a) * r, 0.4, Math.sin(a) * r)), to.clone().add(V(Math.cos(b) * r, 0.4, Math.sin(b) * r)), 0.25, 0.7 + 0.3 * Math.sin(t * 20 + k)); }
    const d = am("sdome", G_DOME, 0x5aa8ff, 0.12); d.position.copy(to); d.scale.set(6 * g, 6 * g, 6 * g); }
  if (pk === "C" && t > open && t < first) { const h = rigPos(kit, "OT_Head").add(V(0, 0.5, 0)); for (let k = 0; k < 7; k++) { const a = Math.sin(t * 4) * 0.8 + (k - 3) * 0.08 + Math.atan2(EN[0].home.x - to.x, EN[0].home.z - to.z); beamA(0xff3040, h, h.clone().add(V(Math.sin(a) * 40, -1.5, Math.cos(a) * 40)), 0.05, 0.35); } }
  shots.forEach((s, i) => { const w = t - s; const from = centre(kit, "OT_BarrelL") || rigPos(kit, "OT_Head"), tg = midOf(EN[0]); const fl = from.distanceTo(tg) / 220;
    if (pk === "B" && w > -0.2 && w < 0) flash(0xff8a2a, from, 4 * (1 + w / 0.2), 0.9);
    if (w < 0) return;
    if (w < 0.08) { flash(pk === "C" ? 0xff3040 : 0xffd08a, from, pk === "A" ? 7 : 4.5, 1); lightPulse(0xff8a2a, to, 8, 1 - w / 0.08); }
    if (pk === "C") { if (w < 0.12) { beamA(0xff3040, from, tg, 0.35, 0.95); beamA(0xffffff, from, tg, 0.12, 0.95); flash(0xff6070, tg, 4, 1); } }
    else if (w < fl) { const p = from.clone().lerp(tg, w / fl); if (pk === "B") { flash(0xff8a2a, p, 2.6, 1); beamA(0xff8a2a, from.clone().lerp(tg, Math.max(0, w / fl - 0.25)), p, 0.35, 0.8); } else { beamA(0xffe2a0, from.clone().lerp(tg, Math.max(0, w / fl - 0.35)), p, 0.22, 0.95); } }
    if (w >= fl && w < fl + 0.4) { const q = (w - fl) / 0.4; flash(pk === "B" ? 0xff8a2a : 0xffe2a0, tg, (pk === "B" ? 9 : 5) * (1 - q), 1); }
    emit(t, {tb: s + fl, n: pk === "B" ? 20 : 12, o: tg, spd: [5, 12], g: 25, drag: 1, life: [0.3, 0.6], s0: 0.7, s1: 0.2, c0: 0xffe2a0, c1: 0xff6a20, tex: "spark", seed: 710 + i, floor: 0.2});
    if (pk === "A") { emit(t, {tb: s, n: 1, o: from, dir: V(1, 1.2, 0.3), spd: [8, 9], g: 40, life: [0.5, 0.6], s0: 0.6, c0: 0xd8b04a, add: false, tex: "spark", seed: 730 + i, floor: 0.3}); emit(t, {tb: s, n: 3, o: from, up: 1, spd: [0.5, 1.5], acc: V(0, 2, 0), life: [0.6, 1], s0: 1, s1: 2.5, c0: 0x9aa3ad, add: false, op: 0.5, tex: "smoke", seed: 740 + i}); } });
};

// ---------- the page: 7 parts, Now + A / B / C on the picked animation ----------
const VFX_IDS = ["lantern", "sap", "portal", "bloom", "burst", "sleep", "sentry"];
const LEN = {lantern: 2.6, sap: 3.4, portal: 3.4, bloom: 4.6, burst: 2.8, sleep: 2.6, sentry: 3.4};
const VM2 = {};
for (const id of VFX_IDS) {
  const pick = ANIM[id][PICK[id]], now = ANIM[id].now;
  VM2[id] = {now: Object.assign({}, now, {len: LEN[id], notes: now.notes.concat(["Today's animation and today's effects, for comparison."])})};
  for (const k of ["A", "B", "C"]) VM2[id][k] = Object.assign({}, pick, PKG[id][k], {vfx: k, len: LEN[id], anim: pick.name, notes: NOTES[id][k].concat([`Body: your pick, ${pick.name}.`]), ref: pick.ref, shake: (pick.shake || [])});
}
VM = VM2;
MOVES = MOVES.filter(m => VFX_IDS.includes(m.id)).map(m => Object.assign({}, m, {len: LEN[m.id]}));
for (const m of MOVES) for (const k in VM[m.id]) VM[m.id][k].len = m.len;
PH.sap = [[0, 0.34, "Wind-up"], [0.34, 0.84, "Pod flies"], [0.84, 1.4, "Splat: the wall rises"], [1.4, 3.4, "The wall stands (8 s at the star)"]];
PH.portal = [[0, 0.3, "Press 1: end A opens"], [0.3, 1.6, "Run (placing the rift)"], [1.6, 2.2, "Press 2: end B opens"], [2.2, 3.4, "The rift is open (30 s)"]];
PH.bloom = [[0, 0.34, "Glow Pod Toss: wind-up"], [0.34, 0.71, "Pod flies"], [0.71, 3.71, "Zone (radius 27, 3 s)"], [3.71, 4.6, "Star: end pulse"]];
PH.burst = [[0, 0.34, "Wind-up"], [0.34, 0.79, "Bud flies"], [0.79, 1.6, "Burst: heal 20 + boost"], [1.6, 2.8, "Boost (4 s)"]];
PH.sleep = [[0, 0.3, "Wind-up"], [0.3, 0.6, "Dart flies"], [0.6, 2.6, "Target asleep (2.5 s)"]];
PH.sentry = [[0, 0.34, "Wind-up"], [0.34, 0.84, "Turret flies"], [0.84, 1.49, "Lands and opens"], [1.49, 3.4, "Fires every 0.5 s"]];
cur = 0; view = "fx";
window.FX_DIST = {lantern: 44, sap: 95, portal: 70, bloom: 62, burst: 40, sleep: 32, sentry: 40}; window.FX_Y = {sleep: 10, lantern: 8};
FOCUS.portal = [0, -10, 30]; FOCUS.sleep = [0, -44, 26];
window.HOOK_FX = (m, v, kit, t) => {
  if (!v.vfx) return null; // Now: today's effects (partFX)
  // the kit rigs and flights of the picked animation (partFX with the pick's flight paths); its own effects are not drawn
  partFX(m.id, kit, t, {fx: 1, name: v.anim, shake: v.shake, len: v.len});
  SHAKE = v.shake || [];
  if (m.id === "sleep") { REACT.sleep = [{d: EN[0], t0: 0.62, t1: 99}]; }
  return () => DRAW[m.id](t, kit, v.vfx);
};
