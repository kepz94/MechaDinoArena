# Troodon new parts mockup builder v0.1 (Mecha Dino Arena): Orbit Pods + Swap Pod, look x animation x effect.
# Assembles one self-contained page from the Troodon animations engine (tools/troodon_parts_anim_mockup: head.html, app.js,
# vfx.js, read only, not edited) + np.js (this folder). Same TROO / KIT / three.js sources as that page's build.py.
# Run: python3 -I tools/troodon_orbit_swap_mockup/build.py [OUT]   (default docs/mockups/troodon_orbit_swap_v0.1.html)
import importlib.util, os, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ENG = os.path.join(ROOT, "tools", "troodon_parts_anim_mockup")
D = os.path.dirname(os.path.abspath(__file__))
out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "docs", "mockups", "troodon_orbit_swap_v0.1.html")
src = open(os.path.join(ENG, "build.py"), encoding="utf-8").read()
src = src[:src.index("kver, kit = rows()")]  # only the helpers rows() / troo() / three()
ns = {"__file__": os.path.join(ENG, "build.py"), "__name__": "eng"}
sys.argv = [sys.argv[0]]
exec(compile(src, "eng_build", "exec"), ns)
kver, kit = ns["rows"]()
head = open(os.path.join(ENG, "head.html"), encoding="utf-8").read()
import re
head = head.replace("<title>Troodon Parts Animations</title>", "<title>Troodon Orbit and Swap</title>")
head = re.sub(r'<meta name="claude:search" content="[^"]*">', '<meta name="claude:search" content="A live 3D mockup of two new mecha parts for a game dinosaur, the Troodon: Orbit Pods (glow pods circle it and pop on enemies that touch them) and Swap Pod (a thrown pod that swaps places with the dino it hits). For each part you mix three hardware looks, three body animations and three effects, play or scrub, switch cameras and pick a combination.">', head)
head = re.sub(r"<h1><span>Troodon</span> · parts animations, pick one per part", "<h1><span>Troodon</span> · Orbit Pods + Swap Pod: look, animation, effect", head)
head = re.sub(r'<p class="lede">.*?</p>', '<p class="lede">Your two picks from the new-parts sheet on the real Troodon. For each part, mix a <b>Look</b> (the hardware on the body), an <b>Animation</b> and an <b>Effect</b>: any of the 27 combinations plays. Dummies show what a hit does (POP, -10, knockback, SLOW, DAZED). Use <b>0.3×</b> for the details; in <b>Player camera</b>, drag to aim like in game. Press Pick when a combination is right.</p>', head, count=1, flags=re.S)
head = head.replace("moves { display: grid; grid-template-columns: repeat(5, minmax(0, 1fr));", "moves { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr));")
app = open(os.path.join(ENG, "app.js"), encoding="utf-8").read()
vfx = open(os.path.join(ENG, "vfx.js"), encoding="utf-8").read()
np_ = open(os.path.join(D, "np.js"), encoding="utf-8").read()
page = (head + ns["three"]() + "\n<script>\n"
        + "// TROO = TroodonModelData geometry (tools/troodon_generator.py --look B --json); KIT = TrooKitLooksV2 " + kver + " rows.\n"
        + "const TROO = " + ns["troo"]() + ";\nconst KIT = " + __import__("json").dumps(kit, separators=(",", ":")) + ";\n"
        + app + "\n" + vfx + "\n" + np_ + "\n</script>\n</body>\n</html>\n")
open(out, "w", encoding="utf-8").write(page)
print(out, len(page))
