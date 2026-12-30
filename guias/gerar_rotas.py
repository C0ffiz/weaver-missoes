"""Escreve ROUTES.md (de campanha.lua e personagens.lua) e DROPS.md (de drops.lua e das tabelas do
jogo), em inglês: os nomes são os do jogo e os textos, as traduções de textos/en.lua.

    python guias/gerar_rotas.py ["pasta do Don't Starve Together"]
"""
import re
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = HERE.parent / "scripts" / "weaver_missoes"
GAME = Path(sys.argv[1] if len(sys.argv) > 1 else r"C:\Program Files (x86)\Steam\steamapps\common\Don't Starve Together")
TOKEN = re.compile(r'--[^\n]*|\s+|"((?:[^"\\]|\\.)*)"|([A-Za-z_]\w*)|(-?[\d.]+(?: / [\d.]+)?)|([{}=,])')
SEASON = {"autumn", "winter", "spring", "summer"}
ENGLISH = {k: v.replace('\\"', '"') for k, v in re.findall(r'^\s*\["((?:[^"\\]|\\.)*)"\] = "((?:[^"\\]|\\.)*)"', (DATA / "textos" / "en.lua").read_text(encoding="utf-8"), re.M)}


def tr(text):
    key = text.replace('"', '\\"')
    if key not in ENGLISH:
        raise SystemExit("sem tradução em textos/en.lua: " + text)
    return ENGLISH[key]


def load(name):
    """Só entende tabelas de dados: textos, números, true e listas."""
    return parse((DATA / name).read_text(encoding="utf-8").split("return", 1)[1])


def parse(text):
    toks = [m for m in TOKEN.finditer(text) if m.lastindex]
    pos = 0

    def value():
        nonlocal pos
        m = toks[pos]
        pos += 1
        if m[1] is not None:
            return m[1].replace('\\"', '"')
        if m[3]:
            over, _, under = m[3].partition(" / ")
            n = float(over) / float(under or 1)
            return int(n) if n == int(n) else n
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
    return {key.lower(): en for _, key, en, _ in pairs}


NAMES = game_names()
GAME_FILES = zipfile.ZipFile(GAME / "data" / "databundles" / "scripts.zip")
SPECIAL = {"transmute_opalpreciousgem": "opalpreciousgem", "wx78_backupbody": "wx78_backupbody"}


def name(prefab):
    return NAMES.get(SPECIAL.get(prefab, prefab), prefab)


def when(x):
    d = x.get("dia")
    days = f"day {d}" if isinstance(d, int) else f"days {d[0]} to {d[1]}" if d and len(d) == 2 else f"from day {d[0]}" if d else ""
    return ", ".join(p for p in (x.get("est") if x.get("est") in SEASON else "", days) if p)


def fill(text):
    return re.sub(r"\[([a-z0-9_]+)\]", lambda m: name(m[1]), tr(text) if text else "")


def line(p, who=None):
    if p.get("txt"):
        what = tr(p["txt"])
    elif p.get("kill"):
        what = "Defeat " + name(p.get("name") or p["kill"])
    elif p.get("have"):
        what = f"{p['n']} {name(p['have'])}" if p["n"] > 1 else name(p["have"])
    else:
        what = name(p["craft"])
    extra = [x for x in (who, "optional" if p.get("opt") else "", when(p)) if x]
    return f"- **{what}**{' (' + '; '.join(extra) + ')' if extra else ''}: {fill(p['dica'])}"


def phase(f, level, number=None):
    head = f"{'#' * level} {str(number) + '. ' if number else ''}{tr(f['nome'])}"
    info = ", ".join(x for x in (when(f), "optional stage" if f.get("opt") else "") if x)
    return [head, "", f"*{info}.* {fill(f['porque'])}" if info else fill(f["porque"]), "", *map(line, f["passos"]), ""]


def loot_tables():
    out = {}
    for file in GAME_FILES.namelist():
        if file.startswith("scripts/prefabs/") and file.endswith(".lua"):
            text = re.sub(r"--\[\[.*?\]\]", "", GAME_FILES.read(file).decode("utf-8", "replace"), flags=re.S)
            for table, rows in re.findall(r"SetSharedLootTable\(\s*['\"](\w+)['\"]\s*,\s*\{(.*?)\n\s*\}\s*\)", text, re.S):
                out[table] = [(a, float(b)) for a, b in re.findall(r"^\s*\{\s*['\"](\w+)['\"]\s*,\s*([\d.]+)", rows, re.M)]
    return out


def item(prefab):
    if prefab.endswith("_sketch"):
        return "Figure Sketch"
    return "Blueprint: " + name(prefab[: -len("_blueprint")]) if prefab.endswith("_blueprint") else name(prefab)


def drops(who, d, tables, away):
    """{item: "8", "6-7" ou "33%"}, a mesma conta de drops.lua"""
    sums = {}
    rows = [(m[0], 0, 1, m[1]) if chance else (m[0], m[1], m[-1], 1) for m, chance in d.get("mais", [])]
    for t in d.get("tabela", [who]):
        rows += [(i, int(c >= 1), 1, min(c, 1)) for i, c in tables.get(t, []) if i not in away]
    for i, low, high, chance in rows:
        a = sums.setdefault(i, [0, 0, 1])
        a[0], a[1], a[2] = a[0] + low, a[1] + high, a[2] * (1 - chance)
    return {i: f"{max(1, int((1 - miss) * 100 + .5))}%" if low == 0 else str(low) if low == high else f"{low}-{high}" for i, (low, high, miss) in sums.items()}


def write_drops():
    text = (DATA / "drops.lua").read_text(encoding="utf-8")
    # { "seda", chance = .25 } mistura lista e chave: separa antes de ler
    text = re.sub(r'\{ ("\w+"), chance = ([^}]+) \}', r"{ { \1, \2 }, true }", text)
    text = re.sub(r'\{ ("\w+", \d+(?:, \d+)?) \}', r"{ { \1 }, false }", text)

    def block(key):
        return parse(text.split(f"D.{key} = ", 1)[1])

    who, serve, away, tables = block("criaturas"), block("serve"), block("fora"), loot_tables()

    def why(i):
        w = serve.get(i)
        if i.endswith("_blueprint"):
            return "teaches the recipe."
        return "used to make " + ", ".join(map(name, w)) + "." if isinstance(w, list) else fill(w or "")

    out = ["# What each one drops", "", "Generated by `gerar_rotas.py` from `drops.lua` and the game's tables. Do not edit it here.",
           "`6-7` is six to seven; `33%`, the chance of dropping. **[game]**", "", "## Bosses", ""]
    small = ["## Monsters and animals", "", "Only the ones that give a material for some quest.", ""]
    for w, d in who.items():
        d = d or {}
        got = drops(w, d, tables, away)
        inside = drops(None, d["em"], tables, away) if "em" in d else {}
        if "bons" not in d:
            small.append(f"- **{name(w)}**: " + ", ".join(f"{n} {item(i)}" for i, n in got.items()))
            continue
        out += [f"### {name('moose1' if w == 'moose' else w)}", ""]
        if "titulo" in d:
            out += [tr(d["titulo"]) + ":", ""]
        out += [f"- **{item(i)}** ({got.get(i) or inside.get(i)}): {why(i)}" for i in d["bons"]]
        rest = [f"{n} {item(i)}" for i, n in got.items() if i not in d["bons"]]
        out += ["- " + ", ".join(rest)] if rest else []
        more = [f"{n} {item(i)}" for i, n in inside.items() if i not in d["bons"]]
        out += [f"- {name(d['em']['nome'])}: " + ", ".join(more)] if more else []
        out += ["- " + tr(d["nota"])] if "nota" in d else []
        out.append("")
    (HERE / "DROPS.md").write_text("\n".join(out + small) + "\n", encoding="utf-8", newline="\n")
    print(f"DROPS.md: {len(who)} criaturas")


def main():
    camp, people = load("campanha.lua"), load("personagens.lua")
    phases = {}
    out = ["# Routes", "", "Generated by `gerar_rotas.py` from `campanha.lua` and `personagens.lua`. Do not edit it here.",
           "Days and seasons are estimates.", ""]
    out += phase(camp["tronco"], 2)
    for lane in camp["trilhas"]:
        out += [f"## {tr(lane['nome'])}", ""]
        for route in lane.get("rotas") or [lane]:
            if route is not lane:
                out += [f"### {tr(route['nome'])}", ""]
            for i, f in enumerate(route["fases"], 1):
                phases[f["id"]] = f"{tr(route['nome'])}, {tr(f['nome'])}"
                out += phase(f, 3 if route is lane else 4, i)
    out += ["## Each character's steps", ""]
    for who in sorted(people, key=name):
        out += [f"### {name(who)}", ""]
        out += [line(p, phases[p["em"]]) for p in people[who]] + [""]
    (HERE / "ROUTES.md").write_text("\n".join(out), encoding="utf-8", newline="\n")
    print(f"ROUTES.md: {len(phases) + 1} fases, {len(people)} personagens")
    write_drops()


main()
