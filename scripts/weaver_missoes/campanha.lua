-- A campanha, do primeiro dia ao fim do jogo. Só dados. De onde veio cada decisão: guias/.
--
-- tronco: o que todo mundo faz primeiro; enquanto não termina, os caminhos ficam trancados.
-- trilhas: três caminhos que seguem lado a lado. O dos bosses se divide em rotas, e cada
-- rota anda sozinha: estações, sombras e lunar.
-- Os passos de cada personagem estão em personagens.lua e entram nestas fases.
--
-- Cada passo se cumpre de um destes jeitos (ver vigia.lua), ou com um clique:
--   craft = receita            fabricou, tem na mão, veste ou há um por perto
--   have = item, n             juntou n na mão e na mochila
--   kill = criatura            ela morreu perto de você
--   proof = { itens }          ter ou ver no chão um deles prova que foi feito
--   near = { estruturas }      há uma por perto
--   cave = true                está numa caverna
-- O nome da receita, item, criatura ou figura é também a identidade do passo: não repita.
-- txt: nome do passo, quando o do item não basta; name: chave do nome da criatura, se for outra.
-- dica: por quê e como; [prefab] vira o nome que o jogo dá àquilo, no idioma do jogador.
-- alvo = { criaturas }: quem matar por este passo, quando os materiais da receita não dizem (drops.lua).
-- icon: figura do álbum do jogo. opt: não conta para terminar a fase.
-- Numa fase, opt = true só avisa que ela inteira é dispensável.
-- est e dia são ESTIMATIVAS, para o jogador saber a melhor hora; nada depende deles.
-- dia = 30 (por volta de), { 1, 8 } (de, até) ou { 71 } (a partir de). Conferidos na
-- versão 768999 com estações padrão: outono 20 dias, inverno 15, primavera 20, verão 15.

return {
    tronco = { id = "inicio", nome = "Primeiros dias", est = "autumn", dia = { 1, 8 },
        porque = "Ferramentas, luz e uma máquina. Sem isso a primeira noite mata.", passos = {
            { craft = "axe", dica = "Madeira é fogo, base e armadura." },
            { craft = "pickaxe", dica = "Quebre as pedras com veios dourados: o ouro faz a primeira máquina." },
            { craft = "torch", dica = "No escuro total você morre. Tenha uma antes da primeira noite.", dia = 1 },
            { have = "cutgrass", n = 20, dica = "Vira corda, armadilha e armadura." },
            { have = "twigs", n = 20, dica = "Entra em quase toda ferramenta." },
            { craft = "researchlab", dica = "Perto dela você aprende receitas novas." },
            { craft = "backpack", dica = "Mais espaço para carregar. Faça cedo." },
            { craft = "firepit", dica = "A base nasce em volta dela. Antes, ande pelo mapa e escolha um lugar com capim, gravetos, pedras e bífalos por perto." },
        } },

    trilhas = {
        { id = "sobrevivencia", nome = "Sobrevivência", fases = {
            { id = "status", nome = "Fome, vida e sanidade", est = "autumn", dia = { 3, 12 },
              porque = "Os três caem todo dia. Tenha um jeito de recuperar cada um.", passos = {
                { craft = "trap", alvo = { "rabbit" }, dica = "Fome: ponha numa toca de coelho e volte depois. É carne todo dia." },
                { craft = "healingsalve", dica = "Vida: cura 20. A glândula vem das aranhas; a cinza, de algo queimado." },
                { craft = "flowerhat", dica = "Sanidade: sobe aos poucos enquanto ela está na cabeça." },
                { craft = "tophat", opt = true, dica = "Sobe mais a sanidade e dura oito dias. Depois a magia pede uma." },
                { craft = "bedroll_straw", opt = true, dica = "Dormir à noite recupera vida e sanidade, mas gasta fome." },
            } },
            { id = "armas", nome = "Armas, armadura e luz", est = "autumn", dia = { 8, 20 },
              porque = "Os cães vêm atrás de você de tempos em tempos. Espere por eles armado.", passos = {
                { craft = "spear", dica = "A primeira arma de verdade." },
                { craft = "armorwood", dica = "Segura 80% do dano. Leve sempre uma de reserva." },
                { craft = "footballhat", dica = "Segura 80% do dano. A pele vem dos porcos." },
                { txt = "Entrar numa caverna", cave = true, icon = "cave_entrance", dica = "Quebre a pedra que tampa um buraco. Lá embaixo nascem as lâmpadas: pegue algumas e volte." },
                { craft = "lantern", dica = "Luz que não acaba: recarregue com lâmpadas das cavernas." },
                { craft = "minerhat", opt = true, dica = "Luz na cabeça, com as mãos livres para lutar. Pegue os vaga-lumes com uma rede." },
            } },
            { id = "frio", nome = "Frio", est = "winter", dia = { 15, 35 },
              porque = "No inverno você congela longe do fogo.", passos = {
                { craft = "heatrock", dica = "Esquente na fogueira e leve com você. No verão, esfrie na geladeira.", dia = 18 },
                { craft = "winterhat", dica = "Raspe a lã dos bífalos enquanto dormem. A seda vem das aranhas.", dia = 18 },
                { have = "log", n = 40, dica = "Fogo para o inverno inteiro.", dia = 20 },
                { craft = "hambat", dica = "Bate quase o dobro da lança, mas estraga: faça perto da luta." },
                { craft = "cane", opt = true, dica = "Andar 25% mais rápido. A presa vem da morsa, que só aparece no inverno." },
                { craft = "trunkvest_winter", opt = true, dica = "O casaco mais quente. No inverno, siga as pegadas na terra até o elefante peludo." },
            } },
            { id = "chuva", nome = "Chuva", est = "spring", dia = { 36, 55 },
              porque = "Molhado, você esfria, perde sanidade e a comida estraga.", passos = {
                { craft = "umbrella", dica = "Segura quase toda a chuva." },
                { craft = "rainhat", opt = true, dica = "Ajuda na chuva e deixa as mãos livres." },
                { craft = "raincoat", opt = true, dica = "Protege da chuva e deixa as mãos livres." },
            } },
            { id = "calor", nome = "Calor", est = "summer", dia = { 56, 70 },
              porque = "No verão você superaquece ao ar livre.", passos = {
                { craft = "strawhat", dica = "Um pouco de sombra. Simples, e já ajuda." },
                { craft = "coldfire", dica = "Uma fogueira que esfria. Fique perto dela de dia." },
                { craft = "featherfan", opt = true, dica = "Esfria o grupo inteiro de uma vez. As penas vêm da [moose1], na primavera." },
                { craft = "watermelonhat", opt = true, dica = "Refresca a cabeça até estragar." },
                { craft = "minifan", opt = true, dica = "Refresca enquanto você corre." },
            } },
            { id = "ruinas", nome = "Ruínas", dia = { 25, 60 },
              porque = "No fundo das cavernas está a melhor armadura comum. Quem já conhece o caminho vai no primeiro outono.", passos = {
                { txt = "Chegar às ruínas", icon = "ancient_altar", proof = { "thulecite_pieces", "thulecite" }, near = { "ancient_altar", "ancient_altar_broken" }, dica = "Leve luz, duas armaduras e comida que cura. A sanidade cai rápido lá dentro." },
                { have = "thulecite", n = 10, dica = "Quebre as estátuas e as paredes, e junte seis fragmentos em um." },
                { craft = "ruinshat", dica = "Só se faz na [ancient_altar], dentro das ruínas." },
                { craft = "armorruins", dica = "Segura 90% do dano. É a armadura das lutas longas." },
                { craft = "yellowamulet", opt = true, dica = "Ilumina e faz andar 20% mais rápido." },
                { craft = "multitool_axe_pickaxe", opt = true, dica = "Machado e picareta numa só, e mais forte que os dois." },
            } },
            { id = "forte", nome = "Equipamento forte", dia = { 40 },
              porque = "Com isto o mundo já não assusta, e os bosses ficam possíveis.", passos = {
                { craft = "nightsword", dica = "O dobro do dano da lança. Gasta sanidade." },
                { craft = "amulet", dica = "Se você morrer, ele traz você de volta." },
                { craft = "panflute", opt = true, dica = "Põe quem está em volta para dormir: a sua saída quando a luta aperta." },
                { craft = "saddle_basic", opt = true, dica = "Um bífalo domado corre, bate e apanha no seu lugar. Leva uns vinte dias." },
                { craft = "orangestaff", opt = true, dica = "Teletransporte curto, para fugir de golpes e cortar caminho." },
            } },
        } },

        { id = "base", nome = "Base", fases = {
            { id = "essencial", nome = "O essencial", est = "autumn", dia = { 5, 20 },
              porque = "Sem estas você não avança: quase toda receita boa passa por elas.", passos = {
                { craft = "researchlab2", dica = "Libera o resto das receitas de ciência: armas, armaduras, luz." },
                { craft = "treasurechest", dica = "Toupeiras, porcos e aranhas levam o que fica no chão." },
                { craft = "shovel", dica = "Arranque capim, mudas e moitas e replante perto de casa. Adube o que secar." },
            } },
            { id = "comida", nome = "Cozinha e comida", opt = true, est = "autumn", dia = { 8, 40 },
              porque = "Dá para viver sem, mas a fome deixa de ser problema.", passos = {
                { craft = "cookpot", dica = "Uma carne e três bagas viram almôndegas: muita comida por pouco." },
                { craft = "icebox", dica = "A comida dura o dobro. As engrenagens vêm dos robôs de xadrez." },
                { craft = "meatrack", dica = "Carne seca dura muito, cura e recupera sanidade." },
                { craft = "birdcage", dica = "O pássaro troca comida por sementes do que você quiser plantar." },
                { craft = "farm_plow_item", dica = "Cenoura, milho e batata em partes iguais: cada uma repõe o que a outra gasta.", est = "spring", dia = 37 },
                { craft = "beebox", dica = "Mel para curar e cozinhar. Pegue as abelhas com uma rede." },
                { craft = "mushroom_farm", dica = "Cogumelos perto de casa. Pede troncos vivos." },
            } },
            { id = "protecao", nome = "Magia e proteção", est = "winter", dia = { 21, 60 },
              porque = "Abre a magia, e salva a base dos cães, do raio e do fogo.", passos = {
                { craft = "researchlab4", dica = "Abre a magia. Pede uma cartola, tábuas e quatro coelhos.", dia = { 21, 26 } },
                { craft = "lightning_rod", dica = "Na primavera os raios põem fogo na base.", est = "spring", dia = 36 },
                { craft = "researchlab3", dica = "A magia mais forte. A gema roxa é uma vermelha com uma azul." },
                { craft = "firesuppressor", dica = "No verão a base pega fogo sozinha.", est = "summer", dia = 55 },
                { craft = "trap_teeth", opt = true, dica = "Uma fileira delas na entrada resolve o ataque dos cães sem você lutar." },
            } },
            { id = "mar", nome = "Barco e mar", dia = { 40, 70 },
              porque = "A rota lunar começa do outro lado do mar.", passos = {
                { craft = "seafaring_prototyper", dica = "Ensina a fazer barcos." },
                { craft = "boat_item", near = { "boat" }, dica = "Leve comida, luz e algo para se aquecer." },
                { craft = "oar", dica = "Faça dois: no meio do mar não há onde fazer outro." },
                { craft = "boatpatch", dica = "Um furo afunda o barco. Leve três." },
                { craft = "mast_item", opt = true, dica = "Com vento a favor você solta o remo." },
                { craft = "steeringwheel_item", opt = true, dica = "Aponte o barco e deixe a vela trabalhar." },
                { craft = "anchor_item", opt = true, dica = "Segura o barco no lugar enquanto você desce ou luta." },
            } },
            { id = "conforto", nome = "Conforto", opt = true, dia = { 30 },
              porque = "Nada aqui é preciso para viver. Faz a base virar casa.", passos = {
                { craft = "tent", dica = "Dormir nela cura bem mais que no saco de palha." },
                { craft = "coldfirepit", dica = "A fogueira fria que fica. Para o verão inteiro." },
                { craft = "saltbox", dica = "Guarda comida por mais tempo que a geladeira. O sal vem do mar." },
                { craft = "dragonflyfurnace", dica = "Esquenta e cozinha sem lenha. A [dragonfly] ensina, e dela vem a escama." },
            } },
        } },

        { id = "bosses", nome = "Bosses", rotas = {
            { id = "estacoes", nome = "Estações", fases = {
                { id = "inverno", nome = "Primeiro inverno", est = "winter", dia = { 21, 35 },
                  porque = "O primeiro vem até você. Lute longe da base para não perder nada.", passos = {
                    { kill = "deerclops", proof = { "deerclops_eyeball", "chesspiece_deerclops_sketch" }, dica = "4.000 de vida. Só vem no inverno e derruba tudo: lute longe da base.", dia = 30 },
                    { craft = "eyebrellahat", dica = "Feito com o olho dele. Protege da chuva da primavera e do sol do verão." },
                    { kill = "klaus", opt = true, proof = { "chesspiece_klaus_sketch" }, dica = "10.000 de vida, e levanta mais forte. No inverno surge um saco pelo mapa: use nele uma galhada de cervo e ele vem.", dia = { 22, 35 } },
                    { kill = "sharkboi", opt = true, proof = { "chesspiece_sharkboi_sketch" }, dica = "8.000 de vida. Aparece quando você pesca no gelo do mar, no inverno. Vencido, vira vendedor." },
                } },
                { id = "gemas", nome = "Gemas e mel", dia = { 36, 70 },
                  porque = "Os dois primeiros esperam no mapa o ano todo: vá quando estiver pronto. As gemas abrem a magia antiga.", passos = {
                    { kill = "dragonfly", proof = { "dragon_scales", "chesspiece_dragonfly_sketch" }, dica = "27.500 de vida, no deserto. Vá com o grupo: dá pelo menos uma gema de cada cor.", dia = { 40, 55 } },
                    { kill = "beequeen", proof = { "chesspiece_beequeen_sketch", "hivehat" }, dica = "22.500 de vida. Bata na colmeia gigante para ela sair. Ensina a embrulhar itens.", dia = { 45, 60 } },
                    { craft = "bundlewrap", dica = "O que está embrulhado não estraga. Leve comida pronta para as lutas longas." },
                    { kill = "moose", name = "moose1", opt = true, proof = { "chesspiece_moosegoose_sketch" }, est = "spring", dia = { 36, 55 }, dica = "6.000 de vida. Faz ninho no mapa e só aparece na primavera." },
                    { kill = "eyeofterror", opt = true, proof = { "chesspiece_eyeofterror_sketch", "eyemaskhat" }, dica = "5.000 de vida, e mais a cada dia que passa. Ache o [terrarium] num baú e ligue à noite." },
                    { kill = "antlion", opt = true, proof = { "chesspiece_antlion_sketch" }, est = "summer", dia = { 56, 70 }, dica = "6.000 de vida, no deserto. Só aparece no verão." },
                } },
                { id = "segundo_ano", nome = "Segundo ano", est = "autumn", dia = { 71, 100 },
                  porque = "Um novo gigante no outono, e os dois mais trabalhosos para quando sobrar tempo.", passos = {
                    { kill = "bearger", proof = { "bearger_fur", "chesspiece_bearger_sketch" }, dica = "6.000 de vida. Só vem no outono, a partir do segundo ano. Lute longe da base.", dia = { 75, 80 } },
                    { craft = "beargervest", opt = true, dica = "Esquenta e segura a fome ao mesmo tempo." },
                    { kill = "malbatross", opt = true, proof = { "chesspiece_malbatross_sketch", "malbatross_beak" }, dica = "5.000 de vida, no mar, perto dos cardumes." },
                    { kill = "toadstool", opt = true, proof = { "chesspiece_toadstool_sketch", "shroom_skin" }, dica = "52.500 de vida, nas cavernas. O mais duro de todos: só com o grupo." },
                } },
            } },

            { id = "sombras", nome = "Sombras", fases = {
                { id = "porcosomem", nome = "Pedra e chave", dia = { 36, 60 },
                  porque = "Os dois vivem embaixo da terra. Um ensina a armadura, o outro guarda a chave.", passos = {
                    { kill = "daywalker", proof = { "chesspiece_daywalker_sketch", "armordreadstone_blueprint", "dreadstonehat_blueprint" }, dica = "10.000 de vida, preso nas cavernas. Quebre os três pilares para soltá-lo: deles sai [dreadstone]. Ele ensina a próxima armadura." },
                    { craft = "armordreadstone", alvo = { "daywalker" }, dica = "Conserta-se sozinha, gastando a sua sanidade. O [horrorfuel] que ele larga dá para uma." },
                    { kill = "minotaur", proof = { "minotaurhorn", "atrium_key", "chesspiece_minotaur_sketch" }, dica = "10.000 de vida, no labirinto das ruínas. Guarda a chave do átrio." },
                } },
                { id = "tecelao", nome = "O Tecelão", est = "summer", dia = { 56, 75 },
                  porque = "Ele pede uma chave, oito fósseis e um coração. Vencê-lo abre o resto da rota.", passos = {
                    { txt = "Completar as 3 estátuas de mármore", icon = "sculpture_knightbody", dica = "Leve cada pedaço solto pelo mapa até a estátua quebrada dele. Elas valem o coração, mais tarde." },
                    { have = "shadowheart", n = 1, dica = "É o coração que o Tecelão pede. Na lua nova as três estátuas viram peças sombrias: vença as três na mesma noite.", dia = 61 },
                    { have = "fossil_piece", n = 8, dica = "Quebre as estalagmites das cavernas." },
                    { kill = "stalker_atrium", proof = { "thurible" }, dica = "16.000 de vida. À noite, no átrio: a chave no portão, o esqueleto montado e o coração.", dia = { 62, 75 } },
                } },
                { id = "fendas_sombrias", nome = "Fendas sombrias", dia = { 70, 95 },
                  porque = "A vitória chama a [charlie_hand]. As fendas dela dão o equipamento das sombras.", passos = {
                    { have = "dreadstone", n = 5, dica = "É o que a [charlie_hand] pede. Sai dos pilares do [daywalker]." },
                    { txt = "Abrir as fendas sombrias", icon = "shadowrift_portal", near = { "shadowrift_portal" }, dica = "Entregue as cinco pedras à [charlie_hand], no átrio. A primeira fenda abre uns cinco dias depois, nas cavernas." },
                    { have = "horrorfuel", n = 9, dica = "Vem dos monstros de tinta, que saem em trio das fissuras. Deles vem também o tecido." },
                    { craft = "shadow_forge_kit", dica = "Faça na [ancient_altar] inteira. É a bancada do equipamento das sombras." },
                    { craft = "voidclothhat", dica = "Junto com a túnica, fica mais forte a cada golpe." },
                    { craft = "armor_voidcloth", dica = "A outra metade do conjunto. Resiste ao dano dos monstros das fendas." },
                    { craft = "voidcloth_scythe", opt = true, dica = "Arma das fendas. Também colhe tudo em volta de uma vez." },
                } },
                { id = "santuario", nome = "O Santuário", dia = { 85, 110 },
                  porque = "Um cofre antigo embaixo do mar guarda a peça que falta para o final.", passos = {
                    { txt = "Chegar ao Santuário", icon = "oceanwhirlbigportal", proof = { "vault_compass" }, near = { "vault_teleporter" }, dica = "Entre com o barco no [oceanwhirlbigportal]. O barco se perde: leve corda para sair, comida e luz." },
                    { have = "vault_key", n = 1, dica = "Junte os quatro pulsos, passe pela sala dos saltos e empurre os quatro besouros nos encaixes. Ela só existe nas cavernas: não tente levar para cima." },
                    { have = "shadowheart_infused", n = 1, dica = "Dê um [shadowheart] a um [chest_mimic_revealed] das ruínas e mate-o logo. Com este, o Tecelão luta do seu lado." },
                } },
                { id = "ritual", nome = "O ritual", dia = { 100 },
                  porque = "Entregue a [vault_key] à [charlie_hand], junte três oferendas e termine a história das sombras.", passos = {
                    { kill = "rocky_boss_shadow", proof = { "atrium_ritual_organ_rocky", "chesspiece_rockyboss_shadow_sketch" }, dica = "5.000 de vida. Leve o Tecelão amigo até o [rocky_boss], na planície de pedra: ele o corrompe, e a oferenda sai dele." },
                    { kill = "bat_boss_shadow", proof = { "atrium_ritual_organ_bat", "chesspiece_batboss_shadow_sketch" }, dica = "3.000 de vida. O [bat_boss] mora na caverna dos morcegos e se divide no meio da luta." },
                    { kill = "worm_boss_shadow", proof = { "atrium_ritual_organ_worm", "chesspiece_wormboss_shadow_sketch" }, dica = "6.000 de vida. O [worm_boss] vem num ataque de vermes. Explosivo na boca dele o deixa tonto." },
                    { kill = "charlie_boss", proof = { "chesspiece_charlie_boss_sketch" }, dica = "18.500 de vida. Com a [atrium_key] no portal, ponha uma oferenda em cada círculo. Ela não queima, não congela e não dorme." },
                    { kill = "shrouden", proof = { "chesspiece_shrouden_sketch" }, final = true, dica = "16.000 de vida, logo depois da Rainha, sem pausa. Vença e a rota das sombras acabou." },
                } },
            } },

            { id = "lunar", nome = "Lunar", fases = {
                { id = "ilha", nome = "Ilha lunar", dia = { 40, 75 },
                  porque = "O primeiro altar está do outro lado do mar. Lá a sanidade funciona ao contrário.", passos = {
                    { txt = "Chegar à ilha lunar", icon = "rock_avocado_bush", proof = { "moonglass", "rock_avocado_fruit", "dug_rock_avocado_bush" }, dica = "Traga vidro lunar e mudas de fruta-pedra." },
                    { txt = "Montar o primeiro altar", near = { "moon_altar" }, icon = "moon_altar", dica = "Quebre as rochas da mina lunar, junte as três peças e encaixe na fissura." },
                    { craft = "glasscutter", opt = true, dica = "Bate o dobro da lança, e ainda mais nas criaturas das sombras." },
                } },
                { id = "altares", nome = "Os três altares", dia = { 70, 95 },
                  porque = "O segundo está enterrado no mapa. O terceiro, com o rei do mar.", passos = {
                    { have = "opalpreciousgem", n = 1, dica = "O Arquivo pede uma. Na lua cheia, ponha o [yellowstaff] na pedra lunar da floresta; depois desfaça o [opalstaff] com o [greenstaff]." },
                    { craft = "archive_resonator_item", dica = "A receita está no Arquivo, nas cavernas. Ele acha as peças do segundo altar." },
                    { txt = "Montar o segundo altar", near = { "moon_altar_astral" }, icon = "moon_altar_astral", dica = "O detector aponta onde cavar cada peça." },
                    { txt = "Ganhar a pérola da Eremita", icon = "hermitcrab", proof = { "hermit_pearl", "hermit_cracked_pearl" }, dica = "Faça dez favores na ilha dela, inclusive as três reformas da casa. Comece cedo: demora." },
                    { kill = "crabking", proof = { "chesspiece_crabking_sketch", "moon_altar_crown" }, dica = "12.000 de vida, no mar. Encaixe nove gemas, a pérola por último: assim ele larga o terceiro altar." },
                    { txt = "Juntar os três altares", near = { "moon_altar_cosmic" }, icon = "moon_altar_cosmic", dica = "Perto um do outro, eles começam as tempestades lunares." },
                } },
                { id = "campeao", nome = "O Campeão", dia = { 90, 110 },
                  porque = "Entre na tempestade, ajude o Wagstaff e chame o Campeão.", passos = {
                    { craft = "moonstorm_goggleshat", dica = "Você aprende ao entrar na tempestade. Sem eles não se enxerga lá dentro." },
                    { have = "moonstorm_static_item", n = 1, dica = "Siga o Wagstaff quatro vezes na tempestade. Depois entregue as ferramentas que ele pedir enquanto os bichos atacam." },
                    { txt = "Montar o experimento", near = { "moon_device", "moon_device_construction1", "moon_device_construction2" }, icon = "moon_device", dica = "Construa em cima da energia, no meio dos três altares. Terminar chama o Campeão." },
                    { kill = "alterguardian_phase3", icon = "alterguardian_phase1", near = { "alterguardian_phase3dead" }, proof = { "chesspiece_guardianphase3_sketch", "alterguardianhatshard" }, dica = "Três formas seguidas, uns 37.000 de vida. Leve velocidade e uma picareta para as armadilhas de sono." },
                } },
                { id = "fendas_lunares", nome = "Fendas lunares", dia = { 95, 120 },
                  porque = "A vitória abre o céu. Os cristais das fendas dão o equipamento lunar.", passos = {
                    { txt = "Abrir as fendas lunares", icon = "lunarrift_portal", near = { "lunarrift_portal" }, dica = "Entregue o [alterguardianhatshard] ao Wagstaff. A primeira fenda abre uns cinco dias depois, na superfície." },
                    { have = "purebrilliance", n = 9, dica = "Quebre os cristais que crescem na fenda." },
                    { have = "lunarplant_husk", n = 6, dica = "Vem da [lunarthrall_plant], que toma as plantas quando a fenda cresce." },
                    { craft = "lunar_forge_kit", dica = "Faça ao lado de um altar completo. É a bancada do equipamento lunar." },
                    { craft = "lunarplanthat", dica = "Com ele a escuridão não mata você. Resiste ao dano dos monstros das fendas." },
                    { craft = "armor_lunarplant", dica = "A outra metade do conjunto lunar." },
                    { craft = "sword_lunarplant", opt = true, dica = "A espada das fendas. Use nos bosses possuídos." },
                } },
                { id = "possuidos", nome = "Os possuídos", dia = { 100, 160 },
                  porque = "Com a fenda aberta, os corpos dos gigantes se levantam outra vez, mais fortes.", passos = {
                    { kill = "mutateddeerclops", proof = { "chesspiece_deerclops_mutated_sketch" }, est = "winter", dia = { 91, 105 }, dica = "6.000 de vida. Vença o [deerclops] com a fenda aberta e espere o corpo se mexer." },
                    { kill = "mutatedbearger", proof = { "chesspiece_bearger_mutated_sketch" }, est = "autumn", dia = { 141, 160 }, dica = "8.000 de vida. O mesmo, com o [bearger]." },
                    { kill = "mutatedwarg", proof = { "chesspiece_warg_mutated_sketch" }, dica = "3.000 de vida. O mesmo, com um [warg]. Vencidos os três, o Wagstaff monta a oficina dele." },
                } },
                { id = "guerrobo", nome = "O robô do Wagstaff", dia = { 110 },
                  porque = "Ele quer a ilha da Eremita para a máquina dele. No fim, algo acorda lá dentro.", passos = {
                    { craft = "wagpunk_floor_kit", dica = "Primeiro convença a Eremita a se mudar, com o mapa que o Wagstaff pede. Depois cubra a ilha dela com estes." },
                    { craft = "gestalt_cage", dica = "Prenda seis espíritos lunares e encaixe onde ele mostrar." },
                    { kill = "alterguardian_phase1_lunarrift", proof = { "gestalt_cage_filled3" }, dica = "8.000 de vida. Vem quando o último espírito entra no lugar. Prenda-o também: é ele que liga o robô." },
                    { kill = "wagboss_robot", proof = { "chesspiece_wagboss_robot_sketch" }, dica = "22.500 de vida. Lute no meio da ilha: do que sobra dele vem o próximo." },
                    { kill = "alterguardian_phase4_lunarrift", proof = { "chesspiece_wagboss_lunar_sketch" }, final = true, dica = "16.000 de vida, logo em seguida. Vença e a rota lunar acabou." },
                } },
            } },
        } },
    },
}
