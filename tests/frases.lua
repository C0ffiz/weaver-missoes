-- O que cada frase tem de virar, no idioma dela: "item log 40", "kill spider 5" ou "-" (só texto).
-- As frases são as que um jogador escreveria, com plural, caso, artigo e apelido.
return {
    pt = {
        ["40 tora"] = "item log 40", ["juntar 40 toras"] = "item log 40", ["tora x40"] = "item log 40", ["40x TORAS"] = "item log 40", ["40 madeiras"] = "item log 40",
        ["20 pedras"] = "item rocks 20", ["10 peles de porco"] = "item pigskin 10", ["5 teias"] = "item silk 5", ["3 cordas"] = "item rope 3", ["2 pepitas de ouro"] = "item goldnugget 2",
        ["pegar 8 galhos"] = "item twigs 8", ["mais 3 tábuas"] = "item boards 3", ["4 coelhos"] = "item rabbit 4", ["4 vagalumes"] = "item fireflies 4", ["40 log"] = "item log 40",
        ["matar 5 aranhas"] = "kill spider 5", ["mate aranha"] = "kill spider 1", ["5 aranhas"] = "kill spider 5", ["matar cervoclope"] = "kill deerclops 1", ["matar o cervoclope"] = "kill deerclops 1",
        ["matar 5 cães de caça"] = "kill hound 5", ["matar 5 cachorros"] = "kill hound 5", ["matar 5 porcos"] = "kill pigman 5", ["matar galce"] = "kill moose 1", ["matar 2 galces"] = "kill moose 2",
        ["matar 3 aranhas guerreiras"] = "kill spider_warrior 3", ["quero matar 5 aranhas"] = "kill spider 5", ["vencer a libélula"] = "kill dragonfly 1", ["matar 10 abelhas"] = "kill bee 10",
        ["matar 5 aranhas e 3 porcos"] = "-", ["matar o tempo"] = "-", ["Dia 40"] = "-", ["3 coisas quaisquer"] = "-", ["Achar o pântano"] = "-", ["tora"] = "-", ["2 baús"] = "-", ["Falar com 3 amigos"] = "-", ["Esperar 3 dias"] = "-", ["3 rotas"] = "-", ["3 pigs"] = "kill pigman 3", ["matar 3 pigs"] = "kill pigman 3", ["Voltar no dia 12"] = "-", ["Base 2"] = "-", ["Usar 2 pontos da árvore"] = "-", ["Marcar 4 cantos"] = "-", ["40"] = "-", ["matar"] = "-",
    },
    en = {
        ["40 log"] = "item log 40", ["gather 40 logs"] = "item log 40", ["40 wood"] = "item log 40", ["10 berry"] = "item berries 10", ["10 pig skins"] = "item pigskin 10", ["2 gold"] = "item goldnugget 2",
        ["get 12 sticks"] = "item twigs 12", ["6 stones"] = "item rocks 6", ["40 toras"] = "item log 40", ["3 beefalo wool"] = "item beefalowool 3",
        ["kill 5 spiders"] = "kill spider 5", ["kill the deerclops"] = "kill deerclops 1", ["kill 3 pigs"] = "kill pigman 3", ["kill 3 pigmen"] = "kill pigman 3", ["kill moose"] = "kill moose 1", ["kill moose/goose"] = "kill moose 1",
        ["kill 5 butterflies"] = "kill butterfly 5", ["slay 10 hounds"] = "kill hound 10", ["kill 2 wolves"] = "kill hound 2", ["kill 3 bats"] = "kill bat 3", ["kill 3 shadow creatures"] = "kill crawlinghorror 3",
        ["matar 5 aranhas"] = "kill spider 5", ["kill time"] = "-", ["Move 2 chests to the pond"] = "-", ["Wait 3 days"] = "-", ["Invite 3 friends"] = "-", ["Be back by day 12"] = "-", ["Build 2 rooms"] = "-", ["Spend 2 skill points"] = "-", ["Make 5 copies"] = "-",
    },
    es = {
        ["40 troncos"] = "item log 40", ["40 maderas"] = "item log 40", ["juntar 20 ramitas"] = "item twigs 20", ["10 pieles de cerdo"] = "item pigskin 10", ["6 telarañas"] = "item silk 6", ["5 rocas"] = "item rocks 5", ["3 huevos"] = "item bird_egg 3",
        ["matar 5 arañas"] = "kill spider 5", ["matar al ciérclope"] = "kill deerclops 1", ["matar 3 cerdos"] = "kill pigman 3", ["matar 4 sabuesos"] = "kill hound 4", ["cazar 4 perros"] = "kill hound 4", ["matar 2 abejas asesinas"] = "kill killerbee 2",
        ["Buscar un sitio"] = "-",
    },
    fr = {
        ["40 bûches"] = "item log 40", ["40 bois"] = "item log 40", ["ramasser 10 pierres"] = "item rocks 10", ["12 petites branches"] = "item twigs 12", ["5 peaux de cochon"] = "item pigskin 5", ["2 pépites d'or"] = "item goldnugget 2", ["3 os"] = "item boneshard 3",
        ["tuer 5 araignées"] = "kill spider 5", ["tuer le cerf-clope"] = "kill deerclops 1", ["tuer 3 cochons"] = "kill pigman 3", ["tuer 4 molosses"] = "kill hound 4", ["tuer 4 chiens"] = "kill hound 4", ["tuer 2 chauves-souris"] = "kill bat 2",
        ["Trouver un lac"] = "-",
    },
    de = {
        ["40 Holzscheite"] = "item log 40", ["40 Holz"] = "item log 40", ["40 Holz sammeln"] = "item log 40", ["10 Steine"] = "item rocks 10", ["12 Zweige"] = "item twigs 12", ["5 Schweinehäute"] = "item pigskin 5", ["3 Seile"] = "item rope 3", ["3 Eier"] = "item bird_egg 3",
        ["töte 5 Spinnen"] = "kill spider 5", ["5 Spinnen töten"] = "kill spider 5", ["den Deerclops besiegen"] = "kill deerclops 1", ["3 Schweine töten"] = "kill pigman 3", ["4 Hunde töten"] = "kill hound 4", ["2 Fledermäuse töten"] = "kill bat 2", ["töte 3 Frösche"] = "kill frog 3",
        ["Einen See finden"] = "-",
    },
    it = {
        ["40 tronchi"] = "item log 40", ["40 legna"] = "item log 40", ["raccogli 10 rocce"] = "item rocks 10", ["12 ramoscelli"] = "item twigs 12", ["5 pelli di maiale"] = "item pigskin 5", ["3 ragnatele"] = "item silk 3", ["2 pepite d'oro"] = "item goldnugget 2", ["3 uova"] = "item bird_egg 3",
        ["uccidi 5 ragni"] = "kill spider 5", ["uccidere il cervoclope"] = "kill deerclops 1", ["uccidi 3 maiali"] = "kill pigman 3", ["uccidi 4 segugi"] = "kill hound 4", ["uccidi 4 cani"] = "kill hound 4", ["uccidi 2 conigli"] = "kill rabbit 2",
        ["Trovare un lago"] = "-",
    },
    pl = {
        ["40 kłód"] = "item log 40", ["40 drewna"] = "item log 40", ["zbierz 10 kamieni"] = "item rocks 10", ["12 gałązek"] = "item twigs 12", ["5 świńskich skór"] = "item pigskin 5", ["3 liny"] = "item rope 3", ["6 pajęczyn"] = "item silk 6", ["4 deski"] = "item boards 4", ["4 desek"] = "item boards 4",
        ["zabij 5 pająków"] = "kill spider 5", ["zabij 2 pająki"] = "kill spider 2", ["pokonaj jeleklopa"] = "kill deerclops 1", ["zabij 3 świnie"] = "kill pigman 3", ["zabij 5 świń"] = "kill pigman 5", ["zabij 4 ogary"] = "kill hound 4", ["zabij 5 psów"] = "kill hound 5", ["zabij 6 pszczół"] = "kill bee 6",
        ["Znaleźć jezioro"] = "-",
    },
    ru = {
        ["40 брёвен"] = "item log 40", ["40 дров"] = "item log 40", ["собрать 10 камней"] = "item rocks 10", ["12 веток"] = "item twigs 12", ["3 верёвки"] = "item rope 3", ["6 паутины"] = "item silk 6", ["4 доски"] = "item boards 4", ["4 досок"] = "item boards 4", ["2 золота"] = "item goldnugget 2",
        ["убить 5 пауков"] = "kill spider 5", ["убить 2 паука"] = "kill spider 2", ["победить циклополеня"] = "kill deerclops 1", ["убить 3 свиньи"] = "kill pigman 3", ["убить 5 свиней"] = "kill pigman 5", ["убить 4 гончих"] = "kill hound 4", ["убить 5 собак"] = "kill hound 5", ["убить 6 пчёл"] = "kill bee 6", ["убить лося"] = "kill moose 1",
        ["Найти озеро"] = "-",
    },
    ko = {
        ["통나무 40개"] = "item log 40", ["나무 40개 모으기"] = "item log 40", ["돌 10개"] = "item rocks 10", ["잔가지 12"] = "item twigs 12", ["거미줄 6개"] = "item silk 6", ["40 통나무"] = "item log 40",
        ["거미 5마리 처치"] = "kill spider 5", ["거미를 5마리 잡기"] = "kill spider 5", ["외눈사슴 처치"] = "kill deerclops 1", ["돼지 3마리 처치"] = "kill pigman 3", ["사냥개 4마리 사냥"] = "kill hound 4",
        ["호수 찾기"] = "-",
    },
    zh = {
        ["40个木头"] = "item log 40", ["收集40木头"] = "item log 40", ["木头 40"] = "item log 40", ["40 木材"] = "item log 40", ["10块石头"] = "item rocks 10", ["12根树枝"] = "item twigs 12", ["6 蛛丝"] = "item silk 6", ["2黄金"] = "item goldnugget 2",
        ["击杀5只蜘蛛"] = "kill spider 5", ["杀5只蜘蛛"] = "kill spider 5", ["击杀独眼巨鹿"] = "kill deerclops 1", ["杀死巨鹿"] = "kill deerclops 1", ["杀3只猪"] = "kill pigman 3", ["猎杀4只猎犬"] = "kill hound 4", ["杀鹿鹅"] = "kill moose 1",
        ["找到湖"] = "-",
    },
    zht = {
        ["40個木頭"] = "item log 40", ["收集40木頭"] = "item log 40", ["10塊石頭"] = "item rocks 10", ["12根樹枝"] = "item twigs 12", ["2黃金"] = "item goldnugget 2",
        ["擊殺5隻蜘蛛"] = "kill spider 5", ["擊殺獨眼巨鹿"] = "kill deerclops 1", ["殺3隻豬"] = "kill pigman 3", ["殺死4隻獵犬"] = "kill hound 4",
        ["找到湖"] = "-",
    },
}
