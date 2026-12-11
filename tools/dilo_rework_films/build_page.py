# Dilo Parts Rework films v0.1 page builder (MDA-639); v0.1.1 meta line (MDA-648)
# python3 -I tools/dilo_rework_films/build_page.py  ->  docs/mockups/dilo_rework_films_v0.1/index.html
# Videos / stills are copied into that folder separately (Dilo_rw_<part>_<X>_v0.1.mp4, game/<part>_<X>.jpg, now/<part>.jpg).
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "docs", "mockups", "dilo_rework_films_v0.1", "index.html")
sys.path.insert(0, HERE)
from page_data import PARTS

head = open(os.path.join(HERE, "page_head.html")).read()
body = """
<div class="wrap">
  <h1>Dilo Parts Rework</h1>
  <p class="lede">The three parts you picked new abilities for, each with <b>three new mecha part designs</b> built in Blender in the Dilo Kit v1.0 style (slate housings, silver trim, one glow colour), a <b>full body animation</b> and <b>effects made from things Roblox can draw</b>. Every film uses the real Dilo and Raptor at in-game size, and the timings match the server: Barb Nova rings 0.42 s and 0.82 s after the press, Antidote Blast jolts at 0.62 s, Venom Wake dashes at once and its trail lasts 5 s. Under each film: the same moment from the in-game camera, about 70 studs behind.</p>
  <ul class="map" id="map" aria-label="Parts"></ul>
  <div id="parts"></div>
  <div class="ask">
    <strong>Pick one per part</strong>
    <p>Reply with a letter for each, for example <b>Nova A, Blast B, Wake A</b>, or name what to change. Once you pick, I'll plan it, red-team it, then build the parts, animations and effects in game behind switches and send you in-game captures before anything is published.</p>
  </div>
  <p class="meta">Dilo Parts Rework films v0.1.1 · MDA-639 · Mecha Dino Arena · 10 Dec 2026 · v0.1.1 11 Dec 2026: Antidote Blast films re-rendered with every tag inside the frame and in front of the dinos (MDA-648) · Blender 5.3 EEVEE, 1080p 24 fps</p>
</div>
<script>
{
const P = __DATA__;
document.getElementById("map").innerHTML = P.map(p => `<li style="--c:${p.c}"><a href="#${p.id}"><i></i><b>${p.name}</b> was ${p.was}</a></li>`).join("");
document.getElementById("parts").innerHTML = P.map(p => `
 <section class="part" id="${p.id}" style="--c:${p.c}">
  <div class="phead">
   <div><h2>${p.name}</h2><p class="was">Replaces ${p.was} · ${p.slot}</p><p>${p.does}</p></div>
   <figure><img src="now/${p.id}.jpg" alt="${p.was} as it looks now" loading="lazy"><figcaption>Now: ${p.nowtxt}</figcaption></figure>
  </div>
  <div class="opts">${p.opts.map(o => `
   <article class="card" style="--c:${o.c || p.c}" id="${p.id}-${o.l}">
    <div class="vid"><video src="Dilo_rw_${p.id}_${o.l}_v0.1.mp4" ${o.l === "A" ? "autoplay " : ""}muted loop playsinline controls preload="metadata" aria-label="${o.name} in action"></video></div>
    <div class="body">
     <div class="head"><span class="letter">${o.l}</span><h3>${o.name}</h3>${o.rec ? '<span class="rec">recommended</span>' : ""}<span class="tag">${o.where}</span></div>
     <p class="k">PART</p><p class="t">${o.design}</p>
     <p class="k">ANIMATION</p><p class="t">${o.anim}</p>
     <p class="k">EFFECTS</p><p class="t">${o.fx}</p>
     ${o.game ? `<div class="game"><figure><img src="game/${p.id}_${o.l}.jpg" alt="${o.name} from the game camera" loading="lazy"><figcaption>${o.game}</figcaption></figure></div>` : ""}
    </div>
   </article>`).join("")}
  </div>
 </section>`).join("");
document.querySelectorAll("video").forEach(v => {
  const io = new IntersectionObserver(es => es.forEach(e => { if (e.isIntersecting) v.play().catch(()=>{}); else v.pause(); }), {threshold: .35});
  io.observe(v);
});
}
</script>
"""
os.makedirs(os.path.dirname(OUT), exist_ok=True)
open(OUT, "w").write(head + body.replace("__DATA__", json.dumps(PARTS, ensure_ascii=False)))
print("wrote", os.path.normpath(OUT))
