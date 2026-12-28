-- Mundo, jogador e mouse de mentira para os testes deste mod. H.board é o quadro com as
-- quatro janelas; H.panel, a que o teste está olhando (H.look troca).

local MOD = "weaver_missoes"
local FILE = "weaver_missoes.json"

-- bag: na mão e na mochila; worn: vestido; around: criaturas e coisas por perto
local H = { mouse = { x = 640, y = 300, down = false }, bag = {}, worn = {}, around = {}, tools = {} }

function H.find(root, pred)
    if pred(root) then return root end
    for _, c in pairs(root.children or {}) do
        local f = H.find(c, pred)
        if f ~= nil then return f end
    end
end

function H.texts(root, out)
    out = out or {}
    if root.shown == false then return out end
    if root.GetString ~= nil and root:GetString() ~= "" then out[#out + 1] = root:GetString() end
    for _, c in pairs(root.children or {}) do H.texts(c, out) end
    return out
end

function H.shows(str, root)
    for _, t in ipairs(H.texts(root or H.panel)) do
        if t:gsub("\n", " "):find(str, 1, true) then return true end
    end
    return false
end

function H.step(t) ENGINE.advance(t or 0.1) end


function H.look(id)
    H.panel = H.board.panels[id]
    return H.panel
end

-- a linha à vista que mostra o texto
function H.row(str)
    for _, r in ipairs(H.panel.rows) do
        for _, t in ipairs(H.texts(r)) do
            if t:gsub("\n", " "):find(str, 1, true) then return r end
        end
    end
    error("linha não encontrada: " .. str .. "\n  há: " .. table.concat(H.texts(H.panel), " | "), 2)
end

function H.has_row(str)
    return (pcall(H.row, str))
end

function H.head(tex)
    -- o ícone e a área de clique nascem juntos, no mesmo lugar
    local pic = H.find(H.panel.head, function(w) return w.texture == tex end) or error("sem ícone " .. tex, 2)
    local p = pic:GetPosition()
    return H.find(H.panel.head, function(w) return w.onclick ~= nil and math.abs(w:GetPosition().x - p.x) < 1 end)
end

-- o título, que se arrasta; com a janela minimizada, o ícone
function H.title(panel)
    return H.find((panel or H.panel).head, function(w) return w.ondown ~= nil end)
end

function H.saved()
    return ENGINE.storage[FILE]
end

function H.ent(prefab, tags)
    local inst = CreateEntity(prefab)
    inst.entity:AddTransform()
    inst.prefab = prefab
    for _, t in ipairs(tags or {}) do inst:AddTag(t) end
    return inst
end

-- a função que este mod pendurou numa classe do jogo; outros mods penduram as deles por cima
local function postfn(package)
    local ctor = require(package)._ctor
    while ctor ~= nil do
        local up = {}
        for i = 1, 10 do
            local name, v = debug.getupvalue(ctor, i)
            if name ~= nil then up[name] = v end
        end
        if up.postfn == nil then break end
        if debug.getinfo(up.postfn, "S").source:find(MOD, 1, true) then return up.postfn end
        ctor = up.constructor
    end
    error("o mod não se ligou a " .. package)
end

local function world(session, server)
    ENGINE.server_name = server
    TheWorld = H.ent("world")
    TheWorld.state = { cycles = 1 }
    TheWorld.meta = { session_identifier = session }
    TheWorld.net = H.ent("forest_network")
    TheWorld.net.components.shardstate = { GetMasterSessionId = function() return session end }
end

H.camera_calls = 0

local function player(prefab)
    ThePlayer = H.ent(prefab or "wolfgang", { "player" })
    local builder = {
        IngredientMod = function() return 1 end,
        HasCharacterIngredient = function() return true, 100 end,
        IsBuildBuffered = function() return false end,
        MakeRecipeFromMenu = function(self, recipe) self.made = recipe.name end,
        MakeRecipeAtPoint = function(self, recipe) self.made = recipe.name end,
    }
    local inventory = { Has = function(_, prefab, n) local have = H.bag[prefab] or 0 return have >= n, have end,
        GetEquips = function() return H.worn end,
        GetItems = function()
            local out = {}
            for prefab, n in pairs(H.bag) do out[#out + 1] = n > 0 and { prefab = prefab } or nil end
            return out
        end,
        GetActiveItem = function() end, GetOverflowContainer = function() end, GetOpenContainers = function() end,
        HasItemWithTag = function(_, tag) return H.tools[tag] == true, 1 end, EquipHasTag = function() return false end }
    builder.HasIngredients = function(_, recipe)
        for _, v in ipairs(recipe.ingredients) do
            if (H.bag[v.type] or 0) < v.amount then return false end
        end
        return true
    end
    ThePlayer.components.playercontroller = { DoCameraControl = function(self)
        H.camera_calls = H.camera_calls + 1
        if GetStaticTime() - self.lastzoomtime > .1 then self.zoomed = true end
    end }
    ThePlayer.replica = { builder = builder, inventory = inventory }
end

function H.enter(char, session)
    world(session or "MUNDO", "Teste")
    player(char)
    local Screen, Widget = require("widgets/screen"), require("widgets/widget")
    if H.hud ~= nil then TheFrontEnd:PopScreen(H.hud) end
    H.hud = Screen("HUD")
    TheFrontEnd:PushScreen(H.hud)
    ThePlayer.HUD = H.hud
    H.hud.crafting = false
    H.hud.IsCraftingOpen = function() return H.hud.crafting end
    H.hud.HasInputFocus = function() return TheFrontEnd:GetActiveScreen() ~= H.hud or TheFrontEnd.textProcessorWidget ~= nil end
    H.hud.OpenCrafting = function() H.hud.crafting = true end
    local controls = H.hud:AddChild(Widget("Controls"))
    H.hud.controls = controls
    controls.owner = ThePlayer
    local prop = controls:AddChild(Widget("top"))
    prop:SetHAnchor(ANCHOR_MIDDLE)
    prop:SetVAnchor(ANCHOR_TOP)
    controls.top_root = prop:AddChild(Widget("top_scale_root"))
    controls.craftingmenu = {
        IsCraftingOpen = function() return H.hud.crafting end,
        GetRecipeState = function() return {} end,
        PopulateRecipeDetailPanel = function(_, name) H.hud.shown_recipe = name end,
    }
    postfn("widgets/controls")(controls)
    H.step()
    H.board = controls.weaver_missoes
    return H.board ~= nil and H.look("sobrevivencia") or nil
end

function H.key(k)
    TheInput:OnRawKey(k, true)
    TheInput:OnRawKey(k, false)
    H.step()
end

-- No jogo, cada criatura registra a tabela do que larga quando o arquivo dela carrega. Aqui, lê
-- do texto dos arquivos, sem carregar as criaturas.
function H.loot()
    local out = {}
    for file in ("deerclops dragonfly beequeen moose eyeofterror antlion bearger malbatross toadstool daywalker daywalker_pillar "
        .. "minotaur rocky_boss bat_boss worm_boss charlie_boss shrouden crabking alterguardian_phase1 alterguardian_phase3 "
        .. "alterguardian_phase3dead warg wagboss_robot alterguardian_phase4_lunarrift hound walrus tentacle lightninggoat slurper "
        .. "knight rook bishop shadowcreature chest_mimic shadowthrall_hands shadowthrall_horns shadowthrall_wings moonbutterfly"):gmatch("%S+") do
        for call in assert(HOST.read("scripts/prefabs/" .. file .. ".lua"), file):gmatch("SetSharedLootTable(%b())") do
            local name, list = assert(loadstring("return " .. call:sub(2, -2)))()
            out[name] = list
        end
    end
    rawset(_G, "LootTables", out)
end

-- o mouse da bancada passa a ser H.mouse; chame depois de boot_game
function H.use_mouse()
    local sim = getmetatable(TheSim).__index
    sim.FindEntities = function(_, _, _, _, _, must, cant, one)
        local out = {}
        for _, e in ipairs(H.around) do
            local ok, some = true, one == nil
            for _, tag in ipairs(cant or {}) do ok = ok and not e:HasTag(tag) end
            for _, tag in ipairs(must or {}) do ok = ok and e:HasTag(tag) end
            for _, tag in ipairs(one or {}) do some = some or e:HasTag(tag) end
            if ok and some then out[#out + 1] = e end
        end
        return out
    end
    sim.GetPosition = function() return H.mouse.x, H.mouse.y end
    sim.GetDigitalControl = function(_, c) return c == CONTROL_PRIMARY and H.mouse.down end
end

return H
