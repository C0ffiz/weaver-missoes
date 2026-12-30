# Guides

What the mod's quests stand on: research in guides and on the wiki, checked in the game's files (version 768999, after the October 2026 update). Done on 2026-12-28.

| File | What for |
| --- | --- |
| [ROUTES.md](ROUTES.md) | every stage and step, as they are in the mod. **Generated**: do not edit it, run `python guias/gerar_rotas.py` |
| [DROPS.md](DROPS.md) | what each boss and monster drops. **Generated** by the same script |
| [01-start-to-finish.md](01-start-to-finish.md) | what to do in each season, and why in this order |
| [02-shadow-route.md](02-shadow-route.md) | from the Nightmare Werepig to the Umbral Abomination |
| [03-lunar-route.md](03-lunar-route.md) | from the lunar island to the Celestial Scion |
| [04-bosses.md](04-bosses.md) | health, when they show up and the main things they drop |
| [05-characters.md](05-characters.md) | each one's own path |

In the texts, **[game]** marks what was confirmed in the code and **[guide]** what was only read in a guide or on the wiki and is worth testing.

## When the game changes

1. Read the notes at <https://kleiforums.com/game-updates/dst/>. Look for bosses, recipes, the word "quest" and changes to characters.
2. Run the mod's tests: they point out a recipe, item, creature or picture that no longer exists, and a drop that changed.
3. Fix `campanha.lua` or `personagens.lua`, then these guides, and generate `ROUTES.md` and `DROPS.md` again.

## Sources

**Klei's official notes**
- [From Beyond: Cursed Confrontation, part 1](https://kleiforums.com/game-updates/dst/736805-r2749/) (2026-06-11): Sanctum, Keystone, Waymark Compass
- [Part 2](https://kleiforums.com/game-updates/dst_ps4/02010000-r2820/) (2026-10-22): the end of the shadow story

**Shadow route**
- [Whisper of the House](https://www.whisperofthehouse.com/dont-starve-together), with the pages on the Sanctum, the ritual and the Queen. An independent site, the most complete one; everything that could be checked in the code matched
- Wiki: [Shadow Rift](https://dontstarve.wiki.gg/wiki/Shadow_Rift), [Ancient Fuelweaver](https://dontstarve.wiki.gg/wiki/Ancient_Fuelweaver), [Ancient Gateway](https://dontstarve.wiki.gg/wiki/Ancient_Gateway), [Shadowcraft Plinth](https://dontstarve.wiki.gg/wiki/Shadowcraft_Plinth), [Shrouded Queen](https://dontstarve.wiki.gg/wiki/Charlie/Shrouded_Queen)

**Lunar route**
- Wiki: [Lunar Island](https://dontstarve.wiki.gg/wiki/Lunar_Island), [Lunar Altars](https://dontstarve.wiki.gg/wiki/Lunar_Altars), [Crabby Hermit](https://dontstarve.wiki.gg/wiki/Crabby_Hermit), [Crab King](https://dontstarve.wiki.gg/wiki/Crab_King), [Moonstorm](https://dontstarve.wiki.gg/wiki/Moonstorm), [Celestial Champion](https://dontstarve.wiki.gg/wiki/Celestial_Champion), [Lunar Rift](https://dontstarve.wiki.gg/wiki/Lunar_Rift), [Grainy Transmission](https://dontstarve.wiki.gg/wiki/Grainy_Transmission), [Brightsmithy](https://dontstarve.wiki.gg/wiki/Brightsmithy), [W.A.R.B.O.T.](https://dontstarve.wiki.gg/wiki/W.A.R.B.O.T.), [Celestial Scion](https://dontstarve.wiki.gg/wiki/Celestial_Scion)

**Order of the bosses and the first year**
- [Gamer of Passion](https://gamerofpassion.com/dont-starve-together-boss-progression/) (12/2026): days and health; generic text, the numbers match the game
- [Players' discussion on Steam](https://steamcommunity.com/app/322330/discussions/0/2916598577629742483/) (2020): old, but from people who play
- [Progression Guide](https://dontstarve.wiki/en/guides/progression-guide/) and [EarlyGuides](https://earlyguides.pages.dev/dont-starve-together/walkthrough): generic, used only to check the seasons

**Characters**
- Wiki, each one's "Don't Starve Together" page, for example [Wolfgang](https://dontstarve.wiki.gg/wiki/Wolfgang/Don%27t_Starve_Together). DSTCraft: [Webber](https://www.dstcraft.com/character/webber) and [Woodie](https://www.dstcraft.com/character/woodie)
- WX-78 changed completely in 2026 and the wiki page is still the old one: what is here came from the code

No source gives a complete, current step by step of the whole game. The mod's order is a synthesis: what a step requires from the previous one comes from the code; when to do it, from the guides.
