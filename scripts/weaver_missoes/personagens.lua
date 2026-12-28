-- O que só cada personagem faz. Só dados, no formato de campanha.lua, mais:
--   em = id da fase em que o passo entra, antes dos opcionais dela
-- Receita que pede habilidade da árvore vira opcional sozinha, e a descrição avisa.
-- Itens com que ele já começa o jogo não entram: o passo nasceria cumprido.
-- Quem não está aqui (personagem de outro mod) segue só a campanha geral.

return {
    wilson = {
        { em = "status", craft = "razor", dica = "Raspe a barba: a sanidade sobe na hora, e os pelos servem depois." },
        { em = "protecao", craft = "resurrectionstatue", dica = "Uma vida extra: morrendo, você volta nela. Pede quatro pelos da sua barba." },
        { em = "altares", craft = "transmute_opalpreciousgem", dica = "Junta seis gemas numa só, sem precisar do cajado." },
    },
    willow = {
        { em = "status", craft = "bernie_inactive", dica = "Deixe no chão quando a sanidade cair: ele cresce e luta por você." },
        { em = "armas", have = "willow_ember", n = 5, opt = true, dica = "Com a habilidade certa, o que queima perto de você solta brasas. Elas pagam os seus feitiços de fogo." },
        { em = "forte", craft = "firestaff", dica = "Queima de longe. O fogo não machuca você." },
    },
    wolfgang = {
        { em = "status", craft = "dumbbell_golden", dica = "Força: treinar enche o poderômetro. Poderoso, você dá o dobro de dano. De barriga cheia ele cai mais devagar." },
        { em = "essencial", craft = "mighty_gym", opt = true, dica = "Enche o poderômetro bem mais rápido que os halteres." },
        { em = "frio", craft = "dumbbell_heat", dica = "Treina e aquece você ao mesmo tempo." },
        { em = "ruinas", craft = "armorslurper", opt = true, dica = "A fome cai 40% mais devagar: feito para quem come tanto." },
        { em = "forte", craft = "dumbbell_gem", dica = "O melhor haltere: rende o mesmo em qualquer estado. Pede tulecita e uma gema roxa." },
    },
    wendy = {
        { em = "status", craft = "ghostlyelixir_slowregen", dica = "Cura a Abigail aos poucos. A flor vem dos fantasminhas que você ajuda." },
        { em = "essencial", craft = "sisturn", opt = true, dica = "Com pétalas, a Abigail se fortalece mais rápido." },
        { em = "armas", craft = "ghostlyelixir_shield", dica = "Protege a Abigail quando ela apanha." },
        { em = "inverno", craft = "ghostlyelixir_attack", dica = "A Abigail bate de dia tão forte quanto à noite. Guarde para os bosses." },
    },
    wx78 = {
        { em = "status", craft = "wx78module_maxhealth", dica = "Escaneie uma [spider] para aprender. Mais 40 de vida." },
        { em = "armas", craft = "wx78module_movespeed", dica = "Escaneie um [rabbit] para aprender. Anda mais rápido." },
        { em = "armas", craft = "wx78module_light", dica = "Escaneie [fireflies] para aprender. Luz sem ocupar as mãos." },
        { em = "frio", craft = "wx78module_heat", dica = "Escaneie um [firehound] para aprender. Você passa a aquecer a si mesmo." },
        { em = "calor", craft = "wx78module_cold", dica = "Escaneie um [icehound] para aprender. Esfria você no verão." },
        { em = "gemas", craft = "wx78module_maxhealth2", dica = "Escaneie uma [spider_healer] para aprender. Mais 100 de vida para as lutas longas." },
        { em = "forte", craft = "wx78_backupbody", dica = "Um corpo de reserva, para quando este cair." },
    },
    wickerbottom = {
        { em = "essencial", craft = "bookstation", dica = "Guarda os livros e recupera os usos deles." },
        { em = "comida", craft = "book_horticulture", dica = "Faz a plantação crescer na hora." },
        { em = "armas", craft = "book_sleep", dica = "Põe todos em volta para dormir: fuja, ou bata primeiro." },
        { em = "frio", craft = "book_temperature", dica = "Acerta a temperatura do grupo inteiro e seca todo mundo." },
        { em = "gemas", craft = "book_bees", dica = "Abelhas lutam por você. Só não use contra a [beequeen]." },
        { em = "altares", craft = "book_moon", opt = true, dica = "Chama a lua cheia na hora que você quiser." },
    },
    woodie = {
        { em = "status", craft = "wereitem_beaver", dica = "Vira castor na hora: derruba uma floresta em minutos." },
        { em = "armas", craft = "wereitem_moose", dica = "Vira alce: bate forte e aguenta muita pancada." },
        { em = "armas", craft = "woodcarvedhat", dica = "Um elmo feito só de madeira." },
        { em = "ilha", craft = "wereitem_goose", dica = "Vira ganso e corre sobre a água: chega à ilha sem barco." },
    },
    wes = {
        { em = "status", craft = "balloonhat", dica = "Sobe a sanidade enquanto está na cabeça." },
        { em = "armas", craft = "balloonspeed", dica = "Com ele na mão você anda mais rápido." },
        { em = "gemas", craft = "gunpowder", dica = "A explosão não depende da sua força: é assim que você derruba bosses." },
    },
    waxwell = {
        { em = "status", have = "nightmarefuel", n = 10, dica = "Alimenta o seu livro: os ajudantes das sombras cortam e mineram por você." },
        { em = "armas", craft = "tophat_magician", dica = "Guarda itens nas sombras e abre em qualquer lugar." },
        { em = "essencial", craft = "magician_chest", dica = "Em casa, abre o mesmo espaço da sua cartola." },
    },
    wathgrithr = {
        { em = "armas", craft = "battlesong_durability", dica = "As armas do grupo duram mais enquanto você canta." },
        { em = "inverno", craft = "wathgrithr_improvedhat", dica = "O elmo melhor. A lã vem dos bífalos." },
        { em = "inverno", craft = "spear_wathgrithr_lightning", dica = "A lança do raio: mais dano e um avanço. Os chifres vêm das cabras do deserto." },
        { em = "gemas", craft = "battlesong_healthgain", dica = "Cada golpe cura o grupo enquanto você canta." },
        { em = "fendas_sombrias", craft = "battlesong_shadowaligned", dica = "Só para quem escolheu o lado das sombras na árvore." },
        { em = "fendas_lunares", craft = "battlesong_lunaraligned", dica = "Só para quem escolheu o lado lunar na árvore." },
    },
    webber = {
        { em = "status", craft = "spider_healer_item", dica = "Cura você e as aranhas em volta." },
        { em = "essencial", craft = "spiderden_bedazzler", dica = "Enfeite o ninho perto de casa: as aranhas dele ficam mansas." },
        { em = "armas", craft = "mutator_warrior", dica = "Dê a uma aranha amiga: ela vira guerreira." },
        { em = "gemas", craft = "mutator_healer", dica = "Uma aranha que cura as outras no meio da luta." },
    },
    winona = {
        { em = "essencial", craft = "winona_battery_low", dica = "Dá energia às suas máquinas. Queima [nitre]." },
        { em = "frio", craft = "winona_spotlight", dica = "Ilumina quem anda perto. Com a habilidade certa, também esquenta." },
        { em = "protecao", craft = "winona_catapult", dica = "Atira pedras sozinha. Precisa de um gerador por perto." },
        { em = "protecao", craft = "winona_battery_high", dica = "Funciona com gemas e fica dias sem precisar de mais." },
    },
    warly = {
        { em = "status", craft = "spicepack", dica = "Mais espaço, e a comida dura mais lá dentro." },
        { em = "essencial", craft = "portableblender_item", dica = "Transforma colheita em tempero." },
        { em = "essencial", craft = "portablespicer_item", dica = "Põe o tempero no prato pronto." },
        { em = "armas", craft = "spice_garlic", dica = "Na comida, faz você apanhar menos por alguns minutos." },
        { em = "gemas", craft = "spice_chili", dica = "Na comida, faz você bater mais forte. Prepare antes dos bosses." },
    },
    wortox = {
        { em = "status", have = "wortox_soul", n = 10, dica = "Solte uma para curar quem está perto. Comer mata a fome, mas custa sanidade." },
        { em = "armas", craft = "wortox_nabbag", dica = "Junta e guarda mais almas." },
        { em = "forte", craft = "wortox_souljar", dica = "Leve almas de reserva para as lutas longas." },
        { em = "forte", craft = "wortox_reviver", dica = "Traz um companheiro de volta." },
    },
    wormwood = {
        { em = "status", craft = "compostwrap", dica = "Comida não cura você. Isto cura." },
        { em = "armas", craft = "armor_bramble", dica = "Quem bate em você se espeta." },
        { em = "protecao", craft = "livinglog", dica = "Sai do seu próprio corpo, por 20 de vida. A magia pede vários." },
        { em = "protecao", craft = "trap_bramble", dica = "Machuca quem pisa e arma de novo." },
        { em = "fendas_lunares", craft = "armor_lunarplant_husk", dica = "A armadura lunar com os seus espinhos." },
    },
    wurt = {
        { em = "essencial", craft = "mermhouse_crafted", dica = "Os tritões que nascem ali lutam ao seu lado." },
        { em = "essencial", craft = "mermthrone_construction", dica = "Um tritão senta nele e vira rei. Bem alimentado, ele deixa todos os outros mais fortes." },
        { em = "armas", craft = "merm_armory", dica = "Os seus tritões passam a usar armadura." },
        { em = "comida", craft = "offering_pot", dica = "Deixe algas aqui: os tritões vêm e seguem você." },
    },
    walter = {
        { em = "status", craft = "bandage_butterflywings", dica = "Cura rápida, só com asas de borboleta." },
        { em = "armas", craft = "slingshotammo_gold", dica = "Munição melhor que as pedrinhas." },
        { em = "frio", craft = "portabletent_item", dica = "Dormir nela, em qualquer lugar, cura vida e sanidade." },
        { em = "ruinas", craft = "slingshotammo_thulecite", dica = "Às vezes chama um tentáculo que bate junto com você." },
        { em = "gemas", craft = "slingshotammo_freeze", dica = "Congela o alvo depois de alguns acertos." },
    },
    wanda = {
        { em = "status", craft = "pocketwatch_heal", dica = "Volta a sua idade: é a sua cura." },
        { em = "armas", craft = "pocketwatch_warp", dica = "Volta para onde você estava: desvia de qualquer golpe." },
        { em = "forte", craft = "pocketwatch_recall", dica = "Marque a base e volte para ela de qualquer lugar." },
        { em = "forte", craft = "pocketwatch_weapon", dica = "A sua arma. Quanto mais velha você está, mais forte ela bate." },
    },
}
