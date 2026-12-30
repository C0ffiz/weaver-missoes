-- As janelas e a tela cheia num idioma; run.py repete este arquivo para cada idioma do jogo.

local MOD = "weaver_missoes"
local H = assert(loadstring(HOST.read("../mods/" .. MOD .. "/tests/apoio.lua"), "@apoio.lua"))()
local step, board = H.step, nil

local function width_of(w)
    local width = 0
    for line in (w:GetString() .. "\n"):gmatch("(.-)\n") do
        width = math.max(width, HOST.text_width(w.font or CHATFONT, w.size or 20, line))
    end
    return width * w:GetScale().x
end

-- nada passa da borda de cada janela, e nenhuma fica em cima da outra
local function check(where, free)
    step()
    for i, a in ipairs(board.panels) do
        for j = i + 1, free and 0 or #board.panels do
            local b = board.panels[j]
            local p, q = a:GetPosition(), b:GetPosition()
            T.ok(p.x + a.w <= q.x or q.x + b.w <= p.x or p.y - a.h >= q.y or q.y - b.h >= p.y, where .. ": " .. a.id .. " e " .. b.id .. " se cobrem")
        end
    end
    if HOST.shots then
        shot("missoes-" .. require("weaver_missoes/idioma").code .. "-" .. where)
    end
    for _, panel in ipairs(board.panels) do
        local x0 = panel:GetWorldPosition().x
        local function walk(w)
            if w.shown == false then return end
            if w.GetString ~= nil and w:GetString() ~= "" then
                local at, region = w:GetWorldPosition().x, w:GetRegionSize() * w:GetScale().x
                -- quem se alinha à direita ocupa o fim do lugar dele
                local width = width_of(w)
                local left = w.halign == ANCHOR_RIGHT and at + region / 2 - width or at - region / 2
                T.ok(left >= x0 - 1 and left + width <= x0 + panel.w + 1, where .. ", " .. panel.id .. ": passa da borda: " .. w:GetString())
            end
            for _, c in pairs(w.children) do walk(c) end
        end
        walk(panel)
    end
end

local function phases()
    local C, out = require("weaver_missoes/campanha"), {}
    out[1] = C.tronco
    for _, l in ipairs(C.trilhas) do
        for _, x in ipairs(l.rotas or { l }) do
            for _, f in ipairs(x.fases) do out[#out + 1] = f end
        end
    end
    for _, list in pairs(require("weaver_missoes/personagens")) do
        out[#out + 1] = { nome = C.tronco.nome, porque = C.tronco.porque, passos = list }
    end
    return out
end

T.test("segue o idioma do jogo, com tudo traduzido", function()
    boot_game({ enabled = { [MOD] = true } })
    H.use_mouse()
    local L = require("weaver_missoes/idioma")
    local code = LOC.GetLocaleCode()
    T.eq(L.code, ({ mex = "es" })[code] or code)
    local keys = L.load("en")
    local n = 0
    for key in pairs(keys) do
        n = n + 1
        for _, c in ipairs(L.LANGS) do
            local s = L.load(c)[key]
            T.ok(type(s) == "string" and s ~= "", c .. " sem tradução: " .. key)
            for _, mark in ipairs({ "{1}", "{2}" }) do
                T.eq(s:find(mark, 1, true) ~= nil, key:find(mark, 1, true) ~= nil, c .. ", marcador: " .. key)
            end
            for mark in key:gmatch("%[[a-z0-9_]+%]") do
                T.ok(s:find(mark, 1, true) ~= nil, c .. ", nome do jogo " .. mark .. ": " .. key)
            end
        end
    end
    T.ok(n > 120)
    for _, f in ipairs(phases()) do
        T.ok(keys[f.nome] and keys[f.porque], f.nome)
        for _, p in ipairs(f.passos) do
            T.ok(keys[p.dica] and (p.txt == nil or keys[p.txt]), "sem tradução: " .. tostring(p.dica))
        end
    end
    local D = require("weaver_missoes/drops")
    for item, why in pairs(D.serve) do T.ok(type(why) == "table" or keys[why], "sem tradução: " .. item) end
    for who, def in pairs(D.criaturas) do T.ok((def.nota == nil or keys[def.nota]) and (def.titulo == nil or keys[def.titulo]), "sem tradução: " .. who) end
    local info = KnownModIndex:GetModInfo(MOD)
    T.ok(info.name:find("^Weaver ") ~= nil and #info.configuration_options == 2)
    T.eq(info.configuration_options[2].options[1].description, ({
        pt = "Sim", en = "Yes", es = "Sí", fr = "Oui", de = "Ja", it = "Sì", pl = "Tak", ru = "Да", ko = "예", zh = "是", zht = "是" })[L.code])
    local main = open_menu()
    TheFrontEnd:PopScreen(main)
end)

T.test("os exemplos da dica são entendidos pelo próprio mod", function()
    H.enter("wolfgang")
    board = H.board
    H.mouse.x, H.mouse.y = 760, 660
    local F, L = require("weaver_missoes/leitura"), require("weaver_missoes/idioma")
    local p, n, kind = F.parse("40 " .. STRINGS.NAMES.LOG)
    T.eq(tostring(p) .. tostring(n) .. tostring(kind), "log40item")
    -- "matar 5 aranhas", como a dica deste idioma ensina
    local hint = L.tr("Enter guarda, Esc sai. “{1}” conta o que você junta; “matar 5 {2}” conta as mortes.", "x", STRINGS.NAMES.SPIDER)
    local verb = ({ pt = "matar", en = "kill", es = "matar", fr = "tuer", de = "töten", it = "uccidi", pl = "zabij", ru = "убить",
        ko = "처치", zh = "击杀", zht = "擊殺" })[L.code]
    T.ok(hint:find(verb .. " 5 " .. STRINGS.NAMES.SPIDER, 1, true), hint)
    p, n, kind = F.parse(verb .. " 5 " .. STRINGS.NAMES.SPIDER)
    T.eq(tostring(p) .. tostring(n) .. tostring(kind), "spider5kill", "[" .. verb .. "]")
end)

T.test("frases de jogador neste idioma: plural, caso, artigo e apelido", function()
    local F, L = require("weaver_missoes/leitura"), require("weaver_missoes/idioma")
    -- sem --render os nomes do jogo ficam em inglês, e só as frases em inglês valem
    local code = HOST.shots and L.code or "en"
    local all = assert(loadstring(HOST.read("../mods/" .. MOD .. "/tests/frases.lua"), "@frases.lua"))()
    for s, want in pairs(all[code]) do
        local p, n, kind = F.parse(s)
        T.eq(p ~= nil and kind .. " " .. p .. " " .. n or "-", want, s)
    end
    -- em inglês, como na wiki, vale em todos os idiomas, até a palavra de três letras
    for s, want in pairs({
        ["kill 3 pigs"] = "kill pigman 3", ["kill the pig"] = "kill pigman 1", ["kill 3 bats"] = "kill bat 3", ["kill 5 bees"] = "kill bee 5", ["kill 4 dogs"] = "kill hound 4",
        ["kill 2 cats"] = "kill catcoon 2", ["kill 5 spiders"] = "kill spider 5", ["6 eggs"] = "item bird_egg 6", ["40 logs"] = "item log 40",
        ["3 pigarros"] = "-", ["kill 2 apex"] = "-", ["Dia 3"] = "-",
    }) do
        local p, n, kind = F.parse(s)
        T.eq(p ~= nil and kind .. " " .. p .. " " .. n or "-", want, s)
    end
    -- o que a lista grava quando o jogador escolhe tem de ser entendido de novo se ele editar
    for _, prefab in ipairs({ "spider", "deerclops", "pigman", "hound", "moose", "beequeen", "spider_warrior" }) do
        local name
        for _, o in ipairs(F.options(prefab:gsub("_", " "), 9)) do
            if o.kind == "kill" and o.prefab == prefab then name = o.name end
        end
        local p, n, kind = F.parse(L.tr("matar {1} {2}", 5, name))
        T.eq(tostring(p) .. tostring(n) .. tostring(kind), prefab .. "5kill", tostring(name))
    end
end)

T.test("a lista de sugestões cabe na janela", function()
    local list, panel = board.list, board.panels.meus
    for _, w in ipairs({ 220, 306, 600 }) do
        for _, s in ipairs({ "5 " .. STRINGS.NAMES.SPIDER, "3 " .. STRINGS.NAMES.THULECITE, STRINGS.NAMES.PURPLEGEM:sub(1, 6) }) do
            if list:Fill(s, 0, 0, w, 600, 0, panel.theme) then
                for _, t in ipairs(H.texts(list)) do T.ok(not t:find("...", 1, true) or w == 220, w .. " cortado: " .. t) end
            end
        end
    end
    list:Clear()
end)

T.test("nada passa da borda, em janelas estreitas e largas, com conteúdo pequeno e grande", function()
    local J = board.jornada
    check("tronco")
    for _, char in ipairs({ "wickerbottom", "wathgrithr", "wolfgang" }) do
        H.enter(char)
        board = H.board
        for _, t in ipairs(H.texts(board.panels.sobrevivencia.head)) do
            T.ok(not t:find("...", 1, true), "título cortado: " .. t)
        end
    end
    J = board.jornada
    board.data:add(("palavra "):rep(20))
    board.data:add("matar 5 " .. STRINGS.NAMES.SPIDER)
    board.data:toggle_recipe("heatrock")
    J:mark_phase(J.tronco, true)
    J:mark(J.trilhas.base.fases[1].passos[1], true)
    board:Window("meus").open = nil
    board.panels.sobrevivencia:Refresh()
    check("aberto")
    step(14)
    for _, size in ipairs({ { nil, nil, nil }, { 220, 400, 1 }, { 330, 500, 1.6 }, { 600, 500, .7 } }) do
        local id = tostring(size[1] or "padrao")
        board:UI().zoom = size[3]
        for _, p in ipairs(board.panels) do
            p:UI().w, p:UI().h = size[1], size[2]
        end
        for n = 1, 7 do
            J:choose(J.trilhas.bosses.rotas[n % 3 + 1])
            for _, l in ipairs(J.trilhas) do
                local f = J:rota(l).fases[n]
                if f ~= nil then J:show(f) end
            end
            for _, p in ipairs(board.panels) do p.first = 1 end
            board:Refresh()
            check(id .. "-" .. n, size[1] == 600) -- quatro tão grandes não cabem na tela
            for _, p in ipairs(board.panels) do p:Scroll(5) end
            check(id .. "-" .. n .. "b", size[1] == 600)
        end
    end
    board:ResetWindows()
    step()
    T.eq(T.logged("[Missoes] ERRO"), nil)
end)

T.test("a dica cabe na tela, em todos os passos", function()
    for _, f in ipairs(board.jornada.fases) do
        local panel = board.panels[f.trilha ~= nil and f.trilha.id or "sobrevivencia"]
        for _, p in ipairs(f.passos) do
            board:Say(panel:StepTip(p), panel)
            local text = board.tip:GetString()
            T.ok(text ~= "" and not text:find("...", 1, true), "cortada: " .. text)
        end
    end
    board:Say()
end)

T.test("tela cheia: os textos cabem nos seus lugares e no menu lateral", function()
    H.loot()
    board:Path("base")
    step()
    local s = TheFrontEnd:GetActiveScreen()
    local L, Drops = require("weaver_missoes/idioma"), require("weaver_missoes/drops")
    local function cut(root, where)
        for _, t in ipairs(H.texts(root)) do T.ok(not t:find("...", 1, true), where .. " cortado: " .. t) end
    end
    local function low(w)
        local y = 0
        if w.GetString ~= nil and w:GetString() ~= "" then
            local _, h = w:GetRegionSize()
            y = w:GetPosition().y - h / 2
        end
        for _, c in pairs(w.children) do y = math.min(y, low(c)) end
        return y
    end
    local U = require("weaver_missoes/comum")
    -- sem --render a largura das letras é estimada, e um texto pode ganhar uma linha que não existe
    local function describe(s, mine)
        for _, n in ipairs(s.nodes) do
            if not mine or n.p.char ~= nil then
                s:Describe(n)
                cut(s.side, n.p.id)
                T.ok(low(s.side) > (HOST.shots and -636 or -660), n.p.id .. ": passa do fim do menu")
                T.eq(table.contains(H.texts(s.side), L.tr(n.p.kill == "sharkboi" and "O que ele dá em troca de peixes" or "O que larga")), n.p.kill ~= nil, n.p.id)
                -- nenhum monstro ficou de fora por falta de espaço
                local items = { n.p.have }
                for _, e in ipairs(n.p.craft ~= nil and U.needs(ThePlayer, AllRecipes[n.p.craft]) or {}) do
                    items[#items + 1] = e.type
                    for _, r in ipairs(e.raw or {}) do items[#items + 1] = r.type end
                end
                for _, c in ipairs(n.p.kill == nil and not s.jornada:is_done(n.p) and Drops.who(items, n.p.alvo) or {}) do
                    local all = table.concat(H.texts(s.side), "|"):gsub("[ \n]+", " ")
                    T.ok(all:find(c.name, 1, true), n.p.id .. ", faltou " .. c.name)
                end
            end
        end
    end
    describe(s)
    for _, f in ipairs(s.jornada.fases) do
        s:Describe({ f = f, x = 0 })
        cut(s.side, f.id)
    end
    s:Describe(nil)
    for _, root in ipairs({ s.map, s.heads, s.top, s.links }) do
        for _, w in pairs(root.children) do
            w:Show()
            cut(w, "tela cheia")
        end
    end
    s:Move()
    if HOST.shots then
        for _, n in ipairs(s.nodes) do
            if n.p.kill == "crabking" then -- o que tem mais drops
                s:GoTo(n.p, true)
                s:Describe(n)
            end
        end
        step(.5)
        shot("caminho-" .. require("weaver_missoes/idioma").code)
    end
    s:Close()
    step()
    -- os passos próprios de cada personagem
    for char in pairs(require("weaver_missoes/personagens")) do
        H.enter(char)
        board = H.board
        board:Path("base")
        step()
        s = TheFrontEnd:GetActiveScreen()
        describe(s, true)
        s:Close()
        step()
    end
end)
