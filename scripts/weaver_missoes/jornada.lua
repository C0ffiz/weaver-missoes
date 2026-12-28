-- O andamento da campanha. Só regras; quem observa o jogo é vigia.lua.
--
-- Cada personagem tem o seu: v.camp[personagem] = {
--   done = { [id do passo] = "auto" ou "manual" },
--   off  = { [id] = true },             o jogador desmarcou: não marcar sozinho de novo
--   shown = { [id da rota] = id da fase },   a que ele escolheu ver, se não é a atual
--   rota = { [id da trilha] = id da rota } }   a que a janela mostra, onde há mais de uma
--
-- Uma trilha tem uma rota ou várias; cada rota anda sozinha. Rota única tem o id da trilha.

local DADOS = require("weaver_missoes/campanha")
local PESSOAIS = require("weaver_missoes/personagens")

local J = {}
J.__index = J

function J.new(data)
    return setmetatable({ data = data, listeners = {} }, J)
end

local function id_of(p)
    return p.craft or p.kill or p.have or p.icon
end

-- até a 0.3 a identidade levava a fase junto ("inicio/axe")
local function plain(old)
    local out = {}
    for id, how in pairs(type(old) == "table" and old or {}) do
        out[id:match("/(.+)$") or id] = how
    end
    return out
end

local function table_or(x)
    return type(x) == "table" and x or {}
end

-- os passos de uma fase para este personagem: os da campanha, com os dele antes dos opcionais
local function steps_of(f, char)
    local out, at = {}, nil
    for _, p in ipairs(f.passos) do
        if p.opt and at == nil then
            at = #out + 1
        end
        out[#out + 1] = shallowcopy(p)
    end
    at = at or #out + 1
    for _, p in ipairs(PESSOAIS[char] or {}) do
        if p.em == f.id then
            local own = shallowcopy(p)
            own.char = char
            if own.craft ~= nil and AllRecipes[own.craft] ~= nil and AllRecipes[own.craft].builder_skill ~= nil then
                own.opt, own.skill = true, true
            end
            table.insert(out, at, own)
            at = at + 1
        end
    end
    return out
end

function J:enter(char)
    self.char = char
    local camp = self.data.v.camp
    camp[char] = camp[char] or {}
    local s = camp[char]
    s.done, s.off, s.shown, s.rota, s.fase = plain(s.done), plain(s.off), table_or(s.shown), table_or(s.rota), nil
    self.state, self.fases, self.rev = s, {}, (self.rev or 0) + 1

    local function build(f, n, trilha, rota)
        local fase = { i = #self.fases + 1, n = n, id = f.id, nome = f.nome, porque = f.porque, est = f.est, dia = f.dia,
            opt = f.opt, trilha = trilha, rota = rota, passos = {} }
        for _, passo in ipairs(steps_of(f, char)) do
            -- receita que esta versão do jogo não tem fica de fora, em vez de quebrar
            if passo.craft == nil or AllRecipes[passo.craft] ~= nil then
                passo.id, passo.fase = id_of(passo), fase
                table.insert(fase.passos, passo)
            end
        end
        table.insert(self.fases, fase)
        return fase
    end

    self.tronco = build(DADOS.tronco)
    self.trilhas, self.rotas = {}, {}
    for i, t in ipairs(DADOS.trilhas) do
        local trilha = { i = i, id = t.id, nome = t.nome, fases = {}, rotas = {} }
        for k, x in ipairs(t.rotas or { t }) do
            local rota = { i = k, id = x.id, nome = x.nome, trilha = trilha, fases = {} }
            for n, f in ipairs(x.fases) do
                rota.fases[n] = build(f, n, trilha, rota)
                table.insert(trilha.fases, rota.fases[n])
            end
            trilha.rotas[k], self.rotas[x.id] = rota, rota
        end
        self.trilhas[i], self.trilhas[t.id] = trilha, trilha
    end
end

function J:on(fn)
    table.insert(self.listeners, fn)
end

function J:is_done(p)
    return self.state.done[p.id] ~= nil
end

-- cumpridos e total; os opcionais não contam
function J:progress(fase)
    local done, total = 0, 0
    for _, p in ipairs(fase.passos) do
        if not p.opt then
            total = total + 1
            done = done + (self:is_done(p) and 1 or 0)
        end
    end
    return done, total
end

function J:complete(fase)
    local done, total = self:progress(fase)
    return done >= total
end

-- de uma trilha, de uma rota ou da campanha inteira
function J:total(x)
    local done, total = 0, 0
    for _, f in ipairs(x ~= nil and x.fases or self.fases) do
        local d, t = self:progress(f)
        done, total = done + d, total + t
    end
    return done, total
end

-- os três caminhos só abrem depois dos primeiros dias
function J:unlocked()
    return self:complete(self.tronco)
end

-- a rota que a janela da trilha mostra
function J:rota(trilha)
    for _, r in ipairs(trilha.rotas) do
        if r.id == self.state.rota[trilha.id] then
            return r
        end
    end
    return trilha.rotas[1]
end

function J:choose(rota)
    self.state.rota[rota.trilha.id] = rota.id
    self.data:save()
end

-- a fase em andamento de uma rota: a primeira que ainda tem algo a fazer
function J:current(rota)
    for _, f in ipairs(rota.fases) do
        if not self:complete(f) then
            return f
        end
    end
    return rota.fases[#rota.fases]
end

function J:is_current(fase)
    return fase == self.tronco or fase == self:current(fase.rota)
end

-- a que a janela da trilha mostra
function J:shown(trilha)
    local rota = self:rota(trilha)
    for _, f in ipairs(rota.fases) do
        if f.id == self.state.shown[rota.id] then
            return f
        end
    end
    return self:current(rota)
end

function J:show(fase)
    local r = fase.rota
    if r ~= nil then
        self.state.rota[r.trilha.id] = #r.trilha.rotas > 1 and r.id or nil
        self.state.shown[r.id] = fase ~= self:current(r) and fase.id or nil
        self.data:save()
    end
end

-- a fase vizinha da que está à mostra; nil no fim da rota
function J:beside(trilha, by)
    local f = self:shown(trilha)
    return f.rota.fases[f.n + by]
end

-- o próximo passo obrigatório de uma fase
function J:next_step(fase)
    for _, p in ipairs(fase.passos) do
        if not p.opt and not self:is_done(p) then
            return p
        end
    end
end

function J:mark(p, on, how)
    local s, fase = self.state, p.fase
    how = how or "manual"
    if on == self:is_done(p) or (on and how == "auto" and s.off[p.id]) then
        return false
    end
    local open = self:unlocked()
    self.rev = self.rev + 1 -- quem guardou uma lista de passos em aberto refaz a dele
    s.done[p.id] = on and how or nil
    s.off[p.id] = not on and true or nil
    local closed = on and not p.opt and self:complete(fase)
    local r = fase.rota
    if r ~= nil and (closed and s.shown[r.id] == fase.id or s.shown[r.id] == self:current(r).id) then
        s.shown[r.id] = nil -- a fase escolhida acabou, ou o andamento chegou nela
    end
    self.data:save()
    for _, fn in ipairs(self.listeners) do
        fn({ step = p, done = on, how = how, closed = closed, opened = not open and self:unlocked(), over = on and p.final and fase.rota or nil })
    end
    return true
end

function J:mark_phase(fase, on)
    for _, p in ipairs(fase.passos) do
        if not p.opt or not on then
            self:mark(p, on)
        end
    end
end

function J:restart()
    local s = self.state
    s.done, s.off, s.shown, s.rota = {}, {}, {}, {}
    self.rev = self.rev + 1
    self.data:save()
end

-- passos em aberto que passam no teste
function J:pending(test)
    local out = {}
    for _, f in ipairs(self.fases) do
        for _, p in ipairs(f.passos) do
            if not self:is_done(p) and not self.state.off[p.id] and test(p) then
                out[#out + 1] = p
            end
        end
    end
    return out
end

return J
