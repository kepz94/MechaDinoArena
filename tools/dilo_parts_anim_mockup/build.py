# Dilo parts animations mockup builder v0.1 (Mecha Dino Arena). Assembles one self-contained page:
#   head.html (chrome) + three.js r128 (taken inline from docs/mockups/dilo_kit_options_v0.1.html)
#   + DILO (tools/dilo_generator.py --look E --json: the in-game DiloModelData 1.14 geometry)
#   + KIT (the in-game kit rows parsed from src/shared/DiloKitLooksV2.luau, the real piece list)
#   + app.js.
# Run: python3 -I tools/dilo_parts_anim_mockup/build.py [OUT]   (default docs/mockups/dilo_parts_anim_v0.1.html)
import json, os, re, subprocess, sys, tempfile
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
D = os.path.dirname(os.path.abspath(__file__))
ANIM2 = "--anim2" in sys.argv  # v0.3: the picked rework parts' animation + VFX page (app.js + rework.js + anim2.js)
REWORK = "--rework" in sys.argv or ANIM2  # v0.2: the parts rework page (app.js + rework.js, raptor targets)
args = [a for a in sys.argv[1:] if not a.startswith("--")]
out = args[0] if args else os.path.join(ROOT, "docs", "mockups", "dilo_rework_anim_v0.1.html" if ANIM2 else "dilo_parts_rework_v0.1.html" if REWORK else "dilo_parts_anim_v0.1.html")

def rows():
    src = open(os.path.join(ROOT, "src", "shared", "DiloKitLooksV2.luau"), encoding="utf-8").read()
    ver = re.search(r'M\.Version = "([^"]+)"', src).group(1)
    res = []
    for line in src.split("\n"):
        if not line.startswith('{"d'):
            continue
        s = line.strip().rstrip(",")
        s = re.sub(r"0x([0-9a-fA-F]+)", lambda m: str(int(m.group(1), 16)), s)
        s = s.replace("{", "[").replace("}", "]").replace("false", "null")
        s = re.sub(r"(?<![0-9])(-?)\.(\d)", r"\g<1>0.\2", s)
        res.append(json.loads(s))
    return ver, res

def dilo():
    fd, tmp = tempfile.mkstemp(suffix=".json")
    os.close(fd)
    subprocess.run([sys.executable, "-I", os.path.join(ROOT, "tools", "dilo_generator.py"), "--look", "E", "--json", tmp],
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
if REWORK:
    head = (head.replace("<title>Dilo Parts Animations</title>", "<title>Dilo Parts Rework</title>")
            .replace("parts animations, pick one per part", "parts rework, pick one per part")
            .replace("Same parts, same numbers, same timings: only the body moves differently. <b>Now</b> is what the game does today.",
                     "New abilities for the 2 defense parts and Spring Jets. <b>Now</b> is what the part does today; A / B / C are new abilities against raptor targets."))
    rap = open(os.path.join(ROOT, "tools", "dilo_kit_mockup", "raptor.json"), encoding="utf-8").read().strip()
    app = app + "\n// ===== rework.js =====\nconst RAPTOR = " + rap + ";\n" + open(os.path.join(D, "rework.js"), encoding="utf-8").read()
if ANIM2:
    head = (head.replace("<title>Dilo Parts Rework</title>", "<title>Dilo Rework Animations</title>")
            .replace("parts rework, pick one per part", "rework animations + VFX, pick one per part")
            .replace("New abilities for the 2 defense parts and Spring Jets. <b>Now</b> is what the part does today; A / B / C are new abilities against raptor targets.",
                     "Your picks (Barb Nova, Antidote Blast, Venom Wake). A / B / C are animation + VFX packages; the ability is the same in all three. Use <b>0.3×</b> to see the details."))
    app = app + "\n// ===== anim2.js =====\n" + open(os.path.join(D, "anim2.js"), encoding="utf-8").read()
page = (head + three() + "\n<script>\n"
        + "// DILO = DiloModelData 1.14 geometry (tools/dilo_generator.py --look E --json); KIT = DiloKitLooksV2 " + kver
        + " rows (src/shared/DiloKitLooksV2.luau, parsed by tools/dilo_parts_anim_mockup/build.py).\n"
        + "const DILO = " + dilo() + ";\nconst KIT = " + json.dumps(kit, separators=(",", ":")) + ";\n"
        + app + "\n</script>\n</body>\n</html>\n")
open(out, "w", encoding="utf-8").write(page)
print(out, len(page), "kit rows", len(kit))
