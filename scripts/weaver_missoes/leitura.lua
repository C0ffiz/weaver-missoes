-- Entende o que o jogador escreve num objetivo: "40 toras", "matar 5 aranhas". Compara com os
-- nomes que o jogo mostra, em qualquer idioma, e com os apelidos de apelidos.lua.
--
-- Nada aqui sabe gramática. Uma palavra vale como outra quando o começo é igual e só o fim muda,
-- que é como quase todo idioma faz plural e caso: aranha/aranhas, pająk/pająków, паук/пауков.
-- Onde o começo muda (dog/dogs é fácil, пёс/псы não), a forma está nos apelidos.

local lang = require("weaver_missoes/idioma")

local L = {}

------------------------------------------------------------------
-- palavras
------------------------------------------------------------------

local FOLD = {
    a = "áàãâäåąÁÀÃÂÄÅĄ", e = "éèêëęÉÈÊËĘ", i = "íìîïÍÌÎÏ", o = "óòõôöÓÒÕÔÖ", u = "úùûüÚÙÛÜ",
    c = "çćÇĆ", n = "ñńÑŃ", s = "śŚ", z = "źżŹŻ", l = "łŁ", ss = "ß", oe = "œŒ", ae = "æÆ", ["е"] = "ёЁ",
    [" "] = "’‘“”«»，。、！？×", ["0"] = "０", ["1"] = "１", ["2"] = "２", ["3"] = "３", ["4"] = "４", ["5"] = "５", ["6"] = "６",
    ["7"] = "７", ["8"] = "８", ["9"] = "９",
}
local PLAIN = {}
for plain, set in pairs(FOLD) do
    for c in set:gmatch("[\194-\244][\128-\191]*") do
        PLAIN[c] = plain
    end
end

-- Sem acento, em minúsculas, sem pontuação e sem o "s" do plural. Nada de %w nem lower(): eles
-- seguem o idioma do Windows e quebram as letras de fora do inglês.
function L.fold(s)
    s = tostring(s):gsub("[\194-\244][\128-\191]*", PLAIN)
    s = s:gsub("[A-Z]", function(c) return string.char(c:byte() + 32) end)
    s = s:gsub("\208([\144-\159])", function(c) return "\208" .. string.char(c:byte() + 32) end)
    s = s:gsub("\208([\160-\175])", function(c) return "\209" .. string.char(c:byte() - 32) end)
    s = s:gsub("['\"%-%.,;:!%?%(%)/%*]", " ")
    s = (s .. " "):gsub("s ", " "):gsub(" +", " "):gsub("^ ", ""):gsub(" $", "")
    return s
end
local fold = L.fold

-- uma palavra: o texto e as letras dela, que podem ter mais de um byte
local function word(s)
    local w = { s = s, wide = s:byte() >= 227 } -- wide: chinês e coreano, onde uma letra já diz muito
    for c in s:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        w[#w + 1] = c
    end
    return w
end

local function words(folded)
    local out = {}
    for s in folded:gmatch("[^ ]+") do
        out[#out + 1] = word(s)
    end
    return out
end

local function set(list)
    local out = {}
    for w in list:gmatch("[^ \n]+") do
        out[fold(w)] = true
    end
    return out
end

-- como se diz "matar"
local KILL = set([[matar mata mate mato derrotar derrote derrota vencer vença caçar cace caço abater abata eliminar elimine
    kill kills slay defeat hunt beat eliminate matar mata derrotar vencer cazar caza eliminar abatir
    tuer tue tuez vaincre battre chasser abattre éliminer töten töte tötet besiegen besiege jagen jage erlegen erlege
    uccidere uccidi sconfiggere sconfiggi battere batti cacciare caccia eliminare elimina abbattere abbatti
    zabić zabij zabijać pokonać pokonaj upolować upoluj убить убей убейте убивать победить победи одолеть
    처치 처치하기 잡기 사냥 사냥하기 죽이기 击杀 杀死 杀掉 猎杀 消灭 打败 击败 杀 擊殺 殺死 殺掉 獵殺 消滅 打敗 擊敗 殺]])

-- o que pode aparecer em volta do nome sem fazer parte dele: artigos e "juntar"
local LOOSE = set([[o a os as um uma uns umas de do da dos das mais juntar junte pegar pegue coletar colete achar ache farmar conseguir
    the an of some more get gather collect find farm pick pieces piece
    el la los las al un una unos unas del más juntar junta recoger recoge conseguir consigue recolectar buscar
    le les l une des du de d plus ramasser ramasse récolter récolte trouver collecter
    der die das den dem ein eine einen von mehr sammeln sammle sammel finden holen hole besorgen
    il lo i gli uno di del della degli dei delle più raccogliere raccogli trovare trova prendere prendi
    zebrać zbierz zbierać znajdź znaleźć zdobyć zdobądź sztuk szt więcej собрать собери найти найди добыть добудь ещё штук шт
    모으기 모아 수집 찾기 구하기 더 收集 采集 採集 获取 获得 獲取 獲得 找 找到]])

-- contadores colados no número ou no nome: "5마리", "五只" não, "5只蜘蛛" sim
local COUNTERS = { "마리", "개", "只", "隻", "个", "個", "头", "頭", "条", "條", "块", "塊", "根", "把", "张", "張", "朵", "颗", "顆", "匹", "份", "名" }
local PARTICLES = { "들을", "들", "을", "를", "이", "가", "은", "는" }

------------------------------------------------------------------
-- o que dá para reconhecer
------------------------------------------------------------------

local forms, by_first, canon, kinds = nil, nil, nil, nil

local function lower(key)
    return (key:gsub("[A-Z]", function(c) return string.char(c:byte() + 32) end))
end

-- entry = { kind = "item", "kill" ou "craft", prefab, name, used }
-- alias: não é o nome que o jogo mostra; whole: só vale escrito inteiro; id: só vale igual
local function add(entry, name, alias, whole, id)
    local folded = fold(name)
    if folded == "" then
        return
    end
    local f = { entry = entry, words = words(folded), joined = folded:gsub(" ", ""), alias = alias, whole = whole, id = id, size = 0, first = {} }
    for _, w in ipairs(f.words) do
        f.size, f.first[w[1]] = f.size + #w, true
    end
    -- palavra curta de outro idioma parece com qualquer coisa: "łoś", o alce polonês, é "lo"
    if not whole or id or f.size >= 4 or folded:byte() >= 128 then
        forms[#forms + 1] = f
        for first in pairs(f.first) do
            by_first[first] = by_first[first] or {}
            table.insert(by_first[first], f)
        end
    end
end

-- nomes repetidos: vale o que tem apelido, por ser comum; depois o que entra em receitas e o de
-- nome interno mais curto
local function better(a, b)
    if a.known ~= b.known then
        return a.known
    elseif (a.used or false) ~= (b.used or false) then
        return a.used or false
    end
    return #a.prefab < #b.prefab or #a.prefab == #b.prefab and a.prefab < b.prefab
end

local function build()
    forms, by_first, canon, kinds = {}, {}, {}, { item = {}, kill = {}, craft = {} }
    local used = {}
    for _, r in pairs(AllRecipes) do
        for _, v in ipairs(r.ingredients or {}) do
            used[v.type] = true
        end
    end

    local nicks, known = require("weaver_missoes/apelidos"), {}
    for _, list in pairs(nicks) do
        for prefab in pairs(list) do
            known[prefab] = true
        end
    end
    local named = { item = {}, kill = {}, craft = {} }
    local function offer(kind, prefab, name)
        local e = { kind = kind, prefab = prefab, name = name, used = used[prefab], known = known[prefab] or false }
        local key = fold(name)
        local had = named[kind][key]
        if key ~= "" and (had == nil or better(e, had)) then
            named[kind][key] = e
        end
    end
    for key, name in pairs(STRINGS.NAMES) do
        if type(name) == "string" and type(key) == "string" then
            local prefab = lower(key)
            local r = AllRecipes[prefab]
            if (r == nil or r.placer == nil) and GetInventoryItemAtlas(prefab .. ".tex", true) ~= nil then
                offer("item", prefab, name)
            end
        end
    end
    -- as criaturas do álbum do jogo; o nome do Galce, por exemplo, está em MOOSE1
    for prefab, d in pairs(require("screens/redux/scrapbookdata")) do
        if d.type == "creature" or d.type == "giant" then
            local name = STRINGS.NAMES[string.upper(prefab)] or STRINGS.NAMES[string.upper(tostring(d.name))]
            if type(name) == "string" then
                offer("kill", prefab, name)
                canon[prefab] = fold(name)
            end
        end
    end
    for id, r in pairs(AllRecipes) do
        local owner = ThePlayer
        if r.builder_skill == nil and (r.builder_tag == nil or owner ~= nil and owner:HasTag(r.builder_tag)) and (r.product or id) == id then
            local name = STRINGS.NAMES[string.upper(r.nameoverride or id)]
            if type(name) == "string" and (r.image ~= nil or r.imagefn ~= nil) then
                offer("craft", id, name)
            end
        end
    end
    for kind, list in pairs(named) do
        for key, e in pairs(list) do
            kinds[kind][e.prefab] = e
            add(e, e.name)
        end
    end
    -- criatura: qual prefab representa cada nome
    for prefab, key in pairs(canon) do
        canon[prefab] = named.kill[key].prefab
    end

    for code, list in pairs(nicks) do
        for prefab, all in pairs(list) do
            for _, kind in ipairs({ "item", "kill" }) do
                local e = kinds[kind][prefab]
                for name in (e ~= nil and all or ""):gmatch("[^|]+") do
                    -- o inglês é a língua da wiki: "3 pigs" vale em qualquer idioma, mas só igual,
                    -- senão "3 rotas" viraria comida podre ("rot")
                    local foreign = code ~= lang.code
                    add(e, name, true, foreign, foreign and code == "en" and #fold(name) == 3)
                end
            end
        end
    end
    -- o nome interno também serve, se for escrito inteiro: "40 log" em qualquer idioma
    for _, kind in ipairs({ "item", "kill" }) do
        for prefab, e in pairs(kinds[kind]) do
            add(e, (prefab:gsub("_", " ")), true, true, true)
        end
    end
end

------------------------------------------------------------------
-- comparação
------------------------------------------------------------------

-- numa palavra curta, só a vogal do fim pode mudar: rana/rane sim, rook/room não
local VOWELS = {}
for c in ("aeiouyаеиоуыэюяьй"):gmatch("[%z\1-\127\194-\244][\128-\191]*") do
    VOWELS[c] = true
end

-- Quanto uma palavra escrita vale por outra, de 0 a 1, e se é certeza (só o fim muda).
local function alike(a, b)
    if a.s == b.s then
        return 1, true
    end
    local p, la, lb = 0, #a, #b
    while p < la and p < lb and a[p + 1] == b[p + 1] do
        p = p + 1
    end
    local long = math.max(la, lb)
    if not b.wide and p >= 3 and long - p <= 3 and p / long >= .6 then
        local x, y = a[p + 1], b[p + 1]
        return .7 + .3 * p / long, p >= 4 or p / long >= .7 and (x == nil or VOWELS[x] or false) and (y == nil or VOWELS[y] or false)
    elseif not b.wide and p == 2 and long == 3 then
        return .75, false
    elseif p == la and (p >= 2 or b.wide) or b.wide and b.s:find(a.s, 1, true) ~= nil then
        return .6 + .3 * la / lb, false -- ainda está escrevendo
    end
    return 0, false
end

-- a nota de um nome para o que foi escrito, e se é certeza
local function score(form, typed, joined)
    if form.joined == joined then
        return form.whole and .97 or form.alias and .99 or 1, true
    elseif form.id then
        return 0, false
    end
    local sum, size, firm, seen = 0, 0, true, {}
    for _, t in ipairs(typed) do
        local best, sure, at = 0, false, nil
        for i, w in ipairs(form.words) do
            if not seen[i] then
                local v, f = alike(t, w)
                if v > best then
                    best, sure, at = v, f, i
                end
            end
        end
        if at == nil then
            return 0, false
        end
        seen[at] = true
        sum, size, firm = sum + best, size + #form.words[at], firm and sure
    end
    for i, w in ipairs(form.words) do
        if not seen[i] and (w.wide or #w > 2) then
            firm = false -- falta uma palavra do nome
        end
    end
    if form.whole and not firm then
        return 0, false
    end
    local value = sum / #typed * (.6 + .4 * size / form.size)
    return form.alias and value * .98 or value, firm
end

-- os nomes parecidos: entry -> { nota, certeza }
local function search(typed, joined, found)
    local list = by_first[typed[1][1]] or {}
    if typed[1].wide then
        list = forms -- sem espaços, a palavra pode estar no meio do nome
    end
    for _, f in ipairs(list) do
        local value, firm = score(f, typed, joined)
        if value > 0 then
            local had = found[f.entry]
            if had == nil or value > had[1] then
                found[f.entry] = { value, firm }
            end
        end
    end
end

------------------------------------------------------------------
-- a frase
------------------------------------------------------------------

local function cut(s, list, tail)
    for _, c in ipairs(list) do
        if #s > #c and (tail and s:sub(-#c) == c or not tail and s:sub(1, #c) == c) then
            return tail and s:sub(1, -#c - 1) or s:sub(#c + 1)
        elseif s == c then
            return ""
        end
    end
    return s
end

-- tira o verbo; nos idiomas sem espaço ele vem colado
local function without_kill(s)
    local rest, found = {}, false
    for w in s:gmatch("[^ ]+") do
        if not found and KILL[w] then
            found = true
        else
            rest[#rest + 1] = w
        end
    end
    s = table.concat(rest, " ")
    if not found then
        local at, len = nil, 0
        for w in pairs(KILL) do
            local i = w:byte() >= 228 and s:find(w, 1, true) or nil
            if i ~= nil and #w > len then
                at, len = i, #w
            end
        end
        if at ~= nil then
            return s:sub(1, at - 1) .. " " .. s:sub(at + len), true
        end
    end
    return s, found
end

-- { name = palavras do nome, n = quantidade ou nil, kill = pediu para matar }; nil se é só texto
local function read(text)
    local s, kill = without_kill(fold(text))
    local before, digits, after = s:match("^([^0-9]*)([0-9]+)([^0-9]*)$")
    if before == nil then
        if s:find("[0-9]") then
            return nil -- mais de um número é só texto
        end
        before, after = "", s
    end
    local n = tonumber(digits)
    if n ~= nil and (n < 1 or n > 9999) then
        return nil
    end
    -- "x40", "40x": só a letra sozinha
    before = before:gsub(" x$", " "):gsub("^x$", "")
    after = after:gsub("^x ", " ")
    after = cut(after:gsub("^ +", ""), COUNTERS)
    -- "40 toras", ou "통나무 40개 모으기", com o nome antes
    local name = before:find("[^ ]") and before or after
    for w in after:gmatch("[^ ]+") do
        name = LOOSE[w] and name or after
    end
    return { name = name:gsub("^ +", ""):gsub(" +$", ""), n = n, kill = kill }
end

-- as palavras do nome, com e sem o que sobra em volta
local function variants(name)
    local out = { name }
    local rest = {}
    for w in name:gmatch("[^ ]+") do
        if not LOOSE[w] then
            rest[#rest + 1] = w:byte() >= 234 and w:byte() <= 237 and cut(w, PARTICLES, true) or w
        end
    end
    rest = table.concat(rest, " ")
    if rest ~= "" and rest ~= name then
        out[2] = rest
    end
    return out
end

-- O que o texto pode querer dizer, do mais provável ao menos:
--   { kind = "item", "kill" ou "craft", prefab, n, name, sure = é isso mesmo }
-- Só a primeira pode ter sure. Lista vazia: é um lembrete comum.
function L.options(text, max)
    local q = read(text)
    if q == nil or q.name == "" then
        return {}
    end
    if forms == nil then
        build()
    end
    local found = {}
    for _, v in ipairs(variants(q.name)) do
        search(words(v), v:gsub(" ", ""), found)
    end
    local out = {}
    for e, r in pairs(found) do
        if e.kind == "kill" or not q.kill then
            local value = r[1]
            -- "5 aranhas" é matar; "4 coelhos" pode ser para uma receita
            if e.kind == "craft" then
                value = value - .03
            elseif e.kind == "item" and not e.used and kinds.kill[e.prefab] ~= nil and not q.kill then
                value = value - .02
            elseif e.kind == "kill" and not q.kill then
                value = value - .01
            end
            out[#out + 1] = { kind = e.kind, prefab = e.prefab, n = e.kind ~= "craft" and (q.n or 1) or nil, name = e.name,
                value = value, sure = r[2] and e.kind ~= "craft" and (q.n ~= nil or q.kill), entry = e }
        end
    end
    table.sort(out, function(a, b)
        if a.value ~= b.value then
            return a.value > b.value
        elseif a.entry ~= b.entry and a.prefab ~= b.prefab then
            return better(a.entry, b.entry)
        end
        return a.kind < b.kind
    end)
    -- a certeza de quem não ficou em primeiro não serve; e, com certeza, só fica o que é bem parecido
    local top, sure = {}, out[1] ~= nil and out[1].sure
    for i = 1, math.min(max or 5, #out) do
        if i == 1 or out[i].value >= (sure and .75 or .4) then
            top[#top + 1] = out[i]
            out[i].sure, out[i].entry = i == 1 and sure, nil
        end
    end
    return top
end

-- nome, quantidade e "item" ou "kill", quando dá para ter certeza
function L.parse(text)
    local o = L.options(text, 1)[1]
    if o ~= nil and o.sure then
        return o.prefab, o.n, o.kind
    end
end

-- Variantes que contam para quem pediu a criatura comum. Pedir a variante conta só ela.
local KIN = {
    hound = "firehound icehound mutatedhound", spider = "spider_warrior spider_hider spider_spitter spider_dropper spider_healer spider_moon spider_water",
    bee = "killerbee", koalefant_summer = "koalefant_winter", pigman = "pigguard", crawlinghorror = "terrorbeak",
    knight = "knight_nightmare", bishop = "bishop_nightmare", rook = "rook_nightmare",
}
L.KIN = KIN
local parent = {}
for base, list in pairs(KIN) do
    for v in list:gmatch("[^ ]+") do
        parent[v] = base
    end
end

-- true se a morte de prefab conta para quem pediu goal
function L.counts(prefab, goal)
    if prefab == goal or parent[prefab] == goal then
        return true
    end
    if forms == nil then
        build()
    end
    return canon[prefab] ~= nil and canon[prefab] == goal -- outra com o mesmo nome na tela
end

return L
