-- Os objetivos que o jogador escreve. Só regras; quem grava, conta e desenha é outro. A
-- campanha pronta está em campanha.lua e o andamento dela em jornada.lua.
--
--   objetivo = { id, t = "texto" }                      escrito à mão
--              { id, t = "40 toras", c = "log", n = 40 } juntar um recurso
--              { id, t = "matar 5 aranhas", k = "spider", n = 5, got = 2 }
--              { id, r = "heatrock" }                    fabricar uma receita
--              d = true quando feito; by = quem criou, se não foi o jogador

local M = {}
M.__index = M

M.FILE = "weaver_missoes.json"
M.BROKEN = "weaver_missoes_quebrado.json"
M.INBOX = "weaver_missoes_entrada.json" -- escrito de fora do jogo (ver README.md)

local VERSION = 4
local MAX_TEXT, MAX_ITEMS, MAX_SEEN = 200, 100, 60

-- io = { read = function(nome, cb(texto ou nil)), write = function(nome, texto),
--        decode = function(texto), encode = function(tabela),
--        parse = function(texto) -> nome, quantidade, "item" ou "kill",
--        counts = function(morto, pedido) -> true se a morte de um conta para o outro }
function M.new(io)
    return setmetatable({
        io = io, ready = false, listeners = {},
        v = { v = VERSION, next = 1, mine = {}, ui = {}, inbox = {}, camp = {} },
    }, M)
end

-- uma linha, sem espaço nas pontas e com tamanho limitado (sem cortar letra no meio)
local function clean(s)
    -- %c e %s seguem o idioma do Windows e quebram letras acentuadas
    s = tostring(s or ""):gsub("[%z\1-\31\127]+", " "):gsub("^ +", ""):gsub(" +$", "")
    if #s > MAX_TEXT then
        local n = MAX_TEXT
        while n > 0 and s:byte(n + 1) >= 128 and s:byte(n + 1) < 192 do
            n = n - 1
        end
        s = s:sub(1, n)
    end
    return s
end
M.clean = clean

local function parse(io, text)
    if type(text) ~= "string" or text:match("[^ \t\r\n]") == nil then
        return nil
    end
    local ok, t = pcall(io.decode, text)
    return ok and type(t) == "table" and t or nil
end

local function index_of(list, x)
    for i, v in ipairs(list) do
        if v == x then
            return i
        end
    end
end

------------------------------------------------------------------
-- avisos para outros mods: "added", "done" e os da campanha
------------------------------------------------------------------

function M:on(event, fn)
    self.listeners[event] = self.listeners[event] or {}
    table.insert(self.listeners[event], fn)
end

function M:emit(event, info)
    for _, fn in ipairs(self.listeners[event] or {}) do
        local ok, err = pcall(fn, info)
        if not ok then
            print("[Missoes] ERRO em quem escuta '" .. event .. "': " .. tostring(err))
        end
    end
end

function M:describe(item)
    return { id = item.id, text = item.t, recipe = item.r, item = item.c, kill = item.k, n = item.n, by = item.by, done = item.d or false }
end

------------------------------------------------------------------
-- abrir e gravar
------------------------------------------------------------------

local function valid_item(it)
    return type(it) == "table" and (type(it.t) == "string" or type(it.r) == "string")
        and (it.c == nil and it.k == nil or type(it.n) == "number")
end

local function tbl(x)
    return type(x) == "table" and x or {}
end

function M:load(done)
    self.io.read(M.FILE, function(text)
        local t, v = parse(self.io, text), self.v
        if t == nil and type(text) == "string" and text:match("[^ \t\r\n]") ~= nil then
            self.io.write(M.BROKEN, text) -- não joga fora o que não entendeu
        end
        if t ~= nil then
            local old = type(t.v) == "number" and t.v or 1
            local mine = tbl(t.mine)
            if old < 3 then
                -- Antes havia várias missões, e uma por mundo. A lista do jogador é a que
                -- tinha "mine"; as outras não aparecem mais e ficam guardadas em old_lists.
                v.old_lists = {}
                for _, l in ipairs(tbl(t.lists)) do
                    if tbl(l).mine then
                        mine = tbl(l.items)
                    elseif type(l) == "table" then
                        table.insert(v.old_lists, l)
                    end
                end
            else
                v.old_lists = t.old_lists
            end
            v.next = type(t.next) == "number" and t.next or 1
            v.inbox, v.camp = tbl(t.inbox), tbl(t.camp)
            v.ui = tbl(t.ui)
            if old < 4 then
                -- era uma janela só: as três de agora começam no lugar delas
                v.ui = { hide = old >= 2 and v.ui.hide or nil, fade = old >= 2 and v.ui.fade or nil }
            end
            for _, it in ipairs(mine) do
                -- a versão 0.2.0 despejou aqui tarefas que a IA tinha escrito para outro mundo
                if valid_item(it) and not (old < 3 and it.by == "claude-code") then
                    table.insert(v.mine, it)
                    v.next = math.max(v.next, (tonumber(it.id) or 0) + 1)
                end
            end
        end
        self.ready = true
        done()
    end)
end

function M:save()
    if self.ready then -- gravar antes de ler apagaria tudo
        self.io.write(M.FILE, self.io.encode(self.v))
    end
end

------------------------------------------------------------------
-- objetivos
------------------------------------------------------------------

function M:items()
    return self.v.mine
end

-- cumpridos e total
function M:progress()
    local done = 0
    for _, it in ipairs(self.v.mine) do
        done = done + (it.d and 1 or 0)
    end
    return done, #self.v.mine
end

function M:read_text(item, text)
    local name, n, kind = self.io.parse(text)
    item.c, item.k, item.n, item.got = kind ~= "kill" and name or nil, kind == "kill" and name or nil, n, nil
end

-- spec = { text }, { recipe }, { item, n, text } ou { kill, n, text }, mais by. Com plain, o texto não
-- é lido: fica só um lembrete. nil se já existe ou não cabe.
function M:insert(spec)
    local item = { by = spec.by }
    if type(spec.recipe) == "string" then
        item.r = spec.recipe
    else
        item.t = clean(spec.text)
        if type(spec.item) == "string" and tonumber(spec.n) ~= nil then
            item.c, item.n = spec.item, math.max(1, math.floor(tonumber(spec.n)))
        elseif type(spec.kill) == "string" then
            item.k, item.n = spec.kill, math.max(1, math.floor(tonumber(spec.n) or 1))
        elseif item.t ~= "" and not spec.plain then
            self:read_text(item, item.t)
        end
        if item.t == "" and item.c == nil and item.k == nil then
            return nil
        end
    end
    local items = self.v.mine
    for _, it in ipairs(items) do
        if not it.d and it.t == item.t and it.r == item.r and it.c == item.c and it.k == item.k then
            return nil
        end
    end
    if #items >= MAX_ITEMS then
        return nil
    end
    item.id, self.v.next = self.v.next, self.v.next + 1
    table.insert(items, item)
    self:emit("added", { objective = self:describe(item) })
    return item
end

function M:add(text, pick)
    local item = self:insert(pick or { text = text })
    self:save()
    return item
end

function M:find(id)
    for _, it in ipairs(self.v.mine) do
        if it.id == id then
            return it
        end
    end
end

function M:find_recipe(name)
    for _, it in ipairs(self.v.mine) do
        if it.r == name and not it.d then
            return it
        end
    end
end

-- anota a receita, ou tira se já estava
function M:toggle_recipe(name)
    local it = self:find_recipe(name)
    if it ~= nil then
        self:remove(it)
    else
        self:insert({ recipe = name })
        self:save()
    end
    return it == nil
end

-- pick: o que o jogador escolheu na lista de sugestões, no formato de insert
function M:edit(item, text, pick)
    text = clean(text)
    if text ~= "" and item.t ~= nil and (text ~= item.t or pick ~= nil) then
        item.t = text
        if pick ~= nil then
            item.c, item.k, item.n, item.got = pick.item, pick.kill, pick.n, nil
        else
            self:read_text(item, text)
        end
        self:save()
    end
end

function M:remove(item)
    local i = index_of(self.v.mine, item)
    if i ~= nil then
        table.remove(self.v.mine, i)
        self:save()
    end
end

function M:to_top(item)
    local i = index_of(self.v.mine, item)
    if i ~= nil then
        table.insert(self.v.mine, 1, table.remove(self.v.mine, i))
        self:save()
    end
end

function M:tick(item, done)
    if (item.d or false) == (done or false) then
        return
    end
    item.d = done or nil
    if not done and item.k ~= nil and (item.got or 0) >= item.n then
        item.got = 0 -- desfez: conta de novo
    end
    self:save()
    if done then
        self:emit("done", { objective = self:describe(item) })
    end
end

-- objetivos de matar esta criatura
function M:kill_goals(prefab)
    local out = {}
    for _, it in ipairs(self.v.mine) do
        if it.k ~= nil and not it.d and self.io.counts(prefab, it.k) then
            out[#out + 1] = it
        end
    end
    return out
end

-- true quando completou a conta
function M:count_kill(item)
    item.got = math.min(item.n, (item.got or 0) + 1)
    self:save()
    return item.got >= item.n
end

------------------------------------------------------------------
-- de fora do jogo
------------------------------------------------------------------

-- Um recado, ou uma lista deles: { id, by, replace, items }
--   items = { "texto", { recipe = "heatrock" }, { item = "log", n = 40 }, { kill = "spider", n = 5 } }
-- Cada id é lido uma vez. Devolve os objetivos que entraram, ou nil se não há nada novo.
-- Recado com mission ou world é do formato antigo, para listas que não existem mais.
function M:inbox(text)
    local t = parse(self.io, text)
    local added = nil
    for _, m in ipairs(t ~= nil and (t.id ~= nil and { t } or t) or {}) do
        if type(m) == "table" and m.id ~= nil and type(m.items) == "table" and m.mission == nil and m.world == nil
            and not index_of(self.v.inbox, tostring(m.id)) then
            added = added or {}
            self:receive(m, added)
            table.insert(self.v.inbox, tostring(m.id))
            while #self.v.inbox > MAX_SEEN do
                table.remove(self.v.inbox, 1)
            end
        end
    end
    if added ~= nil then
        self:save()
    end
    return added
end

function M:receive(m, added)
    local by = clean(m.by ~= nil and m.by or "?")
    if m.replace == true then
        -- só o que o mesmo autor criou; o que o jogador escreveu fica
        for i = #self.v.mine, 1, -1 do
            if self.v.mine[i].by == by then
                table.remove(self.v.mine, i)
            end
        end
    end
    for _, x in ipairs(m.items) do
        local spec = type(x) == "string" and { text = x } or type(x) == "table" and { text = x.text, recipe = x.recipe, item = x.item, kill = x.kill, n = x.n } or nil
        if spec ~= nil then
            spec.by = by
            added[#added + 1] = self:insert(spec)
        end
    end
end

return M
