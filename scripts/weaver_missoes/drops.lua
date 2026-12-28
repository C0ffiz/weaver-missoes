-- O que cada criatura larga. As quantidades vêm das tabelas do próprio jogo (LootTables), que
-- o cliente também carrega: mudou numa atualização, muda aqui. Só o que o jogo decide por
-- código está escrito à mão, conferido na versão 768999.

local U = require("weaver_missoes/comum")
local tr = require("weaver_missoes/idioma").tr

local D = {}

-- tabela: nomes em LootTables; se falta, é o nome da criatura
-- mais: { item, de, até } ou { item, chance = 0 a 1 }, o que não está em tabela
-- bons: os que valem a luta, na ordem em que aparecem
-- em: de onde sai a outra parte; o nome é o que o jogo dá àquilo
D.criaturas = {
    -- bosses
    deerclops = { bons = { "deerclops_eyeball" } },
    klaus = { mais = { { "monstermeat", 1 }, { "charcoal", 1 }, { "chesspiece_klaus_sketch", 1 } },
        em = { nome = "klaus_sack", mais = { { "krampus_sack", chance = .1 }, { "amulet", 1, 2 }, { "goldnugget", 3 }, { "charcoal", 3, 8 } } },
        bons = { "krampus_sack", "amulet" }, nota = "No saco há também o prêmio de outro gigante, sorteado: escama, olho, pele." },
    sharkboi = { titulo = "O que ele dá em troca de peixes", mais = { { "bootleg", 1, 2 }, { "iceskaterhat", 1 }, { "chesspiece_sharkboi_sketch", 1 } },
        bons = { "bootleg", "iceskaterhat" } },
    dragonfly = { bons = { "dragon_scales", "dragonflyfurnace_blueprint", "lavae_egg" } },
    beequeen = { bons = { "hivehat", "bundlewrap_blueprint" } },
    moose = { bons = { "goose_feather" } },
    eyeofterror = { bons = { "eyemaskhat", "milkywhites" } },
    antlion = { bons = { "townportal_blueprint", "antlionhat_blueprint", "townportaltalisman" } },
    bearger = { bons = { "bearger_fur" } },
    malbatross = { mais = { { "malbatross_feather", 24 } }, bons = { "malbatross_beak", "malbatross_feather" } },
    toadstool = { mais = { { "mushroom_light_blueprint", chance = .67 }, { "mushroom_light2_blueprint", chance = .33 } }, bons = { "shroom_skin", "mushroom_light_blueprint", "mushroom_light2_blueprint" },
        nota = "Ensina também um dos três chapéus de cogumelo, sorteado." },
    daywalker = { bons = { "armordreadstone_blueprint", "dreadstonehat_blueprint" }, em = { nome = "daywalker_pillar", tabela = { "daywalker_pillar" } } },
    minotaur = { bons = { "atrium_key", "minotaurhorn" }, em = { nome = "minotaurchest", mais = { { "atrium_key", 1 }, { "thulecite", 8, 14 },
        { "thulecite_pieces", 12, 36 }, { "orangegem", 2, 4 }, { "yellowgem", 2, 4 }, { "greengem", 2, 3 }, { "gears", 3, 6 } } },
        nota = "A chave só vem se ninguém achou uma antes neste mundo." },
    stalker_atrium = { mais = { { "armorskeleton", 1 }, { "skeletonhat", 1 }, { "thurible", 1 }, { "nightmarefuel", 4, 6 }, { "chesspiece_stalker_sketch", 1 } },
        bons = { "armorskeleton", "skeletonhat", "thurible" } },
    rocky_boss_shadow = { bons = { "atrium_ritual_organ_rocky" } },
    bat_boss_shadow = { bons = { "atrium_ritual_organ_bat" } },
    worm_boss_shadow = { bons = { "atrium_ritual_organ_worm" } },
    charlie_boss = { bons = { "horrorfuel" } },
    shrouden = { tabela = { "shrouden", "shrouden2" }, bons = { "voidcloth", "dreadstone" } },
    crabking = { mais = { { "moon_altar_crown", 1 }, { "mapscroll_crabking", 1 } }, bons = { "moon_altar_crown", "trident_blueprint", "boat_bumper_crabking_kit" },
        nota = "As gemas que você encaixou voltam." },
    alterguardian_phase3 = { bons = { "alterguardianhatshard", "alterguardianhat" }, em = { nome = "alterguardian_phase3dead", tabela = { "alterguardian_phase3dead" } } },
    mutateddeerclops = { bons = { "purebrilliance" } },
    mutatedbearger = { bons = { "purebrilliance" } },
    mutatedwarg = { bons = { "purebrilliance" } },
    alterguardian_phase1_lunarrift = { bons = { "purebrilliance" } },
    wagboss_robot = { bons = { "wagpunk_bits" } },
    alterguardian_phase4_lunarrift = { bons = { "lunar_seed", "purebrilliance" } },

    -- monstros e bichos
    spider = { mais = { { "monstermeat", chance = .5 }, { "silk", chance = .25 }, { "spidergland", chance = .25 } } },
    pigman = { mais = { { "pigskin", chance = .25 }, { "meat", chance = .75 } } },
    rabbit = { mais = { { "smallmeat", 1 } } },
    bee = { mais = { { "stinger", chance = 5 / 6 }, { "honey", chance = 1 / 6 } } },
    beehive = { mais = { { "honeycomb", 1 }, { "honey", 3 } } },
    butterfly = { mais = { { "butterflywings", chance = 5 / 5.1 }, { "butter", chance = .1 / 5.1 } } },
    moonbutterfly = {},
    hound = {},
    walrus = {},
    koalefant_winter = { mais = { { "trunk_winter", 1 }, { "meat", 8 } } },
    tentacle = {},
    lightninggoat = {},
    slurper = {},
    knight = {}, rook = {}, bishop = {},
    crawlinghorror = { tabela = { "shadow_creature" } },
    terrorbeak = { tabela = { "shadow_creature" } },
    shadow_knight = { mais = { { "shadowheart", 1 }, { "nightsword", 1 }, { "armor_sanity", 1 }, { "nightmarefuel", 4, 6 } },
        nota = "Tudo isto sai só da última das três." },
    chest_mimic_revealed = { tabela = { "chest_mimic" }, mais = { { "shadowheart_infused", 1 } } },
    shadowthrall_hands = {}, shadowthrall_horns = {}, shadowthrall_wings = {},
    lunarthrall_plant = { mais = { { "lunarplant_husk", 2 }, { "plantmeat", 2 } } },
}
D.criaturas.shadow_bishop, D.criaturas.shadow_rook = D.criaturas.shadow_knight, D.criaturas.shadow_knight

-- Material de receita que vem de matar alguém, do mais raro ao mais comum: quem já larga um de
-- cima cobre o de baixo. Os que vêm juntos num grupo largam a mesma coisa e dividem um cartão.
D.de = {
    { "deerclops_eyeball", "deerclops" }, { "dragon_scales", "dragonfly" }, { "bearger_fur", "bearger" }, { "goose_feather", "moose" },
    { "shadowheart_infused", "chest_mimic_revealed" }, { "shadowheart", { "shadow_knight", "shadow_bishop", "shadow_rook" } },
    { "voidcloth", { "shadowthrall_hands", "shadowthrall_horns", "shadowthrall_wings" } },
    { "horrorfuel", { "shadowthrall_hands", "shadowthrall_horns", "shadowthrall_wings" } },
    { "lunarplant_husk", "lunarthrall_plant" }, { "slurper_pelt", "slurper" }, { "lightninggoathorn", "lightninggoat" },
    { "tentaclespots", "tentacle" }, { "trunk_winter", "koalefant_winter" }, { "walrus_tusk", "walrus" },
    { "gears", { "knight", "rook" }, "bishop" }, { "houndstooth", "hound" }, { "pigskin", "pigman" },
    { "silk", "spider" }, { "spidergland", "spider" }, { "monstermeat", "spider", "hound" },
    { "stinger", "bee" }, { "honeycomb", "beehive" }, { "butterflywings", "butterfly" }, { "moonbutterflywings", "moonbutterfly" },
    { "nightmarefuel", { "crawlinghorror", "terrorbeak" } },
}

-- Para que serve: receitas que pedem o item, ou uma frase. Projeto não entra: ele ensina.
D.serve = {
    deerclops_eyeball = { "eyebrellahat", "eyeturret_item" },
    dragon_scales = { "armordragonfly", "dragonflychest", "dragonflyfurnace" },
    goose_feather = { "featherfan", "staff_tornado" },
    milkywhites = { "eyemaskhat" },
    townportaltalisman = { "townportal", "antlionhat" },
    bearger_fur = { "beargervest", "beargerfur_sack", "icepack" },
    malbatross_beak = { "premiumwateringcan" },
    malbatross_feather = { "malbatross_feathered_weave" },
    shroom_skin = { "mushroom_light", "mushroom_light2" },
    minotaurhorn = { "eyeturret_item" },
    horrorfuel = { "voidclothhat", "armor_voidcloth", "voidcloth_scythe" },
    voidcloth = { "voidclothhat", "armor_voidcloth", "voidcloth_scythe" },
    dreadstone = { "armordreadstone", "dreadstonehat" },
    purebrilliance = { "lunarplanthat", "armor_lunarplant", "sword_lunarplant" },
    wagpunk_bits = { "wagpunkhat", "armorwagpunk" },
    krampus_sack = "A maior mochila do jogo.",
    amulet = "Se você morrer, ele traz você de volta.",
    bootleg = "Jogado no mar, abre dois redemoinhos ligados: um atalho para o barco.",
    iceskaterhat = "Depois de cinco trocas, por mais um peixe pesado.",
    lavae_egg = "Choque perto do fogo: nasce um bichinho que ilumina e esquenta.",
    hivehat = "Perto de monstros, a sanidade sobe em vez de cair.",
    eyemaskhat = "Segura 80% do dano e se conserta quando você dá comida a ela.",
    atrium_key = "Abre o portão do átrio, onde se chama o [stalker_atrium].",
    armorskeleton = "Anula um golpe inteiro a cada cinco segundos. Gasta [nightmarefuel].",
    skeletonhat = "Enlouquece na hora, e as sombras param de atacar você.",
    thurible = "Aceso na mão, atrai o [stalker].",
    atrium_ritual_organ_rocky = "Uma das três oferendas que chamam a [charlie_boss].",
    atrium_ritual_organ_bat = "Uma das três oferendas que chamam a [charlie_boss].",
    atrium_ritual_organ_worm = "Uma das três oferendas que chamam a [charlie_boss].",
    moon_altar_crown = "O terceiro altar. Só sai se você encaixou a pérola.",
    boat_bumper_crabking_kit = "Protege a borda do barco das batidas.",
    alterguardianhatshard = "Entregue ao Wagstaff: é o que abre as fendas lunares.",
    alterguardianhat = "Sai do corpo dele, com a picareta. Ilumina, e com a sanidade alta um espírito bate junto com você.",
    lunar_seed = "Encaixe na [alterguardianhat]: quanto mais delas, mais forte ela bate.",
}

-- está na tabela, mas não se pega: é um bicho que sai e explode
D.fora = { fused_shadeling_bomb = true }
-- figura que não tem o nome do item
D.figura = { singingshell_octave3 = "singingshell_octave3_2", singingshell_octave4 = "singingshell_octave4_2", singingshell_octave5 = "singingshell_octave5_2" }

------------------------------------------------------------------
-- contas
------------------------------------------------------------------

-- soma as linhas de uma tabela por item, na ordem em que aparecem
local function tally(def, name, out)
    local by = {}
    local function add(item, lo, hi, chance)
        local e = by[item]
        if e == nil then
            e = { item = item, lo = 0, hi = 0, miss = 1 }
            by[item] = e
            out[#out + 1] = e
        end
        e.lo, e.hi, e.miss = e.lo + lo, e.hi + hi, e.miss * (1 - chance)
    end
    for _, v in ipairs(def.mais or {}) do
        add(v[1], v.chance == nil and v[2] or 0, v.chance == nil and (v[3] or v[2]) or 1, v.chance or 1)
    end
    local tables = rawget(_G, "LootTables") or {}
    for _, t in ipairs(def.tabela or { name }) do
        for _, v in ipairs(tables[t] or {}) do
            local sure = v[2] >= 1
            if not D.fora[v[1]] then
                add(v[1], sure and 1 or 0, 1, sure and 1 or v[2])
            end
        end
    end
    return out
end

-- "8", "6-7" ou "33%"
local function amount(e)
    if e.lo == 0 then
        return math.max(1, math.floor((1 - e.miss) * 100 + .5)) .. "%"
    end
    return e.lo == e.hi and tostring(e.lo) or e.lo .. "-" .. e.hi
end

-- nome, figura e para que serve
local function dress(e)
    e.n = amount(e)
    local plan = e.item:match("^(.+)_blueprint$")
    if plan ~= nil and AllRecipes[plan] ~= nil then
        local r = AllRecipes[plan]
        e.plan, e.name, e.why = true, U.recipe_name(r), tr("Ensina a receita.")
        e.atlas, e.tex = r:GetAtlas(), r.imagefn ~= nil and r.imagefn() or r.image
        return e
    end
    e.sketch = e.item:match("^chesspiece_.+_sketch$") ~= nil
    e.name = e.sketch and tr("Esboço da estátua") or U.item_name(e.item)
    e.tex = (D.figura[e.item] or e.item) .. ".tex"
    e.atlas = GetInventoryItemAtlas(e.tex)
    local why = D.serve[e.item]
    if type(why) == "table" then
        local names = {}
        for i, r in ipairs(why) do
            names[i] = U.recipe_name(AllRecipes[r])
        end
        e.why = tr("Serve para fazer: {1}", table.concat(names, ", "))
    elseif why ~= nil then
        e.why = tr(why)
    end
    return e
end

-- O que a criatura larga: best (com e.why), rest e, se houver, inside = { name, list }.
-- nil para quem não está na lista.
function D.of(name)
    local def = D.criaturas[name]
    if def == nil then
        return
    end
    local out = { title = def.titulo ~= nil and tr(def.titulo) or tr("O que larga"), note = def.nota ~= nil and tr(def.nota) or nil, best = {}, rest = {} }
    local rank = {}
    for i, item in ipairs(def.bons or {}) do
        rank[item] = i
    end
    local function sort(list, rest)
        local sketches = {}
        for _, e in ipairs(list) do
            dress(e)
            if rank[e.item] ~= nil then
                out.best[#out.best + 1] = e
                rank[e.item], e.rank = nil, rank[e.item]
            else
                table.insert(e.sketch and sketches or rest, e)
            end
        end
        for _, e in ipairs(sketches) do
            rest[#rest + 1] = e
        end
    end
    sort(tally(def, name, {}), out.rest)
    if def.em ~= nil then
        out.inside = { name = U.item_name(def.em.nome), list = {} }
        sort(tally({ mais = def.em.mais, tabela = def.em.tabela or {} }, nil, {}), out.inside.list)
    end
    table.sort(out.best, function(a, b) return a.rank < b.rank end)
    return out
end

-- Várias que largam a mesma coisa: { who, name, health, list, note }; sem os esboços
function D.card(who)
    who = type(who) == "table" and who or { who }
    local data = require("screens/redux/scrapbookdata")
    local out = { who = who, list = {}, note = D.criaturas[who[1]].nota }
    out.note = out.note ~= nil and tr(out.note) or nil
    local by, names, seen, lo, hi = {}, {}, {}, nil, nil
    for _, name in ipairs(who) do
        for _, e in ipairs(tally(D.criaturas[name], name, {})) do
            local had = by[e.item]
            if had ~= nil then
                had.lo, had.hi = math.min(had.lo, e.lo), math.max(had.hi, e.hi)
            elseif not e.item:find("_sketch$") then
                by[e.item] = e
                out.list[#out.list + 1] = e
            end
        end
        local n = U.item_name(name)
        if not seen[n] then
            seen[n] = true
            names[#names + 1] = n
        end
        -- a vida vem do álbum do jogo: um número, ou "900-8100" para quem cresce; vale a última
        local h = tonumber(tostring(data[name] ~= nil and data[name].health or ""):match("([0-9]+)$"))
        if h ~= nil then
            lo, hi = math.min(lo or h, h), math.max(hi or h, h)
        end
    end
    for _, e in ipairs(out.list) do
        dress(e)
    end
    out.name = table.concat(names, ", ")
    out.health = lo ~= nil and (lo == hi and tostring(lo) or lo .. "-" .. hi) or nil
    return out
end

-- Quem matar para conseguir estes materiais (nomes de item): lista de cartões. O que se
-- procura vem primeiro em cada um, com e.want.
function D.who(items, only)
    local want, got, out = {}, {}, {}
    for _, item in ipairs(items) do
        want[item] = true
    end
    local function add(who)
        local c = D.card(who)
        local first, rest = {}, {}
        for _, e in ipairs(c.list) do
            e.want, got[e.item] = want[e.item], true
            table.insert(e.want and first or rest, e)
        end
        for _, e in ipairs(rest) do
            first[#first + 1] = e
        end
        c.list = first
        out[#out + 1] = c
    end
    for _, who in ipairs(only or {}) do
        add(who)
    end
    if only == nil then
        for _, line in ipairs(D.de) do
            if want[line[1]] and not got[line[1]] then
                for i = 2, #line do
                    add(line[i])
                end
            end
        end
    end
    return out
end

return D
