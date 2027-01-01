-- Weaver Missões: a campanha do primeiro dia ao fim do jogo, em três janelas na tela.
-- Este arquivo só liga o mod ao jogo e aos outros mods. Em scripts/weaver_missoes/:
--   campanha.lua, personagens.lua  os passos (dados)
--   jornada.lua   o andamento de cada personagem
--   missoes.lua   os objetivos do jogador  vigia.lua   marca sozinho o que foi cumprido
--   perto.lua     o que há em volta      painel.lua   uma janela
--   quadro.lua    as janelas lado a lado  tela.lua     a tela cheia, com os três caminhos

local G = GLOBAL

-- A cópia da Oficina e uma local ligadas juntas fariam tudo em dobro (a tecla abriria e fecharia
-- na mesma hora): só a primeira trabalha. Cada mundo recomeça do zero.
if G.rawget(G, "WEAVER_MISSOES") ~= nil then
    print("[Missoes] já há outra cópia ligada: " .. G.WEAVER_MISSOES)
    return
end
G.rawset(G, "WEAVER_MISSOES", modname)

Assets = {}
for _, name in G.ipairs({ "missoes", "mais", "menos", "caminho", "canto", "feito", "opaco", "sobrevivencia", "base", "bosses",
    "meus", "cadeado", "bola", "seta_e", "seta_d", "seta_b", "seta_c", "sombras", "lunar" }) do
    Assets[#Assets + 1] = Asset("ATLAS", "images/" .. name .. ".xml")
    Assets[#Assets + 1] = Asset("IMAGE", "images/" .. name .. ".tex")
end

local KEY = GetModConfigData("KEY")
local AUTO = GetModConfigData("AUTO")

-- Um erro daqui não pode derrubar o jogo de ninguém: escreve no log e segue.
local function safe(what, fn, ...)
    local args, n = { ... }, G.select("#", ...)
    local ok, r = G.xpcall(function() return fn(G.unpack(args, 1, n)) end, G.debug.traceback)
    if not ok then
        print("[Missoes] ERRO em " .. what .. ": " .. G.tostring(r))
        return nil
    end
    return r
end

-- Carregados só dentro de um mundo: AllRecipes e os textos já estão prontos lá.
local data, jornada, vigia, board, Fontes = nil, nil, nil, nil, nil

local json = G.require("json")
local files = {
    decode = function(s) return json.decode(s) end,
    encode = function(t) return json.encode(t) end,
    parse = function(text) return G.require("weaver_missoes/leitura").parse(text) end,
    counts = function(prefab, goal) return G.require("weaver_missoes/leitura").counts(prefab, goal) end,
    read = function(name, cb)
        G.TheSim:GetPersistentString(name, function(ok, text) cb(ok and text or nil) end)
    end,
    write = function(name, text) G.TheSim:SetPersistentString(name, text, false) end,
}

------------------------------------------------------------------
-- porta para outros mods (docs/ECOSYSTEM.md do Workshop Weaver)
------------------------------------------------------------------

local function refresh()
    if board ~= nil and board.inst:IsValid() then
        board:Refresh()
    end
end

local api = { v = 1 }

-- spec = { text = "..." }, { recipe = "heatrock" }, { item = "log", n = 40 } ou { kill = "spider", n = 5 }
-- by = seu mod
function api.add(spec)
    local item = data:insert(spec)
    data:save()
    refresh()
    return item ~= nil and item.id or nil
end

function api.done(id)
    local item = data:find(id)
    if item ~= nil and board ~= nil then
        board:Tick(item, true)
    end
    return item ~= nil
end

function api.remove(id)
    local item = data:find(id)
    if item ~= nil then
        data:remove(item)
        refresh()
    end
    return item ~= nil
end

-- os objetivos do jogador; é uma cópia, mudar o que volta daqui não muda nada
function api.list()
    local out = {}
    for i, it in G.ipairs(data:items()) do
        out[i] = data:describe(it)
    end
    return out
end

-- A campanha do personagem em jogo: fases e passos, com done. path é o caminho da fase
-- ("sobrevivencia", "base" ou "bosses") e route a rota ("estacoes", "sombras" ou "lunar" nos
-- bosses); a primeira fase, comum a todos, não tem.
function api.campaign()
    local out = {}
    for i, f in G.ipairs(jornada.fases) do
        local r, open = f.rota, jornada:unlocked()
        out[i] = { id = f.id, path = r ~= nil and r.trilha.id or nil, route = r ~= nil and r.id or nil,
            optional = f.opt or false, steps = {}, current = open == (r ~= nil) and jornada:is_current(f) }
        for j, p in G.ipairs(f.passos) do
            out[i].steps[j] = { id = p.id, done = jornada:is_done(p), optional = p.opt or false }
        end
    end
    return out
end

-- marca um passo da campanha (id de api.campaign), se o seu mod sabe que ele foi feito
function api.step(id)
    local p = jornada:pending(function(x) return x.id == id end)[1]
    return p ~= nil and jornada:mark(p, true, "auto")
end

-- Uma fonte de recursos: count(prefab) devolve quantos existem nela. Sem count, ela sai.
function api.source(id, name, count)
    Fontes.set(id, name, count)
    api.changed()
end

-- os números da sua fonte mudaram
function api.changed()
    if board ~= nil then
        board.dirty = true
    end
end

-- "added" e "done": fn recebe { objective }. "step_done" e "step_undone": { step = id do passo }
function api.on(event, fn)
    data:on(event, fn)
end

------------------------------------------------------------------
-- jogo
------------------------------------------------------------------

-- Guarda qual receita foi pedida por último: o servidor só avisa que algo ficou pronto.
local function watch_crafting(player)
    local builder, last = player.replica.builder, nil
    if builder == nil then
        return
    end
    for _, name in G.ipairs({ "MakeRecipeFromMenu", "MakeRecipeAtPoint" }) do
        local old = builder[name]
        builder[name] = function(self, recipe, ...)
            safe("receita", function()
                -- sem os materiais, o jogo fabrica o ingrediente que falta, não a receita
                local ready = self:IsBuildBuffered(recipe.name) or self:HasIngredients(recipe)
                last = ready and recipe.name or nil
            end)
            return old(self, recipe, ...)
        end
    end
    local function crafted(name)
        last = nil
        if name ~= nil then
            vigia:crafted(name)
        end
    end
    board.inst:ListenForEvent("buildsuccess", function() safe("fabricado", crafted, last) end, player)
    local function made(_, d) safe("fabricado", crafted, d ~= nil and d.recipe ~= nil and d.recipe.name or nil) end
    board.inst:ListenForEvent("builditem", made, player)
    board.inst:ListenForEvent("buildstructure", made, player)
end

-- O zoom responde à roda por um controle só dele, que não passa pela janela. O jogo espera
-- um instante entre um zoom e outro: com o mouse na janela, essa espera nunca acaba.
local function hold_zoom(player)
    local pc = player.components.playercontroller
    if pc == nil or pc.DoCameraControl == nil or pc.weaver_missoes then
        return
    end
    pc.weaver_missoes = true
    local old = pc.DoCameraControl
    pc.DoCameraControl = function(self, ...)
        if board ~= nil and board.inst:IsValid() and board:Hovered() then
            self.lastzoomtime = G.GetStaticTime()
        end
        return old(self, ...)
    end
end

local function show(controls)
    local Board = G.require("weaver_missoes/quadro")
    local owner = controls.owner
    Fontes.owner = owner
    jornada:enter(owner.prefab)
    -- step: passo da campanha; item: objetivo do jogador que completou
    vigia = AUTO ~= false and G.require("weaver_missoes/vigia").new(owner, jornada, data, function(step, item)
        if item ~= nil then
            board:Tick(item, true)
        elseif step == nil then
            board:Numbers()
        end
    end) or nil
    local watch = vigia ~= nil and { update = function(_, ...) safe("vigia", vigia.update, vigia, ...) end } or nil
    board = controls.top_root:AddChild(Board(owner, data, jornada, watch))
    controls.weaver_missoes = board
    board:Start()
    safe("zoom", hold_zoom, owner)
    if vigia ~= nil then
        watch_crafting(owner)
    end
end

local function attach(controls)
    if data ~= nil then
        return show(controls) -- trocou de personagem: o HUD é outro, e o andamento também
    end
    Fontes = G.require("weaver_missoes/fontes")
    local loaded = G.require("weaver_missoes/missoes").new(files)
    loaded:load(function()
        data = loaded
        jornada = G.require("weaver_missoes/jornada").new(data)
        jornada:on(function(e)
            if board ~= nil and board.inst:IsValid() then
                board:StepChanged(e)
            end
            data:emit(e.done and "step_done" or "step_undone", { step = e.step.id })
        end)
        show(controls)
        G.require("weaver_hub").provide("missoes", api)
    end)
end

AddClassPostConstruct("widgets/controls", function(controls)
    -- um instante depois, com o HUD e os outros mods já no lugar
    controls.inst:DoTaskInTime(0, function() safe("painel", attach, controls) end)
end)

------------------------------------------------------------------
-- fabricação: botão ao lado do nome da receita, no lugar simétrico ao da estrela
------------------------------------------------------------------

local function craft_button(details, name)
    local ImageButton = G.require("widgets/imagebutton")
    local tr = G.require("weaver_missoes/idioma").tr
    local root = details.root_left
    if data == nil or root == nil or not root.inst:IsValid() then
        return
    end
    local b = root.weaver_missoes
    if b == nil then
        b = root:AddChild(ImageButton("images/missoes.xml", "missoes.tex", "missoes.tex", "missoes.tex"))
        b:SetPosition(details.panel_width / 4 - 2, -20)
        b:SetNormalScale(.36)
        b:SetFocusScale(.44)
        root.weaver_missoes = b
    end
    local function paint()
        local on = data:find_recipe(name) ~= nil
        local c = on and 1 or .5
        b:SetImageNormalColour(c, c, c, on and 1 or .8)
        b:SetImageFocusColour(1, 1, 1, 1)
        b:SetHoverText(on and tr("Tirar das missões") or tr("Pôr nas missões"), { offset_y = 34, attach_to_parent = root })
    end
    b:SetOnClick(function()
        safe("anotar", function()
            data:toggle_recipe(name)
            paint()
            refresh()
        end)
    end)
    paint()
end

AddClassPostConstruct("widgets/redux/craftingmenu_details", function(details)
    local populate = details.PopulateRecipeDetailPanel
    details.PopulateRecipeDetailPanel = function(self, recipe_data, ...)
        local r = populate(self, recipe_data, ...)
        if recipe_data ~= nil then
            safe("fabricação", craft_button, self, recipe_data.recipe.name)
        end
        return r
    end
end)

-- O jogo só acompanha as versões dos mods enviados pelo programa da Klei, e este foi enviado de outro jeito: sem isto, a
-- versão nova só viria quando a Steam percebesse. Se não houver uma, nada é baixado. No menu, este mod não lê mais arquivo
-- nenhum: a Steam pode trocá-los sem misturar duas versões.
AddClassPostConstruct("screens/redux/multiplayermainscreen", function()
    G.staticScheduler:ExecuteInTime(5, function()
        safe("versão nova", function()
            if G.TheWorld == nil and G.IsWorkshopMod(modname) and G.TheSim:IsLoggedOn() then G.TheSim:UpdateWorkshopMod(modname) end
        end)
    end)
end)

if KEY ~= nil and KEY ~= "" then
    G.TheInput:AddKeyUpHandler(G.rawget(G, KEY), function()
        local player = G.ThePlayer
        local hud = player ~= nil and player.HUD or nil
        -- não reage enquanto o jogador digita ou está em outra tela
        if hud ~= nil and not hud:HasInputFocus() and hud.controls ~= nil and hud.controls.weaver_missoes ~= nil then
            safe("tecla", function() hud.controls.weaver_missoes:Toggle() end)
        end
    end)
end
