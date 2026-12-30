# Weaver Quests

A *Don't Starve Together* mod: the path from the first day to the end of the game, in three windows on screen. It runs only on the player's computer, so it joins any server. It speaks the game's 11 languages.

**Install:** subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3865114336). Or download this folder to `Don't Starve Together/mods/weaver_missoes` and turn it on in *Mods > Client Mods*. It is part of the Workshop Weaver ecosystem, but works on its own.

**Why these quests:** the research is in [guias/](guias/README.md), and the list of every step in [guias/ROUTES.md](guias/ROUTES.md).

## How it works

- **First days, then three paths.** The beginning is the same for everyone. When it ends, three paths open and go on side by side, each in its own color: **Survival** (yellow), **Base** (green) and **Bosses** (red). You can follow only one: the bosses are events apart.
- **Bosses in three routes.** Seasons, what each time of year brings; **Shadow** (purple), in the caves, up to the Umbral Abomination; **Lunar** (blue), on the surface, up to the Celestial Scion. Those are the game's two endings, and one does not rule out the other.
- **Optional.** What is not needed to move on shows up as optional.
- **The progress belongs to the character** ("Wolfgang's quests"), not to the world. The 18 characters also have steps of their own; the ones that need a skill from the tree are optional and say so. Day and season are estimates: nothing depends on them.
- **It checks itself off.** You crafted it, gathered it, wore it, there is a structure nearby, the creature died near you or left something on the ground that proves it. It even counts for a path that is still locked. What another player did far away, a click marks. What the player unmarks does not come back by itself.
- **Windows.** They sit in a row at the top; drag them by the title to another place. Hovering does nothing: one click wakes the window (and only that), another one outside puts it to rest. The arrows go through the stages, the bottom corner changes the size and `⌃` minimizes: what is left is the drawing of the path, with how many steps are missing. **−**, **+** and the opacity apply to all of them; at 100% the background is opaque. `N` minimizes everything and then brings back what was open.
- **Resources.** `+4 [picture] 0/4 Log`: in white, what is in your hands and in the backpack; in orange, how much of what is missing is around you, on the ground or to be harvested (trees and rocks only count if you have the tool). Hover to see how much there is in the chests.
- **Full screen.** The strip at the bottom of each window opens it: first days on top, three lanes below, and the bosses' lane splits into shadow and lunar. Clicking a square marks or unmarks it. With the mouse over it, the description opens in a side menu, on the opposite side: for bosses, what they drop, with the chance and what it is for; for the other quests, who to kill to get the material. That is where you restart the campaign and put the windows back in place.
- **Your goals.** A fourth window, only the player's, which starts minimized. `40 logs` counts what you have; `kill 5 spiders` counts kills; anything else is a reminder. While you type, a list shows what the text may be (gather, kill or craft): the arrows or the mouse choose, Enter saves the lit line. It understands plurals, articles and nicknames ("wood", "pig") in the 11 languages, and names from another language if written in full. The × deletes.

## Where to make changes (`scripts/weaver_missoes/`)

| File | What it has |
| --- | --- |
| `campanha.lua` | the steps, data only; the format is at the top. A new step goes into the window, the full screen and the detection with nothing else to do |
| `personagens.lua` | each character's steps, and which stage they go into |
| `drops.lua` | what each creature drops, what it is for and who drops each material. The amounts come from the game's tables |
| `jornada.lua` | progress per character, the routes, what is locked and each path's stage |
| `vigia.lua` | what checks itself off |
| `missoes.lua`, `fontes.lua` | the player's goals and the counting |
| `leitura.lua`, `apelidos.lua` | understands what the player writes. The nicknames are generated: change `guias/gerar_apelidos.py` |
| `sugestoes.lua` | the list that opens while they type |
| `perto.lua` | what is around and how much it yields for sure |
| `quadro.lua` | the four windows together: row, tooltip, zoom, opacity, key |
| `painel.lua` | one window |
| `tela.lua` | the full screen |
| `comum.lua` | colors of the paths, names, pictures and the grid of materials |
| `textos/<code>.lua` | translations; the key is the text in Portuguese |

In the hints, `[prefab]` becomes the name the game gives it in the player's language: use that instead of writing the name.

A step's identity is the name of the recipe, item, creature or picture. Moving a step to another stage does not lose progress; changing the name does.

The game does not tell a client mod what happens far from it: it only tags (`isdead`) the creatures loaded on screen. The Nightmare Werepig does not die, it runs away; that is why each boss also has `proof`, the items only it drops.

## Writing goals from outside the game

For AIs and scripts. Write `client_save/weaver_missoes_entrada.json` (in `Documents/Klei/DoNotStarveTogether/<account>/`); with a world open, the game reads it within 4 seconds.

```json
{
  "id": "2026-12-26T18:00",
  "by": "claude-code",
  "replace": true,
  "items": ["Find beefalo", { "item": "log", "n": 40 }, { "recipe": "heatrock" }, { "kill": "spider", "n": 5 }]
}
```

- The file can have one message or a list of them (`[ {…}, {…} ]`). Add to the list instead of writing over it: with the game closed, the previous message has not been read yet.
- `id`: any new text for each message. The same `id` is not read twice.
- They go into the "Your goals" window. Messages with `mission` or `world`, from the old format, are ignored.
- `replace`: replaces only what the same `by` had created and is still open. What the player wrote stays.
- The names of `item`, `recipe` and `kill` are the game's internal ones, in English.

The mouse wheel reaches the camera through a control of its own (`CONTROL_ZOOM_IN`), which does not go through the screens: `modmain.lua` holds the zoom while the mouse is over the active window.

Everything is kept in `client_save/weaver_missoes.json`; the lists from old versions, in `old_lists`, without showing in the game; the campaign's progress, in `camp.<character>.done`. Read it as much as you like (skip the header before the first `{`), but do not edit it: the game writes over it.

## For other mods

The `missoes` service is described in Workshop Weaver's `docs/ECOSYSTEM.md`.

## Publishing a version

With Steam open on the author's account:

1. Raise `version` in `modinfo.lua` and write what changed in `oficina/novidades.md`.
2. Commit.
3. `python oficina/publicar.py` checks and shows what will go; with `--enviar`, it publishes to the Workshop, tags the version in git and pushes to GitHub.

Only what the game uses goes to the Workshop (`modinfo.lua`, `modmain.lua`, icon, `images/`, `scripts/`). Its page is `oficina/`: one text per language in `pagina/`, the cover and the screenshots in `telas/`. If you only edited that, run the same command without changing the version. The item's number is in `oficina/item.json`: do not delete it, or the next upload creates another one.

The Workshop copy and a local one can be on together: only the first one works.

## Testing

In the [Workshop Weaver](https://github.com/C0ffiz/dst-workshop-weaver) folder: `python tests/game/run.py --mod weaver_missoes`. It runs the whole mod against the game's scripts, in the 11 languages. With `--render <folder>` it uses the game's own names, letters and pictures, and saves images of the screens; without it, the names are always in English and the widths are estimates, so run it with `--render` before publishing. After changing a step or a drop, generate the lists again: `python guias/gerar_rotas.py`. A sentence that should have been understood and was not: put it in `tests/frases.lua`.

The code, its comments and the texts it translates from are in Portuguese; the documentation is in English.
