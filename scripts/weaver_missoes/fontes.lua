-- De onde vêm os recursos. "Com você" já vem pronta; outros mods acrescentam as suas
-- (baús da base, outros jogadores) pela porta, sem este mod saber como elas contam.

-- near: o que há no chão e para colher em volta (perto.lua), prefab -> quantos
local F = { list = {}, owner = nil, near = {} }

-- count(prefab) -> quantos existem ali. Sem count, a fonte sai.
function F.set(id, name, count)
    for i = #F.list, 1, -1 do
        if F.list[i].id == id then
            table.remove(F.list, i)
        end
    end
    if type(count) == "function" then
        table.insert(F.list, { id = id, name = tostring(name or id), count = count })
    end
end

-- na mão, na mochila e no que está aberto: o mesmo que a fabricação do jogo enxerga
function F.hand(prefab, need)
    local inventory = F.owner ~= nil and F.owner.replica.inventory or nil
    if inventory == nil then
        return 0, false
    end
    local has, n = inventory:Has(prefab, math.max(1, need or 1), true)
    return n or 0, has
end

-- soma das outras fontes e a parte de cada uma
function F.elsewhere(prefab)
    local total, parts = 0, {}
    for _, s in ipairs(F.list) do
        local ok, n = pcall(s.count, prefab)
        n = ok and type(n) == "number" and n or 0
        if n > 0 then
            total = total + n
            parts[#parts + 1] = { name = s.name, n = n }
        end
    end
    return total, parts
end

------------------------------------------------------------------
-- "40 toras" -> log, 40
------------------------------------------------------------------

local FOLD = {
    a = "áàãâäåąÁÀÃÂÄÅĄ", e = "éèêëęÉÈÊËĘ", i = "íìîïÍÌÎÏ", o = "óòõôöÓÒÕÔÖ", u = "úùûüÚÙÛÜ",
    c = "çćÇĆ", n = "ñńÑŃ", s = "śŚ", z = "źżŹŻ", l = "łŁ",
}
local PLAIN = {}
for plain, set in pairs(FOLD) do
    for c in set:gmatch("[\194-\244][\128-\191]*") do
        PLAIN[c] = plain
    end
end

-- sem acento, em minúsculas e sem o "s" do plural. Nada de %w nem lower(): eles seguem
-- o idioma do Windows e quebram as letras de fora do inglês.
function F.fold(s)
    s = tostring(s):gsub("[\194-\244][\128-\191]*", PLAIN)
    s = s:gsub("[A-Z]", function(c) return string.char(c:byte() + 32) end)
    s = s:gsub("\208([\144-\159])", function(c) return "\208" .. string.char(c:byte() + 32) end)
    s = s:gsub("\208([\160-\175])", function(c) return "\209" .. string.char(c:byte() - 32) end)
    s = (s .. " "):gsub("s ", " "):gsub(" +", " "):gsub("^ ", ""):gsub(" $", "")
    return s
end

local names = nil

-- nome do item no idioma do jogo -> prefab, só do que cabe no inventário
local function index()
    names = {}
    local used = {}
    for _, r in pairs(AllRecipes) do
        for _, v in ipairs(r.ingredients or {}) do
            used[v.type] = true
        end
    end
    local function better(a, b) -- nomes repetidos: vale o que entra em receitas, depois o mais curto
        if (used[a] or false) ~= (used[b] or false) then
            return used[a] or false
        end
        return #a < #b or (#a == #b and a < b)
    end
    for key, name in pairs(STRINGS.NAMES) do
        if type(name) == "string" and type(key) == "string" then
            local prefab = key:gsub("[A-Z]", function(c) return string.char(c:byte() + 32) end)
            local recipe, folded = AllRecipes[prefab], F.fold(name)
            if (recipe == nil or recipe.placer == nil) and folded ~= "" and (names[folded] == nil or better(prefab, names[folded]))
                and GetInventoryItemAtlas(prefab .. ".tex", true) ~= nil then
                names[folded] = prefab
            end
        end
    end
end

function F.prefab_named(name)
    if names == nil then
        index()
    end
    return names[F.fold(name)]
end

------------------------------------------------------------------
-- "matar 5 aranhas" -> spider, 5
------------------------------------------------------------------

-- como o jogador escreve "matar" em cada idioma, já sem acento nem "s" final (F.fold)
local KILL = {}
for w in ("matar mata mate derrotar derrote vencer vença caçar cace kill slay defeat hunt derrota vencer tuer tuez tue vaincre töten töte besiegen "
    .. "uccidere uccidi sconfiggi zabić zabij pokonaj pokonać убить убей победить убейте 처치 잡기 击杀 杀死 杀 擊殺 殺死 殺"):gmatch("[^ ]+") do
    KILL[F.fold(w)] = true
end

local creatures = nil

-- nome da criatura no idioma do jogo -> prefab, pelo álbum do jogo
function F.creature_named(name)
    if creatures == nil then
        creatures = {}
        for prefab, d in pairs(require("screens/redux/scrapbookdata")) do
            local shown = (d.type == "creature" or d.type == "giant") and STRINGS.NAMES[string.upper(prefab)] or nil
            if type(shown) == "string" then
                local key = F.fold(shown)
                if creatures[key] == nil or #prefab < #creatures[key] or #prefab == #creatures[key] and prefab < creatures[key] then
                    creatures[key] = prefab
                end
            end
        end
    end
    return creatures[F.fold(name)]
end

-- o texto sem o verbo, ou nil se não pede para matar nada
local function without_kill(text)
    local rest, found = {}, false
    for w in text:gmatch("[^ ]+") do
        if not found and KILL[F.fold(w)] then
            found = true
        else
            rest[#rest + 1] = w
        end
    end
    if not found then -- idiomas que não usam espaço
        for w in pairs(KILL) do
            if w:byte() >= 228 and text:sub(1, #w) == w then
                return text:sub(#w + 1)
            end
        end
    end
    return found and table.concat(rest, " ") or nil
end

-- quantidade e nome num texto curto; mais de um número é só texto. (%d segue o idioma do
-- Windows e toma pedaços de letras russas por números.)
local function split(text)
    local n, name = text:match("^[^0-9]*([0-9]+) *[xX]? +([^0-9]+)$")
    if n == nil then
        n, name = text:match("^[^0-9]*([0-9]+)([\128-\255][^0-9]*)$") -- idiomas que não usam espaço
    end
    if n == nil then
        name, n = text:match("^([^0-9]-) +[xX]?([0-9]+)$")
    end
    n = tonumber(n)
    if n ~= nil and n >= 1 and n <= 9999 then
        return n, name
    end
end

-- "40 toras", "Juntar 40 toras", "Tora x40": item. "Matar 5 aranhas", "matar Cervoclope": morte.
-- Qualquer outra coisa é só texto.
function F.parse(text)
    local hunt = without_kill(text)
    local n, name = split(hunt or text)
    if hunt ~= nil then
        local prefab = F.creature_named(name or hunt)
        if prefab ~= nil and (n ~= nil or not hunt:find("[0-9]")) then
            return prefab, n or 1, "kill"
        end
        return nil
    end
    if n == nil then
        return nil
    end
    local prefab = F.prefab_named(name)
    if prefab ~= nil then
        return prefab, n, "item"
    end
    prefab = F.creature_named(name)
    if prefab ~= nil then
        return prefab, n, "kill"
    end
end

return F
