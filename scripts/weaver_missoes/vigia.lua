-- Observa o jogo e marca sozinho o que foi cumprido: fabricação, coisas na mão,
-- estruturas por perto, criaturas mortas e a entrada nas cavernas.
--
-- Tudo aqui roda no computador do jogador e só enxerga o que o jogo mostra a ele. Um
-- chefe morto por outros, longe dele, não aparece: por isso o clique também marca.

local Fontes = require("weaver_missoes/fontes")

local V = {}
V.__index = V

local DEATH_RADIUS, NEAR_RADIUS = 45, 28
local DEAD = { "isdead" }
local SEEN = { "structure", "sketch", "boat", "shadowrift_portal", "lunarrift_portal", "virtualroomteleporter" }

function V.new(owner, jornada, data, changed)
    return setmetatable({
        owner = owner, jornada = jornada, data = data, changed = changed,
        t_dead = 0, t_near = 0, t_own = 0, dead = {},
    }, V)
end

-- Tudo o que está com o jogador, de uma vez: na mão, na mochila, vestido, segurado ou num
-- baú aberto. São mais de cem passos para conferir; perguntar um por um ao jogo pesaria.
function V:carried()
    local out, inventory = {}, self.owner.replica.inventory
    local function add(items)
        for _, item in pairs(items or {}) do
            if item.prefab ~= nil then
                out[item.prefab] = true
            end
        end
    end
    if inventory ~= nil then
        add(inventory:GetItems())
        add(inventory:GetEquips())
        add({ inventory:GetActiveItem() })
        local bag = inventory:GetOverflowContainer()
        add(bag ~= nil and bag:GetItems() or nil)
        for ent in pairs(inventory:GetOpenContainers() or {}) do
            local c = ent.replica.container
            add(c ~= nil and c:GetItems() or nil)
        end
    end
    return out
end

-- os passos em aberto que cada busca procura; só muda quando algum é marcado
function V:lists()
    local j = self.jornada
    if self.rev ~= j.rev then
        self.rev = j.rev
        self.own_list = j:pending(function(p) return p.craft ~= nil or p.have ~= nil or p.proof ~= nil or p.cave end)
        self.want = {}
        for _, p in ipairs(j:pending(function(p) return p.near ~= nil or p.proof ~= nil or p.craft ~= nil and AllRecipes[p.craft].placer ~= nil end)) do
            for _, list in ipairs({ p.near or {}, p.proof or {}, p.craft ~= nil and { AllRecipes[p.craft].product or p.craft } or {} }) do
                for _, prefab in ipairs(list) do
                    self.want[prefab] = p
                end
            end
        end
    end
    return self.own_list, self.want
end

function V:mark(p)
    if self.jornada:mark(p, true, "auto") then
        self.changed(p)
    end
end

function V:crafted(name)
    local recipe = name ~= nil and AllRecipes[name] or nil
    for _, p in ipairs(self.jornada:pending(function(p) return p.craft == name or recipe ~= nil and p.craft == recipe.product end)) do
        self:mark(p)
    end
    local item = name ~= nil and self.data:find_recipe(name) or nil
    if item ~= nil then
        self.changed(nil, item)
    end
end

function V:killed(prefab)
    for _, p in ipairs(self.jornada:pending(function(p) return p.kill == prefab end)) do
        self:mark(p)
    end
    for _, item in ipairs(self.data:kill_goals(prefab)) do
        if self.data:count_kill(item) then
            self.changed(nil, item)
        else
            self.changed()
        end
    end
end

function V:position()
    return self.owner.Transform:GetWorldPosition()
end

-- o motor etiqueta quem morreu; o corpo ainda fica um instante no chão
function V:deaths(dt)
    for guid, t in pairs(self.dead) do
        self.dead[guid] = t > dt and t - dt or nil
    end
    local x, _, z = self:position()
    for _, ent in ipairs(TheSim:FindEntities(x, 0, z, DEATH_RADIUS, DEAD)) do
        if self.dead[ent.GUID] == nil and not ent:HasTag("player") then
            self:killed(ent.prefab)
        end
        self.dead[ent.GUID] = 20
    end
end

function V:own()
    local mine, cave = self:carried(), TheWorld:HasTag("cave")
    for _, p in ipairs((self:lists())) do
        local ok = p.cave and cave
            or p.have ~= nil and mine[p.have] and Fontes.hand(p.have, p.n) >= p.n
            or p.craft ~= nil and mine[AllRecipes[p.craft].product or p.craft]
        for _, item in ipairs(not ok and p.proof or {}) do
            ok = ok or mine[item]
        end
        if ok then
            self:mark(p)
        end
    end
end

function V:near()
    local _, want = self:lists()
    if next(want) == nil then
        return
    end
    local x, _, z = self:position()
    -- o que prova a vitória sobre o Campeão não tem etiqueta nenhuma
    local last = self.jornada:current(self.jornada.rotas.lunar).id == "campeao"
    for _, ent in ipairs(TheSim:FindEntities(x, 0, z, NEAR_RADIUS, nil, nil, not last and SEEN or nil)) do
        local p = want[ent.prefab]
        if p ~= nil and not (ent.replica.health ~= nil and ent.replica.health:IsDead()) then
            self:mark(p)
        end
    end
end

function V:update(dt, dirty)
    self.t_dead, self.t_near, self.t_own = self.t_dead + dt, self.t_near + dt, self.t_own + dt
    if self.t_dead >= .5 then
        self:deaths(self.t_dead)
        self.t_dead = 0
    end
    if dirty and self.t_own >= .5 or self.t_own >= 5 then
        self.t_own = 0
        self:own()
    end
    if self.t_near >= 2 then
        self.t_near = 0
        self:near()
    end
end

return V
