-- Rode na pasta do Workshop Weaver: python tests/game/run.py --mod weaver_missoes
-- O mod inteiro contra os scripts reais do jogo; o mundo e o jogador são de mentira.

local MOD = "weaver_missoes"
local FILE, INBOX = "weaver_missoes.json", "weaver_missoes_entrada.json"

local H = assert(loadstring(HOST.read("../mods/" .. MOD .. "/tests/apoio.lua"), "@apoio.lua"))()
local find, texts, shows, step, row, has_row, head, title, saved, key = H.find, H.texts, H.shows, H.step, H.row, H.has_row, H.head, H.title, H.saved, H.key
local mouse, panel = H.mouse, nil

local function J() return panel.jornada end
local function lane(id) return J().trilhas[id] end
local function look(id) panel = H.look(id) return panel end
local function board() return H.board end
local function passo(id)
    for _, f in ipairs(J().fases) do
        for _, p in ipairs(f.passos) do if p.id == id then return p end end
    end
    error("não há o passo " .. id, 2)
end
local function done(id) return J():is_done(passo(id)) end
local function name(p) return require("weaver_missoes/comum").step_name(p) end
local function away() mouse.x, mouse.y = 300, 200 end
local function over() mouse.x, mouse.y = 640 + panel:GetPosition().x + 60, 690 end
local function wake() if not panel.active then if panel.shield.shown then panel.shield.onclick() else H.board:Activate(panel) end step() end end
local function sleep() H.board:Activate(nil) end
-- cumpre os primeiros dias, ou volta a eles
local function trunk(on)
    J():mark_phase(J().tronco, on)
    J().state.off = {} -- desmarcado pelo jogador não se marca sozinho; aqui é só o teste arrumando a mesa
    step(14)
end

T.test("liga o mod: opções traduzidas, ícone e nenhum erro", function()
    boot_game({ enabled = { [MOD] = true } })
    local info = KnownModIndex:GetModInfo(MOD)
    T.eq(info.name, "Weaver Missões")
    T.eq(#info.configuration_options, 2)
    T.ok(not KnownModIndex:IsModKnownBad(MOD))
    H.use_mouse()
    local main = open_menu()
    TheFrontEnd:PushScreen(require("screens/redux/modsscreen")())
    step()
    TheFrontEnd:PopScreen()
    TheFrontEnd:PopScreen(main)
end)

T.test("mundo novo: os primeiros dias já estão lá; os três caminhos, trancados", function()
    T.ok(H.enter("wolfgang") ~= nil, "as janelas não apareceram: " .. tostring(T.logged("[Missoes] ERRO")))
    panel = H.panel
    T.eq(T.logged("[Missoes] ERRO"), nil)
    T.ok(shows("Missões Wolfgang") and not shows("Teste"), "o personagem, não o mundo")
    T.ok(shows("Primeiros dias") and shows("dias 1 a 8") and shows("0/8") and shows("Abrir todas as missões"))
    T.ok(has_row(STRINGS.NAMES.AXE) and has_row(STRINGS.NAMES.PICKAXE))
    for _, id in ipairs({ "base", "bosses" }) do
        local p = board().panels[id]
        T.ok(p:Locked() and not p:IsOpen() and p.w < 80, id)
        T.ok(find(p.head, function(w) return w.texture == "cadeado.tex" end) ~= nil)
    end
    T.ok(not board().panels.meus:IsOpen() and not board().panels.meus:Locked())
    shot("missoes-inicio")
    -- o cadeado abre a tela cheia, que mostra o que vem depois
    title(board().panels.base).ondown()
    title(board().panels.base).onclick()
    step()
    T.eq(TheFrontEnd:GetActiveScreen().name, "WeaverCaminho")
    TheFrontEnd:GetActiveScreen():Close()
    step()
end)

T.test("parada, a janela só tem o clique que a ativa; fora dela, volta a ficar parada", function()
    over()
    step(1)
    T.ok(not panel.active and panel.shield.shown, "passar o mouse não ativa")
    T.eq(panel.glow, 0)
    T.eq(board():Hovered(), false)
    T.ok(panel.shield.size_x >= panel.w and panel.shield.size_y >= panel.h, "o escudo cobre tudo")
    panel.shield.onclick()
    step(1)
    T.ok(panel.active and not panel.shield.shown and board():Hovered() == panel)
    T.eq(J():total(), 0, "o clique que ativa não marca nada")
    T.eq(panel.glow, 1)
    shot("missoes-ativa")
    away()
    step(1)
    T.ok(panel.active, "tirar o mouse não desativa")
    mouse.down = true
    step()
    mouse.down = false
    step()
    T.ok(not panel.active and panel.shield.shown, "clicou no mundo")
end)

T.test("a roda na janela ativa não mexe no zoom do jogo; parada ou fora dela, mexe", function()
    local pc = ThePlayer.components.playercontroller
    local function zooms()
        pc.lastzoomtime = -99
        pc:DoCameraControl()
        return GetStaticTime() - pc.lastzoomtime > 1
    end
    wake()
    over()
    step()
    T.ok(board():Hovered() and not zooms())
    away()
    step()
    T.ok(zooms(), "com o mouse no mundo")
    over()
    sleep()
    step()
    T.ok(zooms(), "com a janela parada")
    T.eq(H.camera_calls, 3, "a função do jogo continua sendo chamada")
    away()
end)

T.test("opacidade: a janela parada tem exatamente a que o jogador escolheu, até 100%", function()
    -- o que o motor recebeu
    local function alpha(w) local r = ENGINE.rec_of(w) return (r.tint or r.colour)[4] end
    local function word(p, s) return find(p, function(w) return w.GetString ~= nil and w:GetString() == s end) end
    trunk(true)
    wake()
    step(1)
    local seen = {}
    for i = 1, 5 do
        head("opaco.tex").onclick()
        seen[i] = board():Fade()
        T.ok(board().tip:GetString():find(tostring(math.floor(seen[i] * 100 + .5)) .. "%%"), board().tip:GetString())
        step(1)
        for _, id in ipairs({ "sobrevivencia", "base", "bosses" }) do
            local p = board().panels[id]
            T.ok(math.abs(alpha(p.back) - seen[i]) < .01, id .. ", fundo: " .. alpha(p.back) .. " em " .. seen[i])
            T.ok(math.abs(alpha(word(p, p:Title())) - (.65 + .35 * seen[i])) < .01, "o texto some menos")
        end
        step(2)
        T.ok(alpha(panel.back) >= .95 and alpha(word(panel, panel:Title())) == 1, "ativa, volta inteira")
    end
    T.eq(table.concat(seen, " "), "0.5 0.25 0 1 0.75")
    head("opaco.tex").onclick()
    step(3)
    sleep()
    step(1)
    H.bag = { twigs = 1 }
    ThePlayer:PushEvent("itemget")
    step(1)
    T.ok(math.abs(alpha(word(row(STRINGS.NAMES.TRAP), "1/2")) - .825) < .01, "um número que muda continua transparente")
    H.bag = {}
    ThePlayer:PushEvent("itemlose")
    step(1)
    T.ok(saved():find('"fade":0.5', 1, true))
    board():UI().fade = 1
    wake()
    sleep()
    step(1)
    T.eq(alpha(panel.back), 1)
    shot("missoes-opaca")
    board():UI().fade = nil
    trunk(false)
end)

T.test("o título só arrasta: clicar nele não abre nada", function()
    local before = #panel.rows
    title().ondown()
    title().onclick()
    step()
    T.eq(#panel.rows, before)
    T.eq(TheFrontEnd:GetActiveScreen(), H.hud)
end)

T.test("recursos em volta: chão, plantas prontas, árvores e pedras, em outra cor", function()
    local function thing(prefab, tags, n)
        local e = H.ent(prefab, tags)
        if n ~= nil then
            e:AddTag("_stackable")
            rawset(e, "replica", { stackable = { StackSize = function() return n end } })
        end
        return e
    end
    H.bag = { twigs = 1 }
    H.around = { thing("cutgrass", { "_inventoryitem" }, 5), thing("grass", { "pickable", "plant" }), thing("grass", { "plant" }),
        thing("evergreen", { "tree" }), thing("evergreen", { "tree", "stump" }), thing("rock2", { "boulder" }), thing("twigs", { "_inventoryitem", "INLIMBO" }, 9) }
    step(1.5)
    local near = require("weaver_missoes/fontes").near
    T.ok(near.cutgrass == 6 and near.log == nil and near.rocks == nil, "sem machado nem picareta, árvore e pedra não contam")
    H.tools = { CHOP_tool = true, MINE_tool = true }
    step(1.5)
    near = require("weaver_missoes/fontes").near
    T.eq(near.cutgrass, 6, "cinco no chão e uma moita pronta; a colhida não conta")
    T.eq(near.log, 1, "o toco não conta")
    T.ok(near.rocks == 3 and near.goldnugget == 1 and near.twigs == nil, "o que está guardado não conta")
    local torch = row(STRINGS.NAMES.TORCH)
    local all = table.concat(texts(torch), " ")
    T.ok(all:find("+2", 1, true) and all:find("0/2", 1, true) and all:find("1/2", 1, true), all)
    -- só o que está em volta é colorido; a conta é sempre branca
    local U = require("weaver_missoes/comum")
    local function colour_of(s) return find(torch, function(w) return w.GetString ~= nil and w:GetString() == s end).colour end
    for i = 1, 3 do
        T.eq(colour_of("0/2")[i], U.TEXT[i])
        T.eq(colour_of("1/2")[i], U.TEXT[i])
        T.eq(colour_of("+2")[i], U.NEAR[i])
    end
    panel:Scroll(3)
    T.ok(table.concat(texts(row("0/20")), " "):find("+6", 1, true))
    T.ok(panel:StepTip(passo("cutgrass")):find("perto de você 6", 1, true))
    shot("missoes-perto")
    H.bag, H.around, H.tools = {}, {}, {}
    step(1.5)
    T.ok(not table.concat(texts(panel), " "):find("+6", 1, true), "foi embora")
    panel:Scroll(-99)
end)

T.test("todo passo da campanha existe no jogo: receita, item, criatura, figura e nome citado", function()
    local U = require("weaver_missoes/comum")
    local C, P = require("weaver_missoes/campanha"), require("weaver_missoes/personagens")
    local seen, phases, finals = {}, {}, 0
    local function check_step(p, mine)
        local id = p.craft or p.kill or p.have or p.icon
        T.ok(not seen[id] and not (mine or {})[id], "repetido: " .. id)
        if mine ~= nil then mine[id] = true else seen[id] = true end
        T.ok(p.craft == nil or AllRecipes[p.craft] ~= nil, "receita: " .. tostring(p.craft))
        T.ok(p.have == nil or p.n ~= nil and STRINGS.NAMES[p.have:upper()] ~= nil, "item: " .. tostring(p.have))
        T.ok(p.kill == nil or STRINGS.NAMES[(p.name or p.kill):upper()] ~= nil, "criatura: " .. tostring(p.kill))
        T.ok(p.kill == nil or p.proof ~= nil, "chefe sem prova: " .. tostring(p.kill))
        T.ok(p.txt == nil or p.icon ~= nil, "sem figura: " .. id)
        T.ok(p.dica ~= nil, "sem dica: " .. id)
        for _, list in ipairs({ p.proof or {}, p.near or {} }) do
            for _, x in ipairs(list) do T.ok(type(x) == "string" and x == x:lower(), id) end
        end
        if p.craft == nil or AllRecipes[p.craft].image ~= nil then
            local atlas, tex = U.step_icon(p)
            T.ok(atlas ~= nil and tex ~= nil and tex ~= "missoes.tex", "figura: " .. id)
        end
    end
    local function names(s)
        for id in s:gmatch("%[([a-z0-9_]+)%]") do T.ok(STRINGS.NAMES[id:upper()] ~= nil, "nome citado: " .. id) end
    end
    local function check(f)
        T.ok(not phases[f.id], "fase repetida: " .. f.id)
        phases[f.id] = true
        names(f.porque)
        local need = 0
        for i, p in ipairs(f.passos) do
            check_step(p)
            names(p.dica)
            need = need + (p.opt and 0 or 1)
            finals = finals + (p.final and 1 or 0)
            T.ok(not p.final or i == #f.passos, "a chegada é o último passo")
        end
        T.ok(need > 0, "fase sem nada obrigatório: " .. f.id)
    end
    check(C.tronco)
    T.eq(#C.trilhas, 3)
    for _, l in ipairs(C.trilhas) do
        for _, x in ipairs(l.rotas or { l }) do
            for _, f in ipairs(x.fases) do check(f) end
        end
    end
    T.eq(finals, 2, "uma chegada nas sombras e uma na lua")

    -- todo personagem do jogo tem os seus, em fases que existem
    for _, char in ipairs(DST_CHARACTERLIST) do
        T.ok(char == "wonkey" or P[char] ~= nil and #P[char] >= 3, "poucos passos: " .. char) -- o macaco é uma maldição, não uma escolha
    end
    for char, list in pairs(P) do
        T.ok(table.contains(DST_CHARACTERLIST, char), "personagem: " .. char)
        local mine = {}
        for _, p in ipairs(list) do
            T.ok(phases[p.em], char .. ", fase: " .. tostring(p.em))
            check_step(p, mine)
            names(p.dica)
            local rec = p.craft ~= nil and AllRecipes[p.craft] or nil
            T.ok(rec == nil or rec.builder_skill == nil or not p.opt, p.craft and p.craft .. ": habilidade já é opcional" or "")
        end
    end
end)

T.test("drops: tudo o que é para matar diz o que larga, e o que está escrito bate com o jogo", function()
    H.loot()
    local D, U = require("weaver_missoes/drops"), require("weaver_missoes/comum")
    local C, P = require("weaver_missoes/campanha"), require("weaver_missoes/personagens")
    local function known(e, where)
        T.ok(e.name ~= nil and e.name ~= e.item, where .. ", sem nome: " .. e.item)
        T.ok(e.plan or TheSim:AtlasContains(e.atlas, e.tex), where .. ", sem figura: " .. e.item)
        T.ok(e.n:find("^%d+%%?$") or e.n:find("^%d+%-%d+$"), where .. ": " .. e.n)
    end
    for name, def in pairs(D.criaturas) do
        for _, t in ipairs(def.tabela or def.mais == nil and { name } or {}) do
            T.ok(LootTables[t] ~= nil, "tabela: " .. t)
        end
        T.ok(STRINGS.NAMES[name:upper()] ~= nil or name == "moose", "nome: " .. name)
        local loot = D.of(name)
        T.eq(#loot.best, #(def.bons or {}), name .. ": um dos bons não sai mais dele")
        T.ok(#loot.best + #loot.rest > 0, name)
        for _, list in ipairs({ loot.best, loot.rest, loot.inside ~= nil and loot.inside.list or {} }) do
            for _, e in ipairs(list) do known(e, name) end
        end
        for _, e in ipairs(loot.best) do T.ok(e.why ~= nil, "sem o para quê: " .. e.item) end
    end
    for item, why in pairs(D.serve) do
        for _, r in ipairs(type(why) == "table" and why or {}) do
            local uses = false
            for _, v in ipairs(AllRecipes[r].ingredients) do uses = uses or v.type == item end
            T.ok(uses, r .. " não leva " .. item)
        end
    end
    -- quem é apontado por um material larga mesmo aquilo, e os de um grupo largam o mesmo
    for _, line in ipairs(D.de) do
        for i = 2, #line do
            local c = D.who({ line[1] })[i - 1]
            T.ok(c.list[1].want or line[1] == "gears", line[1])
            for _, e in ipairs(c.list) do known(e, line[1]) end
            for _, who in ipairs(c.who) do
                T.eq(#D.card(who).list, #c.list, who .. " não larga o mesmo que o grupo")
                local _, tex = U.creature_icon(who)
                T.eq(tex, who .. ".tex", "figura")
            end
        end
    end
    for _, l in ipairs(C.trilhas) do
        for _, x in ipairs(l.rotas or { l }) do
            for _, f in ipairs(x.fases) do
                for _, p in ipairs(f.passos) do
                    T.ok(p.kill == nil or D.criaturas[p.kill] ~= nil, "sem drops: " .. tostring(p.kill))
                    T.ok(p.alvo == nil or D.criaturas[p.alvo[1]] ~= nil, "sem drops: " .. tostring(p.alvo and p.alvo[1]))
                end
            end
        end
    end
    -- o que o jogo decide por código, e está escrito à mão: mudou lá, este teste avisa
    for _, x in ipairs({ { "spider", 'AddRandomLoot("silk", .5)' }, { "spider", 'AddRandomLoot("monstermeat", 1)' }, { "pigman", 'AddRandomLoot("meat", 3)' },
        { "bee", 'AddRandomLoot("stinger", 5)' }, { "butterfly", 'AddRandomLoot("butter", 0.1)' }, { "beehive", '{ "honey", "honey", "honey", "honeycomb" }' },
        { "stalker", 'AddChanceLoot("skeletonhat", 1)' }, { "stalker", 'AddChanceLoot("armorskeleton", 1)' }, { "minotaur", '{item = {"thulecite"}, count = {8, 14}}' },
        { "minotaur", 'if not WORLDSTATETAGS.GetTagEnabled("ATRIUM_KEY_FOUND")' }, { "minotaur", '{item = {"greengem"}, count = {2, 3}}' }, { "shadowchesspieces", 'table.insert(loot, "shadowheart")' }, { "sharkboi", "local MAX_TRADES = 5" }, { "crabking", "SpawnPrefab(socket.itemprefab)" },
        { "toadstool", 'math.random() < .33 and "mushroom_light2_blueprint"' }, { "lunarthrall_plant", '"lunarplant_husk",\n    "lunarplant_husk",\n    "plantmeat"' },
        { "koalefant", '"meat","trunk_winter"}' }, { "klaus", '"monstermeat",\n    "charcoal",' } }) do
        T.ok(HOST.read("scripts/prefabs/" .. x[1] .. ".lua"):gsub("\r", ""):find(x[2], 1, true), x[1] .. " mudou: " .. x[2])
    end
    T.ok(HOST.read("scripts/components/klaussackloot.lua"):find("if math.random() < .1 then", 1, true))
    T.ok(HOST.read("scripts/stategraphs/SGmalbatross.lua"):find("for i=1,24-inst.feathers do", 1, true))
end)

T.test("clicar na caixinha marca com o check verde, e clicar de novo desfaz", function()
    wake()
    over()
    step()
    row(STRINGS.NAMES.AXE).box.onclick()
    step()
    T.ok(done("axe") and shows("1/8"))
    T.ok(find(row(STRINGS.NAMES.AXE), function(w) return w.texture == "feito.tex" end) ~= nil, "sem o check")
    T.eq(panel.rows[1], row(STRINGS.NAMES.AXE), "com o mouse em cima, nada pula")
    row(STRINGS.NAMES.AXE).box.onclick()
    step()
    T.ok(not done("axe"))
    -- desmarcado pelo jogador: ter o machado na mão não marca de novo
    H.bag = { axe = 1 }
    ThePlayer:PushEvent("itemget")
    step(2)
    T.ok(not done("axe"))
    row(STRINGS.NAMES.AXE).box.onclick()
    step()
    T.ok(done("axe"))
    away()
    step(6)
    panel:Scroll(99)
    T.eq(row(STRINGS.NAMES.AXE), panel.rows[#panel.rows], "com o mouse longe, o feito vai para depois dos outros")
    row("Objetivos Concluídos (1)").hit.onclick()
    step()
    panel:Scroll(99)
    T.ok(not has_row(STRINGS.NAMES.AXE) and shows("Objetivos Concluídos (1)"))
    row("Objetivos Concluídos (1)").hit.onclick()
    step()
    panel:Scroll(-99)
    H.bag = {}
end)

T.test("marca sozinho: fabricou, juntou, vestiu ou há um por perto", function()
    H.bag = { cutgrass = 19 }
    ThePlayer:PushEvent("itemget")
    step(1.5)
    T.ok(not done("cutgrass"))
    H.bag = { cutgrass = 20 }
    ThePlayer:PushEvent("itemget")
    step(1.5)
    T.ok(done("cutgrass"))
    H.bag = {}
    ThePlayer:PushEvent("itemlose")
    step(1.5)
    T.ok(done("cutgrass"), "gastou, mas o passo foi cumprido")

    -- sem material o jogo fabrica o ingrediente, não a receita
    local builder = ThePlayer.replica.builder
    builder:MakeRecipeFromMenu(AllRecipes.torch)
    T.eq(builder.made, "torch", "a função do jogo continua sendo chamada")
    ThePlayer:PushEvent("buildsuccess")
    step()
    T.ok(not done("torch"))
    H.bag = { cutgrass = 2, twigs = 2 }
    builder:MakeRecipeFromMenu(AllRecipes.torch)
    ThePlayer:PushEvent("buildsuccess")
    step()
    T.ok(done("torch"))

    H.worn = { body = { prefab = "backpack" } }
    ThePlayer:PushEvent("equip")
    step(1.5)
    T.ok(done("backpack"), "vestida também conta")
    ThePlayer.replica.inventory.GetOverflowContainer = function() return { GetItems = function() return { { prefab = "spear" } } end } end
    step(6)
    T.ok(done("spear"), "o que está na mochila também")
    ThePlayer.replica.inventory.GetOverflowContainer = function() end
    J():mark(passo("spear"), false)
    J().state.off = {}

    H.around = { H.ent("firepit", { "structure" }), H.ent("treasurechest", { "structure" }) }
    step(3)
    T.ok(done("firepit"), "outro jogador construiu")
    T.ok(done("treasurechest") and not J():unlocked(), "o que é de um caminho trancado já fica anotado")
    H.around, H.worn, H.bag = {}, {}, {}
end)

T.test("primeiros dias completos: comemora e abre os três caminhos lado a lado", function()
    sleep()
    for _, id in ipairs({ "pickaxe", "twigs", "researchlab" }) do J():mark(passo(id), true) end
    step(.5)
    T.ok(J():unlocked() and shows("Os três caminhos estão abertos!") and shows("Fome, vida e sanidade"))
    shot("missoes-tres")
    step(14)
    T.ok(not shows("Os três caminhos"))
    local last = -9999
    for _, s in ipairs({ { "sobrevivencia", "Sobrevivência", "Abrir missões de sobrevivência" }, { "base", "Base", "Abrir missões da base" }, { "bosses", "Bosses", "Abrir missões dos bosses" } }) do
        look(s[1])
        T.ok(panel:IsOpen() and shows(s[2]) and shows(s[3]), s[1])
        local x = panel:GetPosition().x
        T.ok(x >= last, s[1] .. " em cima da vizinha")
        last = x + panel.w
    end
    T.ok(last < 400, "a direita do topo é do relógio")
    look("sobrevivencia")
end)

T.test("as linhas têm separador, e os recursos ficam na mesma coluna em todas elas", function()
    H.bag = {}
    ThePlayer:PushEvent("itemlose")
    step(1)
    local at = {}
    for _, p in ipairs(board().panels) do
        for _, r in ipairs(p.rows) do
            local bottom = find(r, function(w) return w.texture == "square.tex" and w:GetPosition().y == -r.h end)
            T.ok(bottom ~= nil, "linha sem separador")
        end
    end
    for _, r in ipairs(panel.rows) do
        local function walk(w)
            if w.name == "material" then at[w:GetPosition().x] = true end
            for _, c in pairs(w.children) do walk(c) end
        end
        walk(r)
    end
    local n = 0
    for _ in pairs(at) do n = n + 1 end
    T.eq(n, 2, "duas colunas, as mesmas para todas as linhas")
end)

T.test("materiais: quanto tem na mão e na mochila, e do que se faz o que falta", function()
    H.bag = { log = 3, cutgrass = 4 }
    J():show(passo("armorwood").fase)
    panel:Refresh()
    step(1)
    local r = row(STRINGS.NAMES.ARMORWOOD)
    local t = table.concat(texts(r), " ")
    T.ok(t:find("3/8", 1, true) and t:find("0/2", 1, true), t)
    T.ok(t:find("4/6", 1, true) and t:find(STRINGS.NAMES.CUTGRASS, 1, true), "a corda abre em grama: " .. t)
    H.bag = { log = 8, rope = 2 }
    ThePlayer:PushEvent("itemget")
    step(1)
    t = table.concat(texts(row(STRINGS.NAMES.ARMORWOOD)), " ")
    T.ok(t:find("8/8", 1, true) and t:find("2/2", 1, true) and not t:find("4/6", 1, true), "com a corda pronta, a grama some: " .. t)
    shot("missoes-materiais")
    row(STRINGS.NAMES.ARMORWOOD).hit.onclick()
    T.eq(H.hud.shown_recipe, "armorwood", "clicar abre a receita")
    H.hud.crafting = false
    H.bag = {}
    step(1)
end)

T.test("as setas passeiam pelas fases, e a escolhida acaba quando é cumprida", function()
    J():show(J():current(J().rotas.sobrevivencia))
    panel:Refresh()
    step()
    wake()
    local names = {}
    for i = 1, #lane("sobrevivencia").fases do
        names[i] = panel:Phase().id
        T.eq(panel:Phase().n, i)
        if i < #lane("sobrevivencia").fases then
            head("seta_d.tex").onclick()
            step()
        end
    end
    T.eq(table.concat(names, " "), "status armas frio chuva calor ruinas forte")
    head("seta_e.tex").onclick()
    step()
    T.eq(panel:Phase().id, "ruinas")
    head("seta_e.tex").onclick()
    step()
    T.eq(panel:Phase().id, "calor")
    T.ok(saved():find('"shown":{"sobrevivencia":"calor"}', 1, true))
    J():mark_phase(panel:Phase(), true)
    step()
    T.eq(panel:Phase().id, "status", "volta para a que está em andamento")
    J():mark_phase(passo("coldfire").fase, false)
    step(14)
end)

T.test("chefe: conta quando morre por perto, uma vez, e o que ele larga também prova", function()
    local boss = H.ent("deerclops", { "epic" })
    H.around = { boss }
    step(2)
    T.ok(not done("deerclops"), "vivo não conta")
    boss:AddTag("isdead")
    step(1)
    T.ok(done("deerclops"))
    H.around = { H.ent("chesspiece_daywalker_sketch", { "sketch" }) }
    step(3)
    T.ok(done("daywalker"), "o Porcosomem não morre: prova é o que ele larga")
    H.around = { H.ent("shadowrift_portal", { "shadowrift_portal" }) }
    step(3)
    T.ok(done("shadowrift_portal"), "a fenda à vista prova que ela abriu")
    H.around = {}
    H.bag = { minotaurhorn = 1 }
    ThePlayer:PushEvent("itemget")
    step(2)
    T.ok(done("minotaur"))
    H.bag = {}
end)

T.test("bosses: três abas, cada rota na sua cor e na sua fase", function()
    local U = require("weaver_missoes/comum")
    look("bosses")
    wake()
    local function tab(id) return find(panel.head, function(w) return w.rota == id end) end
    local function red() return ENGINE.rec_of(panel.top_back).tint[1] end
    T.ok(shows("Primeiro inverno") and shows("Estações") and shows("Sombras") and shows("Lunar"))
    tab("sombras").onclick()
    step()
    T.ok(shows("Pedra e chave") and panel.theme == U.THEME.sombras)
    T.ok(math.abs(red() - U.THEME.sombras.card[1]) < .01, "o cabeçalho muda de cor")
    T.ok(saved():find('"rota":{"bosses":"sombras"}', 1, true), "fica gravado")
    head("seta_d.tex").onclick()
    step()
    T.eq(panel:Phase().id, "tecelao")
    tab("lunar").onclick()
    step()
    T.eq(panel:Phase().id, "ilha")
    tab("sombras").onclick()
    step()
    T.eq(panel:Phase().id, "tecelao", "cada rota lembra a fase dela")
    shot("missoes-sombras")
    -- o andamento de uma não mexe na outra
    J():mark_phase(J().rotas.lunar.fases[1], true)
    step()
    T.eq(J():current(J().rotas.lunar).id, "altares")
    T.eq(J():current(J().rotas.sombras).id, "porcosomem")
    J():mark_phase(J().rotas.lunar.fases[1], false)
    tab("estacoes").onclick()
    step(14)
    look("sobrevivencia")
end)

T.test("caverna: entrar já cumpre o passo", function()
    T.ok(not done("cave_entrance"))
    TheWorld:AddTag("cave")
    step(6)
    T.ok(done("cave_entrance"))
    TheWorld:RemoveTag("cave")
end)

T.test("objetivos escritos ficam numa janela só deles: recurso, morte e texto", function()
    look("meus")
    T.ok(not panel:IsOpen() and panel.number:GetString() == "")
    title().ondown()
    title().onclick()
    step()
    T.ok(panel:IsOpen() and panel.active, "o ícone abre, já ativa")
    over()
    row("Escrever um objetivo").hit.onclick()
    step()
    T.ok(panel.entry ~= nil and panel.entry.editing, "já pronto para escrever")
    T.ok(H.hud:HasInputFocus(), "o jogo não anda enquanto se escreve")
    for _, s in ipairs({ "Achar o pântano", "matar 2 " .. STRINGS.NAMES.SPIDER .. "s", "12 " .. STRINGS.NAMES.ROCKS, "Achar o pântano" }) do
        panel.entry:SetString(s)
        panel.entry:OnProcess()
        step()
        T.ok(panel.entry.editing, "continua pronto para o próximo")
    end
    shot("missoes-escrevendo")
    panel.entry:OnControl(CONTROL_CANCEL, false)
    step()
    T.eq(panel.entry, nil, "Esc fecha a caixa")
    local items = panel.data:items()
    T.eq(#items, 3, "repetido não entra duas vezes")
    T.eq(items[2].k .. items[2].n, "spider2")
    T.eq(items[3].c .. items[3].n, "rocks12")
    local a, b = H.ent("spider", { "isdead" }), H.ent("spider", { "isdead" })
    H.around = { a }
    step(3)
    T.eq(items[2].got, 1, "o mesmo corpo conta uma vez só")
    H.around = { a, b }
    step(1)
    T.eq(items[2].got, 2)
    T.ok(items[2].d, "completou")
    H.around = {}
    away()
    step(7)
    T.eq(#items, 3, "o feito fica na lista, com o check")
    T.ok(shows("Objetivos Concluídos (1)") and shows("1/3"))
    T.ok(not shows("Achar o pântano", board().panels.sobrevivencia), "separados da campanha")
    shot("missoes-seus")
end)

T.test("sugestões: a linha acesa é o que o Enter guarda; setas e clique escolhem outra", function()
    look("meus")
    local list, data, N = board().list, panel.data, STRINGS.NAMES
    local before = #data:items()
    local function write(s)
        if not panel:IsOpen() then title().ondown() title().onclick() step() end
        wake()
        if panel.entry == nil then row("Escrever um objetivo").hit.onclick() step() end
        panel.entry:SetString(s)
    end
    local function last() return data:items()[#data:items()] end
    write("")
    T.ok(not list.shown, "nada escrito, nada a sugerir")
    -- entendeu: a primeira já vem acesa, e o texto fica como o jogador escreveu
    write("7 " .. N.TWIGS:lower())
    T.ok(list.shown and list.at == 1 and shows("7 × " .. N.TWIGS, list) and shows("juntar", list) and shows("Só um lembrete", list))
    shot("missoes-sugestoes")
    panel.entry:OnProcess()
    step()
    T.ok(last().c == "twigs" and last().n == 7 and last().t == "7 " .. N.TWIGS:lower())
    T.ok(panel.entry.editing and not list.shown, "pronto para o próximo")
    -- pela metade: acesa é o lembrete; seta para baixo dá a volta e chega na primeira
    write("9 " .. N.TWIGS:sub(1, 3))
    T.ok(list.shown and list.at == #list.backs, "sem certeza, o Enter só guarda o texto")
    TheFrontEnd:OnRawKey(KEY_DOWN, true)
    TheFrontEnd:OnRawKey(KEY_DOWN, false)
    T.eq(list.at, 1)
    local first = list.options[1]
    panel.entry:OnProcess()
    step()
    T.ok(last().n == 9 and (last().c or last().k) == first.prefab and last().t:find(first.name, 1, true), "fica com o nome do jogo: " .. tostring(last().t) .. " | " .. first.kind .. " " .. first.name)
    -- entendeu, mas o jogador só quer um lembrete
    write("3 " .. N.ROPE)
    TheFrontEnd:OnRawKey(KEY_UP, true)
    panel.entry:OnProcess()
    step()
    T.ok(last().t == "3 " .. N.ROPE and last().c == nil and last().n == nil)
    -- clique: o mouse solta fora da caixa, e o jogo fecha a caixa antes de avisar a lista
    write("4 " .. N.SPIDER)
    T.eq(list.options[1].kind, "kill", "aranha não entra em receita: é para matar")
    local at
    for i, o in ipairs(list.options) do at = at or o.kind == "item" and i or nil end
    if at ~= nil then
        local b = nil
        local n = 0
        for _, w in pairs(list.children) do if w.onclick ~= nil then n = n + 1 if math.abs(w:GetPosition().y - list.backs[at]:GetPosition().y) < 1 then b = w end end end
        T.eq(n, #list.backs)
        b.ongainfocusfn()
        T.eq(list.over, at)
        TheFrontEnd:SetForceProcessTextInput(false, panel.entry)
        step()
        T.ok(last().c == "spider" and last().n == 4 and last().k == nil)
        T.eq(panel.entry, nil, "clicar fecha a caixa")
    end
    -- construção vira a receita, que mostra os materiais
    write(N.ICEBOX)
    T.ok(list.options[1].kind == "craft" and list.options[1].prefab == "icebox" and shows("fabricar", list))
    TheFrontEnd:OnRawKey(KEY_TAB, true)
    panel.entry:OnProcess()
    step()
    T.eq(last().r, "icebox")
    panel.entry:OnControl(CONTROL_CANCEL, false)
    step()
    T.ok(panel.entry == nil and not list.shown, "Esc fecha as duas")
    -- abrir para editar e sair sem mexer não zera a conta
    data:add("matar 5 " .. N.HOUND)
    local hunt = last()
    data:count_kill(hunt)
    panel:Write(hunt)
    step()
    T.ok(not list.shown)
    panel.entry:OnProcess()
    step()
    T.eq(hunt.got, 1)
    -- trocar o texto lê de novo
    panel:Write(hunt)
    step()
    panel.entry:SetString("6 " .. N.LOG)
    panel.entry:OnProcess()
    step()
    T.ok(hunt.c == "log" and hunt.k == nil and hunt.n == 6 and hunt.got == nil)
    while #data:items() > before do data:remove(last()) end
    panel:Refresh()
    step()
end)

T.test("mortes: as variantes contam para a comum, e a comum não conta para a variante", function()
    local L = require("weaver_missoes/leitura")
    T.ok(L.counts("hound", "hound") and L.counts("firehound", "hound") and L.counts("spider_warrior", "spider"))
    T.ok(not L.counts("spider", "spider_warrior") and not L.counts("spiderqueen", "spider") and not L.counts("warg", "hound"))
    T.ok(L.counts("koalefant_winter", "koalefant_summer") and L.counts("moose", "moose"))
    local data = require("screens/redux/scrapbookdata")
    for base, list in pairs(L.KIN) do
        T.ok(data[base] ~= nil, base)
        for v in list:gmatch("[^ ]+") do T.ok(data[v] ~= nil, "não existe: " .. v) end
    end
    local codes = {}
    for code, list in pairs(require("weaver_missoes/apelidos")) do
        codes[#codes + 1] = code
        for prefab in pairs(list) do
            T.ok(STRINGS.NAMES[prefab:upper()] ~= nil or data[prefab] ~= nil, "apelido de quem não existe: " .. prefab)
        end
    end
    T.eq(#codes, 11)
end)

T.test("editar troca o texto; clicar fora não perde o que foi escrito; botão direito leva ao topo", function()
    row("Achar o pântano").hit.onclick()
    step()
    T.eq(panel.entry:GetString(), "Achar o pântano")
    panel.entry:SetString("Achar o deserto")
    TheFrontEnd:SetForceProcessTextInput(false, panel.entry)
    step()
    T.eq(panel.entry, nil)
    local b = row("0/12").hit
    b.focus = true
    T.ok(b:OnControl(CONTROL_SECONDARY, true) and b:OnControl(CONTROL_SECONDARY, false))
    step()
    T.eq(panel.data:items()[1].c, "rocks")
    T.eq(panel.data:items()[2].t, "Achar o deserto")
    row("0/12").erase.onclick()
    step()
    T.eq(#panel.data:items(), 2)
    panel:Minimize()
    step()
    T.ok(not panel:IsOpen() and panel.number:GetString() == "1", "minimizada, mostra quantos faltam")
    look("sobrevivencia")
    wake()
end)

T.test("+ e -: mudam só o conteúdo de todas, com limite, e ficam gravados", function()
    local w, s = panel.w, panel.scaled:GetScale().x
    head("mais.tex").onclick()
    step()
    T.eq(board():ZoomLevel(), .9)
    T.eq(panel.w, w, "a janela não muda de largura")
    T.ok(panel.scaled:GetScale().x > s and board().panels.bosses.scaled:GetScale().x > s)
    for _ = 1, 20 do head("mais.tex").onclick() step() end
    T.eq(board():ZoomLevel(), 1.6)
    shot("missoes-grande")
    for _ = 1, 30 do head("menos.tex").onclick() step() end
    T.eq(board():ZoomLevel(), .5)
    T.ok(saved():find('"zoom":0.5', 1, true), "gravou")
    shot("missoes-pequeno")
    board():UI().zoom = nil
    board():Refresh()
    step()
end)

T.test("a alça muda a largura e a altura; o mouse longe solta", function()
    local x = panel:GetPosition().x
    mouse.x, mouse.y, mouse.down = 900, 400, true
    panel.grip.ondown()
    mouse.x, mouse.y = 1000, 250
    step()
    local w0, h0 = panel.w, panel.h
    mouse.x, mouse.y = 1100, 150
    step()
    local builds, old = 0, panel.Build
    panel.Build = function(self) builds = builds + 1 return old(self) end
    for i = 1, 30 do -- um segundo; a bancada anda a 30 quadros
        mouse.x = 1100 + i % 7
        step(1 / 30)
    end
    panel.Build = old
    T.ok(builds >= 4 and builds <= 10, "refaz o conteúdo poucas vezes por segundo: " .. builds)
    step(.2)
    T.ok(panel.w > w0 and panel.h > h0, "cresce enquanto arrasta")
    T.eq(panel:GetPosition().x, x, "o canto de cima não sai do lugar")
    mouse.down = false
    step()
    T.eq(panel.dragging, nil)
    T.ok(saved():find('"w":' .. panel.w, 1, true))
    shot("missoes-larga")
    mouse.x, mouse.y, mouse.down = 1000, 100, true
    panel.grip.ondown()
    mouse.x, mouse.y = -2000, 3000
    step()
    mouse.down = false
    step()
    T.eq(panel.w, 220, "tem um mínimo")
    T.ok(panel.h >= 110 and panel.h < 260, "e cabe pelo menos uma linha: " .. panel.h)
    shot("missoes-minima")
end)

T.test("arrastar o título muda de lugar, não sai da tela, e as outras fecham a fila", function()
    local ui = panel:UI()
    ui.w, ui.h, ui.x, ui.y = 306, 300, nil, nil
    panel:Refresh()
    step()
    local base = board().panels.base
    local x, y, was = panel:GetPosition().x, panel:GetPosition().y, base:GetPosition().x
    mouse.x, mouse.y, mouse.down = 700, 700, true
    title().ondown()
    mouse.x, mouse.y = 750, 300
    step()
    mouse.down = false
    title().onclick()
    step()
    T.eq(panel:GetPosition().x, x + 50)
    T.eq(panel:GetPosition().y, y - 400)
    T.ok(base:GetPosition().x < was, "a vizinha ocupa o lugar vazio")
    step(.5)
    mouse.x, mouse.y, mouse.down = 600, 500, true
    title().ondown()
    mouse.x, mouse.y = 5000, -900
    step()
    mouse.down = false
    step(.5)
    T.eq(panel:GetPosition().x, 640 - panel.w)
    T.ok(panel:GetPosition().y >= -720 + 28)
    board():ResetWindows()
    step()
    T.eq(panel:GetPosition().x, x)
    T.eq(base:GetPosition().x, was)
end)

T.test("não cabe tudo: a roda desce linha por linha e todas aparecem", function()
    over()
    step(6)
    wake()
    T.ok(panel.more, "a fase é mais alta que a janela")
    local seen, n = {}, #panel.rows
    for _ = 1, n do
        for i, r in ipairs(panel.rows) do seen[i] = seen[i] or r.shown end
        TheInput.oncontrol:HandleEvent(CONTROL_SCROLLFWD, true) -- a roda, quando nenhuma linha a pegou
    end
    for i = 1, n do T.ok(seen[i], "a linha " .. i .. " nunca apareceu") end
    T.ok(shows("do começo"))
    panel:Scroll(-n)
    T.eq(panel.first, 1)
    sleep()
    TheInput.oncontrol:HandleEvent(CONTROL_SCROLLFWD, true)
    T.eq(panel.first, 1, "parada, não rola")
    wake()
end)

T.test("a fabricação aberta empurra as janelas, some com as que não cabem e elas voltam", function()
    local before = {}
    for i, p in ipairs(board().panels) do before[i] = p:GetPosition().x end
    H.hud.crafting = true
    step(.6)
    local edge, last = 545 * TheFrontEnd:GetCraftingMenuScale() / TheFrontEnd:GetHUDScale() - 640, nil
    for _, p in ipairs(board().panels) do
        if p.shown then
            T.ok(p:GetPosition().x >= edge - 1, p.id .. " embaixo da fabricação")
            T.ok(last == nil or p:GetPosition().x >= last, p.id .. " em cima da vizinha")
            last = p:GetPosition().x + p.w
            T.ok(last <= 641)
        end
    end
    T.ok(board().panels.base.shown and not board().panels.bosses.shown, "duas cabem, a terceira não")
    shot("missoes-fabricando")
    H.hud.crafting = false
    step(.6)
    for i, p in ipairs(board().panels) do
        T.ok(p.shown and p:GetPosition().x == before[i], p.id .. " não voltou")
    end
end)

T.test("minimizar e abrir: cada uma pelo botão, todas pela tecla", function()
    local bosses = board().panels.bosses
    local was = bosses:GetPosition().x
    look("base")
    head("seta_c.tex").onclick()
    step()
    T.ok(not panel:IsOpen() and saved():find('"open":false', 1, true))
    T.ok(board().panels.sobrevivencia:IsOpen() and bosses:IsOpen(), "só ela")
    T.ok(bosses:GetPosition().x < was, "a vizinha encosta")
    shot("missoes-minimizada")
    T.ok(panel.back.shown == false and panel.top_back.shown == false, "sem fundo atrás do ícone")
    T.ok(panel.w >= 60 and panel.h >= 60, "grande o bastante para clicar")
    T.ok(title().size_x == panel.w and title().size_y == panel.h, "o clique vale no ícone inteiro")
    key(KEY_N)
    for _, p in ipairs(board().panels) do T.ok(not p:IsOpen(), "a tecla minimiza todas: " .. p.id) end
    shot("missoes-minimizadas")
    key(KEY_N)
    T.ok(board().panels.sobrevivencia:IsOpen() and bosses:IsOpen() and not panel:IsOpen(), "e devolve só as que estavam abertas")
    title().ondown()
    title().onclick()
    step()
    T.ok(panel:IsOpen())
    look("meus")
    title().ondown()
    title().onclick()
    step()
    panel:Write()
    step()
    key(KEY_N)
    T.ok(panel:IsOpen(), "escrevendo, N é só uma letra")
    panel.entry:OnControl(CONTROL_CANCEL, false)
    step()
    panel:Minimize()
    look("sobrevivencia")
    step()
end)

T.test("tela cheia: três raias, clique marca, fase inteira, e fecha com Esc", function()
    local before = J():total()
    look("base").strip.hit.onclick()
    step()
    local s = TheFrontEnd:GetActiveScreen()
    T.eq(s.name, "WeaverCaminho")
    local n = 0
    for _, f in ipairs(J().fases) do n = n + #f.passos end
    T.eq(#s.nodes, n)
    local function node(id) return s:Find(passo(id)) or error("sem o quadrado " .. id) end
    s:GoTo(passo("axe"), true)
    shot("caminho-inicio")
    T.ok(node("trap").x < node("researchlab2").x and node("researchlab2").x < node("deerclops").x, "lado a lado")
    T.ok(node("daywalker").x < node("moon_altar").x and node("daywalker").y < node("bearger").y, "sombras e lunar saem das estações, lado a lado")
    node("spear").button.onclick()
    step()
    T.ok(done("spear"))
    T.eq(J():total(), before + 1)
    T.ok(find(node("spear").w, function(w) return w.texture == "feito.tex" end) ~= nil)
    node("spear").button.onclick()
    step()
    T.ok(not done("spear"))
    local fase = passo("nightsword").fase
    fase.mark.onclick()
    step()
    T.eq(J():progress(fase), 3, "a fase inteira, com o passo do personagem")
    fase.mark.onclick()
    step()
    T.eq(J():progress(fase), 0)
    -- clicar no cartão leva a fase para a janela
    fase.card.hot.onclick()
    T.eq(J():shown(lane("sobrevivencia")), fase)
    J():show(J():current(J().rotas.sobrevivencia))
    -- a roda desce até a chegada, e o que está fora da área não recebe clique
    for _ = 1, 40 do s:OnControl(CONTROL_SCROLLFWD, true) step(.1) end
    step(1)
    T.ok(node("alterguardian_phase4_lunarrift").w.shown and not node("axe").w.shown)
    for _, x in ipairs(s.sticky) do T.ok(x.stop ~= nil or x.w:GetPosition().y == x.under, "o nome da raia fica preso no alto") end
    shot("caminho-fim")
    local function button(label) return find(s, function(w) return w.label == label end) end
    button("Recomeçar a campanha").onclick()
    step()
    T.ok(J():total() > 0 and button("Clique de novo para confirmar") ~= nil, "o primeiro clique só pergunta")
    step(5)
    T.ok(button("Recomeçar a campanha") ~= nil, "desistiu")
    s:OnControl(CONTROL_CANCEL, false)
    step()
    T.ok(TheFrontEnd:GetActiveScreen() ~= s and board().shown)
end)

T.test("menu lateral: abre do lado oposto ao mouse, e nunca cobre o quadrado", function()
    board():Path("sobrevivencia")
    step()
    local s = TheFrontEnd:GetActiveScreen()
    T.eq(#texts(s.side), 0, "só aparece com o mouse em cima")
    for _, node in ipairs(s.nodes) do
        node.button.ongainfocusfn()
        step(.3)
        local left = s.side:GetPosition().x
        local x = node.x - 616 -- na tela
        T.ok(x + node.size / 2 < left or x - node.size / 2 > left + 440, node.p.id .. " coberto pelo menu")
        T.eq(left, node.x < 610 and 604 - 440 or -616)
    end
    s:Find(passo("spear")).button.ongainfocusfn()
    step(.3)
    local t = table.concat(texts(s.side), " ")
    T.ok(t:find(STRINGS.NAMES.SPEAR, 1, true) and t:find("Ainda falta", 1, true) and t:find("0/2", 1, true), t)
    shot("caminho-menu")
    s:Find(passo("spear")).button.onlosefocusfn()
    s:Find(passo("armorwood")).button.ongainfocusfn()
    step(.5)
    T.ok(table.concat(texts(s.side), " "):find(STRINGS.NAMES.ARMORWOOD, 1, true), "passou ao vizinho, continua aberto")
    s:Find(passo("armorwood")).button.onlosefocusfn()
    step(.5)
    T.eq(#texts(s.side), 0, "saiu, fecha")
    s:Close()
    step()
end)

T.test("trancado: nada dos três caminhos se marca com clique, e a tela diz o que falta", function()
    trunk(false)
    board():Path("bosses")
    step()
    local s = TheFrontEnd:GetActiveScreen()
    T.ok(shows("Complete os Primeiros dias para abrir os três caminhos.", s))
    s:Find(passo("spear")).button.onclick()
    step()
    T.ok(not done("spear"))
    s:Find(passo("spear")).button.ongainfocusfn()
    T.ok(shows("Trancada até completar os Primeiros dias.", s.side))
    step(.5)
    shot("caminho-trancado")
    J().tronco.mark.onclick()
    step()
    T.ok(J():unlocked() and not shows("Complete os Primeiros dias para abrir", s))
    s:Close()
    step()
    T.ok(board().panels.base:IsOpen())
end)

T.test("o fim do jogo é comemorado; recomeçar limpa tudo, com confirmação", function()
    look("bosses")
    J():mark(passo("shrouden"), true)
    step()
    T.ok(not shows("Rota das sombras completa!"), "ainda falta o resto da fase")
    J():mark(passo("shrouden"), false)
    for _, f in ipairs(J().rotas.sombras.fases) do J():mark_phase(f, true) end
    step()
    T.ok(shows("Rota das sombras completa!") and not shows("Você zerou o jogo!"))
    for _, f in ipairs(J().rotas.lunar.fases) do J():mark_phase(f, true) end
    step()
    T.ok(shows("Você zerou o jogo!"), "as duas rotas são o fim do jogo")
    panel:Path()
    step()
    local s = TheFrontEnd:GetActiveScreen()
    for _, label in ipairs({ "Recomeçar a campanha", "Clique de novo para confirmar" }) do
        T.ok(done("axe"))
        find(s, function(w) return w.label == label end).onclick()
        step()
    end
    T.eq(J():total(), 0)
    look("sobrevivencia"):UI().w = 500
    find(s, function(w) return w.label == "Janelas no lugar original" end).onclick()
    step()
    T.ok(panel.w == 306 and TheFrontEnd:GetActiveScreen() == H.hud)
end)

T.test("cada personagem tem o seu andamento e o seu passo", function()
    J():mark(passo("axe"), true)
    T.ok(passo("mighty_gym") ~= nil and passo("dumbbell_golden") ~= nil)
    T.ok(passo("dumbbell_heat").opt and passo("dumbbell_heat").skill, "o que pede habilidade não trava a fase")
    T.ok(panel:StepTip(passo("dumbbell_heat")):find("Pede uma habilidade da sua árvore.", 1, true))
    H.enter("willow")
    panel = H.panel
    T.ok(shows("Missões Willow"))
    T.ok(not done("axe"))
    T.ok(passo("bernie_inactive") ~= nil and not pcall(passo, "mighty_gym"))
    T.ok(passo("bernie_inactive").char == "willow" and shows("Willow"))
    H.enter("wolfgang", "OUTRO-MUNDO")
    panel = H.panel
    T.ok(done("axe"), "o andamento é do personagem, não do mundo")
    H.enter("personagem_de_mod")
    panel = H.panel
    T.ok(shows("personagem_de_mod") and #lane("bosses").rotas == 3, "personagem de outro mod também joga")
    H.enter("wolfgang")
    panel = H.panel
end)

T.test("de fora do jogo: escreve pelo arquivo de entrada, uma vez só, sem apagar o que é do jogador", function()
    local function items() return panel.data:items() end
    local mine = #items()
    ENGINE.storage[INBOX] = [[{"id":"1","by":"claude-code","items":["Guardar madeira",{"recipe":"winterhat"},{"item":"log","n":40},{"kill":"hound","n":3},42]}]]
    step(5)
    T.eq(#items(), mine + 4)
    step(5)
    T.eq(#items(), mine + 4, "não entra de novo")
    ENGINE.storage[INBOX] = [[{"id":"2","by":"claude-code","replace":true,"items":["Só isto agora"]}]]
    step(5)
    T.eq(#items(), mine + 1)
    -- repetido, defeituoso e do formato antigo, com missão ou mundo
    ENGINE.storage[INBOX] = [==[[{"id":"2","items":["repetido"]},7,{"id":"4","items":"x"},{"id":"5","mission":"Chefes","items":["Deerclops"]},{"id":"7","world":"Outro mundo","items":["De outro mundo"]}]]==]
    step(5)
    T.eq(#items(), mine + 1)
    ENGINE.storage[INBOX] = "{quebrado"
    step(5)
    T.eq(T.logged("[Missoes] ERRO"), nil)
end)

T.test("texto com quantidade vira conta, no idioma do jogo", function()
    local F = require("weaver_missoes/leitura")
    local name = STRINGS.NAMES.LOG
    local function is(text, prefab, n)
        local p, q = F.parse(text)
        T.eq(p, prefab, text)
        T.eq(q, n, text)
    end
    local function kill(text, prefab, n)
        local p, q, kind = F.parse(text)
        T.eq(tostring(p) .. tostring(q) .. tostring(kind), prefab .. n .. "kill", text)
    end
    kill("matar 5 " .. STRINGS.NAMES.SPIDER .. "s", "spider", 5)
    kill("Derrotar " .. STRINGS.NAMES.DEERCLOPS, "deerclops", 1)
    if HOST.shots then kill("3 " .. STRINGS.NAMES.HOUND, "hound", 3) end -- sem as figuras, tudo parece caber na mochila
    is("matar o tempo", nil, nil)
    is("40 " .. name, "log", 40)
    is("40 " .. name:lower() .. "s", "log", 40)
    is("Juntar 40 " .. name, "log", 40)
    is(name .. " x40", "log", 40)
    is("12x " .. STRINGS.NAMES.CUTGRASS, "cutgrass", 12)
    is("8 " .. STRINGS.NAMES.TWIGS .. " e 40 " .. name, nil, nil)
    is("Dia 40", nil, nil)
    is("3 coisas quaisquer", nil, nil)
    is("2 " .. STRINGS.NAMES.TREASURECHEST, nil, nil)
    is(name, nil, nil)
    T.eq(F.fold("Lã de BÍFALO"), "la de bifalo")
    T.eq(F.fold("БРЕВНО"), "бревно")
end)

T.test("outros mods: somam recursos, criam e cumprem objetivos, e são avisados", function()
    local hub = require("weaver_hub")
    local api, late = nil, nil
    hub.use("missoes", function(x) api = x end)
    T.ok(api ~= nil and api.v == 1)
    hub.use("jogadores", function(x) late = x end)
    hub.provide("jogadores", { v = 1 })
    T.eq(late.v, 1, "quem pediu antes recebe quando o outro mod chega")
    hub.use("missoes", function() error("defeito de outro mod") end)
    T.ok(T.logged("[WeaverHub] ERRO"), "o erro do outro fica no log e não passa daqui")

    local chests = { log = 28 }
    api.source("baus", "baús da base", function(prefab) return chests[prefab] end)
    api.source("quebrada", "quebrada", function() error("x") end)
    local heard = {}
    for _, e in ipairs({ "added", "done", "step_done" }) do
        api.on(e, function(d) heard[#heard + 1] = e .. ":" .. tostring(d.step or d.objective.item) end)
    end
    H.bag = { log = 12 }
    local a = api.add({ item = "log", n = 40, by = "outro_mod" })
    T.eq(api.add({ item = "log", n = 40 }), nil, "repetido não entra")
    look("meus"):UI().open = nil
    panel:Refresh()
    step(.5)
    panel:Scroll(99)
    local r = row("12/40")
    r.hit.ongainfocusfn()
    T.ok(board().tip:GetString():find("com você 12, baús da base 28", 1, true), board().tip:GetString())
    shot("missoes-fontes")
    T.ok(api.done(a) and not api.done(999999))
    away()
    step(7)
    T.eq(api.list()[#api.list()].done, true)
    local camp = api.campaign()
    T.ok(camp[1].steps[1].done and camp[1].path == nil and camp[1].current and camp[2].path == "sobrevivencia" and not camp[2].current)
    T.ok(camp[#camp].route == "lunar" and camp[#camp].path == "bosses")
    T.ok(api.step("pickaxe") and not api.step("pickaxe") and not api.step("x"))
    T.eq(table.concat(heard, " "), "added:log done:log step_done:pickaxe")
    api.source("baus", nil, nil)
    api.source("quebrada", nil, nil)
    panel:Refresh()
    step()
end)

T.test("arquivos das versões antigas: ficam os objetivos do jogador e o andamento; o resto não aparece", function()
    local M = require("weaver_missoes/missoes")
    local function open(text)
        ENGINE.storage[FILE] = text
        local m = M.new(panel.data.io)
        m:load(function() end)
        return m
    end
    -- 0.2.0: a IA tinha despejado aqui tarefas de outro mundo
    local m = open([[{"v":2,"next":160,"memo":true,"ui":{"x":113,"y":0,"w":409,"h":303,"zoom":0.8,"hide":true},"inbox":["a"],
        "camp":{"wolfgang":{"done":{"inicio/axe":"auto"},"off":{}}},"lists":[
        {"id":1,"name":"Mundo antigo","items":[{"id":2,"t":"antiga"}],"done":[]},
        {"id":151,"name":"","mine":true,"items":[{"id":152,"t":"Objetivo Criado de Teste"},{"id":153,"c":"log","n":40,"t":"","by":"claude-code"},{"id":154,"r":"tophat","by":"claude-code"}],"done":[]}]}]])
    T.eq(#m:items(), 1)
    T.eq(m:items()[1].t, "Objetivo Criado de Teste")
    T.eq(m.v.camp.wolfgang.done["inicio/axe"], "auto")
    T.ok(m.v.ui.zoom == nil and m.v.ui.hide, "era uma janela só: as três começam no lugar delas")
    T.eq(#m.v.old_lists, 1, "guardada, sem aparecer")
    m:insert({ text = "da IA, pedida agora", by = "claude-code" })
    m:save()
    m = open(ENGINE.storage[FILE])
    T.eq(#m:items(), 2, "o que chega depois não é apagado")
    T.eq(m.v.old_lists[1].name, "Mundo antigo")

    m = open([[{"v":1,"next":9,"ui":{"x":300,"cols":1},"lists":[{"id":1,"name":"Mundo","world":"X","items":[{"id":2,"t":"nota"}],"done":[]}]}]])
    T.eq(#m:items(), 0)
    T.eq(m.v.ui.x, nil, "o lugar antigo era medido do meio")

    m = open("{isto não é json")
    T.eq(ENGINE.storage["weaver_missoes_quebrado.json"], "{isto não é json")

    -- até a 0.3 a identidade do passo levava a fase junto
    m = open([[{"v":3,"next":2,"ui":{"x":1,"zoom":1,"fade":1},"mine":[],"camp":{"wolfgang":{"fase":"base","done":{"inicio/axe":"manual","base/spear":"auto"},"off":{"final/moon_device":true}}}}]])
    local j = require("weaver_missoes/jornada").new(m)
    j:enter("wolfgang")
    local s = m.v.camp.wolfgang
    T.ok(m.v.ui.fade == 1 and m.v.ui.x == nil, "a opacidade escolhida continua")
    T.ok(s.done.axe == "manual" and s.done.spear == "auto" and s.off.moon_device and s.fase == nil)
    H.enter("wolfgang")
    panel = H.panel
end)

T.test("nenhum nome sem dono nos arquivos do mod", function()
    local declared, bad = getmetatable(_G).__declared, {}
    for line in HOST.names(MOD):gmatch("[^\n]+") do
        local n = line:match(" (%S+)$")
        if rawget(_G, n) == nil and not declared[n] then bad[#bad + 1] = line end
    end
    T.ok(#bad == 0, "nomes que não existem:\n    " .. table.concat(bad, "\n    "))
end)

T.test("clica em tudo da janela e do caminho: nenhum erro", function()
    local function buttons(root, out)
        out = out or {}
        if not root.shown then return out end
        if root.onclick ~= nil then out[#out + 1] = root end
        local kids = {}
        for _, c in pairs(root.children or {}) do kids[#kids + 1] = c end
        table.sort(kids, function(a, b) return a.inst.GUID < b.inst.GUID end)
        for _, c in ipairs(kids) do buttons(c, out) end
        return out
    end
    local clicks = 0
    panel.data:add("um texto")
    if not J():unlocked() then trunk(true) end
    for _, id in ipairs({ "sobrevivencia", "base", "bosses", "meus" }) do
        for _, open_it in ipairs({ true, false }) do
            local function open()
                while TheFrontEnd:GetActiveScreen() ~= H.hud do TheFrontEnd:PopScreen() end
                board():Show()
                look(id)
                H.hud.crafting = false
                if not J():unlocked() then J():mark_phase(J().tronco, true) end
                panel:UI().open, panel.writing = open_it, nil
                board():Activate(panel)
                panel.first = 99
                board():Refresh()
                step()
                return buttons(panel)
            end
            for i = 1, #open() do
                local b = open()[i]
                if b ~= nil then
                    if b.ongainfocusfn ~= nil then b.ongainfocusfn() end
                    b.onclick()
                    step(.3)
                    if b.onlosefocusfn ~= nil and b.inst:IsValid() then b.onlosefocusfn() end
                    clicks = clicks + 1
                end
            end
            open()
        end
    end
    panel:Path()
    step()
    local s = TheFrontEnd:GetActiveScreen()
    for i = 1, #buttons(s) do
        local b = buttons(s)[i]
        if b ~= nil and b.label ~= "Voltar" and b.label ~= "Janelas no lugar original" then
            if b.ongainfocusfn ~= nil then b.ongainfocusfn() end
            b.onclick()
            step(.1)
            clicks = clicks + 1
        end
    end
    s:Close()
    step()
    T.ok(clicks > 80, "só " .. clicks .. " cliques")
    T.eq(T.logged("[Missoes] ERRO"), nil)
end)

T.test("fabricação do jogo ganha o botão de anotar", function()
    local Details = require("widgets/redux/craftingmenu_details")
    ThePlayer.replica.inventory.GetEquippedItem = function() end
    ThePlayer.replica.builder.GetTechTrees = function() return {} end
    ThePlayer.replica.builder.IsFreeBuildMode = function() return false end
    ThePlayer.replica.builder.CanLearn = function() return true end
    H.hud.controls.craftingmenu.GetRecipeState = nil
    H.hud.controls.craftingmenu.GetRecipeState = function() return nil end
    local d = Details(ThePlayer, { crafting_hud = {}, OnFavoriteChanged = function() end }, 500, 200)
    H.hud:AddChild(d)
    d:SetPosition(300, 400)
    local function open(name) d:PopulateRecipeDetailPanel({ recipe = AllRecipes[name], meta = { build_state = "prototype", can_build = false } }, nil) end
    for _, r in ipairs({ "heatrock", "winterhat" }) do
        if panel.data:find_recipe(r) ~= nil then panel.data:toggle_recipe(r) end
    end
    open("heatrock")
    T.eq(T.logged("[Missoes] ERRO"), nil)
    local b = d.root_left.weaver_missoes
    T.ok(b ~= nil, "sem o botão")
    b.onclick()
    step()
    T.ok(panel.data:find_recipe("heatrock") ~= nil)
    shot("missoes-anotar")
    b.onclick()
    T.eq(panel.data:find_recipe("heatrock"), nil)
    open("winterhat")
    d.root_left.weaver_missoes.onclick()
    T.ok(panel.data:find_recipe("winterhat") ~= nil, "o botão segue a receita aberta")
end)
