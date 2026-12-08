# Herrera Kit v1.1 picks mockup builder: inlines img/*.jpg as data URIs into index.html
import base64, pathlib
D = pathlib.Path(__file__).resolve().parent
def uri(n): return "data:image/jpeg;base64," + base64.b64encode((D / "img" / n).read_bytes()).decode()
html = (D / "template.html").read_text(encoding="utf-8")
for f in sorted((D / "img").glob("*.jpg")):
    html = html.replace("{{" + f.stem + "}}", uri(f.name))
assert "{{" not in html, "unfilled image slot"
(D / "index.html").write_text(html, encoding="utf-8")
print("index.html", len(html))
