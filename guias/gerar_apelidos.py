"""Escreve scripts/weaver_missoes/apelidos.lua: outros jeitos de chamar os itens e as criaturas.

    python guias/gerar_apelidos.py ["pasta do Don't Starve Together"]

Junta duas coisas: a lista abaixo, escrita à mão, com as palavras comuns de cada idioma (en, pt, es,
fr, de, it, pl, ru, ko, zh), e o nome que o jogo dá àquilo em cada idioma, para "40 tora" valer
também com o jogo em inglês. O plural comum não precisa entrar: leitura.lua já entende. O que muda
o começo da palavra precisa (псы, 'mice').
"""
import re
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = HERE.parent / "scripts" / "weaver_missoes" / "apelidos.lua"
GAME = Path(sys.argv[1] if len(sys.argv) > 1 else r"C:\Program Files (x86)\Steam\steamapps\common\Don't Starve Together")
# os códigos de idioma.lua, na ordem das colunas abaixo; o chinês simplificado e o tradicional dividem a última
LANGS = {"en": None, "pt": "portuguese_br", "es": "spanish", "fr": "french", "de": "german", "it": "italian", "pl": "polish", "ru": "russian",
         "ko": "korean", "zh": "chinese_s", "zht": "chinese_t"}

WORDS = """
log: wood, timber | madeira, lenha, tronco | madera, leña | bois, rondin | holz | legna, legno | drewno, drwa, pień | дерево, древесина, дрова, полено | 나무, 목재 | 木材, 原木, 圆木, 圓木, 木
twigs: stick, branch | galho | palo, palito, rama | brindille, bâton, branche | ast, äste, stock, stöcke | rametto, bastoncino, ramo | patyk, gałąź | веток, палка, палок | 나뭇가지 | 小树枝, 小樹枝
cutgrass: grass | grama, capim | hierba, pasto, césped | herbe | gras | erba | trawa | трава | 풀 | 草, 干草, 乾草
cutreeds: reed | junco | caña, carrizo | roseau | schilf | canna | trzcina, tatarak | камыш, тростник | 갈대 | 芦苇, 蘆葦
rocks: rock, stone | pedra, rocha | piedra | roche, caillou | fels, felsen | pietra, sasso | kamień, głaz | камней, булыжник | 돌, 바위 | 石
flint: | sílex | sílex | silex | | pietra focaia | | кремней | | 火石
goldnugget: gold | ouro | oro | or | gold | oro | złoto | золото | 금 | 黄金, 黃金, 金子, 金
nitre: niter, saltpeter | nitro | salitre | nitre | | salnitro | saletra | | 질산 |
rope: | | soga | | strick | corda | sznur | верёвок | 로프 | 绳, 繩
boards: board, plank | tábua, prancha | tabla | planche | brett | asse, assi | desek | досок | 널빤지 | 板子
cutstone: brick, stone block | tijolo, bloco | ladrillo, bloque | brique | ziegel, steinblock | mattone | cegła | кирпич | 벽돌 | 砖, 磚, 石块, 石塊
papyrus: paper | papel | papel | papier | papier | carta | papier | бумага | 종이 | 纸, 紙
silk: web, spider web, cobweb | teia, teia de aranha | telaraña, tela de araña | toile, toile d'araignée | spinnwebe, spinnenseide | ragnatela | jedwab, pajęczyna | шёлк, паутинка | 비단, 실크 | 丝, 絲, 蛛丝, 蛛絲
spidergland: gland | glândula | glándula | glande | drüse | ghiandola | gruczoł | железа, желёз | | 腺体, 腺體
smallmeat: small meat | petisco, carne pequena | carne pequeña | petite viande | kleines fleisch | carne piccola | małe mięso | маленькое мясо | 작은 고기 | 小块肉, 小塊肉
fishmeat: fish | peixe | pescado, pez, peces | poisson | fisch | pesce | ryba, ryb | рыба, рыб | 물고기, 생선 | 鱼, 魚, 鱼肉, 魚肉
froglegs: frog leg | perna de rã, coxa de sapo | anca de rana | cuisse de grenouille | | coscia di rana | | | | 青蛙腿
berries: berry | frutinha | baya | baie | beere | bacca | jagoda, jagód | ягод | 딸기 | 莓, 莓果
carrot: | | | | möhre | | marchew, marchewka | морковка | | 红萝卜, 紅蘿蔔
petals: flower, petal | flor, flores | flor, flores | fleur | blume, blüte | fiore | kwiat, kwiatek | цветок, цветы, цветов | 꽃 | 花, 花朵
ash: ash | cinza | ceniza | cendre | | cenere | | зола | | 灰
charcoal: coal | carvão, carvões | | | kohle | carbone | | уголь, угля | 석탄 | 煤, 煤炭, 炭
pigskin: pig leather, pigskin | couro de porco, pele | cuero de cerdo | cuir de cochon | schweineleder | cuoio di maiale | skóra | свиная кожа, кожа | | 猪皮革, 豬皮革
houndstooth: tooth, teeth, dog tooth | dente, dente de cão | diente, colmillo | dent, croc | zahn, zähne | dente | ząb, zęby, kieł, kły | зуб, клык, клыков | 이빨 | 狗牙, 牙
stinger: sting | | | aiguillon | | aculeo | | | 침 | 蜂刺, 刺
honeycomb: | favo | | rayon | wabe | favo | plaster | сот | 벌집 | 蜂巢
beefalowool: wool | lã | lana | laine | wolle | lana | wełna | шерсть | 털 | 毛
horn: horn | chifre | cuerno | corne | horn | corno | róg | рог | 뿔 | 角
gears: gear, cog | engrenagem | engranaje | engrenage | zahnrad | ingranaggio | zębatka, trybik | шестерня, шестерёнок, шестерней | 기어 | 齿轮, 齒輪
transistor: transistor, doodad | transistor, treco | transistor, cacharro | transistor, bidule | transistor | transistor, aggeggio | tranzystor | транзистор | 트랜지스터 | 晶体管, 晶體管
moonrocknugget: moonstone, moonrock | pedra da lua, pedra lunar | piedra lunar | roche lunaire | mondstein | pietra lunare | kamień księżycowy | лунная порода | | 月石
moonglass: moon glass, moonglass | vidro lunar | vidrio lunar | verre lunaire | mondglas | vetro lunare | księżycowe szkło | лунное стекло | 달유리 | 月亮玻璃, 月玻璃
saltrock: salt | sal | sal | sel | salz | sale | sól, soli | соль, соли | 소금 | 盐, 鹽
livinglog: living wood | madeira viva, tronco vivo | madera viva | bois vivant | lebendes holz | legno vivo | żywe drewno | живое дерево, живая древесина | 살아있는 나무 | 活木
nightmarefuel: nightmare | combustível, pesadelo | combustible, pesadilla | essence, carburant | albtraum, kraftstoff | carburante, incubo | paliwo | топливо, кошмар | 연료 | 噩梦, 噩夢, 燃料
redgem: ruby, rubies | rubi, gema vermelha | rubí | rubis | rubin | rubino | rubin | рубин | 루비 |
bluegem: sapphire | safira, gema azul | zafiro | saphir | saphir | zaffiro | szafir | сапфир | 사파이어 |
purplegem: amethyst | ametista, gema roxa | amatista | améthyste | amethyst | ametista | ametyst | аметист, фиолетовый самоцвет | 자수정 |
yellowgem: topaz | topázio, gema amarela | topacio | topaze | topas | topazio | topaz | топаз | 토파즈 |
orangegem: | gema laranja | | | | | | | |
greengem: emerald | esmeralda, gema verde | esmeralda | émeraude | smaragd | smeraldo | szmaragd | изумруд | 에메랄드 |
thulecite: thule | | | | | | | | | 铥矿石, 銩礦石
lightbulb: lightbulb, bulb | lâmpada | bombilla | ampoule | glühbirne | lampada | | лампочек, лампа | 전구 | 灯泡, 燈泡, 荧光果实
fireflies: firefly | vagalume, pirilampo | luciérnaga | luciole | | lucciola | świetlik | светлячок | 반디 |
seeds: seed | semente | semilla | graine | samen | seme | nasiono, ziarno | семя, семян, зерно | 씨 | 种籽, 種籽
poop: poop, dung, fertilizer | esterco, cocô, bosta, adubo | caca, abono | fumier, crotte | kot, dünger | cacca, concime | łajno, nawóz | какашка, удобрение | 똥, 비료 | 粪, 糞, 便便, 粪便, 糞便
spoiled_food: rotten food, spoiled food | comida podre, podre | comida podrida | pourriture, nourriture pourrie | verdorbenes essen | cibo marcio | zgnilizna | гнилая еда, тухлятина | 썩은 음식 | 腐烂食物, 腐爛食物
boneshard: bone | osso | hueso | os | knochen | osso, ossa | kość | кость | 뼈 | 骨, 骨头, 骨頭
feather_crow: black feather | pena preta | pluma negra | plume noire | | piuma nera | | чёрное перо | |
feather_robin: red feather | pena vermelha | pluma roja | plume rouge | rote feder | piuma rossa | czerwone pióro | красное перо | |
feather_robin_winter: blue feather | pena azul | pluma azul | plume bleue | blaue feder | piuma blu | niebieskie pióro | синее перо | |
goose_feather: goose feather | pena de ganso | pluma de ganso | plume d'oie | gänsefeder | | gęsie pióro | гусиное перо | 거위 깃털 | 鹅毛, 鵝毛
walrus_tusk: tusk | presa | | défense | hauer | zanna | | бивней | 상아 |
tentaclespots: tentacle skin | pele de tentáculo | piel de tentáculo | peau de tentacule | tentakelhaut | pelle di tentacolo | skóra macki | кожа щупальца | |
tentaclespike: tentacle spike | | | | | | kolec macki | | |
beardhair: beard | barba | barba | barbe | bart, barthaare | barba | broda | борода, бороды | | 胡子, 鬍子
butterflywings: butterfly wing | asa de borboleta | ala de mariposa | aile de papillon | | | skrzydło motyla | крыло бабочки | | 蝶翅
red_cap: red mushroom | | seta roja | champignon rouge | roter pilz, rote pilze | fungo rosso | czerwony grzyb | | 빨간 버섯 | 红蘑菇, 紅蘑菇
green_cap: green mushroom | | seta verde | champignon vert | grüner pilz, grüne pilze | fungo verde | zielony grzyb | | 녹색 버섯 | 绿蘑菇, 綠蘑菇
blue_cap: blue mushroom | | seta azul | champignon bleu | blauer pilz, blaue pilze | fungo blu | niebieski grzyb | | 파란 버섯 | 蓝蘑菇, 藍蘑菇
cactus_meat: cactus | cacto | cactus | cactus | kaktus | cactus | kaktus | кактус | 선인장 | 仙人掌
batwing: bat wing | asa de morcego | ala de murciélago | aile de chauve-souris | fledermausflügel | ala di pipistrello | skrzydło nietoperza | крыло летучей мыши | 박쥐 날개 | 蝙蝠翅膀
bird_egg: egg | ovo | huevo | oeuf | ei, eier | uovo, uova | jajko, jajek, jajo | яйцо, яиц | 달걀, 계란 | 蛋, 鸡蛋, 雞蛋
driftwood_log: driftwood | madeira flutuante | madera flotante | bois flotté | treibholz | legno galleggiante | | коряга | 유목 | 浮木
kelp: seaweed, kelp | alga | alga | algue | alge | alga | wodorost, glon | водоросль | 해초, 미역 | 海带, 海帶, 海藻
healingsalve: salve | pomada | ungüento | pommade | salbe | pomata | maść | мазь | 연고 | 药膏, 藥膏
bandage: bandage | curativo, bandagem | venda | pansement | verband, verbände | benda | bandaż | бинт | 붕대 | 绷带, 繃帶

spider: | | | | | | | | |
spider_warrior: warrior spider | aranha guerreira | araña guerrera | araignée guerrière | kriegerspinne | | | | 거미 전사 |
spiderqueen: queen spider | aranha rainha, rainha aranha | araña reina, reina de las arañas | reine des araignées | | ragno regina | królowa pająków | паучья королева | 거미 여왕 | 蜘蛛女皇
hound: dog, wolf, wolves | cachorro, cão, cães, cães de caça, lobo | perro, lobo | chien, loup | wolf, wölfe, hunde | cane, cani, lupo | pies, psy, psów, wilk | собака, пёс, псы, псов, волк, гончих | 개, 늑대, 들개 | 狗, 狼, 猎狗, 獵狗
firehound: red hound | cão vermelho | sabueso rojo | molosse rouge | roter hund | segugio rosso | czerwony ogar | красная гончая | 빨간 사냥개 | 红狗, 紅狗, 火狗
icehound: blue hound | | | | | | | | | 蓝狗, 藍狗, 冰狗
pigman: pig, pigmen | porco, homem porco | cerdo, puerco | cochon, porc | schwein | maiale, porco | świnia | свинья, свинолюдов | 돼지 | 猪, 豬
bunnyman: bunnymen, bunny man | homem coelho, coelho gigante | | | hasenmänner | | | кроликочеловек | | 兔子人
merm: merman, mermen | tritão, tritões | sirénido | homme-poisson | fischmensch | uomo pesce | | | 인어 | 人鱼, 人魚, 魚人
beefalo: buffalo | búfalo, boi | búfalo | buffle, bison | büffel | bufalo | bawół | бизон, бык | 버팔로, 소 | 牛, 野牛, 水牛
rabbit: bunny, bunnies | lebre | liebre | lièvre | hase | | zając, zające | зайцев | | 兔
mole: mole | toupeira | topo | taupe | maulwurf, maulwürfe | talpa | | крот | 두더지 | 地鼠
bee: | | | | | | | пчёл | 꿀벌 |
killerbee: wasp | vespa | avispa | guêpe | wespe | vespa | osa | оса, пчёл-убийц | |
mosquito: | pernilongo | zancudo | | mücke, stechmücke | | | | |
butterfly: | | | | falter | | | | |
frog: toad | rã | sapo | crapaud | frosch, frösche | rospo | ropucha | жаба | |
tentacle: | | | | | | macek | | |
tallbird: tall bird | pássaro alto, ave alta | ave alta | oiseau géant | | uccello alto | | | | 高鸟, 高鳥
koalefant_summer: elephant | elefante | elefante | éléphant | elefant | elefante | słoń | слон | 코끼리 | 大象, 象
walrus: walrus | morsa | morsa | morse | walross | tricheco | mors | морж | 바다코끼리 | 海象
perd: turkey | | pavo | dinde | pute | | | индейка, индюшка | |
catcoon: cat, raccoon | gato, guaxinim | gato, mapache | chat, raton laveur | katze, waschbär | gatto, procione | kot, szop | кот, енот | 고양이, 너구리 | 猫, 貓, 浣熊
lightninggoat: goat | cabra, bode, cabrito | cabra | chèvre | ziege | capra | koza, kóz | коза, козёл | 염소 | 羊, 山羊, 电羊, 電羊
bat: bat | morcego | murciélago | chauve-souris, chauves-souris | fledermaus, fledermäuse | pipistrello | nietoperz | летучая мышь, летучих мышей | 박쥐 | 蝙蝠
slurtle: snail | caracol, lesma | caracol | escargot | schnecke | lumaca | ślimak | улитка | 달팽이 | 蜗牛, 蝸牛
monkey: monkey | macaco | mono | singe | | scimmia | małpa | обезьяна | 원숭이 | 猴子, 猴
rocky: lobster | lagosta | langosta | homard | hummer | aragosta | homar | лобстер | 가재 | 龙虾, 龍蝦
knight: | cavalo, cavaleiro | caballo | chevalier | ritter | cavallo | skoczek | конь | 나이트 | 骑士, 騎士
bishop: bishop | bispo | alfil | évêque, fou | bischof, läufer | alfiere | goniec | | 비숍 | 主教
rook: rook | torre | torre | tour | turm, türme | torre | wieża | ладья | 루크 | 战车, 戰車
leif: tree guard, ent | árvore, ent | árbol, ent | arbre, ent | ent | albero, ent | ent | | 나무 수호자 | 树人, 樹人
ghost: | | | | | | duchy, duchów | | 귀신 | 鬼, 鬼魂
penguin: penguin | pinguim, pinguins | pingüino | manchot | pinguin | pinguino | pingwin | пингвин | 펭귄 | 企鹅, 企鵝
crow: raven | | | corneille | krähe, rabe | | wrona | ворона | | 乌鸦, 烏鴉
crawlinghorror: shadow, shadow creature | sombra, criatura das sombras | sombra | ombre, créature des ombres | schatten, schattenkreatur | ombra | cień | тень, теней | 그림자 | 暗影怪, 影怪, 影怪物
deerclops: deer | cervo, veado, ciclope | ciervo, cíclope | cerf | hirsch, hirschzyklop | cervo, ciclope | jeleń, cyklop | олень-циклоп, циклоп, олень | 디어클롭스 | 巨鹿, 鹿
dragonfly: | dragão | dragón, libélula | dragon | drache | drago, libellula | smok, ważka | дракон, стрекоза | 드래곤플라이, 잠자리 | 蜻蜓
beequeen: queen bee | rainha das abelhas | reina abeja, reina de las abejas | reine des abeilles | | regina delle api | pszczela królowa | королева пчёл, пчелиная королева | 벌 여왕 | 蜂后, 女王蜂
moose: goose, moose goose | ganso, alce, pata | ganso, alce, oca | oie, élan | gans, gänse | oca | gęś, łoś | гусь, гусыня | 거위, 무스 | 鹿鹅, 鹿鵝, 大鹅, 大鵝, 鹅, 鵝
bearger: bear, badger | urso, texugo | oso, tejón | ours, blaireau | bär, bären, dachs | orso, tasso | niedźwiedź, borsuk | медведь, барсук | 곰, 베어거 | 熊, 熊大
antlion: ant lion | formiga leão | hormiga león | fourmi-lion | | | | муравьиный лев | 개미귀신 |
minotaur: guardian, minotaur | guardião, guardião ancestral, minotauro, guarda | guardián, minotauro | gardien, minotaure | wächter, minotaurus | guardiano, minotauro | wartownik, minotaur, strażnik | страж, минотавр | 수호자, 미노타우로스 | 犀牛, 守护者, 守護者
toadstool: toad | sapo venenoso, cogumelo | sapo hongo | champignon | kröte | rospo velenoso | | поганка | | 蛤蟆, 毒蛤蟆, 蟾蜍
malbatross: albatross | albatroz | albatros | albatros | albatros | albatro | albatros | альбатрос | 알바트로스 | 信天翁
crabking: crab | caranguejo | cangrejo | crabe | krabbe | granchio | krab | краб | 게 | 螃蟹, 蟹王
eyeofterror: eye | olho | ojo | oeil, yeux | auge | occhio | oko | глаз | 눈 | 眼球, 大眼
stalker_atrium: weaver, fuelweaver | tecelão | tejedor | trameur, tisseur | weber | tessitore | tkacz | ткач, прядильщик | 직공 | 织影者, 織影者
daywalker: werepig | porco do pesadelo, porcosomem | cerdo de pesadilla | cochon-garou | werschwein | maiale mannaro | świniołak | свин-оборотень | 늑대돼지 | 疯猪, 瘋豬
"""
# de onde vem o nome, quando não é o da própria criatura
NAMED = {"moose": "moose1"}


def main():
    names = {code: {} for code in LANGS}
    with zipfile.ZipFile(GAME / "data" / "databundles" / "scripts.zip") as z:
        for code, lang in LANGS.items():
            if lang is None:
                continue
            text = z.read(f"scripts/languages/{lang}.po").decode("utf-8").replace("\r\n", "\n")
            for key, en, own in re.findall(r'msgctxt "STRINGS\.NAMES\.(\w+)"\nmsgid "(.*)"\nmsgstr "(.*)"', text):
                names["en"][key.lower()] = en
                names[code][key.lower()] = own
    out = ["-- Outros jeitos de chamar itens e criaturas, por idioma. Gerado por guias/gerar_apelidos.py: mude lá.",
           "-- O nome que o jogo mostra vem antes destes; os dos outros idiomas só valem escritos inteiros.", "", "return {"]
    lines = [line.split(":", 1) for line in WORDS.strip().splitlines() if line.strip()]
    for code in LANGS:
        out.append(f"    {code} = {{")
        for prefab, words in lines:
            columns = words.split("|")
            if len(columns) != 10:
                raise SystemExit(f"{prefab}: são 10 colunas, separadas por |")
            game = NAMED.get(prefab, prefab)
            if game not in names["en"]:
                raise SystemExit(prefab + ": não existe no jogo")
            own = columns[min(list(LANGS).index(code), 9)].split(",") + [names[code].get(game, "")]
            # o jogo às vezes deixa sobra de tradução no nome
            own = dict.fromkeys(w for w in (w.strip(" .。") for w in own) if w and not re.search(r'["\\\d]', w))
            if own:
                out.append(f'        {prefab} = "{"|".join(own)}",')
        out.append("    },")
    OUT.write_text("\n".join(out + ["}", ""]), encoding="utf-8", newline="\n")
    print(f"apelidos.lua: {len(lines)} itens e criaturas, {OUT.stat().st_size // 1024} KB")


main()
