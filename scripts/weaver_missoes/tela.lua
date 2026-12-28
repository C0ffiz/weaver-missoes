-- A tela cheia: os primeiros dias em cima e, daí para baixo, três raias lado a lado,
-- cada uma na sua cor, até o fim do jogo. A dos bosses se abre em duas, sombras e lunar. Cada passo é um quadrado; feito, ganha o check
-- verde no canto. Clicar marca ou desmarca. Com o mouse em cima, um menu lateral com a
-- descrição desliza por cima das raias, no lado da tela oposto ao dele.

local Widget = require("widgets/widget")
local Screen = require("widgets/screen")
local Image = require("widgets/image")
local ImageButton = require("widgets/imagebutton")
local U = require("weaver_missoes/comum")
local Drops = require("weaver_missoes/drops")
local tr = require("weaver_missoes/idioma").tr

local GOLD, FOCUS, TEXT, DIM, GREEN = U.GOLD, U.FOCUS, U.TEXT, U.DIM, U.GREEN
local label, hit, colour = U.label, U.hit, U.colour

-- a tela tem 1280 x 720 e o zero no meio
local X, W = -616, 1220         -- a área que rola
local TOP, H = 288, 640         -- contada do topo para baixo
local GAP = 16
local WIDTH = { 374, 374, W - 374 * 2 - GAP * 2 }  -- das raias; a dos bosses precisa caber duas
local COLS, BOX, BIG = 4, 50, 92
local LANE_HEAD, ROUTE_HEAD = 40, 30
local SIDE = WIDTH[3]           -- o menu lateral cobre uma raia

local Path = Class(Screen, function(self, owner, jornada, board, id, step)
    Screen._ctor(self, "WeaverCaminho")
    self.owner, self.jornada, self.board = owner, jornada, board
    self.y, self.to, self.t = 0, nil, 0

    self.dark = self:AddChild(Image("images/global.xml", "square.tex"))
    self.dark:SetVRegPoint(ANCHOR_MIDDLE)
    self.dark:SetHRegPoint(ANCHOR_MIDDLE)
    self.dark:SetVAnchor(ANCHOR_MIDDLE)
    self.dark:SetHAnchor(ANCHOR_MIDDLE)
    self.dark:SetScaleMode(SCALEMODE_FILLSCREEN)
    self.dark:SetTint(.05, .04, .032, .99)

    local root = self:AddChild(Widget("raiz"))
    root:SetVAnchor(ANCHOR_MIDDLE)
    root:SetHAnchor(ANCHOR_MIDDLE)
    root:SetScaleMode(SCALEMODE_PROPORTIONAL)
    self.root = root

    label(root, tr("Missões {1}", U.char_name(jornada.char)), X, 352, 380, 30, GOLD, 1, HEADERFONT)
    self.top = root:AddChild(Widget("andamento"))
    self:Button(X + W - 120, 350, 120, tr("Voltar"), function() self:Close() end)
    self.links = root:AddChild(Widget("atalhos"))
    self:Links(false)

    self.view = root:AddChild(Widget("janela"))
    self.view:SetPosition(X, TOP)
    self.view:SetScissor(-4, -H, W + 8, H)
    self.map = self.view:AddChild(Widget("mapa"))
    self.heads = self.view:AddChild(Widget("titulos")) -- os nomes das raias, que não somem ao rolar
    U.rect(root, X + W + 12, TOP - H / 2, 4, H, { 0, 0, 0, .5 })
    self.thumb = root:AddChild(ImageButton("images/global.xml", "square.tex", "square.tex", "square.tex", nil, nil, { 1, 1 }, { 0, 0 }))
    self.thumb.scale_on_focus, self.thumb.move_on_click = false, false
    self.thumb.clickoffset = Vector3(0, 0, 0)
    self.thumb:SetImageNormalColour(.75, .62, .36, .9)
    self.thumb:SetImageFocusColour(1, .85, .5, 1)
    self.thumb:SetOnDown(function()
        self.grab = { m = TheInput:GetScreenPosition().y, y = self.y }
    end)
    self.side = root:AddChild(Widget("lateral"))

    self:Build()
    local lane = jornada:unlocked() and jornada.trilhas[id] or nil
    self:GoTo(step or jornada:next_step(lane ~= nil and jornada:shown(lane) or jornada.tronco), true)
    if step ~= nil then
        self:Describe(self:Find(step))
    end
end)

function Path:Button(x, y, w, text, fn)
    local back = U.rect(self.root, x + w / 2, y - 16, w, 32, { .2, .15, .1, 1 })
    U.rect(self.root, x + w / 2, y - 31, w, 2, { .75, .62, .36, .8 })
    local t = label(self.root, text, 0, 0, w - 12, 19, GOLD)
    t:SetPosition(x + w / 2 + 3, y - 16)
    local b = hit(self.root, x, y, w, 32, fn)
    b:SetOnGainFocus(function() back:SetTint(.34, .26, .16, 1) colour(t, FOCUS) end)
    b:SetOnLoseFocus(function() back:SetTint(.2, .15, .1, 1) colour(t, GOLD) end)
    b.label = text
end

-- texto que se clica, encostado em x à direita; devolve onde começa
local function link(parent, x, y, text, size, c, fn)
    local t = label(parent, text, 0, 0, 260, size, c)
    t:SetPosition(x - t.w / 2, y - size / 2)
    local b = hit(parent, x - t.w - 6, y + 4, t.w + 12, size + 8, fn)
    b:SetOnGainFocus(function() colour(t, FOCUS) end)
    b:SetOnLoseFocus(function() colour(t, c) end)
    b.label = text
    return x - t.w, b
end

-- recomeçar pede um segundo clique
function Path:Links(sure)
    self.links:KillAllChildren()
    self.t_again = sure and 4 or nil
    local x = link(self.links, X + W, 312, sure and tr("Clique de novo para confirmar") or tr("Recomeçar a campanha"), 16, sure and U.RED or DIM, function()
        self.ask_again = not sure
        if sure then
            self:Change(function() self.jornada:restart() end)
        end
    end)
    link(self.links, x - 26, 312, tr("Janelas no lugar original"), 16, DIM, function()
        self.board:ResetWindows()
        self:Close()
    end)
end

------------------------------------------------------------------
-- o mapa
------------------------------------------------------------------

function Path:Build()
    self.map:KillAllChildren()
    self.heads:KillAllChildren()
    self.nodes, self.blocks, self.pulses, self.sticky = {}, {}, {}, {}
    self.open = self.jornada:unlocked()
    self.trail = self.map:AddChild(Widget("trilha")) -- embaixo de tudo
    self:Describe(nil)

    local trunk = self:Trunk()
    -- dos primeiros dias saem os três caminhos
    local x, spots, low = 0, {}, trunk
    for i, lane in ipairs(self.jornada.trilhas) do
        spots[i] = { x = x, w = WIDTH[i], c = self:Line(U.THEME[lane.id]) }
        x = x + WIDTH[i] + GAP
    end
    self:Fork(W / 2, trunk, spots)
    for i, lane in ipairs(self.jornada.trilhas) do
        low = math.min(low, self:Lane(lane, spots[i].x, trunk - 30, spots[i].w))
    end
    self.length = math.max(H, -low + 10)
    self:Top()
    self:Move()
end

function Path:Line(theme)
    return self.open and theme.line or U.shade(theme.line, .4)
end

-- a trilha que chega em (x, y) se abre para o meio de cada lugar, 30 abaixo
function Path:Fork(x, y, spots)
    local bar = y - 14
    for _, s in ipairs(spots) do
        local mid = s.x + s.w / 2
        U.rect(self.trail, (mid + x) / 2, bar, math.abs(x - mid) + 6, 6, s.c)
    end
    for _, s in ipairs(spots) do
        U.rect(self.trail, s.x + s.w / 2, bar - 9, 6, 24, s.c)
    end
    U.rect(self.trail, x, bar + 8, 6, 22, spots[math.ceil(#spots / 2)].c)
end

-- os primeiros dias: uma faixa só, de ponta a ponta. Devolve onde ela termina.
function Path:Trunk()
    local f, theme = self.jornada.tronco, U.THEME.sobrevivencia
    local card = self:Card(f, 0, 0, 330, theme, true)
    local nodes, x0 = {}, 330
    local step = (W - x0) / #f.passos
    for i, p in ipairs(f.passos) do
        nodes[i] = { p = p, x = x0 + (i - .5) * step, y = -8 - BOX / 2, size = BOX, room = step - 8 }
    end
    local h = math.max(card, self:Nodes(nodes, nil, theme, true) + 8)
    self:Resize(f, h)
    return -h
end

-- O nome de uma raia ou rota. Acompanha a rolagem e fica preso no alto quando ela passa
-- dele, a "under" do topo. Devolve o widget.
function Path:Heading(x, w, y, h, theme, pic, name, done, total, under)
    local head = self.heads:AddChild(Widget("titulo"))
    head:SetPosition(x, y)
    local s = { w = head, y = y, h = h, under = under or 0 }
    self.sticky[#self.sticky + 1] = s
    local a, mid, size = theme.accent, -h / 2 + 1, h * .55
    U.rect(head, w / 2, -h / 2, w, h, theme.card)
    U.rect(head, w / 2, -h + 1.5, w, 3, { 0, 0, 0, .5 })
    if done > 0 then
        U.rect(head, w * done / total / 2, -h + 1.5, w * done / total, 3, a)
    end
    U.own(head, self.open and pic or "cadeado", h * .55, mid, h * .76)
    local n = label(head, done .. "/" .. total, 0, 0, 80, size * .88, TEXT, 1, HEADERFONT)
    n:SetPosition(w - 10 - n.w / 2, mid)
    label(head, name, h * 1.08, mid + size / 2 + 1, w - h * 1.08 - n.w - 20, size, U.shade(a, self.open and 1 or .55), 1, HEADERFONT)
    return s
end

-- uma raia inteira; devolve onde ela termina
function Path:Lane(lane, x, y, w)
    local done, total = self.jornada:total(lane)
    local head = self:Heading(x, w, y, LANE_HEAD, U.THEME[lane.id], lane.id, tr(lane.nome), done, total)
    y = y - LANE_HEAD - 8
    if #lane.rotas == 1 then
        return self:Phases(lane.rotas[1], x, y, w, COLS)
    end

    -- a primeira rota ocupa a raia toda; as outras saem dela, lado a lado
    local first = lane.rotas[1]
    done, total = self.jornada:total(first)
    local top = self:Heading(x, w, y, ROUTE_HEAD, U.THEME[first.id], U.pic_of(first), tr(first.nome), done, total, -LANE_HEAD)
    y = self:Phases(first, x, y - ROUTE_HEAD - 8, w, COLS) + 4
    local spots, n = {}, #lane.rotas - 1
    local each = (w - (n - 1) * 12) / n
    for i = 1, n do
        spots[i] = { x = x + (i - 1) * (each + 12), w = each, c = self:Line(U.THEME[lane.rotas[i + 1].id]) }
    end
    self:Fork(x + w / 2, y, spots)
    y = y - 30
    top.stop = y
    local low = y
    for i, s in ipairs(spots) do
        local r = lane.rotas[i + 1]
        done, total = self.jornada:total(r)
        self:Heading(s.x, s.w, y, ROUTE_HEAD, U.THEME[r.id], U.pic_of(r), tr(r.nome), done, total, -LANE_HEAD)
        low = math.min(low, self:Phases(r, s.x, y - ROUTE_HEAD - 8, s.w, 2))
    end
    head.w:MoveToFront()
    return low
end

-- as fases de uma rota, em cols colunas; devolve onde terminam
function Path:Phases(rota, x, y, w, cols)
    local theme, last = U.THEME[rota.id], nil
    for _, f in ipairs(rota.fases) do
        y = y - self:Card(f, x, y, w, theme, false) - 10
        local at, nodes = 0, {}
        for _, p in ipairs(f.passos) do
            local big = p.final
            if big and at % cols ~= 0 then
                at = at + cols - at % cols -- o último é a chegada: sozinho e maior
            end
            local line, col = math.floor(at / cols), at % cols
            nodes[line + 1] = nodes[line + 1] or {}
            -- vai e volta, como um caminho
            col = big and (cols - 1) / 2 or line % 2 == 1 and cols - 1 - col or col
            table.insert(nodes[line + 1], { p = p, x = x + (col + .5) * w / cols, size = big and BIG or BOX, room = big and w - 8 or w / cols - 6 })
            at = at + 1
        end
        for _, row in ipairs(nodes) do
            for _, node in ipairs(row) do
                node.y = y - node.size / 2 - (node.p.final and 14 or 0)
            end
            local h
            h, last = self:Nodes(row, last, theme, self.open)
            y = y - h - 12
        end
        y = y - 4
    end
    return y
end

-- o cartão da fase. Devolve a altura; full: a faixa dos primeiros dias
function Path:Card(f, x, y, w, theme, full)
    local b = self.map:AddChild(Widget("fase"))
    b:SetPosition(x, y)
    local open = full or self.open
    local done, total = self.jornada:progress(f)
    local over = total > 0 and done == total
    local here = open and not over and self.jornada:is_current(f)
    local c = here and theme.card or theme.dark
    local a = open and theme.accent or U.shade(theme.accent, .5)
    local back = U.rect(b, 0, 0, 1, 1, c)
    local mark = U.rect(b, 0, 0, 1, 1, (here or over) and a or U.shade(a, .4))

    local n = label(b, done .. "/" .. total, 0, 0, 80, 17, over and GREEN or open and TEXT or DIM, 1, HEADERFONT)
    n:SetPosition(w - 12 - n.w / 2, -16)
    U.fit(b, (f.n ~= nil and f.n .. ". " or "") .. tr(f.nome), 14, -6, w - 38 - n.w, { 20, 17, 15 }, here and FOCUS or a, 1, HEADERFONT)
    local when = U.when(f)
    if f.opt then
        when = tr("opcional") .. (when ~= "" and ", " .. when or "")
    end
    local y2, narrow = -28, w < 300
    if when ~= "" then
        label(b, when, 14, y2, narrow and w - 26 or w - 130, 14, DIM)
    end
    local t = label(b, tr(f.porque), 14, y2 - 17, w - 26, 15, open and TEXT or DIM, 6)
    local h = 28 + 17 + t.h + (narrow and 24 or 8) -- no estreito, "marcar tudo" tem uma linha só dele

    local hot = hit(b, 0, 0, w, h, function()
        if open and f.trilha ~= nil then
            self.jornada:show(f)
            TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/click_move")
            self:Describe({ f = f, x = x + w / 2 })
        end
    end)
    hot:SetOnGainFocus(function()
        back:SetTint(c[1] * 1.35, c[2] * 1.35, c[3] * 1.35, 1)
        self:Describe({ f = f, x = x + w / 2 })
    end)
    hot:SetOnLoseFocus(function()
        back:SetTint(c[1], c[2], c[3], 1)
        self:Forget(f)
    end)
    if open and total > 0 then
        -- a fase inteira de uma vez: para quem entrou num mundo já andado
        local _, all = link(b, w - 12, narrow and -h + 19 or y2 - 1, over and tr("Desmarcar tudo") or tr("Marcar tudo"), 14, DIM, function()
            self:Change(function() self.jornada:mark_phase(f, not over) end)
        end)
        f.mark = all
    end
    f.card = { back = back, mark = mark, hot = hot, block = { w = b, top = y }, w = full and W or w, y = y }
    self.blocks[#self.blocks + 1] = f.card.block
    self:Resize(f, h)
    return h
end

function Path:Resize(f, h)
    local c = f.card
    c.back:SetSize(c.w, h)
    c.back:SetPosition(c.w / 2, -h / 2)
    c.mark:SetSize(4, h)
    c.mark:SetPosition(2, -h / 2)
    c.block.bottom = c.y - h
end

-- uma fileira de passos; devolve a altura dela e o último passo
function Path:Nodes(row, last, theme, open)
    local h = 0
    for _, node in ipairs(row) do
        node.theme, node.open = theme, open
        h = math.max(h, self:Node(node))
        if last ~= nil then
            self:Trail(last, node)
        end
        last = node
        self.nodes[#self.nodes + 1] = node
    end
    return h, last
end

function Path:Trail(a, b)
    local both = self.jornada:is_done(a.p) and self.jornada:is_done(b.p)
    local c = U.shade(b.theme.line, both and 1.15 or b.open and .5 or .3)
    local dx, dy, parent = b.x - a.x, b.y - a.y, self.trail
    if math.abs(dy) < 2 then
        U.rect(parent, (a.x + b.x) / 2, a.y, math.abs(dx), 6, c)
        return
    end
    -- desce até pouco antes do próximo, anda de lado e termina de descer
    local mid = b.y + b.size / 2 + 6
    U.rect(parent, a.x, (a.y + mid) / 2, 6, a.y - mid + 6, c)
    if math.abs(dx) > 2 then
        U.rect(parent, (a.x + b.x) / 2, mid, math.abs(dx) + 6, 6, c)
    end
    U.rect(parent, b.x, (mid + b.y) / 2, 6, mid - b.y, c)
end

-- desenha um passo e devolve a altura, com o nome
function Path:Node(node)
    local p, size, open, a = node.p, node.size, node.open, node.theme.accent
    local w = self.map:AddChild(Widget("passo"))
    w:SetPosition(node.x, node.y)
    node.w = w
    local f = p.fase
    local done = self.jornada:is_done(p)
    local here = open and self.jornada:is_current(f)
    local is_next = here and p == self.jornada:next_step(f)
    if p.final then
        U.rect(w, 0, 0, size + 14, size + 14, done and GREEN or U.shade(GOLD, open and 1 or .5))
    end
    if is_next then
        self.pulses[#self.pulses + 1] = { U.rect(w, 0, 0, size + 10, size + 10, a), a }
    end
    local ring = U.rect(w, 0, 0, size + 6, size + 6, { a[1], a[2], a[3], 0 })
    local shade = not open and .32 or (done or here) and 1 or .62
    local atlas, tex, framed = U.step_icon(p)
    if framed then
        U.icon(w, atlas, tex, 0, 0, size):SetTint(shade, shade, shade, 1)
    else
        U.icon(w, "images/hud.xml", "inv_slot.tex", 0, 0, size):SetTint(shade, shade, shade, 1)
        U.icon(w, atlas, tex, 0, 0, size * .78):SetTint(shade, shade, shade, 1)
    end
    if done then
        U.own(w, "feito", -size / 2 + 8, -size / 2 + 9, p.final and 44 or 29)
    end
    -- nome embaixo, no meio; a trilha passa por trás dele
    local plate = U.rect(w, 0, 0, 1, 1, { .05, .04, .032, 1 })
    local top = -size / 2 - 5
    local t = U.fit(w, U.step_name(p, true), 0, 0, node.room, p.final and { 21 } or { 14, 12.5, 11 },
        done and GREEN or not open and U.shade(DIM, .7) or (is_next or p.final) and FOCUS or TEXT, 3)
    t:SetHAlign(ANCHOR_MIDDLE)
    t:SetPosition(0, top - (t.h + 2) / 2)
    local wide, tall = t.w, t.h
    local tag = U.tag(p)
    if tag ~= nil then
        local o = label(w, tag, 0, 0, node.room, 12, p.char ~= nil and U.shade(a, open and .85 or .45) or U.shade(DIM, open and .9 or .6))
        o:SetPosition(0, top - t.h - (o.h + 2) / 2)
        wide, tall = math.max(wide, o.w), tall + o.h
    end
    if not (f == self.jornada.tronco) then
        plate:SetSize(wide + 6, tall + 2)
        plate:SetPosition(0, top - (tall + 2) / 2)
    else
        plate:Hide()
    end
    local b = hit(w, -size / 2 - 3, size / 2 + 3, size + 6, size + 6, function()
        if open then
            self:Change(function() self.jornada:mark(p, not self.jornada:is_done(p)) end, p)
        end
    end)
    b:SetOnGainFocus(function()
        ring:SetTint(a[1], a[2], a[3], 1)
        self:Describe(node)
    end)
    b:SetOnLoseFocus(function()
        ring:SetTint(a[1], a[2], a[3], 0)
        self:Forget(p)
    end)
    node.button = b
    self.blocks[#self.blocks + 1] = { w = w, top = node.y + size / 2 + 8, bottom = node.y - size / 2 - tall - 8 }
    return size + 5 + tall + (p.final and 28 or 0)
end

function Path:Find(p)
    for _, n in ipairs(self.nodes) do
        if n.p == p then
            return n
        end
    end
end

-- Muda algo e refaz a tela no próximo quadro, porque o botão clicado também é refeito.
-- p: a descrição que continua aberta
function Path:Change(fn, p)
    fn()
    TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/research_available")
    self.rebuild = p or true
end

function Path:Top()
    self.top:KillAllChildren()
    label(self.top, self.open and tr("Clique num quadrado para marcar ou desmarcar. Os dias são só uma estimativa.")
        or tr("Complete os Primeiros dias para abrir os três caminhos."), X, 316, 690, 16, self.open and DIM or FOCUS)
    local done, total = self.jornada:total()
    local x, w = -210, 420
    U.rect(self.top, x + w / 2, 326, w, 8, { 0, 0, 0, .6 })
    if done > 0 then
        U.rect(self.top, x + w * done / total / 2, 326, w * done / total, 8, GOLD)
    end
    local t = label(self.top, tr("{1} de {2} passos até o fim", done, total), 0, 0, w, 17, TEXT)
    t:SetPosition(x + w / 2, 343)
end

------------------------------------------------------------------
-- menu lateral
------------------------------------------------------------------

-- o mouse saiu do que está descrito; espera um instante, porque ele pode só ir ao vizinho
function Path:Forget(what)
    if self.told == what then
        self.t_forget = .15
    end
end

-- at = { p = passo } ou { f = fase }, com o x no mapa; nil fecha
function Path:Describe(at)
    local s, was = self.side, self.told ~= nil and self.right
    s:KillAllChildren()
    self.told, self.t_forget = at ~= nil and (at.p or at.f) or nil, nil
    if at == nil then
        return
    end
    local f = at.f or at.p.fase
    local a = U.theme_of(f).accent
    self.right = at.x < W / 2
    if was ~= self.right then
        self.slide = 1 -- entrou agora, ou trocou de lado
    end
    U.rect(s, SIDE / 2, -H / 2, SIDE + 12, H + 12, { .05, .04, .032, 1 }) -- solta o menu das raias
    U.rect(s, SIDE / 2, -H / 2, SIDE, H, { .1, .078, .056, 1 })
    U.rect(s, SIDE / 2, -1, SIDE, 2, a)
    if at.p ~= nil then
        self:AboutStep(s, at.p, a)
    else
        self:AboutPhase(s, f, a)
    end
    self:Slide(0)
end

-- desliza da borda da tela até o lugar
function Path:Slide(dt)
    self.slide = math.max(0, (self.slide or 0) - dt * 8)
    local out = (SIDE + 40) * self.slide * self.slide
    self.side:SetPosition(self.right and X + W - SIDE + out or X - out, TOP)
end

local SX, SW = 18, SIDE - 36 -- o texto dentro do menu

-- um texto por linha, de cima para baixo; devolve onde a próxima começa
local function say(s, str, y, size, c, lines)
    return y - label(s, str, SX, y, SW, size, c, lines or 4).h
end

-- título de uma parte, com um fio até a borda
local function section(s, str, y, c)
    local t = label(s, str, SX, y, SW, 17, c, 1, HEADERFONT)
    local x = SX + t.w + 14
    U.rect(s, (x + SX + SW) / 2, y - t.h / 2 - 1, SX + SW - x, 2, U.shade(c, .45))
    return y - t.h - 8
end

-- figura à esquerda; ao lado, o nome, a melhor hora e a situação
local function heading(s, name, when, state, a, c)
    local x, w = 130, SIDE - 144
    local y = -18
    y = y - label(s, name, x, y, w, 25, a, 3, HEADERFONT).h - 5
    if when ~= "" then
        y = y - label(s, when, x, y, w, 17, DIM, 2).h - 3
    end
    y = y - label(s, state, x, y, w, 17, c, 2).h
    return math.min(y, -114) - 20
end

function Path:AboutPhase(s, f, a)
    local lane = f.trilha
    U.own(s, lane ~= nil and (self.open and U.pic_of(f.rota) or "cadeado") or "caminho", 66, -66, 90)
    local done, total = self.jornada:progress(f)
    local y = heading(s, (f.n ~= nil and f.n .. ". " or "") .. tr(f.nome), U.when(f), tr("{1} de {2} passos", done, total), a, done == total and GREEN or TEXT)
    y = say(s, tr(f.porque), y, 20, TEXT, 7) - 16
    if f.opt then
        y = say(s, tr("Opcional: nada nesta fase é obrigatório."), y, 17, DIM) - 14
    end
    if lane ~= nil then
        say(s, not self.open and tr("Trancada até completar os Primeiros dias.")
            or f == self.jornada:shown(lane) and tr("Esta fase já está na janela.")
            or tr("Clique para mostrar esta fase na janela."), y, 17, self.open and FOCUS or DIM)
    end
end

function Path:AboutStep(s, p, a)
    local done = self.jornada:is_done(p)
    local atlas, tex, framed = U.step_icon(p)
    if not framed then
        U.icon(s, "images/hud.xml", "inv_slot.tex", 66, -66, 96)
    end
    U.icon(s, atlas, tex, 66, -66, framed and 96 or 76)
    if done then
        U.own(s, "feito", 32, -98, 48)
    end
    local y = heading(s, U.step_name(p), U.when(p.dia ~= nil and p or p.fase),
        done and (self.jornada.state.done[p.id] == "auto" and tr("Feito. O jogo confirmou.") or tr("Feito. Marcado por você."))
            or p.opt and tr("Opcional: não trava a fase.") or tr("Ainda falta."), a, done and GREEN or TEXT)
    if p.dica ~= nil then
        y = say(s, tr(p.dica), y, 20, TEXT, 8) - 16
    end
    if p.skill then
        y = say(s, tr("Pede uma habilidade da sua árvore."), y, 17, a) - 12
    end
    if p.kill ~= nil then
        y = self:Loot(s, Drops.of(p.kill), y, U.theme_of(p.fase))
    end
    if done then
        return
    end
    local e = p.have ~= nil and U.have(p.have, p.n) or nil
    local list = p.craft ~= nil and U.needs(self.owner, AllRecipes[p.craft]) or nil
    if e ~= nil then
        e.atlas, e.tex, e.name = GetInventoryItemAtlas(p.have .. ".tex"), p.have .. ".tex", U.item_name(p.have)
        list = { e }
    end
    if list ~= nil and #list > 0 then
        y = section(s, e ~= nil and tr("Na mão e na mochila") or tr("Materiais, na mão e na mochila"), y, a)
        y = y - U.grid(s, list, SX - 12, y, SW + 16) - 16
    end
    local how = label(s, not self.open and p.fase.trilha ~= nil and tr("Trancada até completar os Primeiros dias.")
        or p.craft ~= nil and tr("Marca sozinho quando você fabrica ou já tem um.")
        or p.have ~= nil and tr("Marca sozinho quando você junta tudo.")
        or p.kill ~= nil and tr("Marca sozinho se morrer perto de você. Se outro jogador vencer longe, clique no quadrado.")
        or (p.near ~= nil or p.proof ~= nil or p.cave) and tr("Marca sozinho quando o jogo mostra. Se não marcar, clique no quadrado.")
        or tr("O jogo não avisa este: clique no quadrado quando terminar."), SX, 0, SW, 17, DIM, 5)
    if p.kill == nil then
        y = self:Prey(s, p, list, y, a, how.h + 16)
    end
    how:SetPosition(SX + (how.w + 6) / 2, y - (how.h + 2) / 2)
end

-- O que um boss larga: os itens que valem a luta em faixas, com o para quê; o resto em grade.
function Path:Loot(s, loot, y, theme)
    local a = theme.accent
    y = section(s, loot.title, y, a)
    for _, e in ipairs(loot.best) do
        local back = U.rect(s, 0, 0, 1, 1, theme.dark)
        local edge = U.rect(s, 0, 0, 1, 1, a)
        local n = label(s, e.n, 0, 0, 80, 19, e.lo == 0 and a or TEXT, 1, HEADERFONT)
        local name = label(s, e.name, SX + 64, y - 6, SW - 64 - n.w - 22, 18, FOCUS, 2)
        local h = 6 + name.h
        if e.why ~= nil then
            h = h + 1 + label(s, e.why, SX + 64, y - h - 1, SW - 74, 15, TEXT, 3).h
        end
        h = math.max(54, h + 7)
        n:SetPosition(SX + SW - 10 - n.w / 2, y - 6 - name.h / 2)
        back:SetSize(SW, h)
        back:SetPosition(SX + SW / 2, y - h / 2)
        edge:SetSize(3, h)
        edge:SetPosition(SX + 1.5, y - h / 2)
        U.icon(s, "images/hud.xml", "inv_slot.tex", SX + 33, y - h / 2, 48)
        U.item(s, e, SX + 33, y - h / 2, 38)
        y = y - h - 5
    end
    if #loot.rest > 0 then
        y = y - 3
        y = y - U.loot(s, loot.rest, SX, y, SW, 2, a)
    end
    if loot.inside ~= nil and #loot.inside.list > 0 then
        y = section(s, loot.inside.name, y - 8, a)
        y = y - U.loot(s, loot.inside.list, SX, y, SW, 2, a)
    end
    if loot.note ~= nil then
        y = say(s, loot.note, y - 6, 15, DIM)
    end
    return y - 14
end

-- Quem matar para conseguir os materiais do passo, um cartão para cada. room: o espaço que o
-- texto do fim ocupa; o cartão que não couber fica de fora.
function Path:Prey(s, p, list, y, a, room)
    local items = {}
    for _, e in ipairs(list or {}) do
        items[#items + 1] = e.type
        for _, r in ipairs(e.raw or {}) do
            items[#items + 1] = r.type
        end
    end
    local cards = Drops.who(items, p.alvo)
    if #cards == 0 then
        return y
    end
    local top, box = y, s:AddChild(Widget("quem"))
    y = section(box, tr("Quem larga"), y, a)
    for i, c in ipairs(cards) do
        local w = box:AddChild(Widget("cartao"))
        local h = self:Beast(w, c, a)
        if y - h < -H + room then
            local last = i > 1 and w or box
            last:Kill()
            return i > 1 and y - 11 or top
        end
        w:SetPosition(SX, y)
        y = y - h - 5
    end
    return y - 11
end

-- o cartão: figuras, nome, vida e drops; devolve a altura
function Path:Beast(w, c, a)
    local back, edge = U.rect(w, 0, 0, 1, 1, { .15, .115, .08, 1 }), U.rect(w, 0, 0, 1, 1, a)
    local size = #c.who > 2 and 40 or 52
    local x = 12
    for _, who in ipairs(c.who) do
        local atlas, tex = U.creature_icon(who)
        U.icon(w, atlas, tex, x + size / 2, -8 - size / 2, size)
        x = x + size + 4
    end
    x = x + 6
    local life = label(w, c.health ~= nil and tr("Vida {1}", c.health) or "", 0, 0, 130, 15, DIM)
    life:SetPosition(SW - 10 - life.w / 2, -8 - life.h / 2)
    local name = label(w, c.name, x, -7, SW - x - life.w - 20, 17, FOCUS, 3)
    local h = 7 + name.h + 5
    if #c.who < 3 then
        h = h + U.loot(w, c.list, x, -h, SW - x - 4, #c.who == 1 and 2 or 1, a)
    else
        h = math.max(h, 8 + size + 5)
        h = h + U.loot(w, c.list, 10, -h, SW - 16, 2, a)
    end
    if c.note ~= nil then
        h = h + 3 + label(w, c.note, 14, -h - 3, SW - 28, 15, DIM, 3).h
    end
    h = math.max(size + 16, h + 6)
    back:SetSize(SW, h)
    back:SetPosition(SW / 2, -h / 2)
    edge:SetSize(3, h)
    edge:SetPosition(1.5, -h / 2)
    return h
end

------------------------------------------------------------------
-- rolar
------------------------------------------------------------------

function Path:Move()
    self.y = math.clamp(self.y, 0, self.length - H)
    self.map:SetPosition(0, self.y)
    for _, s in ipairs(self.sticky) do
        local y = math.min(s.under, s.y + self.y)
        if s.stop ~= nil then
            y = math.max(y, s.stop + self.y + s.h) -- empurrado pelos que vêm depois
        end
        s.w:SetPosition(s.w:GetPosition().x, y)
    end
    -- fora da área não desenha nem recebe clique
    for _, b in ipairs(self.blocks) do
        if b.bottom + self.y < 0 and b.top + self.y > -H then b.w:Show() else b.w:Hide() end
    end
    local size = math.max(40, H * H / self.length)
    local at = self.length > H and self.y / (self.length - H) or 0
    self.thumb:ForceImageSize(9, size)
    self.thumb:SetPosition(X + W + 12, TOP - size / 2 - (H - size) * at)
    self.track = H - size
end

function Path:GoTo(p, now)
    local n = p ~= nil and self:Find(p) or nil
    if n ~= nil then
        self.to = math.clamp(-n.y - H * .42, 0, self.length - H)
        if now then
            self.y, self.to = self.to, nil
            self:Move()
        end
    end
end

function Path:Close()
    TheFrontEnd:PopScreen(self)
    self.board:Show()
    self.board:Refresh()
end

function Path:OnControl(control, down)
    if Path._base.OnControl(self, control, down) then
        return true
    end
    if control == CONTROL_SCROLLFWD or control == CONTROL_SCROLLBACK then
        if down then
            self.to = math.clamp((self.to or self.y) + (control == CONTROL_SCROLLFWD and 110 or -110), 0, self.length - H)
        end
        return true
    end
    if not down and (control == CONTROL_CANCEL or control == CONTROL_MENU_BACK) then
        TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/click_move")
        self:Close()
        return true
    end
    return false
end

function Path:OnUpdate(dt)
    if self.rebuild then
        local p = self.rebuild
        self.rebuild = nil
        self:Build()
        if p ~= true then
            self:Describe(self:Find(p))
        end
    end
    if self.ask_again ~= nil then
        self:Links(self.ask_again)
        self.ask_again = nil
    elseif self.t_again ~= nil then
        self.t_again = self.t_again - dt
        if self.t_again <= 0 then
            self:Links(false)
        end
    end
    if self.grab ~= nil then
        if TheInput:IsControlPressed(CONTROL_PRIMARY) then
            local _, sh = TheSim:GetScreenSize()
            local moved = (self.grab.m - TheInput:GetScreenPosition().y) / (sh / 720)
            self.y, self.to = self.grab.y + moved / math.max(1, self.track) * (self.length - H), nil
            self:Move()
        else
            self.grab = nil
        end
    elseif self.to ~= nil then
        local d = self.to - self.y
        if math.abs(d) < 1 then
            self.y, self.to = self.to, nil
        else
            self.y = self.y + d * math.min(1, dt * 12)
        end
        self:Move()
    end
    if self.t_forget ~= nil then
        self.t_forget = self.t_forget - dt
        if self.t_forget <= 0 then
            self:Describe(nil)
        end
    end
    if (self.slide or 0) > 0 then
        self:Slide(dt)
    end
    self.t = self.t + dt
    for _, p in ipairs(self.pulses) do
        p[1]:SetTint(p[2][1], p[2][2], p[2][3], .5 + .4 * math.sin(self.t * 4))
    end
end

return Path
