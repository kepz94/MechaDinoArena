// ===== np2.js (Troodon new parts: the parts themselves + where they mount, v0.1) =====
// Kepu 2026-12-11 19:36: picks Orbit Pods = look B Back drum, animation B Flare, effect C Spore bulbs; Swap Pod = look C Crest
// beacon, animation B Overhand, effect B Warp streak; "now have to mockup the actual mecha part itself and how it will mount
// compared to whats already available for the troodon". The two parts are built as TrooKitLooksV2 rows (MOUNTS rows, made by
// tools/troodon_orbit_swap_mockup/mounts.py) at 3 mount spots each, drawn by the engine's own kit builder next to the 10 live
// kit looks. Fit at rest (MOUNTS.mounts[*].fit) is measured in mounts.py; the motion check below (the part's picked move and a
// run cycle) is measured here on box corners (approximate).
const MNT = MOUNTS.mounts;
for (const id in MNT) KIT_BY[MNT[id].key] = buildKit(MNT[id].key);
const PICK2 = {orbit: "BBC", swap: "CBB"};
const MSEL = {orbit: "A", swap: "A"};
const MPICK = {};
let MOUNT_C = null;
const MCAM = {orbitA: [-1, 0.9, -0.3, 11], orbitB: [-1, 0.8, 0.25, 11], orbitC: [-1, 0.3, -0.45, 10], swapA: [-0.8, 0.7, -1, 7.5], swapB: [-1, 0.55, -0.8, 7.5], swapC: [-1, 0.8, -0.5, 8.5]};
{ const orig = placeCam;
  placeCam = function (dt, snap) {
    if (view !== "mount" || !MOUNT_C) return orig(dt, snap);
    const d = MCAM[M().id + MSEL[M().id]], look = MOUNT_C.clone(), goal = look.clone().add(new THREE.Vector3(d[0], d[1], d[2]).normalize().multiplyScalar(d[3]));
    if (cam.fov !== 34) { cam.fov = 34; cam.updateProjectionMatrix(); }
    const k = snap ? 1 : 1 - Math.pow(0.0005, dt); camPos.lerp(goal, k); camLook.lerp(look, k);
    cam.position.copy(camPos); cam.lookAt(camLook);
  };
  const b = document.createElement("button"); b.className = "btn"; b.dataset.view = "mount"; b.setAttribute("aria-pressed", "false"); b.textContent = "Mount close-up";
  document.querySelector('[data-view="side"]').before(b);
  b.addEventListener("click", () => { view = "mount"; document.querySelector(".stage").classList.remove("phone"); document.querySelectorAll("[data-view]").forEach(y => y.setAttribute("aria-pressed", y === b)); pcHud(); });
  document.querySelectorAll("[data-view]").forEach(x => { if (x !== b) x.addEventListener("click", () => b.setAttribute("aria-pressed", "false")); });
}
let KIT_ON = true, BODY_ON = true;
const RED = new THREE.MeshLambertMaterial({color: 0xff2a2a, emissive: 0x661010});
const pieceWorld = p => new THREE.Vector3().setFromMatrixPosition(p.mesh.matrix);
const findPiece = (K, name) => K.pieces.find(p => p.name === name);
// effect start points: the drum's bulbs; the swap pod from the right hand (the Overhand throw)
{ const _lp = lookPos; lookPos = (L, tag) => (L && L.pos) ? L.pos(tag) : _lp(L, tag); }
function adapt(id, NK) {
  if (id === "orbit") return {pos: tag => pieceWorld(findPiece(NK, "OR_Bulb" + tag.slice(3)))};
  return {pos: () => new THREE.Vector3().setFromMatrixPosition(byName("ArmR_hand").mesh.matrix)};
}
function animNew(NK, id, t) {
  if (id === "orbit") {
    const R = NK.rigs.OR_Drum, a = 4 * Math.PI * easeOut(Math.max(0, Math.min(1, (t - 0.12) / 0.5))) + Math.max(0, t - 0.62) * 1.5;
    R.delta.makeRotationY(a);
    for (const p of NK.pieces) p.hide = /^OR_Bulb/.test(p.name) && t >= OR.rel;
  } else {
    for (const p of NK.pieces) p.hide = /^OW_Pod/.test(p.name) && t >= 0.06 && t < 1.6;
  }
}
function tint(K, on) {
  const f = on && MNT[M().id + MSEL[M().id]].fit.live[K.key];
  const names = new Set(f ? f.pieces : []);
  for (const p of K.pieces) p.mesh.material = names.has(p.name) ? RED : p.mat;
}
VM = {orbit: {[PICK2.orbit]: VM3.orbit[PICK2.orbit]}, swap: {[PICK2.swap]: VM3.swap[PICK2.swap]}};
window.HOOK_FX = (m, v, kit, t) => {
  REACT = {hits: [], sleep: [], stun: [], heal: []};
  SHAKE = (v.shake || []).concat(m.id === "orbit" ? ORB.pops.map(p => [p.t, 0.15]) : [[SWT.tS, 0.2]]);
  for (const k in NP_LOOKS) NP_LOOKS[k].g.visible = false;
  const NK = KIT_BY[MNT[m.id + MSEL[m.id]].key];
  for (const id in MNT) KIT_BY[MNT[id].key].g.visible = false;
  return () => {
    const hidden = m.id === "swap" && swapHidden(v.fxp, t);
    for (const k of KEYS_ALL) { const K = KIT_BY[k]; K.g.visible = KIT_ON && !hidden; if (K.g.visible) { placeKit(K); tint(K, true); } }
    animNew(NK, m.id, t); placeKit(NK); NK.g.visible = !hidden;
    { const c = new THREE.Vector3(); let n = 0; for (const p of NK.pieces) { c.add(pieceWorld(p)); n++; } if (n) MOUNT_C = c.divideScalar(n); }
    if (m.id === "swap" && t >= 0.06 && t < SW.rel) { // the beacon pops the pod up into the hands during the wind-up
      const from = pieceWorld(findPiece(NK, "OW_PodBody")), to = adapt("swap").pos(), u = easeOut(Math.min(1, (t - 0.06) / 0.2));
      const p = arcP(from, to, u, 1.4); const s = solid("swpod", G_BALL, HOTV, 1); s.position.copy(p); s.scale.set(0.45, 0.45, 0.7); flash(VIOLET, p, 3, 1);
      if (t < 0.14) flash(TEAL, from, 3, 1);
    }
    if (m.id === "swap" && t >= 1.6 && t < 1.9) flash(VIOLET, pieceWorld(findPiece(NK, "OW_PodBody")), 3 * (1 - (t - 1.6) / 0.3), 1);
    DRAW2[m.id](t, adapt(m.id, NK), v.fxp);
  };
};
{ const prev = window.HOOK_AFTER; window.HOOK_AFTER = (m, v, t) => { prev(m, v, t); if (!BODY_ON) dino.g.visible = false; }; }

// ---------- motion check: the part's picked move + a run cycle, closest distance to every live look (box corners) ----------
const MOTION = {};
const _bb = new THREE.Box3(), _pv = new THREE.Vector3();
function localPts(p, n) { const g = p.mesh.geometry; if (!g.boundingBox) g.computeBoundingBox(); const b = g.boundingBox, out = [];
  const st = n === 3 ? [0, 0.5, 1] : [0, 1];
  for (const a of st) for (const bq of st) for (const c of st) out.push(new THREE.Vector3(b.min.x + (b.max.x - b.min.x) * a, b.min.y + (b.max.y - b.min.y) * bq, b.min.z + (b.max.z - b.min.z) * c));
  if (n !== 3) out.push(b.getCenter(new THREE.Vector3())); return out; }
function poseFromSim(v, t) {
  const A = {}; for (const j of JN) A[j] = ST.spr[j].x.slice();
  if (v.spin) { const [a, b, d] = v.spin; const u = Math.max(0, Math.min(1, (t - a) / (b - a))); A.RootJoint[1] += d * E.out(u); }
  dino.yaw = 0; dino.pos.set(-ST.root.side.x, 0, -ST.root.fwd.x); dino.y = 0; poseDino(A);
  const lock = Math.max(-3, Math.min(3, restFeetY - feetMinY())); dino.y = -restFeetY + lock + Math.max(0, ST.root.up.x); poseDino(A);
}
function motionCheck(mid) {
  if (MOTION[mid]) return MOTION[mid];
  const M0 = MNT[mid], NK = KIT_BY[M0.key], id = M0.part;
  const newPts = NK.pieces.filter(p => !/^OR_Bulb|^OW_Pod/.test(p.name)).map(p => [p, localPts(p, 3)]);
  const live = {}; for (const k of KEYS_ALL) live[k] = KIT_BY[k].pieces.map(p => [p, localPts(p, 2)]);
  const res = {}; for (const k of KEYS_ALL) res[k] = {move: Infinity, run: Infinity};
  const measure = which => {
    placeKit(NK); for (const k of KEYS_ALL) placeKit(KIT_BY[k]);
    const NP = []; for (const [p, L] of newPts) for (const q of L) NP.push(q.clone().applyMatrix4(p.mesh.matrix));
    for (const k of KEYS_ALL) { let best = res[k][which];
      for (const [p, L] of live[k]) for (const q of L) { _pv.copy(q).applyMatrix4(p.mesh.matrix); for (const a of NP) { const d = a.distanceToSquared(_pv); if (d < best * best) best = Math.sqrt(d); } }
      res[k][which] = best; }
  };
  const runV = {keys: [[0, READY], [3, READY]], osc: RUN(0, 3, 2.6, 26)};
  for (const [v, len, which] of [[VM[id][PICK2[id]], M0.part === "orbit" ? OR.len : SW.len, "move"], [runV, 1.6, "run"]]) {
    resetSim(); let t = 0;
    while (t < len) { const t2 = t + 0.05; while (ST.t + 1e-9 < t2) stepSim(v, Math.min(1 / 120, t2 - ST.t)); t = t2; poseFromSim(v, t); for (const p of NK.pieces) p.hide = false; NK.rigs.OR_Drum && NK.rigs.OR_Drum.delta.identity(); measure(which); }
  }
  simV = null;
  for (const k in res) { res[k].move = +res[k].move.toFixed(2); res[k].run = +res[k].run.toFixed(2); }
  return (MOTION[mid] = res);
}

// ---------- UI ----------
const PARTN = {
  orbit: {design: ["Saddle plate with two straps and two lime spore vents at its back, a short post.", "The drum: steel, 1.2 studs wide and 0.5 tall, six dark flutes and two lime bands; it turns twice as it fires (0.12-0.62 s), then idles while the pods circle.", "Four bays in its top hold the lime bulbs (the pods, 4 at the ★ numbers) with pale tips; they leave on the Flare and come back when the part recharges.", "A pale cap on the top centre. 28 pieces, 1.2 wide x 1.15 tall at full size (1.02 wide on the hip at 0.85 size)."],
    pick: "look B Back drum · animation B Flare · effect C Spore bulbs"},
  swap: {design: ["Base plate with two side clamps, a steel housing.", "Two lenses on the front with pale rims: teal and violet (the two places).", "A cradle on top with the loaded swap pod (violet, glowing). With your Overhand pick the beacon pops the pod up into the hands in the wind-up (0.06-0.26 s), the arms throw it; a new pod glows back in at 1.6 s.", "A short mast with a glowing tip at the back. 13 pieces, 0.62 wide x 0.7 tall at full size."],
    pick: "look C Crest beacon · animation B Overhand · effect B Warp streak"},
};
function verdict(f, mo) {
  if (f.clash > 0) return ["Clash at rest", "#ff6b5b"];
  if (f.gap <= 0.02) return ["Touching at rest", "#ff6b5b"];
  const m = mo ? Math.min(mo.move, mo.run) : Infinity;
  if (m <= 0.05) return ["Touches when moving", "#ffb02e"];
  if (f.gap < 0.15 || m < 0.15) return ["Tight", "#ffd21a"];
  return ["Clear", "#7dff9a"];
}
renderAll = function () {
  const id = M().id; variant = PICK2[id]; simV = null; SW_PODFROM = null;
  const mid = id + MSEL[id], MM = MNT[mid], AR = AREA[M().area];
  $("ver").textContent = "v0.2";
  $("moves").innerHTML = MOVES.map((mm, i) => `<button class="tab" data-i="${i}" aria-pressed="${i === cur}">${mm.name}<small style="color:${AREA[mm.area][1]}">${MPICK[mm.id] ? "mount " + MPICK[mm.id] + " picked" : AREA[mm.area][0]}</small></button>`).join("");
  const summ = k => { const f = MNT[id + k].fit, bad = Object.values(f.live).filter(x => x.clash > 0 || x.gap <= 0.02); if (bad.length) return bad.map(x => (x.clash > 0 ? "clashes with " : "touches ") + x.name).join(", "); const near = Object.values(f.live).sort((a, b) => a.gap - b.gap)[0]; return `clear · ${near.gap} from ${near.name}`; };
  $("varRow").innerHTML = `<div class="row" style="width:100%"><span class="lbl" style="min-width:86px">Mount</span>` + ["A", "B", "C"].map(k => `<button class="var" data-mt="${k}" aria-pressed="${MSEL[id] === k}">${MNT[id + k].label}<small>${summ(k)}</small></button>`).join("") + `</div>` +
    `<div class="row" style="width:100%"><span class="lbl" style="min-width:86px">Show</span><button class="btn" data-tg="kit" aria-pressed="${KIT_ON}">The 10 current parts: ${KIT_ON ? "on" : "off"}</button><button class="btn" data-tg="body" aria-pressed="${BODY_ON}">Troodon body: ${BODY_ON ? "on" : "off"}</button><span class="note">Red = a current part's pieces the new part hits at this mount.</span></div>` +
    `<div class="row" style="width:100%"><button class="btn go" id="mtPick">Pick mount ${MSEL[id]} for ${M().name}</button><span class="lbl">${MPICK[id] ? "Picked: mount " + MPICK[id] : ""}</span></div>`;
  $("phases").innerHTML = PH[id].map(p => `<button class="ph" data-t="${p[0]}" aria-current="false"><i>${p[0].toFixed(2)}–${p[1].toFixed(2)} s</i>${p[2]}</button>`).join("");
  const f = MM.fit, mo = MOTION[mid];
  const rows = Object.entries(f.live).sort((a, b) => a[1].gap - b[1].gap).map(([k, x]) => { const m2 = mo && mo[k]; const [vt, col] = verdict(x, m2);
    return `<tr><td>${x.name}</td><td style="color:${col};font-weight:800">${vt}</td><td>${x.clash > 0 ? x.clash + "%" : "0"}</td><td>${x.gap}</td><td>${m2 ? m2.move : "…"}</td><td>${m2 ? m2.run : "…"}</td></tr>`; }).join("");
  $("info").innerHTML = `<div class="kind" style="color:${AR[1]}">${AR[0]} · ${M().name} · mount ${MSEL[id]}</div><h2>${MM.label}</h2><p class="note">${MM.why} Segment ${MM.seg}, size ${MM.scale}x, seated ${MM.lift} studs up so at most 1% sits inside the body (now ${f.inBody}%).</p>
    <div style="overflow-x:auto"><table class="cmp"><thead><tr><th>Current part</th><th>Fit</th><th>Overlap at rest</th><th>Gap at rest</th><th>Closest in the move</th><th>Closest running</th></tr></thead><tbody>${rows}</tbody></table></div>
    <p class="note">Studs on the x2 Troodon. Overlap and gap at rest: sampled every 0.04 studs. "In the move" (your picked animation) and "running" (a run cycle): box corners every 0.05 s, so they read a little wider than the real gap.</p>`;
  $("part").innerHTML = `<div class="kind" style="color:${AR[1]}">The part · your picks: ${PARTN[id].pick}</div><h2>${M().name}: the hardware</h2><ul>${PARTN[id].design.map(n => `<li>${n}</li>`).join("")}</ul><p class="note">Built as TrooKitLooksV2 rows (same row format and builder as the 10 live parts), so the picked mount goes into the game as is. Colours: steel / dark / pale like the live kit, lime for Orbit (the Bloom Tank lime), teal + violet for Swap.</p><p class="note">Picked mounts so far: ${MOVES.map(mm => mm.name + " " + (MPICK[mm.id] || "-")).join(" · ")}</p>`;
  if (!mo) setTimeout(() => { motionCheck(mid); if (M().id + MSEL[M().id] === mid) renderAll(); }, 60);
};
$("varRow").addEventListener("click", e => {
  const id = M().id;
  if (e.target.closest("#mtPick")) { MPICK[id] = MSEL[id]; const txt2 = "Troodon new parts v0.1 mounts:\n" + MOVES.map(mm => mm.name + ": " + (MPICK[mm.id] ? "mount " + MNT[mm.id + MPICK[mm.id]].label : "no pick")).join("\n"); try { navigator.clipboard.writeText(txt2).catch(() => {}); } catch (_) {} renderAll(); return; }
  const tg = e.target.closest("[data-tg]"); if (tg) { if (tg.dataset.tg === "kit") KIT_ON = !KIT_ON; else BODY_ON = !BODY_ON; renderAll(); return; }
  const b = e.target.closest("[data-mt]"); if (!b) return; MSEL[id] = b.dataset.mt; renderAll();
});
window.__mt = {MSEL, MPICK, MNT, MOTION, motionCheck, set(id, mt, t, camv) { cur = MOVES.findIndex(mm => mm.id === id); MSEL[id] = mt; window.__troo.set(id, PICK2[id], t, camv); renderAll(); variant = PICK2[id]; tt = t; playing = false; }, toggles(k, b) { KIT_ON = k; BODY_ON = b; renderAll(); }};
cur = 0; view = "mount"; document.querySelector(".stage").classList.remove("phone"); document.querySelectorAll("[data-view]").forEach(x => x.setAttribute("aria-pressed", x.dataset.view === view));
renderAll(); syncPlay(); pcHud();
