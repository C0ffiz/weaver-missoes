# Weaver Missões

Mod de *Don't Starve Together*: o caminho do primeiro dia ao fim do jogo, em três janelas na tela. Roda só no computador do jogador: entra em qualquer servidor. Fala os 11 idiomas do jogo.

**Instalar:** assine na [Oficina Steam](https://steamcommunity.com/sharedfiles/filedetails/?id=3865114336). Ou baixe esta pasta para `Don't Starve Together/mods/weaver_missoes` e ligue em *Mods > Mods do cliente*. Faz parte do ecossistema do Workshop Weaver, mas funciona sozinho.

**Por que estas missões:** a pesquisa está em [guias/](guias/README.md), e a lista de todos os passos em [guias/ROTAS.md](guias/ROTAS.md).

## Como funciona

- **Primeiros dias, depois três caminhos.** O começo é igual para todos. Quando ele termina, abrem três caminhos que seguem lado a lado, cada um na sua cor: **Sobrevivência** (amarelo), **Base** (verde) e **Bosses** (vermelho). Dá para seguir só um: os bosses são eventos à parte.
- **Bosses em três rotas.** Estações, o que cada época traz; **Sombras** (roxo), nas cavernas, até a Abominação Umbral; **Lunar** (azul), na superfície, até o Herdeiro Celestial. São os dois finais do jogo, e um não exclui o outro.
- **Opcional.** O que não é preciso para avançar aparece como opcional.
- **Andamento do personagem** ("Missões Wolfgang"), não do mundo. Os 18 personagens têm também passos só deles; o que pede habilidade da árvore é opcional e avisa. Dia e estação são estimativas: nada depende deles.
- **Marca sozinho.** Fabricou, juntou, vestiu, há uma estrutura por perto, a criatura morreu perto ou deixou no chão algo que prova. Vale até para um caminho ainda trancado. O que outro jogador fez longe, o clique marca. O que o jogador desmarca não volta sozinho.
- **Janelas.** Ficam em fila no topo; arraste pelo título para outro lugar. Passar o mouse não faz nada: um clique ativa a janela (e só isso), outro fora dela a deixa parada. As setas passeiam pelas fases, o canto de baixo muda o tamanho e `⌃` minimiza: sobra o desenho do caminho, com quantos passos faltam. **−**, **+** e a opacidade valem para todas; a 100% o fundo é opaco. `N` minimiza tudo e depois devolve o que estava aberto.
- **Recursos.** `+4 [figura] 0/4 Tora`: em branco, o que está na mão e na mochila; em laranja, quanto do que falta está em volta, no chão ou para colher (árvore e pedra só entram se você tem a ferramenta). Passe o mouse para ver quanto há nos baús.
- **Tela cheia.** A faixa de baixo de cada janela a abre: primeiros dias em cima, três raias embaixo, e a dos bosses se abre em sombras e lunar. Clicar num quadrado marca ou desmarca. Com o mouse em cima, a descrição abre num menu lateral, do lado oposto: nos bosses, o que eles largam, com a chance e para que serve; nas outras missões, quem matar para conseguir o material. É lá que se recomeça a campanha e se devolvem as janelas ao lugar.
- **Seus objetivos.** Uma quarta janela, só do jogador, que começa minimizada. `40 toras` conta o que você tem; `matar 5 aranhas` conta mortes; o resto é lembrete. Enquanto você digita, uma lista mostra o que o texto pode ser (juntar, matar ou fabricar): as setas ou o mouse escolhem, o Enter guarda a linha acesa. Entende plural, artigo e apelido ("madeira", "porco") nos 11 idiomas, e nomes de outro idioma se escritos inteiros. O × apaga.

## Onde mexer (`scripts/weaver_missoes/`)

| Arquivo | O que tem |
| --- | --- |
| `campanha.lua` | os passos, só dados; o formato está no topo. Passo novo entra na janela, na tela cheia e na detecção sem mais nada |
| `personagens.lua` | os passos de cada personagem, e em que fase entram |
| `drops.lua` | o que cada criatura larga, para que serve e quem larga cada material. As quantidades vêm das tabelas do jogo |
| `jornada.lua` | andamento por personagem, as rotas, o que está trancado e a fase de cada caminho |
| `vigia.lua` | o que se marca sozinho |
| `missoes.lua`, `fontes.lua` | objetivos do jogador e contas |
| `leitura.lua`, `apelidos.lua` | entende o que o jogador escreve. Os apelidos são gerados: mude `guias/gerar_apelidos.py` |
| `sugestoes.lua` | a lista que abre enquanto ele digita |
| `perto.lua` | o que há em volta e quanto rende com certeza |
| `quadro.lua` | as quatro janelas juntas: fila, dica, zoom, opacidade, tecla |
| `painel.lua` | uma janela |
| `tela.lua` | a tela cheia |
| `comum.lua` | cores dos caminhos, nomes, figuras e a grade de materiais |
| `textos/<código>.lua` | traduções; a chave é o texto em português |

Nas dicas, `[prefab]` vira o nome que o jogo dá àquilo no idioma do jogador: use em vez de escrever o nome.

A identidade de um passo é o nome da receita, do item, da criatura ou da figura. Mudar um passo de fase não perde o andamento; trocar o nome, sim.

O jogo não conta a um mod de cliente o que acontece longe dele: ele só etiqueta (`isdead`) as criaturas que estão carregadas na tela. O Porcosomem do Pesadelo não morre, foge; por isso cada chefe tem também `proof`, os itens que só ele larga.

## Escrever objetivos de fora do jogo

Para IAs e scripts. Grave `client_save/weaver_missoes_entrada.json` (em `Documentos/Klei/DoNotStarveTogether/<conta>/`); com um mundo aberto, o jogo lê em até 4 segundos.

```json
{
  "id": "2026-12-26T18:00",
  "by": "claude-code",
  "replace": true,
  "items": ["Achar bífalos", { "item": "log", "n": 40 }, { "recipe": "heatrock" }, { "kill": "spider", "n": 5 }]
}
```

- O arquivo pode ter um recado ou uma lista deles (`[ {…}, {…} ]`). Acrescente à lista em vez de gravar por cima: com o jogo fechado, o recado anterior ainda não foi lido.
- `id`: qualquer texto novo a cada recado. O mesmo `id` não é lido duas vezes.
- Entram na janela "Seus objetivos". Recados com `mission` ou `world`, do formato antigo, são ignorados.
- `replace`: troca só o que o mesmo `by` tinha criado e ainda está em aberto. O que o jogador escreveu fica.
- Nomes de `item`, `recipe` e `kill` são os internos do jogo, em inglês.

A roda do mouse chega à câmera por um controle próprio (`CONTROL_ZOOM_IN`), que não passa pelas telas: `modmain.lua` segura o zoom enquanto o mouse está na janela ativa.

Tudo fica em `client_save/weaver_missoes.json`; as listas das versões antigas, em `old_lists`, sem aparecer no jogo; o andamento da campanha, em `camp.<personagem>.done`. Leia à vontade (pule o cabeçalho antes do primeiro `{`), mas não edite: o jogo grava por cima.

## Para outros mods

O serviço `missoes` está em `docs/ECOSYSTEM.md` do Workshop Weaver.

## Publicar uma versão

Com a Steam aberta na conta do autor:

1. Suba `version` em `modinfo.lua` e escreva o que mudou em `oficina/novidades.md`.
2. Faça o commit.
3. `python oficina/publicar.py` confere e mostra o que vai; com `--enviar`, publica na Oficina, etiqueta a versão no git e envia ao GitHub.

Só vai para a Oficina o que o jogo usa (`modinfo.lua`, `modmain.lua`, ícone, `images/`, `scripts/`). A página dela é `oficina/`: um texto por idioma em `pagina/`, a capa e as imagens em `telas/`. Editou só isso, rode o mesmo comando sem mudar a versão. O número do item fica em `oficina/item.json`: não apague, ou o próximo envio cria outro.

A cópia da Oficina e uma local podem ficar ligadas juntas: só a primeira trabalha.

## Testar

Na pasta do [Workshop Weaver](https://github.com/C0ffiz/dst-workshop-weaver): `python tests/game/run.py --mod weaver_missoes`. Roda o mod inteiro contra os scripts do jogo, nos 11 idiomas. Com `--render <pasta>` ele também confere as figuras e salva imagens das telas. Depois de mudar um passo ou um drop, gere as listas de novo: `python guias/gerar_rotas.py`. Frase que devia ser entendida e não foi: ponha em `tests/frases.lua`.
