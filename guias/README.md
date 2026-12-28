# Guias

O que sustenta as missões do mod: pesquisa em guias e na wiki, conferida nos arquivos do jogo (versão 768999, depois da atualização de outubro de 2026). Feito em 28/12/2026.

| Arquivo | Para quê |
| --- | --- |
| [ROTAS.md](ROTAS.md) | todas as fases e passos, como estão no mod. **Gerado**: não edite, rode `python guias/gerar_rotas.py` |
| [DROPS.md](DROPS.md) | o que cada boss e monstro larga. **Gerado** pelo mesmo script |
| [01-do-inicio-ao-fim.md](01-do-inicio-ao-fim.md) | o que fazer em cada estação, e por que nesta ordem |
| [02-rota-das-sombras.md](02-rota-das-sombras.md) | do Porcosomem à Abominação Umbral |
| [03-rota-lunar.md](03-rota-lunar.md) | da ilha lunar ao Herdeiro Celestial |
| [04-chefes.md](04-chefes.md) | vida, quando aparece e o principal que larga |
| [05-personagens.md](05-personagens.md) | o caminho próprio de cada um |

Nos textos, **[jogo]** marca o que foi confirmado no código e **[guia]** o que só foi lido em guia ou na wiki e vale testar.

## Quando o jogo mudar

1. Leia as notas em <https://kleiforums.com/game-updates/dst/>. Procure chefes, receitas, o nome "quest" e mudanças em personagem.
2. Rode os testes do mod: eles acusam receita, item, criatura ou figura que deixou de existir, e drop que mudou.
3. Corrija `campanha.lua` ou `personagens.lua`, depois estes guias, e gere `ROTAS.md` e `DROPS.md` de novo.

## Fontes

**Notas oficiais da Klei**
- [From Beyond: Cursed Confrontation, parte 1](https://kleiforums.com/game-updates/dst/736805-r2749/) (11/06/2026): Santuário, Pedra Angular, Bússola de Teletransporte
- [Parte 2](https://kleiforums.com/game-updates/dst_ps4/02010000-r2820/) (22/10/2026): o final da história das sombras

**Rota das sombras**
- [Whisper of the House](https://www.whisperofthehouse.com/dont-starve-together), com as páginas do Santuário, do ritual e da Rainha. Site independente, o mais completo; tudo o que deu para conferir no código bateu
- Wiki: [Shadow Rift](https://dontstarve.wiki.gg/wiki/Shadow_Rift), [Ancient Fuelweaver](https://dontstarve.wiki.gg/wiki/Ancient_Fuelweaver), [Ancient Gateway](https://dontstarve.wiki.gg/wiki/Ancient_Gateway), [Shadowcraft Plinth](https://dontstarve.wiki.gg/wiki/Shadowcraft_Plinth), [Shrouded Queen](https://dontstarve.wiki.gg/wiki/Charlie/Shrouded_Queen)

**Rota lunar**
- Wiki: [Lunar Island](https://dontstarve.wiki.gg/wiki/Lunar_Island), [Lunar Altars](https://dontstarve.wiki.gg/wiki/Lunar_Altars), [Crabby Hermit](https://dontstarve.wiki.gg/wiki/Crabby_Hermit), [Crab King](https://dontstarve.wiki.gg/wiki/Crab_King), [Moonstorm](https://dontstarve.wiki.gg/wiki/Moonstorm), [Celestial Champion](https://dontstarve.wiki.gg/wiki/Celestial_Champion), [Lunar Rift](https://dontstarve.wiki.gg/wiki/Lunar_Rift), [Grainy Transmission](https://dontstarve.wiki.gg/wiki/Grainy_Transmission), [Brightsmithy](https://dontstarve.wiki.gg/wiki/Brightsmithy), [W.A.R.B.O.T.](https://dontstarve.wiki.gg/wiki/W.A.R.B.O.T.), [Celestial Scion](https://dontstarve.wiki.gg/wiki/Celestial_Scion)

**Ordem dos chefes e primeiro ano**
- [Gamer of Passion](https://gamerofpassion.com/dont-starve-together-boss-progression/) (12/2026): dias e vida; texto genérico, os números conferem com o jogo
- [Discussão de jogadores no Steam](https://steamcommunity.com/app/322330/discussions/0/2916598577629742483/) (2020): antiga, mas de quem joga
- [Progression Guide](https://dontstarve.wiki/en/guides/progression-guide/) e [EarlyGuides](https://earlyguides.pages.dev/dont-starve-together/walkthrough): genéricos, usados só para conferir as estações

**Personagens**
- Wiki, página "Don't Starve Together" de cada um, por exemplo [Wolfgang](https://dontstarve.wiki.gg/wiki/Wolfgang/Don%27t_Starve_Together). DSTCraft: [Webber](https://www.dstcraft.com/character/webber) e [Woodie](https://www.dstcraft.com/character/woodie)
- WX-78 mudou por inteiro em 2026 e a página da wiki ainda é a antiga: o que está aqui veio do código

Nenhuma fonte dá um passo a passo completo e atual do jogo inteiro. A ordem do mod é uma síntese: o que um passo exige do anterior vem do código; a hora de fazer, dos guias.
