"""Escreve ROTAS.md a partir de campanha.lua e personagens.lua, com os nomes em português do jogo.

    python guias/gerar_rotas.py ["pasta do Don't Starve Together"]
"""
import re
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = HERE.parent / "scripts" / "weaver_missoes"
GAME = Path(sys.argv[1] if len(sys.argv) > 1 else r"C:\Program Files (x86)\Steam\steamapps\common\Don't Starve Together")
TOKEN = re.compile(r'--[^\n]*|\s+|"((?:[^"\\]|\\.)*)"|([A-Za-z_]\w*)|(-?[\d.]+)|([{}=,])')
SEASON = {"autumn": "outono", "winter": "inverno", "spring": "primavera", "summer": "verão"}


def load(name):
    """Só entende tabelas de dados: textos, números, true e listas."""
    text = (DATA / name).read_text(encoding="utf-8")
    toks = [m for m in TOKEN.finditer(text) if m.lastindex]
    pos = 1  # pula o "return"

    def value():
        nonlocal pos
        m = toks[pos]
        pos += 1
        if m[1] is not None:
            return m[1].replace('\\"', '"')
        if m[3]:
            return int(m[3])
        if m[2]:
            return m[2] == "true"
        table, items = {}, []
        while toks[pos][4] != "}":
            if toks[pos][2] and toks[pos + 1][4] == "=":
                key = toks[pos][2]
                pos += 2
                table[key] = value()
            else:
                items.append(value())
            if toks[pos][4] == ",":
                pos += 1
        pos += 1
        return table or items

    return value()


def game_names():
    with zipfile.ZipFile(GAME / "data" / "databundles" / "scripts.zip") as z:
        po = z.read("scripts/languages/portuguese_br.po").decode("utf-8").replace("\r\n", "\n")
    pairs = re.findall(r'msgctxt "STRINGS\.(NAMES|CHARACTER_NAMES)\.(\w+)"\nmsgid "(.*)"\nmsgstr "(.*)"', po)
    return {key.lower(): pt or en for _, key, en, pt in pairs}


NAMES = game_names()
SPECIAL = {"transmute_opalpreciousgem": "opalpreciousgem", "wx78_backupbody": "wx78_backupbody"}


def name(prefab):
    return NAMES.get(SPECIAL.get(prefab, prefab), prefab)


def when(x):
    d = x.get("dia")
    days = f"dia {d}" if isinstance(d, int) else f"dias {d[0]} a {d[1]}" if d and len(d) == 2 else f"a partir do dia {d[0]}" if d else ""
    return ", ".join(p for p in (SEASON.get(x.get("est"), ""), days) if p)


def fill(text):
    return re.sub(r"\[([a-z0-9_]+)\]", lambda m: name(m[1]), text)


def line(p, who=None):
    if p.get("txt"):
        what = p["txt"]
    elif p.get("kill"):
        what = "Derrotar " + name(p.get("name") or p["kill"])
    elif p.get("have"):
        what = f"{p['n']} {name(p['have'])}" if p["n"] > 1 else name(p["have"])
    else:
        what = name(p["craft"])
    extra = [x for x in (who, "opcional" if p.get("opt") else "", when(p)) if x]
    return f"- **{what}**{' (' + '; '.join(extra) + ')' if extra else ''}: {fill(p['dica'])}"


def phase(f, level, number=None):
    head = f"{'#' * level} {str(number) + '. ' if number else ''}{f['nome']}"
    info = ", ".join(x for x in (when(f), "fase opcional" if f.get("opt") else "") if x)
    return [head, "", f"*{info}.* {fill(f['porque'])}" if info else fill(f["porque"]), "", *map(line, f["passos"]), ""]


def main():
    camp, people = load("campanha.lua"), load("personagens.lua")
    phases = {}
    out = ["# Rotas", "", "Gerado por `gerar_rotas.py` a partir de `campanha.lua` e `personagens.lua`. Não edite aqui.",
           "Dias e estações são estimativas.", ""]
    out += phase(camp["tronco"], 2)
    for lane in camp["trilhas"]:
        out += [f"## {lane['nome']}", ""]
        for route in lane.get("rotas") or [lane]:
            if route is not lane:
                out += [f"### {route['nome']}", ""]
            for i, f in enumerate(route["fases"], 1):
                phases[f["id"]] = f"{route['nome']}, {f['nome']}"
                out += phase(f, 3 if route is lane else 4, i)
    out += ["## Passos de cada personagem", ""]
    for who in sorted(people, key=name):
        out += [f"### {name(who)}", ""]
        out += [line(p, phases[p["em"]]) for p in people[who]] + [""]
    (HERE / "ROTAS.md").write_text("\n".join(out), encoding="utf-8", newline="\n")
    print(f"ROTAS.md: {len(phases) + 1} fases, {len(people)} personagens")


main()
