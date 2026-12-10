import sys
src, newjs, out = sys.argv[1], sys.argv[2], sys.argv[3]
s=open(src).read()
new=open(newjs).read()
i0=s.index('const ENEMY = 0x9b2c22, ALLY = 0x2f8f6a;')
i1=s.index('// ---------- UI ----------')
body = "const __P = (() => {\n" + new.replace("const ENEMY = 0x9b2c22;","const ENEMY = 0x9b2c22, ALLY = 0x2f8f6a;") + "\nreturn {VM, MOVES};\n})();\nconst VM = __P.VM, MOVES = __P.MOVES;\n"
s = s[:i0] + body + s[i1:]
def rep(a,b,cnt=1):
    global s
    assert s.count(a)==cnt,(a[:80], s.count(a)); s=s.replace(a,b)
rep('look(mortarCannon, "mortar", "attack"); look(stompQuake, "stomp", "defense"); look(bellowSacs, "bellow", "health");\n  look(challengeBeacon, "chal", "defense"); look(leapRams, "leap", "speed"); look(shieldMane, "shield", "defense");',
    'look(mortarCannon, "mortar", "attack"); look(leapRams, "leap", "speed"); look(shieldMane, "shield", "defense"); // v0.3 kit: stomp / bellow / challenge swapped out')
rep('let side = "front", variant = "now"; // (v0.2: "now" opens the Mortar)','let side = "front", variant = "A";')
rep('let cur = 1, playing = true, speed = 1, view = "side", tt = 0; // v0.2: opens on the Mortar','let cur = 0, playing = true, speed = 1, view = "side", tt = 0;')
rep('cur = +b.dataset.i; variant = MOVES[cur].id === "tgrab" ? "A" : "now";','cur = +b.dataset.i; variant = "A";')
rep('<small style="color:${AREA[m.area][1]}">${m.id === "tgrab" ? "A picked · live" : "4 versions"}</small>','<small style="color:${AREA[m.area][1]}">3 options</small>')
rep('${VS[k].name}${VS[k].rec ? \' <span class="rec">· recommended</span>\' : ""}<small>${VS[k].sub}</small></button>`).join("");',
    '${VS[k].name}<small>${VS[k].sub}</small></button>`).join("") + \'<button class="btn go" id="pickBtn" style="margin-left:8px">Pick \' + variant + \' for \' + M().name + \'</button><span id="picks" class="lbl" style="margin-left:8px"></span>\';')
rep('rig.rotation.y = 0; rig.position.set(0, 0, 0);','rig.rotation.set(0, 0, 0); rig.position.set(0, 0, 0); rig.visible = true;')
rep('  updateEquip();\n  if (headOff)','  updateEquip(); if (window.afterEquip) window.afterEquip();\n  if (headOff)')
rep('goalPos = off; goalLook = goalPos.clone().add(new THREE.Vector3(-0.05, -0.12, -1).applyAxisAngle(UP, h));','goalPos = off.add(new THREE.Vector3(rig.position.x, 0, rig.position.z)); goalLook = goalPos.clone().add(new THREE.Vector3(-0.05, -0.12, -1).applyAxisAngle(UP, h));')
h0=s.index('<h1>'); h1=s.index('</header>')
s = s[:h0] + '<h1><span>Teno</span> · new parts, pick the look <span id="ver" style="color:var(--muted);font-size:.6em"></span></h1>\n    <p class="lede">Picked: Fault Line <b>B Rock Wave</b>, Drill Burrow <b>A Nose Dive</b>, 3rd Move <b>C Saw Claw</b> (replaces Shock Claws). v0.6: Rock Wave uses a low forefoot stamp (no rear-up), heavier effects on all three. Use 0.3×, the scrubber or the phase chips to stop on any frame, and <b>Player camera</b> to see it the way you will. Hit <b>Pick</b> on the one you want for each part.</p>\n  ' + s[h1:]
if '<title>Teno Move Animations</title>' in s: rep('<title>Teno Move Animations</title>','<title>Teno Parts Animations</title>')
rep('renderAll();\n\n// ---------- loop ----------','''const PICKS = {fault: "B", drill: "A", third: "C"};
function showPicks() { const p = MOVES.filter(m => PICKS[m.id]).map(m => m.name + " " + PICKS[m.id]).join(" · "); const el = document.getElementById("picks"); if (el) el.textContent = p ? "Picked: " + p : ""; }
document.addEventListener("click", e => { if (e.target.id !== "pickBtn") return; PICKS[M().id] = variant; showPicks();
  const txt = MOVES.map(m => m.name + ": " + (PICKS[m.id] ? PICKS[m.id] + " " + VM[m.id][PICKS[m.id]].name.split(" · ")[1] : "no pick")).join("\\n");
  try { navigator.clipboard.writeText(txt).catch(() => {}); } catch (_) {} });
const _ra = renderAll; renderAll = function () { _ra(); showPicks(); };
renderAll();

// ---------- loop ----------''')
rep('$("ver").textContent = "v" + ANIM_VERSION;','$("ver").textContent = "v0.6";')
open(out,'w').write(s)
print(len(s))
