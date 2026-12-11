# Troodon parts animations mockup builder v0.1 (Mecha Dino Arena). Assembles one self-contained page:
#   head.html (chrome) + three.js r128 (taken inline from docs/mockups/dilo_kit_options_v0.1.html, as the Dilo page)
#   + TROO (tools/troodon_generator.py --look B --json: the in-game TroodonModelData geometry)
#   + KIT (the in-game kit rows parsed from src/shared/TrooKitLooksV2.luau, the real piece list)
#   + app.js.
# Run: python3 -I tools/troodon_parts_anim_mockup/build.py [OUT]   (default docs/mockups/troodon_parts_anim_v0.1.html)
import json, os, re, subprocess, sys, tempfile
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
D = os.path.dirname(os.path.abspath(__file__))
VFX = "--vfx" in sys.argv  # v0.2: the VFX page (app.js + vfx.js): 7 abilities on the picked animations, Now / A / B / C effects
args = [a for a in sys.argv[1:] if not a.startswith("--")]
out = args[0] if args else os.path.join(ROOT, "docs", "mockups", "troodon_vfx_v0.1.html" if VFX else "troodon_parts_anim_v0.1.html")

def rows():
    src = open(os.path.join(ROOT, "src", "shared", "TrooKitLooksV2.luau"), encoding="utf-8").read()
    ver = re.search(r'M\.Version = "([^"]+)"', src).group(1)
    res = []
    for line in src.split("\n"):
        if not line.startswith('{"o'):
            continue
        s = line.strip().rstrip(",")
        s = re.sub(r"0x([0-9a-fA-F]+)", lambda m: str(int(m.group(1), 16)), s)
        s = s.replace("{", "[").replace("}", "]").replace("false", "null")
        s = re.sub(r"(?<![0-9])(-?)\.(\d)", r"\g<1>0.\2", s)
        res.append(json.loads(s))
    return ver, res

def troo():
    fd, tmp = tempfile.mkstemp(suffix=".json")
    os.close(fd)
    subprocess.run([sys.executable, "-I", os.path.join(ROOT, "tools", "troodon_generator.py"), "--look", "B", "--json", tmp],
                   check=True, stdout=subprocess.DEVNULL)
    s = open(tmp, encoding="utf-8").read().strip()
    os.remove(tmp)
    return s

def three():
    h = open(os.path.join(ROOT, "docs", "mockups", "dilo_kit_options_v0.1.html"), encoding="utf-8").read()
    i = h.index("<script>/* three.js r128")
    j = h.index("</script>", i)
    return h[i:j + len("</script>")]

kver, kit = rows()
head = open(os.path.join(D, "head.html"), encoding="utf-8").read()
app = open(os.path.join(D, "app.js"), encoding="utf-8").read()
if VFX:
    rep = [("<title>Troodon Parts Animations</title>", "<title>Troodon Ability Effects</title>"),
           ("A live 3D mockup of a game dinosaur, the Troodon, using each of its ten mecha parts. For every part you compare what the game does now with three new body animations and stronger effects, play or scrub the move, switch cameras including a player camera, and pick one.",
            "A live 3D mockup of the visual effects for seven of the Troodon's mecha abilities in a dinosaur game. For each ability you compare today's effects with three new, more dramatic effect packages on the picked animation, play or scrub, switch cameras and pick one."),
           ("<h1><span>Troodon</span> · parts animations, pick one per part", "<h1><span>Troodon</span> · ability effects, pick one per ability"),
           ("Same parts, same numbers, same timings. <b>Now</b> is what the game does today; <b>A / B / C</b> move the body with more weight and make the effects stronger. In <b>Player camera</b>, drag to aim like in game. Then tell me which parts feel too weak or passive for the new-abilities page.",
            "The 7 abilities you asked for, each on the animation you picked. <b>Now</b> is what the game shows today; <b>A / B / C</b> are new effects packages, all made from things Roblox can draw (particles, beams, trails, neon parts, lights). Same numbers, same timings. Use <b>0.3×</b> to see the details; in <b>Player camera</b>, drag to aim like in game."),
           ("moves { display: grid; grid-template-columns: repeat(5, minmax(0, 1fr));", "moves { display: grid; grid-template-columns: repeat(7, minmax(0, 1fr));"),
           ('<button class="btn" data-view="side" aria-pressed="true">Side</button>', '<button class="btn" data-view="fx" aria-pressed="true">Effect close-up</button><button class="btn" data-view="side" aria-pressed="false">Side</button>')]
    for a, b in rep:
        assert a in head, a
        head = head.replace(a, b)
    app = app + "\n" + open(os.path.join(D, "vfx.js"), encoding="utf-8").read()
page = (head + three() + "\n<script>\n"
        + "// TROO = TroodonModelData geometry (tools/troodon_generator.py --look B --json); KIT = TrooKitLooksV2 " + kver
        + " rows (src/shared/TrooKitLooksV2.luau, parsed by tools/troodon_parts_anim_mockup/build.py).\n"
        + "const TROO = " + troo() + ";\nconst KIT = " + json.dumps(kit, separators=(",", ":")) + ";\n"
        + app + "\n</script>\n</body>\n</html>\n")
open(out, "w", encoding="utf-8").write(page)
print(out, len(page), "kit rows", len(kit))
