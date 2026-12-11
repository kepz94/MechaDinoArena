# Troodon effects films v0.1 page builder (MDA-651)
# python3 -I tools/troodon_vfx_films/build_page.py  ->  docs/mockups/troodon_vfx_films_v0.1/index.html
# Films are copied into that folder separately (Troo_rw_<id>_v0.1.mp4, rendered by its scripts/ on the PC: MDA_TrooKit).
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "docs", "mockups", "troodon_vfx_films_v0.1", "index.html")
sys.path.insert(0, HERE)
from page_data import FILMS
head = open(os.path.join(HERE, "page_head.html"), encoding="utf-8").read()
body = """
<div class="wrap">
  <h1>Troodon effects films</h1>
  <p class="lede">Your 7 effect picks, rendered in Blender on the real Troodon and kit, each on the animation you picked. The body is the page's own animation, frame by frame, and the timings are the server's. Everything shown is something Roblox can draw: particles, beams, trails, neon parts and lights.</p>
  <ul class="map" id="map" aria-label="Abilities"></ul>
  <div class="opts" id="films"></div>
  <div class="ask">
    <strong>All good?</strong>
    <p>Say <b>all good</b>, or name what to change per film. Then I'll plan it, red-team it and build the animations and effects in game behind switches, and send you in-game captures before anything is published.</p>
  </div>
  <p class="meta">Troodon effects films v0.1.1 · MDA-651 / MDA-652 · Mecha Dino Arena · 11 Dec 2026 · Blender 5.3 EEVEE, 1080p 24 fps</p>
</div>
<script>
{
const F = __DATA__;
document.getElementById("map").innerHTML = F.map(p => `<li style="--c:${p.c}"><a href="#${p.id}"><i></i><b>${p.name}</b> ${p.pick.split(" · ")[1]}</a></li>`).join("");
document.getElementById("films").innerHTML = F.map((p, i) => `
   <article class="card" style="--c:${p.c}" id="${p.id}">
    <div class="vid"><video src="Troo_rw_${p.id}_v0.1.mp4" ${i === 0 ? "autoplay " : ""}muted loop playsinline controls preload="metadata" aria-label="${p.name} film"></video></div>
    <div class="body">
     <div class="head"><h3>${p.name}</h3><span class="tag">effects ${p.pick}</span><span class="tag">body ${p.anim}</span></div>
     <p class="k">THE ABILITY</p><p class="t">${p.does}</p>
     <p class="k">WHAT YOU SEE</p><p class="t">${p.fx}</p>
     ${p.note ? `<p class="k">NOTE</p><p class="t">${p.note}</p>` : ""}
    </div>
   </article>`).join("");
document.querySelectorAll("video").forEach(v => {
  const io = new IntersectionObserver(es => es.forEach(e => { if (e.isIntersecting) v.play().catch(()=>{}); else v.pause(); }), {threshold: .35});
  io.observe(v);
});
}
</script>
"""
os.makedirs(os.path.dirname(OUT), exist_ok=True)
open(OUT, "w", encoding="utf-8").write(head + body.replace("__DATA__", json.dumps(FILMS, ensure_ascii=False)))
print("wrote", os.path.normpath(OUT))
