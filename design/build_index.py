"""Rebuilds the switcher bar in every design preview and the overview page (index.html).

Active designs:   design/previews/*.html
Rejected designs: design/previews/vyrazene/*.html

Run: python3 design/build_index.py
"""
import re
from pathlib import Path

ROOT = Path(__file__).parent / "previews"
REJ = ROOT / "vyrazene"

DESC = {
    "n2-nocni-terminal": "Terminál pro lidi v tmavém režimu, limetková.",
    "p2-bento-hravy": "Bento dlaždice s hravými barvami a obrysy.",
    "a2-dilna-skica": "Dílna + ručně kreslené poznámky ze Skici.",
    "l2-kalkulacka": "Interaktivní kalkulačka ceny s panelem shrnutí.",
    "x2-vysledky": "Ukazuje výsledek: Google, mobil, poptávka v e-mailu.",
    "a-dilna": "Teplý papír, signální oranžová, ceník jako tarif.",
    "b-noc": "Tmavý, limetková, moderní a technický.",
    "g-hravy": "Hravé barvy, samolepky, přátelský tón.",
    "l-sloupec": "Pevný boční panel s kontaktem, obsah vedle.",
    "m-skica": "Ručně kreslené čáry a poznámky, zvýrazňovač.",
    "n-terminal-lidi": "Terminál, ale srozumitelný pro každého.",
    "p-bento": "Mozaika dlaždic různých velikostí.",
    "o-studio-iii": "Elegance ve vínové a pudrové, Bodoni, vše na střed.",
    "r-pohyb-ii": "Animace, tenké písmo, šalvějová a kobaltová.",
    "s-krabice": "Web jako balík: kraftový papír, štítky, razítka.",
    "t-klid": "Klidná šalvějová v odstínech, zaoblené tvary.",
    "u-kontrast": "Černobílá s neonově růžovou, módní a výrazný.",
    "v-vykres": "Technický výkres: milimetrový papír, kóty, specifikace.",
    "w-balicek": "Karty, které se při scrollování skládají na sebe.",
    "x-ukazka": "Prodává ukázkou: hotový web klienta v prohlížeči.",
    "y-konverzace": "Celá stránka jako chat: otázky a odpovědi.",
    "z-zemity": "Olivová a terakota, organické tvary, motiv růstu.",
}
NEW = {"n2-nocni-terminal", "p2-bento-hravy", "a2-dilna-skica", "l2-kalkulacka", "x2-vysledky"}

NAV_RE = re.compile(r'<div (?:id="dnav" )?style="position:sticky;top:0;z-index:99;.*?← Přehled</a>.*?</div>', re.S)


def title_of(path):
    m = re.search(r"<title>(.*?)</title>", path.read_text(encoding="utf-8"))
    return m.group(1) if m else path.stem


def nav(current, active, prefix=""):
    links = "".join(
        f'<a href="{prefix}{p.name}" style="color:#fff;text-decoration:none;padding:4px 10px;border-radius:6px;'
        f'{"background:#444;" if p.stem == current else ""}">{title_of(p)}</a>'
        for p in active
    )
    return ('<div id="dnav" style="position:sticky;top:0;z-index:99;background:#000;color:#fff;'
            'font:14px system-ui,sans-serif;padding:8px 16px;display:flex;flex-wrap:wrap;gap:6px;align-items:center">'
            f'<a href="{prefix}index.html" style="color:#aaa;text-decoration:none;margin-right:10px">← Přehled</a>{links}</div>')


def inject(path, bar):
    s = path.read_text(encoding="utf-8")
    s = s.replace("<!--NAV-->", bar) if "<!--NAV-->" in s else NAV_RE.sub(lambda _: bar, s, count=1)
    path.write_text(s, encoding="utf-8")


active = sorted(p for p in ROOT.glob("*.html") if p.name != "index.html")
rejected = sorted(REJ.glob("*.html")) if REJ.exists() else []

for p in active:
    inject(p, nav(p.stem, active))
for p in rejected:
    inject(p, nav(p.stem, active, prefix="../"))

badge = ' <span style="background:#111;color:#fff;font-size:12px;padding:2px 8px;border-radius:99px;vertical-align:middle">nový</span>'
cards = "".join(
    f'<a href="{p.name}" style="display:block;border:1px solid #ddd;border-radius:12px;padding:24px;text-decoration:none;color:#111;background:#fff">'
    f'<b style="font-size:22px">{title_of(p)}</b>{badge if p.stem in NEW else ""}'
    f'<p style="margin:8px 0 0;color:#555">{DESC.get(p.stem, "")}</p></a>'
    for p in active
)
rej_links = " ".join(f'<a href="vyrazene/{p.name}" style="color:#777;margin-right:14px">{title_of(p)}</a>' for p in rejected)

(ROOT / "index.html").write_text(
    '<!doctype html><html lang="cs"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
    '<title>Webovna – návrhy vzhledu</title></head><body style="margin:0;font-family:system-ui,sans-serif;background:#f4f4f4">'
    '<div style="max-width:1000px;margin:0 auto;padding:48px 24px"><h1 style="margin:0 0 8px">Webovna – návrhy vzhledu</h1>'
    f'<p style="margin:0 0 32px;color:#555">{len(active)} aktivních návrhů. Stejný obsah, různý styl.</p>'
    f'<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(280px,1fr));gap:16px">{cards}</div>'
    f'<p style="margin:40px 0 0;color:#777;font-size:14px;line-height:2">Vyřazené: {rej_links}</p></div></body></html>',
    encoding="utf-8",
)
print(f"{len(active)} aktivních, {len(rejected)} vyřazených")
