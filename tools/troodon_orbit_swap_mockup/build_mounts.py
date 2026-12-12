# Troodon new parts MOUNT mockup builder v0.1 (Mecha Dino Arena): Orbit Pods (Back drum) + Swap Pod (Crest beacon) as kit rows at
# 3 mount spots each, next to the 10 live kit looks (mounts.json from mounts.py; run mounts.py first). np.js + np2.js on the engine.
# Assembles one self-contained page from the Troodon animations engine (tools/troodon_parts_anim_mockup: head.html, app.js,
# vfx.js, read only, not edited) + np.js (this folder). Same TROO / KIT / three.js sources as that page's build.py.
# Run: python3 -I tools/troodon_orbit_swap_mockup/build_mounts.py [OUT]   (default docs/mockups/troodon_part_mounts_v0.1.html)
import importlib.util, json, os, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ENG = os.path.join(ROOT, "tools", "troodon_parts_anim_mockup")
D = os.path.dirname(os.path.abspath(__file__))
out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "docs", "mockups", "troodon_part_mounts_v0.1.html")
src = open(os.path.join(ENG, "build.py"), encoding="utf-8").read()
src = src[:src.index("kver, kit = rows()")]  # only the helpers rows() / troo() / three()
ns = {"__file__": os.path.join(ENG, "build.py"), "__name__": "eng"}
sys.argv = [sys.argv[0]]
exec(compile(src, "eng_build", "exec"), ns)
kver, kit = ns["rows"]()
head = open(os.path.join(ENG, "head.html"), encoding="utf-8").read()
import re
head = head.replace("<title>Troodon Parts Animations</title>", "<title>Troodon Part Mounts</title>")
head = re.sub(r'<meta name="claude:search" content="[^"]*">', '<meta name="claude:search" content="A live 3D mockup of two new mecha parts on a game dinosaur, the Troodon: a revolver drum that fires orbiting pods and a head beacon that swaps places. Each part is shown at three mount spots next to the ten mecha parts it already has, with measured overlaps and gaps, the picked move playing, and a pick button per part.">', head)
head = re.sub(r"<h1><span>Troodon</span> · parts animations, pick one per part", "<h1><span>Troodon</span> · the new parts and where they mount", head)
head = re.sub(r'<p class="lede">.*?</p>', '<p class="lede">The Back drum and the Crest beacon as real kit parts, on the Troodon wearing all 10 parts it has today. Each part has 3 mount spots: <b>A</b> is where it sat in your pick, <b>B</b> and <b>C</b> are free spots. The table measures every current part against it (overlap, gap at rest, closest gap during your picked move and while running); red pieces are hits. Any 4 slotted parts can be worn together, so a mount has to clear all 10.</p>', head, count=1, flags=re.S)
head = head.replace("moves { display: grid; grid-template-columns: repeat(5, minmax(0, 1fr));", "moves { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr));")
app = open(os.path.join(ENG, "app.js"), encoding="utf-8").read()
vfx = open(os.path.join(ENG, "vfx.js"), encoding="utf-8").read()
np_ = open(os.path.join(D, "np.js"), encoding="utf-8").read() + "\n" + open(os.path.join(D, "np2.js"), encoding="utf-8").read()
MJ = json.load(open(os.path.join(D, "mounts.json"), encoding="utf-8")); kit = kit + MJ["rows"]; del MJ["rows"]
page = (head + ns["three"]() + "\n<script>\n"
        + "// TROO = TroodonModelData geometry (tools/troodon_generator.py --look B --json); KIT = TrooKitLooksV2 " + kver + " rows.\n"
        + "const TROO = " + ns["troo"]() + ";\nconst KIT = " + json.dumps(kit, separators=(",", ":")) + ";\nconst MOUNTS = " + json.dumps(MJ, separators=(",", ":")) + ";\n"
        + app + "\n" + vfx + "\nwindow.NP_PODS = 4;\n" + np_ + "\n</script>\n</body>\n</html>\n")
open(out, "w", encoding="utf-8").write(page)
print(out, len(page))
