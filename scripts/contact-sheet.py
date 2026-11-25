#!/usr/bin/env python3
"""Builds a single self-contained HTML contact sheet of every product screenshot
referenced from src/content/products/*.yaml, for review before deploy.

Usage: scripts/contact-sheet.py out.html
Publish: curl -X PUT -H "Authorization: Bearer $POMOI_TOKEN" --data-binary @out.html https://html.me.uk/t/<topic>/index.html
"""
import base64, html, io, re, sys
from datetime import datetime
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SCREENS = ROOT / "src/assets/screens"
PRODUCTS = ROOT / "src/content/products"

def field(text, key):
    m = re.search(rf"^{key}:\s*(.+)$", text, re.M)
    return m.group(1).strip().strip('"') if m else None

def encode(p, maxw=1400):
    im = Image.open(p).convert("RGB")
    if im.width > maxw:
        im = im.resize((maxw, round(im.height * maxw / im.width)), Image.LANCZOS)
    b = io.BytesIO(); im.save(b, "JPEG", quality=82, optimize=True)
    return base64.b64encode(b.getvalue()).decode()

cards = []
for y in sorted(PRODUCTS.glob("*.yaml")):
    t = y.read_text()
    shot = field(t, "screenshot")
    if not shot:
        continue
    p = SCREENS / shot
    name = field(t, "name"); note = field(t, "screenshotNote") or ""; alt = field(t, "screenshotAlt") or ""
    enabled = field(t, "enabled") != "false"
    if not p.exists():
        cards.append(f'<figure class="missing"><div class="eyebrow">{html.escape(name)}</div><p>missing: {shot}</p></figure>'); continue
    w, h = Image.open(p).size
    mtime = datetime.fromtimestamp(p.stat().st_mtime).strftime("%Y-%m-%d")
    cards.append(f'''<figure><div class="eyebrow">{html.escape(name)}{"" if enabled else " · disabled"}</div>
<img src="data:image/jpeg;base64,{encode(p)}" alt="{html.escape(alt)}">
<figcaption><b>{html.escape(shot)}</b> · {w}×{h} · file date {mtime}<br>{html.escape(alt)}{("<br><i>" + html.escape(note) + "</i>") if note else ""}</figcaption></figure>''')

title = "BeFeast portfolio · screenshot contact sheet"
out = Path(sys.argv[1])
out.write_text(f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{title}</title><style>
:root{{--navy:#163065;--blue:#2563eb;--paper:#f6f9ff;--ink:#182b4e;--muted:#73809a;--line:#dce4f1}}
body{{margin:0;background:var(--paper);color:var(--ink);font:14px/1.5 Archivo,Arial,sans-serif;padding:32px 40px 60px}}
h1{{font-size:32px;font-weight:650;letter-spacing:-1.2px;margin:0 0 6px}} p.lede{{color:var(--muted);margin:0 0 28px}}
.grid{{display:grid;grid-template-columns:repeat(auto-fill,minmax(520px,1fr));gap:24px}}
figure{{margin:0;background:#fff;border:1px solid var(--line);border-radius:7px;padding:14px}}
img{{width:100%;height:auto;border:1px solid var(--line);border-radius:4px;display:block}}
.eyebrow{{font-size:10px;font-weight:650;letter-spacing:2px;text-transform:uppercase;color:var(--navy);margin-bottom:10px;display:flex;align-items:center;gap:8px}}
.eyebrow:before{{content:'';width:6px;height:6px;border-radius:50%;background:var(--blue)}}
figcaption{{margin-top:10px;font-size:12px;color:var(--muted)}} figcaption b{{color:var(--ink);font-weight:550}}
.missing{{border-style:dashed;color:#ae3d45}}
</style></head><body><h1>{title}</h1><p class="lede">{len(cards)} screenshots · generated {datetime.now():%Y-%m-%d %H:%M} · these are the exact files that ship in the build</p>
<div class="grid">{"".join(cards)}</div></body></html>''')
print(out, out.stat().st_size)
