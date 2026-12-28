-- Peças usadas pelas janelas e pela tela do caminho: cores, textos, figuras e contas.

local Widget = require("widgets/widget")
local Image = require("widgets/image")
local ImageButton = require("widgets/imagebutton")
local Text = require("widgets/text")
local Fontes = require("weaver_missoes/fontes")
local tr = require("weaver_missoes/idioma").tr

local U = {}

U.GOLD, U.FOCUS = UICOLOURS.HIGHLIGHT_GOLD, UICOLOURS.GOLD_FOCUS
U.TEXT, U.DIM = { .96, .93, .86, 1 }, { .72, .69, .62, 1 }
U.GREEN, U.RED, U.BLUE = { .62, .88, .45, 1 }, { 1, .55, .45, 1 }, { .6, .82, 1, 1 }
U.NEAR = { 1, .66, .22, 1 } -- está em volta, falta pegar

-- Cada caminho, e cada rota dos bosses, tem a sua cor. accent: títulos, bordas e barra; card: fundo do cabeçalho e
-- da fase atual; dark: fundo das outras fases; line: a trilha que liga os passos.
U.THEME = {
    sobrevivencia = { accent = { .95, .76, .38, 1 }, card = { .29, .215, .125, 1 }, dark = { .15, .115, .08, 1 }, line = { .72, .55, .27, 1 } },
    base = { accent = { .60, .84, .42, 1 }, card = { .15, .25, .12, 1 }, dark = { .085, .13, .07, 1 }, line = { .40, .62, .27, 1 } },
    estacoes = { accent = { .96, .47, .38, 1 }, card = { .32, .125, .10, 1 }, dark = { .16, .075, .065, 1 }, line = { .72, .28, .22, 1 } },
    sombras = { accent = { .77, .62, .97, 1 }, card = { .22, .14, .32, 1 }, dark = { .115, .08, .165, 1 }, line = { .50, .35, .72, 1 } },
    lunar = { accent = { .56, .87, .93, 1 }, card = { .10, .24, .29, 1 }, dark = { .06, .125, .15, 1 }, line = { .28, .57, .64, 1 } },
    meus = { accent = { .88, .85, .76, 1 }, card = { .20, .19, .17, 1 }, dark = { .11, .105, .095, 1 }, line = { .5, .48, .42, 1 } },
}
U.THEME.bosses = U.THEME.estacoes

-- a cor e o desenho de uma fase
function U.theme_of(fase)
    return U.THEME[fase.rota ~= nil and fase.rota.id or "sobrevivencia"]
end

function U.pic_of(rota)
    return rota.id == "estacoes" and "bosses" or rota.id
end

-- "opcional", "habilidade" ou o personagem de quem é o passo; nil no passo comum
function U.tag(p)
    return p.skill and tr("habilidade") or p.opt and tr("opcional") or p.char ~= nil and U.char_name(p.char) or nil
end

function U.shade(c, k)
    return { c[1] * k, c[2] * k, c[3] * k, 1 }
end

function U.colour(t, c)
    t:SetColour(c[1], c[2], c[3], c[4] or 1)
end

-- texto que não atrapalha o mouse, com o canto de cima à esquerda em (x, y)
function U.label(parent, str, x, y, w, size, c, lines, font)
    local t = parent:AddChild(Text(font or CHATFONT_OUTLINE, size or 20))
    t:SetClickable(false)
    U.colour(t, c or U.TEXT)
    t:SetMultilineTruncatedString(str, lines or 1, w, nil, true)
    local tw, th = t:GetRegionSize()
    t:SetHAlign(ANCHOR_LEFT)
    t:SetVAlign(ANCHOR_TOP)
    -- a folga evita que o motor quebre a última palavra
    t:SetRegionSize(tw + 6, th + 2)
    t:SetPosition(x + (tw + 6) / 2, y - (th + 2) / 2)
    t.w, t.h = tw, th
    return t
end

-- label que tenta tamanhos menores em vez de cortar o texto ou partir uma palavra
function U.fit(parent, str, x, y, w, sizes, c, lines, font)
    for i, size in ipairs(sizes) do
        local t = U.label(parent, str, x, y, w, size, c, lines, font)
        if i == #sizes or t:GetString():gsub("[ \n]+", " ") == str then
            return t
        end
        t:Kill()
    end
end

-- área que recebe clique, sem desenho; canto de cima à esquerda em (x, y)
function U.hit(parent, x, y, w, h, fn)
    local b = parent:AddChild(ImageButton("images/ui.xml", "blank.tex", "blank.tex", "blank.tex", nil, nil, { 1, 1 }, { 0, 0 }))
    b.scale_on_focus, b.move_on_click = false, false
    b.clickoffset = Vector3(0, 0, 0)
    b:ForceImageSize(w, h)
    b:SetPosition(x + w / 2, y - h / 2)
    b:SetOnClick(fn)
    return b
end

function U.icon(parent, atlas, tex, x, y, size)
    local i = parent:AddChild(Image(atlas, tex))
    i:SetClickable(false)
    i:ScaleToSize(size, size)
    i:SetPosition(x, y)
    return i
end

function U.own(parent, name, x, y, size)
    return U.icon(parent, "images/" .. name .. ".xml", name .. ".tex", x, y, size)
end

-- um item largado; projeto é a figura do que ele ensina, com um papel no canto
function U.item(parent, e, x, y, size)
    U.icon(parent, e.atlas, e.tex, x, y, size)
    if e.plan then
        U.icon(parent, GetInventoryItemAtlas("blueprint_rare.tex"), "blueprint_rare.tex", x + size * .3, y - size * .28, size * .55)
    end
end

function U.rect(parent, x, y, w, h, c)
    local i = parent:AddChild(Image("images/global.xml", "square.tex"))
    i:SetClickable(false)
    i:SetSize(w, h)
    i:SetPosition(x, y)
    i:SetTint(c[1], c[2], c[3], c[4] or 1)
    return i
end

------------------------------------------------------------------
-- nomes e figuras
------------------------------------------------------------------

function U.item_name(prefab)
    return STRINGS.NAMES[string.upper(prefab)] or prefab
end

function U.recipe_name(recipe)
    return STRINGS.NAMES[string.upper(recipe.nameoverride or recipe.name)] or U.item_name(recipe.product or recipe.name)
end

function U.char_name(prefab)
    return STRINGS.CHARACTER_NAMES[prefab] or U.item_name(prefab)
end

-- short: debaixo do quadrado, onde a figura já diz o resto
function U.step_name(p, short)
    if p.txt ~= nil then
        return tr(p.txt)
    elseif p.craft ~= nil then
        return U.recipe_name(AllRecipes[p.craft])
    elseif p.kill ~= nil then
        local name = U.item_name(p.name or p.kill)
        return short and name or tr("Derrotar {1}", name)
    end
    return short and p.n > 1 and p.n .. " " .. U.item_name(p.have) or U.item_name(p.have)
end

-- atlas, figura e se ela já vem com moldura (as do álbum do jogo vêm)
function U.creature_icon(name)
    local tex = name .. ".tex"
    local atlas = GetScrapbookIconAtlas(tex)
    if atlas ~= nil then
        return atlas, tex, true
    end
    return "images/missoes.xml", "missoes.tex", false
end

function U.step_icon(p)
    if p.craft ~= nil then
        local r = AllRecipes[p.craft]
        return r:GetAtlas(), r.imagefn ~= nil and r.imagefn() or r.image, false
    elseif p.icon ~= nil or p.kill ~= nil then
        return U.creature_icon(p.icon or p.kill)
    end
    return GetInventoryItemAtlas(p.have .. ".tex"), p.have .. ".tex", false
end

-- "Inverno, por volta do dia 30". Só uma estimativa. short: só a estação
function U.when(p, short)
    local out = {}
    local est, dia = p.est or p.fase ~= nil and p.fase.est or nil, p.dia
    if est ~= nil then
        out[1] = STRINGS.UI.SERVERLISTINGSCREEN.SEASONS[string.upper(est)]
    end
    if short and #out > 0 then
        dia = nil
    end
    if type(dia) == "number" then
        out[#out + 1] = tr("por volta do dia {1}", dia)
    elseif dia ~= nil and dia[2] ~= nil then
        out[#out + 1] = tr("dias {1} a {2}", dia[1], dia[2])
    elseif dia ~= nil then
        out[#out + 1] = tr("a partir do dia {1}", dia[1])
    end
    return table.concat(out, ", ")
end

------------------------------------------------------------------
-- contas
------------------------------------------------------------------

-- Quanto há de um recurso: na mão e na mochila, em volta, e no total com os baús.
function U.have(prefab, need)
    local hand, ok = Fontes.hand(prefab, need)
    local near = Fontes.near[prefab] or 0
    local total = hand + near + Fontes.elsewhere(prefab)
    return { type = prefab, need = need, hand = hand, near = near, total = total, ok = ok }
end

-- "+5": quanto do que falta está em volta
function U.nearby(e)
    local n = e.ok and 0 or math.min(e.near or 0, math.ceil(e.need - e.hand))
    return n > 0 and "+" .. n or ""
end

-- "3/10": o que está com o jogador; passou do que precisa, mostra "10/10"
function U.amount(e)
    local need = math.floor(e.need + .5)
    return math.max(0, math.min(need, math.floor(e.hand))) .. "/" .. need
end

-- "Tora: com você 12, perto de você 5, Baús da base 28"
function U.where(prefab)
    local hand = Fontes.hand(prefab)
    local _, parts = Fontes.elsewhere(prefab)
    local out = { tr("com você {1}", hand) }
    if (Fontes.near[prefab] or 0) > 0 then
        out[2] = tr("perto de você {1}", Fontes.near[prefab])
    end
    for _, p in ipairs(parts) do
        out[#out + 1] = p.name .. " " .. p.n
    end
    return U.item_name(prefab) .. ": " .. table.concat(out, ", ")
end

-- receita comum, que qualquer um faz: serve para abrir "corda" em "grama cortada"
local function simple(prefab)
    local r = AllRecipes[prefab]
    if r ~= nil and r.placer == nil and r.builder_tag == nil and r.builder_skill == nil and not r.no_deconstruction
        and (r.product or r.name) == prefab and #(r.ingredients or {}) > 0 and #(r.character_ingredients or {}) == 0 then
        return r
    end
end

-- O que a receita pede. Cada linha tem raw, o que falta para fabricar um material que
-- também é receita; ready diz se já dá para fabricar.
function U.needs(owner, recipe)
    local builder = owner.replica.builder
    local out, ready = {}, true
    if builder == nil then
        return out, false
    end
    for _, v in ipairs(recipe.ingredients or {}) do
        local n = v.amount > 0 and math.max(1, RoundBiasedUp(v.amount * builder:IngredientMod())) or 0
        local e = U.have(v.type, n)
        e.atlas, e.tex, e.name = v:GetAtlas(), v:GetImage(), U.item_name(v.type)
        local part = not e.ok and simple(v.type) or nil
        if part ~= nil then
            e.raw = {}
            local times = math.ceil((n - e.hand) / (part.numtogive or 1))
            for _, w in ipairs(part.ingredients) do
                local x = U.have(w.type, w.amount * times)
                x.atlas, x.tex, x.name = w:GetAtlas(), w:GetImage(), U.item_name(w.type)
                e.raw[#e.raw + 1] = x
            end
        end
        out[#out + 1] = e
    end
    for _, v in ipairs(recipe.character_ingredients or {}) do
        local ok, n = builder:HasCharacterIngredient(v)
        out[#out + 1] = { need = v.amount, hand = n or 0, total = n or 0, ok = ok,
            atlas = v:GetAtlas(), tex = v:GetImage(), name = "" }
    end
    for _, e in ipairs(out) do
        ready = ready and e.ok
    end
    return out, ready and #out > 0
end

-- muda quando um material passa a precisar, ou deixa de precisar, dos ingredientes dele
function U.shape(list)
    local s = ""
    for _, e in ipairs(list) do
        s = s .. (e.raw ~= nil and "r" or "-")
    end
    return s
end

------------------------------------------------------------------
-- materiais em grade: a mesma coluna em todas as linhas da janela
------------------------------------------------------------------

local CELL, LINE_H, RAW_H = 152, 25, 18
-- dentro da célula: "+4" até NEAR_X, figura, "0/4", nome
local NEAR_X, PIC_X, COUNT_X, NAME_X = 25, 39, 54, 90

local function text(parent, str, x, y, w, size, c, align, font)
    local t = parent:AddChild(Text(font or CHATFONT_OUTLINE, size, str))
    t:SetClickable(false)
    U.colour(t, c)
    t:SetHAlign(align)
    t:SetRegionSize(w, size + 4)
    t:SetPosition(align == ANCHOR_RIGHT and x - w / 2 or x + w / 2, y)
    return t
end

-- "+4 [figura] 0/4 Tora", com o meio em y = 0. raw: a linha menor, do que se faz o
-- material, sem figura. Devolve a célula, a altura e a função que troca os números.
local function cell(parent, e, w, raw)
    local c, size = parent:AddChild(Widget("material")), raw and 14 or 17
    local near = text(c, "", NEAR_X, 0, 40, size, U.NEAR, ANCHOR_RIGHT)
    local count, tick
    if raw then
        count = text(c, "", COUNT_X, 0, 60, size, U.DIM, ANCHOR_LEFT)
    else
        U.icon(c, e.atlas, e.tex, PIC_X, 0, 23)
        count = text(c, "", COUNT_X, 0, 60, size, U.TEXT, ANCHOR_LEFT)
        tick = U.own(c, "feito", PIC_X - 6, -5, 15)
    end
    local h = raw and RAW_H or LINE_H
    if e.name ~= "" then
        -- nome comprido desce para a segunda linha
        local n = U.label(c, e.name, NAME_X, 0, math.max(20, w - NAME_X - 6), size - 2, U.DIM, 2)
        n:SetPosition(NAME_X + (n.w + 6) / 2, 0)
        h = math.max(h, n.h + 3)
    end
    return c, h, function(now)
        near:SetString(U.nearby(now))
        count:SetString(U.amount(now))
        if tick ~= nil then
            if now.ok then tick:Show() else tick:Hide() end
        end
    end
end

-- Desenha os materiais a partir de (x, y), em w de largura. Devolve a altura e a função que
-- troca os números. A altura não muda com eles: o lugar do "+4" está sempre reservado.
function U.grid(parent, list, x, y, w)
    local cols = math.max(1, math.floor(w / CELL))
    local cw, updates = w / cols, {}
    local top, i = y, 1
    -- uma fileira de células na mesma altura; at(e) diz o que desenhar de cada material
    local function line(raw, at)
        local cells, h = {}, 0
        for c = 0, cols - 1 do
            local e = at(list[i + c])
            if e ~= nil then
                local g, tall, update = cell(parent, e, cw, raw)
                cells[c], h = g, math.max(h, tall)
                updates[#updates + 1] = { update, i + c, at }
            end
        end
        for c, g in pairs(cells) do
            g:SetPosition(x + c * cw, top - h / 2)
        end
        top = top - h
        return h > 0
    end
    while i <= #list do
        local from, k = top, 1
        line(false, function(e) return e end)
        local function raw(n)
            return function(e) return e ~= nil and e.raw ~= nil and e.raw[n] or nil end
        end
        while line(true, raw(k)) do
            k = k + 1
        end
        for c = 1, cols - 1 do
            if list[i + c] ~= nil then
                U.rect(parent, x + c * cw - 1, (from + top) / 2, 2, from - top - 6, { 1, .95, .8, .28 })
            end
        end
        i = i + cols
    end
    local function show(now)
        for _, u in ipairs(updates) do
            local e = u[3](now[u[2]])
            if e ~= nil then
                u[1](e)
            end
        end
    end
    show(list)
    return y - top, show
end

-- Os drops em grade, "[figura] 6-7 Carne", em cols colunas; quem não cai sempre mostra a
-- chance, na cor c. Devolve a altura.
function U.loot(parent, list, x, y, w, cols, c)
    local cw, top, counts, wide = w / cols, y, {}, 0
    for i, e in ipairs(list) do
        counts[i] = U.label(parent, e.n, 0, 0, 80, 17, e.lo == 0 and c or U.TEXT)
        wide = math.max(wide, counts[i].w)
    end
    local at = 34 + wide + 10 -- os nomes, na mesma coluna em todas as linhas
    for i = 1, #list, cols do
        local h, cells = 30, {}
        for k = 0, cols - 1 do
            local e = list[i + k]
            if e ~= nil then
                cells[k] = U.label(parent, e.name, 0, 0, cw - at - 8, 15, e.want and U.TEXT or U.DIM, 3)
                h = math.max(h, cells[k].h + 4)
            end
        end
        for k, n in pairs(cells) do
            local left, mid, count = x + k * cw, top - h / 2, counts[i + k]
            U.icon(parent, "images/hud.xml", "inv_slot.tex", left + 14, mid, 28)
            U.item(parent, list[i + k], left + 14, mid, 23)
            count:SetPosition(left + 34 + (count.w + 6) / 2, mid)
            n:SetPosition(left + at + (n.w + 6) / 2, mid)
            if k > 0 then
                U.rect(parent, left - 6, mid, 2, h - 8, { 1, .95, .8, .28 })
            end
        end
        top = top - h
    end
    return y - top
end

-- a conta de um recurso bruto, na linha de baixo e sem figura: a dele já está no título
function U.tally(parent, x, y)
    local near = text(parent, "", x + NEAR_X, y, 40, 17, U.NEAR, ANCHOR_RIGHT)
    local count = text(parent, "", x + NEAR_X + 8, y, 80, 17, U.TEXT, ANCHOR_LEFT)
    return LINE_H - 2, function(now)
        near:SetString(U.nearby(now))
        count:SetString(U.amount(now))
    end
end

return U
