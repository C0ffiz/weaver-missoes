-- Uma janela de missões. Há quatro iguais (quadro.lua): os três caminhos da campanha e os
-- objetivos do jogador. Cada uma mostra uma fase por vez, como lista de conferir.
--
-- Passar o mouse não faz nada: a janela só responde depois de um clique nela, que não
-- serve para mais nada, e volta a ficar parada quando o jogador clica fora. Parada, um
-- escudo cobre tudo e os botões de ajuste somem.
--
-- Medidas na unidade do HUD (a tela tem 1280 x 720). O zero é o canto de cima à esquerda
-- da janela. O conteúdo tem escala própria (o zoom); o cabeçalho e a faixa de baixo, não.

local Widget = require("widgets/widget")
local Image = require("widgets/image")
local ImageButton = require("widgets/imagebutton")
local Text = require("widgets/text")
local TextEdit = require("widgets/textedit")
local U = require("weaver_missoes/comum")
local tr = require("weaver_missoes/idioma").tr

local GOLD, FOCUS, TEXT, DIM, RED = U.GOLD, U.FOCUS, U.TEXT, U.DIM, U.RED
local colour, label, hit, icon = U.colour, U.label, U.hit, U.icon

local MIN_W, MIN_H, MAX_W = 220, 150, 760
local HEAD, PAD, FOOT, STRIP = 52, 9, 20, 32
local TABS = 27                 -- as rotas, na janela que tem mais de uma
local ICON = 58                 -- minimizada
local GRID_X = 4                -- onde começam os materiais, em todas as linhas
local KEEP = 4                  -- segundos que o que foi cumprido espera antes de sair do lugar

local Panel = Class(Widget, function(self, board, id)
    Widget._ctor(self, "missoes_" .. id)
    self.board, self.id = board, id
    self.owner, self.data, self.jornada = board.owner, board.data, board.jornada
    self.theme = U.THEME[id]    -- muda com a rota à mostra

    self.first = 1              -- primeira linha à vista
    self.active = false         -- o jogador clicou nela
    self.glow = 0               -- 0 = parada, 1 = ativa
    self.fresh = {}             -- o que acabou de chegar ou de ser cumprido: item -> segundos que faltam
    self.rows, self.tabs = {}, {}
    self.w, self.h = 0, 0

    -- dois pontos para converter pixels em unidades, seja qual for a escala do HUD
    self.p0, self.p1 = self:AddChild(Widget("p0")), self:AddChild(Widget("p1"))
    self.p1:SetPosition(100, 0)

    self.back = U.rect(self, 0, 0, 1, 1, { 0, 0, 0, 0 })
    self.top_back = U.rect(self, 0, 0, 1, 1, { 0, 0, 0, 0 })
    self.bar_back, self.bar = U.rect(self, 0, 0, 1, 1, { 0, 0, 0, .5 }), U.rect(self, 0, 0, 1, 1, self.theme.accent)
    self.body = self:AddChild(Widget("corpo"))
    self.head = self:AddChild(Widget("topo"))
    -- a alça de redimensionar não é refeita junto com o resto: o jogador está segurando ela
    self.grip = hit(self, 0, 0, 26, 26)
    self.grip_pic = self.grip:AddChild(Image("images/canto.xml", "canto.tex"))
    self.grip_pic:SetClickable(false)
    self.grip_pic:ScaleToSize(16, 16)
    self.grip:SetOnDown(function() self:Hold("size") end)
    self:Tip(self.grip, tr("Arraste para mudar o tamanho da janela."))
    self.shield = hit(self, 0, 0, 10, 10, function() board:Activate(self) end)
end)

------------------------------------------------------------------
-- o que ela mostra
------------------------------------------------------------------

function Panel:Lane()
    return self.jornada.trilhas[self.id]
end

-- os três caminhos só abrem depois dos primeiros dias
function Panel:Locked()
    return self:Lane() ~= nil and self.id ~= "sobrevivencia" and not self.jornada:unlocked()
end

-- enquanto o tronco não termina, ele aparece no lugar da sobrevivência
function Panel:Trunk()
    return self.id == "sobrevivencia" and not self.jornada:unlocked()
end

function Panel:Phase()
    local lane = self:Lane()
    return self:Trunk() and self.jornada.tronco or lane ~= nil and self.jornada:shown(lane) or nil
end

-- só a dos bosses tem mais de uma rota; nil nas outras
function Panel:Route()
    local lane = self:Lane()
    return lane ~= nil and #lane.rotas > 1 and self.jornada:rota(lane) or nil
end

function Panel:Title()
    if self:Trunk() then
        return tr("Missões {1}", U.char_name(self.jornada.char))
    end
    local lane = self:Lane()
    return lane ~= nil and tr(lane.nome) or tr("Seus objetivos")
end

-- cumpridos e total do que o ícone resume
function Panel:Count()
    local fase = self:Phase()
    if fase ~= nil then
        return self.jornada:progress(fase)
    end
    return self.data:progress()
end

------------------------------------------------------------------
-- lugar e tamanho
------------------------------------------------------------------

function Panel:UI()
    return self.board:Window(self.id)
end

function Panel:IsOpen()
    return self:UI().open ~= false and not self:Locked()
end

-- pixels por unidade, e onde está o zero
function Panel:Pixels()
    local a, b = self.p0:GetWorldPosition(), self.p1:GetWorldPosition()
    return math.max(.01, (b.x - a.x) / 100), a.x, a.y
end

-- meia largura e altura da tela, em unidades
function Panel:Limits()
    local px = self:Pixels()
    local sw, sh = TheSim:GetScreenSize()
    return sw / 2 / px, sh / px
end

function Panel:Place()
    local ui, home = self:UI(), self.board:Home(self.id)
    local half, tall = self:Limits()
    self.w = self:IsOpen() and math.clamp(ui.w or math.min(home.w, (half * 2 - 260) / 3), MIN_W, math.min(MAX_W, half * 2)) or ICON + 12
    local need = self:IsOpen() and math.min(ui.h or 240, tall) + 6 or ICON
    self.x = ui.x ~= nil and math.clamp(ui.x, -half, half - self.w) or nil -- sem lugar escolhido, entra na fila (quadro.lua)
    -- perto do fim da tela ela sobe o bastante para mostrar algumas linhas
    self.y = math.clamp(ui.y or 0, -(tall - need), 0)
    self.room = tall + self.y - 6 -- até o fim da tela
    self.board:Arrange()
end

-- começou a segurar o título ("move") ou a alça ("size")
function Panel:Hold(what)
    local m, p = TheInput:GetScreenPosition(), self:GetPosition()
    self.dragging = { what = what, mx = m.x, my = m.y, x = p.x, y = p.y, w = self.w, h = self.h }
end

function Panel:Drag()
    local d = self.dragging
    local m = TheInput:GetScreenPosition()
    local dx, dy = m.x - d.mx, m.y - d.my
    if not d.moved and dx * dx + dy * dy < 49 then
        return
    end
    d.moved = true
    self.board:Say()
    local ui, px = self:UI(), self:Pixels()
    local half, tall = self:Limits()
    if d.what == "move" then
        ui.x = math.clamp(d.x + dx / px, -half, half - self.w)
        ui.y = math.clamp(d.y + dy / px, -(tall - ICON), 0)
        self:SetPosition(ui.x, ui.y)
    else
        local p = self:GetPosition()
        ui.x, ui.y = p.x, p.y
        local w = math.floor(math.clamp(d.w + dx / px, MIN_W, math.min(MAX_W, half - p.x)))
        local h = math.floor(math.clamp(d.h - dy / px, MIN_H, math.max(MIN_H, tall + p.y - 6)))
        if w ~= ui.w or h ~= ui.h then
            ui.w, ui.h = w, h
            self:Refresh()
            -- o fundo acompanha o mouse; o conteúdo, mais pesado, vem logo depois (Update)
            self.back:SetSize(w, h)
            self.back:SetPosition(w / 2, -h / 2)
            self.grip:SetPosition(w - 11, -h + 11)
        end
    end
end

function Panel:Drop()
    local moved = self.dragging ~= nil and self.dragging.moved
    self.dragging = nil
    if moved then
        self.t_click = .2 -- soltar depois de arrastar não é um clique
        self.data:save()
        self:Refresh()
    end
end

-- o que se arrasta: o título e o ícone. Só no ícone o clique faz algo.
function Panel:Grab(b, fn)
    b:SetOnDown(function() self:Hold("move") end)
    b:SetOnClick(function()
        self:Drop()
        if fn ~= nil and self.t_click == nil then
            fn()
        end
    end)
end

-- o escudo cobre a janela aberta e parada
function Panel:Guard()
    if self:IsOpen() and not self.active then
        self.shield:ForceImageSize(self.w, self.h)
        self.shield:SetPosition(self.w / 2, -self.h / 2)
        self.shield:Show()
        self.shield:MoveToFront()
    else
        self.shield:Hide()
    end
end

function Panel:Tip(b, str, on, off)
    b:SetOnGainFocus(function()
        if self.dragging == nil then
            self.board:Say(type(str) == "function" and str() or str, self)
        end
        if on ~= nil then on() end
    end)
    b:SetOnLoseFocus(function()
        self.board:Say()
        if off ~= nil then off() end
    end)
end

------------------------------------------------------------------
-- montagem
------------------------------------------------------------------

-- Refaz a janela no próximo quadro: quase sempre quem pede é um botão que vai ser
-- refeito junto, e o jogo ainda mexe nele depois do clique.
function Panel:Refresh()
    self.rebuild = true
end

function Panel:Build()
    if self.entry ~= nil and self.entry.editing then
        self.entry.OnStopForceEdit = nil
        self.entry:SetEditing(false)
    end
    self:Place()
    self.body:KillAllChildren()
    self.head:KillAllChildren()
    self.rows, self.controls = {}, {}
    local route = self:Route()
    self.theme = U.THEME[route ~= nil and route.id or self.id]
    self.tabs = {}
    self.entry, self.number, self.bola, self.foot, self.strip = nil, nil, nil, nil, nil
    self.board:Say()
    if self.id == "meus" then
        self.board.list:Clear()
    end
    if self:IsOpen() then
        self:BuildOpen()
    else
        self:BuildIcon()
    end
    self:Guard()
    self:Paint()
end

-- minimizada: só o desenho do caminho, com um contador no canto. Trancada, um cadeado.
function Panel:BuildIcon()
    self.h = ICON + 6
    for _, w in ipairs({ self.back, self.top_back, self.bar, self.bar_back, self.grip }) do
        w:Hide()
    end
    local locked = self:Locked()
    local at = ICON / 2 + 2
    local pic = U.own(self.head, self.id, at, -at, ICON)
    local k = locked and .45 or 1
    pic:SetTint(k, k, k, locked and .8 or 1)
    if locked then
        U.own(self.head, "cadeado", at + 17, -at - 15, 30)
    else
        local bola = U.own(self.head, "bola", at + 23, -at - 17, 27)
        local a = self.theme.accent
        bola:SetTint(a[1], a[2], a[3], 1)
        self.bola = bola
        self.number = self.head:AddChild(Text(HEADERFONT, 19, ""))
        self.number:SetClickable(false)
        self.number:SetColour(.1, .07, .04, 1)
        self.number:SetPosition(at + 23.5, -at - 17.5)
    end
    local b = hit(self.head, 0, 0, self.w, self.h)
    self:Tip(b, locked and tr("{1}: complete os Primeiros dias para liberar.", self:Title()) or self:Title(),
        function() pic:ScaleToSize(ICON * 1.1, ICON * 1.1) end, function() pic:ScaleToSize(ICON, ICON) end)
    self:Grab(b, function()
        if locked then
            self:Path()
        else
            self:UI().open = nil
            self.data:save()
            self.board:Activate(self)
            self:Refresh()
        end
    end)
    self:Numbers()
end

function Panel:HeadButton(name, x, size, hint, fn, idle)
    local pic = U.own(self.head, name, x, -16, size)
    local b = hit(self.head, x - 11, -4, 22, 24, fn)
    self:Tip(b, hint, function() pic:ScaleToSize(size * 1.2, size * 1.2) end, function() pic:ScaleToSize(size, size) end)
    self.controls[#self.controls + 1] = { pic, idle or 0 }
end

function Panel:BuildOpen()
    local w, fase, a = self.w, self:Phase(), self.theme.accent
    local own = fase == nil
    for _, x in ipairs({ self.back, self.top_back, self.grip }) do
        x:Show()
    end
    self.top_back:SetSize(w, HEAD)
    self.top_back:SetPosition(w / 2, -HEAD / 2)

    U.own(self.head, self.id, 19, -17, 27)
    -- nome comprido encolhe um pouco; não bastou, fica só o do personagem
    local title, short = self:Title(), self:Trunk() and U.char_name(self.jornada.char) or self:Title()
    for i, x in ipairs({ { title, 21 }, { title, 18 }, { title, 16 }, { short, 18 }, { short, 16 } }) do
        local t = label(self.head, x[1], 38, -17 + x[2] / 2, w - 38 - 104, x[2], a, 1, HEADERFONT)
        if i == 5 or not t:GetString():find("...", 1, true) then
            break
        end
        t:Kill()
    end
    self:Grab(hit(self.head, 0, 0, w, HEAD - 2))

    -- ajustes, que valem para todas as janelas e só aparecem na que está ativa
    self:HeadButton("seta_c", w - 15, 19, tr("Minimizar"), function() self:Minimize() end, .7)
    self:HeadButton("opaco", w - 42, 18, function() return self.board:FadeText() end, function() self.board:NextFade() end)
    self:HeadButton("mais", w - 65, 17, tr("Aumentar o conteúdo"), function() self.board:Zoom(1) end)
    self:HeadButton("menos", w - 87, 17, tr("Diminuir o conteúdo"), function() self.board:Zoom(-1) end)

    local _, total = self:Count()
    if own then
        self.number = label(self.head, total .. "/" .. total, 12, -29, 60, 16, TEXT)
    else
        -- "‹ 3/8 Frio · Inverno, dias 15 a 35 ›": as setas passeiam pelas fases do caminho
        local lane, left, right = self:Lane(), 12, w - 8
        if not self:Trunk() then
            local before, after = self.jornada:beside(lane, -1), self.jornada:beside(lane, 1)
            left, right = 27, w - 25
            for _, s in ipairs({ { "seta_e", 13, before }, { "seta_d", w - 13, after } }) do
                local pic = U.own(self.head, s[1], s[2], -37, 15)
                if s[3] == nil then
                    pic:SetTint(1, 1, 1, .18)
                else
                    local b = hit(self.head, s[2] - 12, -26, 24, 24, function()
                        self.jornada:show(s[3])
                        self.first = 1
                        self:Refresh()
                    end)
                    self:Tip(b, tr(s[3].nome), function() pic:ScaleToSize(19, 19) end, function() pic:ScaleToSize(15, 15) end)
                end
            end
        end
        self.number = label(self.head, total .. "/" .. total, left, -29, 60, 16, TEXT)
        local x = left + self.number.w + 7
        local name = label(self.head, tr(fase.nome), x, -29, right - x, 16, a)
        x = x + name.w + 9
        -- não cabe inteiro: só a estação; nem ela: nada
        for _, rest in ipairs({ U.when(fase), U.when(fase, true) }) do
            rest = label(self.head, rest, x, -30, 400, 14, DIM)
            if x + rest.w <= right then
                break
            end
            rest:Kill()
        end
    end

    local top = HEAD + 3
    if self:Route() ~= nil then
        self:Tabs()
        top = top + TABS
    end
    if self.writing ~= nil then
        self:BuildEntry(top)
        top = top + 36
    end
    self.top = top
    self.scaled = self.body:AddChild(Widget("conteudo"))
    self.scaled:SetScale(self.board:ZoomLevel())
    self.scaled:SetPosition(PAD, -top)
    self.col = (w - PAD * 2) / self.board:ZoomLevel()
    if own then
        self:OwnRows()
    else
        self:PhaseRows(fase)
    end
    self:Layout()
    self:Numbers()
end

-- "Estações | Sombras | Lunar": cada rota guarda a fase em que está
function Panel:Tabs()
    local routes, now = self:Lane().rotas, self:Route()
    local w, y = self.w / #routes, -HEAD - TABS / 2 - 1
    for i, r in ipairs(routes) do
        local theme, x = U.THEME[r.id], (i - 1) * w
        local a = r == now and theme.accent or U.shade(theme.accent, .72)
        local back = U.rect(self.head, x + w / 2, y, w - 2, TABS - 2, r == now and theme.card or theme.dark)
        if r == now then
            U.rect(self.head, x + w / 2, y - TABS / 2 + 2, w - 2, 2, theme.accent)
        end
        local done, total = self.jornada:total(r)
        local n = label(self.head, done .. "/" .. total, 0, 0, 50, 13, r == now and TEXT or DIM)
        local t = label(self.head, tr(r.nome), 0, 0, w - n.w - 20, 16, a)
        local all = t.w + 6 + n.w
        t:SetPosition(x + (w - all) / 2 + (t.w + 6) / 2, y)
        n:SetPosition(x + (w + all) / 2 - n.w / 2 + 3, y - 1)
        local b = hit(self.head, x, y + TABS / 2, w, TABS, function()
            self.jornada:choose(r)
            self.first = 1
            self:Refresh()
        end)
        b.rota = r.id
        b:SetOnGainFocus(function() colour(t, FOCUS) end)
        b:SetOnLoseFocus(function() colour(t, a) end)
        self.tabs[i] = back
    end
end

function Panel:Minimize()
    self:UI().open = false
    self.first, self.writing = 1, nil
    self.data:save()
    self.board:Activate(nil)
    self:Refresh()
end

-- uma linha nova; h é a altura dela, em unidades do conteúdo
function Panel:Row(kind)
    local row = self.scaled:AddChild(Widget(kind))
    row.h = 24
    self.rows[#self.rows + 1] = row
    return row
end

-- fecha a linha: folga embaixo e o traço que a separa da próxima
local function rule(row, w)
    U.rect(row, w / 2, -row.h, w, 2, { 1, .95, .8, .17 })
    return row
end

function Panel:StripHeight()
    return self:Lane() ~= nil and STRIP or 6
end

-- Mostra as linhas inteiras que cabem a partir da primeira à vista. Quem define a altura
-- é o jogador; enquanto ele não escolhe, a janela cresce com o conteúdo.
function Panel:Layout()
    local ui, zoom, strip = self:UI(), self.board:ZoomLevel(), self:StripHeight()
    local total = 0
    for _, r in ipairs(self.rows) do
        total = total + r.h
    end
    local want = self.top + total * zoom + strip
    local most = math.max(MIN_H, math.min(ui.h or self.board:Home(self.id).h, self.room))
    self.h = ui.h ~= nil and most or math.min(want, most)
    local space = (self.h - self.top - strip) / zoom
    self.more = total > space + 1
    if self.more then
        space = space - FOOT / zoom
    end

    -- a última posição que ainda enche a janela
    local last, used = #self.rows, 0
    for i = #self.rows, 1, -1 do
        used = used + self.rows[i].h
        if used > space + 1 then
            break
        end
        last = i
    end
    self.last_first = self.more and last or 1
    self.first = math.clamp(self.first, 1, self.last_first)

    local y, shown = 0, 0
    for i, r in ipairs(self.rows) do
        if i >= self.first and (shown == 0 or y + r.h <= space + 1) and (shown == 0 or self.rows[i - 1].shown) then
            r:SetPosition(0, -y)
            r:Show()
            y, shown = y + r.h, shown + 1
        else
            r:Hide()
        end
    end

    local tight = self.top + y * zoom + (self.more and FOOT or 0) + strip
    if ui.h == nil and self.more or tight > self.h then
        self.h = tight -- não sobra vazio, e uma linha alta nunca vaza pela borda
    end
    self.back:SetSize(self.w, self.h)
    self.back:SetPosition(self.w / 2, -self.h / 2)
    self.grip:SetPosition(self.w - 11, -self.h + 11)
    self.page_shown = shown
    if self.foot ~= nil then
        self.foot:Kill()
        self.foot = nil
    end
    if self:Lane() ~= nil then
        self:Strip()
    end
    if self.more then
        self:Foot(#self.rows - self.first - shown + 1)
    end
end

-- um texto para cada: "abrir missões de X" não se monta por pedaços em todos os idiomas
local OPEN = { sobrevivencia = "Abrir missões de sobrevivência", base = "Abrir missões da base", bosses = "Abrir missões dos bosses" }

-- a faixa de baixo abre a tela cheia; tem fundo próprio para não se confundir com os ajustes
function Panel:Strip()
    if self.strip ~= nil then
        self.strip:Kill()
    end
    local s, a, card = self.body:AddChild(Widget("faixa")), self.theme.accent, self.theme.card
    self.strip = s
    local w, y = self.w - PAD - 26, -self.h + STRIP / 2
    local back = U.rect(s, PAD / 2 + w / 2, y, w, STRIP - 8, card)
    U.own(s, "caminho", PAD + 9, y, 20)
    local done, total = self.jornada:total(not self:Trunk() and self:Lane() or nil)
    local n = label(s, done .. "/" .. total, 0, 0, 60, 15, TEXT)
    n:SetPosition(PAD / 2 + w - n.w / 2 - 5, y)
    local t = label(s, self:Trunk() and tr("Abrir todas as missões") or tr(OPEN[self.id]), 0, 0, w - n.w - 42, 16, a)
    t:SetPosition(PAD + 24 + (t.w + 6) / 2, y)
    local b = hit(s, PAD / 2, y + STRIP / 2, w, STRIP, function() self:Path() end)
    self:Tip(b, tr("Abre a tela com os três caminhos, até o fim do jogo."), function()
        back:SetTint(math.min(1, card[1] * 1.5), math.min(1, card[2] * 1.5), math.min(1, card[3] * 1.5), 1)
        colour(t, FOCUS)
    end, function()
        back:SetTint(card[1], card[2], card[3], 1)
        colour(t, a)
    end)
    s.hit = b
end

-- rodapé quando não cabe tudo: quanto falta ver, e a barra ao lado
function Panel:Foot(left)
    local f, strip = self.body:AddChild(Widget("rodape")), self:StripHeight()
    self.foot = f
    local t = label(f, left > 0 and tr("mais {1}", left) or tr("do começo"), PAD, -self.h + strip + FOOT - 2, self.w - 60, 15, DIM)
    local b = hit(f, 0, -self.h + strip + FOOT, t.w + PAD * 2, FOOT, function()
        self:Scroll(left > 0 and math.max(1, self.page_shown - 1) or -#self.rows)
    end)
    b:SetOnGainFocus(function() colour(t, FOCUS) end)
    b:SetOnLoseFocus(function() colour(t, DIM) end)
    local space = self.h - self.top - strip - FOOT
    local size = math.max(14, space * self.page_shown / math.max(1, #self.rows))
    local at = (self.first - 1) / math.max(1, self.last_first - 1)
    local a = self.theme.accent
    U.rect(f, self.w - 4, -self.top - space / 2, 3, space, { 0, 0, 0, .45 })
    U.rect(f, self.w - 4, -self.top - size / 2 - (space - size) * at, 3, size, { a[1], a[2], a[3], .85 })
end

function Panel:Scroll(by)
    if not self.more then
        return
    end
    local to = math.clamp(self.first + by, 1, self.last_first)
    if to ~= self.first then
        self.first = to
        self.board:Say()
        self:Layout()
        self:Numbers()
        self.board:Arrange()
        self:Paint()
    end
end

------------------------------------------------------------------
-- linhas
------------------------------------------------------------------

-- Linha comum a passos e objetivos: caixinha, figura e nome; embaixo, os materiais.
-- o = { done, box, atlas, tex, name, note, sub, need, count, recipe, click, tip, menu, erase, new }
function Panel:Line(o)
    local row = self:Row("linha")
    local w, a = self.col, self.theme.accent
    local alpha = o.done and .45 or 1
    local glow = U.rect(row, w / 2, 0, w, 1, { a[1], a[2], a[3], 0 })
    local y = -17 -- o meio da linha do título
    local left = 28
    if o.atlas ~= nil then
        icon(row, o.atlas, o.tex, left + 13, y, 27):SetTint(1, 1, 1, alpha)
        left = left + 33
    end
    local right = o.erase ~= nil and 22 or 0
    if o.note ~= nil and not o.done then
        local note = label(row, o.note, 0, 0, 90, 14, DIM)
        note:SetPosition(w - right - (note.w + 6) / 2, y)
        right = right + note.w + 8
    end
    local base = o.done and DIM or o.new and GOLD or TEXT
    local t = label(row, o.name, left, y + 11, w - left - right - 2, 21, base, 2)
    row.h = math.max(35, t.h + 15)

    if not o.done then
        if o.sub ~= nil then
            row.h = row.h - 4 + label(row, o.sub, left, -row.h + 4, w - left, 15, DIM, 2).h + 4
        end
        if o.recipe ~= nil then
            local list = U.needs(self.owner, o.recipe)
            local h, show = U.grid(row, list, GRID_X, -row.h + 2, w - GRID_X)
            row.h = row.h + h + 7
            local shape = U.shape(list)
            row.live = function()
                local now = U.needs(self.owner, o.recipe)
                if U.shape(now) ~= shape then
                    return self:Refresh()
                end
                show(now)
            end
        elseif o.count ~= nil then
            local h, show = U.tally(row, GRID_X, -row.h - 9)
            row.h = row.h + h + 3
            row.live = function() show(o.count()) end
        end
    end

    glow:SetSize(w, row.h - 2)
    glow:SetPosition(w / 2, -row.h / 2)
    if o.erase ~= nil then
        local x = label(row, "×", w - 14, y + 12, 16, 22, DIM)
        row.erase = hit(row, w - 22, y + 13, 22, 26, o.erase)
        self:Tip(row.erase, tr("Apagar"), function() colour(x, RED) end, function() colour(x, DIM) end)
    end
    local b = hit(row, 25, 0, w - 25 - (o.erase ~= nil and 22 or 0), row.h, o.click)
    self:Tip(b, o.tip, function()
        glow:SetTint(a[1], a[2], a[3], .12)
        colour(t, FOCUS)
    end, function()
        glow:SetTint(a[1], a[2], a[3], 0)
        colour(t, base)
    end)
    if o.menu ~= nil then
        local old = b.OnControl
        b.OnControl = function(s, control, down)
            if control == CONTROL_SECONDARY then
                if not down then o.menu() end
                return true
            end
            return old(s, control, down)
        end
    end
    row.hit = b

    -- a caixinha; feita, ganha o check verde
    local box = row:AddChild(ImageButton("images/global_redux.xml", "checkbox_normal.tex", "checkbox_focus.tex", "checkbox_normal.tex", nil, nil, { 1, 1 }, { 0, 0 }))
    box.scale_on_focus = false
    box.clickoffset = Vector3(0, 0, 0)
    box:SetScale(.52)
    box:SetPosition(11, y)
    box:SetOnClick(o.box)
    self:Tip(box, o.done and tr("Feito. Clique para desfazer.") or tr("Clique para marcar como feito."))
    row.box = box
    if o.done then
        U.own(row, "feito", 13, y + 2, 24)
    end
    return rule(row, w)
end

function Panel:TextRow(text, c, fn, arrow)
    local row = self:Row("texto")
    local t = label(row, text, 4, -7, self.col - 40, 18, c, 2)
    row.h = math.max(32, t.h + 14)
    local pic = arrow ~= nil and U.own(row, arrow, self.col - 14, -row.h / 2, 15) or nil
    if fn ~= nil then
        local b = hit(row, 0, 0, self.col, row.h, fn)
        b:SetOnGainFocus(function() colour(t, FOCUS) end)
        b:SetOnLoseFocus(function() colour(t, c) end)
        row.hit = b
    end
    row.arrow = pic
    return rule(row, self.col)
end

------------------------------------------------------------------
-- campanha
------------------------------------------------------------------

function Panel:StepTip(p)
    local lines = {}
    if p.dica ~= nil then
        lines[1] = tr(p.dica)
    end
    local when = U.when(p.dia ~= nil and p or p.fase)
    if when ~= "" then
        lines[#lines + 1] = tr("Melhor hora: {1}.", when)
    end
    if p.skill then
        lines[#lines + 1] = tr("Pede uma habilidade da sua árvore.")
    end
    if not self.jornada:is_done(p) then
        if p.have ~= nil then
            lines[#lines + 1] = U.where(p.have)
        elseif p.craft ~= nil then
            for _, e in ipairs(U.needs(self.owner, AllRecipes[p.craft])) do
                if not e.ok and e.type ~= nil and e.total > e.hand then
                    lines[#lines + 1] = U.where(e.type)
                end
            end
            lines[#lines + 1] = tr("Clique para abrir na fabricação.")
        end
    end
    return table.concat(lines, "\n")
end

function Panel:StepRow(p)
    local done = self.jornada:is_done(p)
    local atlas, tex = U.step_icon(p)
    self:Line({
        done = done, atlas = atlas, tex = tex, name = U.step_name(p), new = self.fresh[p.id] ~= nil and not done,
        note = U.tag(p),
        sub = p.craft == nil and p.have == nil and p.dia ~= nil and U.when(p) or nil,
        recipe = p.craft ~= nil and AllRecipes[p.craft] or nil,
        count = p.have ~= nil and function() return U.have(p.have, p.n) end or nil,
        box = function()
            local on = not self.jornada:is_done(p)
            self.fresh[p.id] = on and KEEP or nil
            self.jornada:mark(p, on)
        end,
        click = function()
            if p.craft ~= nil and not done then
                self:OpenRecipe(p.craft)
            else
                self:Path(p)
            end
        end,
        tip = function() return self:StepTip(p) end,
    })
end

function Panel:PhaseRows(fase)
    if self.party ~= nil then
        self:TextRow(self.party, GOLD)
    end
    local open, done = {}, {}
    for _, p in ipairs(fase.passos) do
        -- o que acabou de ser cumprido fica no lugar, para dar tempo de ver o check
        table.insert(self.jornada:is_done(p) and self.fresh[p.id] == nil and done or open, p)
    end
    for _, p in ipairs(open) do
        self:StepRow(p)
    end
    self:DoneRows(done, function(p) self:StepRow(p) end)
end

-- "Objetivos concluídos (3)": um clique abre ou fecha a lista
function Panel:DoneRows(done, row)
    if #done == 0 then
        return
    end
    local ui = self.board:UI()
    self:TextRow(tr("Objetivos Concluídos ({1})", #done), DIM, function()
        ui.hide = not ui.hide or nil
        self.data:save()
        self.board:Refresh()
    end, ui.hide and "seta_b" or "seta_c")
    for _, x in ipairs(not ui.hide and done or {}) do
        row(x)
    end
end

-- um passo desta janela mudou, por clique ou sozinho
function Panel:StepChanged(e)
    if e.done then
        self.fresh[e.step.id] = KEEP
        if e.closed then
            self.party = e.over and self:Victory(e.over) or e.opened and tr("Os três caminhos estão abertos!")
                or tr("Fase completa: {1}", tr(e.step.fase.nome))
            self.t_party, self.first = e.over and 60 or 12, 1
        end
    end
    self:Refresh()
end

-- as rotas das sombras e lunar terminam cada uma no seu chefe; as duas são o fim do jogo
function Panel:Victory(route)
    local both = true
    for _, r in ipairs(route.trilha.rotas) do
        local last = r.fases[#r.fases].passos
        both = both and (not last[#last].final or self.jornada:is_done(last[#last]))
    end
    return both and tr("Você zerou o jogo!") or route.id == "sombras" and tr("Rota das sombras completa!") or tr("Rota lunar completa!")
end

function Panel:Path(p)
    self.board:Path(self.id, p)
end

function Panel:OpenRecipe(name)
    local hud = self.owner.HUD
    if hud == nil or hud.controls == nil or hud.controls.craftingmenu == nil then
        return
    end
    hud:OpenCrafting()
    local menu = hud.controls.craftingmenu
    if menu:IsCraftingOpen() and menu:GetRecipeState(name) ~= nil then
        menu:PopulateRecipeDetailPanel(name)
    end
end

------------------------------------------------------------------
-- objetivos do jogador
------------------------------------------------------------------

function Panel:OwnRows()
    self:TextRow("+ " .. tr("Escrever um objetivo"), self.theme.accent, function() self:Write() end)
    local done = {}
    for _, it in ipairs(self.data:items()) do
        if it.d and self.fresh[it] == nil then
            done[#done + 1] = it
        else
            self:GoalRow(it)
        end
    end
    self:DoneRows(done, function(it) self:GoalRow(it) end)
end

function Panel:Tick(item, done)
    self.data:tick(item, done)
    self.fresh[item] = done and KEEP or nil
    if done then
        TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/research_available")
    end
    self:Refresh()
end

function Panel:GoalRow(item)
    local recipe = item.r ~= nil and AllRecipes[item.r] or nil
    local o = {
        done = item.d or false, new = self.fresh[item] ~= nil and not item.d,
        box = function() self:Tick(item, not item.d) end,
        erase = function()
            self.data:remove(item)
            self:Refresh()
        end,
        menu = function()
            self.data:to_top(item)
            self.first = 1
            self:Refresh()
        end,
    }
    if recipe ~= nil then
        o.name, o.recipe = U.recipe_name(recipe), recipe
        o.atlas, o.tex = U.step_icon({ craft = item.r })
        o.click = function() self:OpenRecipe(item.r) end
        o.tip = tr("Clique para abrir na fabricação.")
    else
        local str = item.t or tostring(item.r)
        if item.c ~= nil then
            o.atlas, o.tex = GetInventoryItemAtlas(item.c .. ".tex"), item.c .. ".tex"
            o.count = function() return U.have(item.c, item.n) end
            -- a quantidade já está na conta embaixo
            str = str:match("^[0-9]+ *[xX]? *(.+)$") or str ~= "" and str or U.item_name(item.c)
        elseif item.k ~= nil then
            o.atlas, o.tex = U.creature_icon(item.k)
            o.count = function() return { need = item.n, hand = item.got or 0, ok = (item.got or 0) >= item.n } end
            str = str ~= "" and str or tr("Derrotar {1}", U.item_name(item.k))
        end
        o.name = str
        o.click = function() self:Write(item) end
        o.tip = function()
            local tip = tr("Clique para editar. O botão direito leva para o topo.")
            return (str ~= U.item_name(item.c or "") and str .. "\n" or "")
                .. (item.c ~= nil and U.where(item.c) .. "\n" or item.k ~= nil and tr("Conta quando morre perto de você.") .. "\n" or "") .. tip
        end
    end
    self:Line(o)
end

-- what: nil = objetivo novo, um item = editar
function Panel:Write(what)
    self.writing = what or "goal"
    self:Refresh()
end

function Panel:BuildEntry(top)
    local what, w = self.writing, self.w
    local start = type(what) == "table" and what.t or ""
    local bg = self.body:AddChild(Image("images/global_redux.xml", "textbox3_gold_normal.tex"))
    bg:ScaleToSize(w - PAD, 32)
    bg:SetPosition(w / 2, -top - 16)
    local e = self.body:AddChild(TextEdit(CHATFONT, 20, start, UICOLOURS.BLACK))
    e:SetForceEdit(true)
    e:SetPosition(w / 2, -top - 16)
    e:SetRegionSize(w - PAD - 30, 26)
    e:SetHAlign(ANCHOR_LEFT)
    e:SetTextLengthLimit(200)
    e:EnableScrollEditWindow(true)
    e:SetFocusedImage(bg, "images/global_redux.xml", "textbox3_gold_normal.tex", "textbox3_gold_hover.tex", "textbox3_gold_focus.tex")
    e:SetTextPrompt(tr("Escreva e aperte Enter"), UICOLOURS.GREY)
    e.OnTextEntered = function(str) self:Written(str, true) end
    e.OnStopForceEdit = function() self:Written(e:GetString(), false) end -- clicou fora, talvez na lista
    e.onchange = function() self:Suggest() end
    -- as setas e o Tab são da lista enquanto ela está aberta
    local raw = e.OnRawKey
    e.OnRawKey = function(_, key, down)
        if e.editing and self.board.list.shown and (key == KEY_UP or key == KEY_DOWN or key == KEY_TAB) then
            if down then
                self.board.list:Move(key == KEY_UP and -1 or 1)
            end
            return true
        end
        return raw(e, key, down)
    end
    self.entry, self.entry_top = e, top
    self.suggested = self.data.clean(start) -- abrir um objetivo para editar não sugere nada
end

-- o que o texto pode ser, embaixo dele; sem nada parecido, a dica de como escrever
function Panel:Suggest()
    local e, at = self.entry, self:GetPosition()
    local str = self.data.clean(e:GetString())
    if str == self.suggested then
        return -- o jogo avisa também ao fechar a caixa, e refazer perderia a escolha das setas
    end
    self.suggested = str
    local y = at.y - self.entry_top
    if self.board.list:Fill(str, at.x + PAD / 2, y - 34, self.w - PAD, (self.room or 0) - self.entry_top - 40, y + 2, self.theme) then
        self.board:Say()
    else
        self:HowTo()
    end
end

function Panel:HowTo()
    self.board:Say(tr("Enter guarda, Esc sai. “{1}” conta o que você junta; “matar 5 {2}” conta as mortes.",
        "40 " .. U.item_name("log"), U.item_name("spider")), self)
end

-- again: depois de um objetivo novo com Enter, continua pronto para o próximo
function Panel:Written(str, again)
    local what = self.writing
    if what == nil then
        return
    end
    self.writing = nil
    str = self.data.clean(str)
    local spec, picked = self.board.list:Choice(str, not again)
    self.board.list:Clear()
    if str == "" then
        again = false
    elseif type(what) ~= "table" then
        self.data:add(str, spec)
    elseif spec.recipe ~= nil then
        self.data:remove(what)
        self.data:add(str, spec)
    elseif picked or str ~= what.t then
        self.data:edit(what, spec.text, spec)
    end
    if again and type(what) ~= "table" then
        self.writing = "goal"
    end
    self:Refresh()
end

------------------------------------------------------------------
-- números, cor e relógio
------------------------------------------------------------------

-- Troca os números das linhas à vista; as outras se acertam quando a roda chega nelas.
-- Nenhuma cor muda aqui, então não é preciso repintar.
function Panel:Numbers()
    for _, row in ipairs(self.rows) do
        if row.live ~= nil and row.shown then
            row.live()
        end
    end
    local done, total = self:Count()
    if self.number ~= nil then
        self.number:SetString(self:IsOpen() and done .. "/" .. total or total > 0 and tostring(total - done) or "")
        if self.bola ~= nil then
            if total > 0 then self.bola:Show() else self.bola:Hide() end
        end
    end
    if self:IsOpen() then
        local part = total > 0 and done / total or 0
        self.bar_back:Show()
        self.bar_back:SetSize(self.w, 3)
        self.bar_back:SetPosition(self.w / 2, -HEAD + 1)
        if part > 0 then
            self.bar:Show()
            self.bar:SetSize(self.w * part, 3)
            self.bar:SetPosition(self.w * part / 2, -HEAD + 1)
        else
            self.bar:Hide()
        end
    end
end

-- Parada, o fundo tem exatamente a opacidade que o jogador escolheu; o texto some menos,
-- para continuar legível. Ativa, tudo aparece por inteiro.
function Panel:Paint()
    local g, fade = self.glow, self.board:Fade()
    local back = math.max(fade, .96) * g + fade * (1 - g)
    local text = g + (.65 + .35 * fade) * (1 - g)
    local card = self.theme.card
    self.back:SetTint(.055, .044, .036, back)
    self.top_back:SetTint(card[1], card[2], card[3], back)
    self.bar:SetTint(self.theme.accent[1], self.theme.accent[2], self.theme.accent[3], 1)
    self.grip_pic:SetTint(1, 1, 1, g)
    for _, c in ipairs(self.controls or {}) do
        c[1]:SetTint(1, 1, 1, c[2] + (1 - c[2]) * g)
    end
    -- por último: trocar a cor de algo desfaz a opacidade dele
    self.body:SetFadeAlpha(text)
    self.head:SetFadeAlpha(text)
    self.bar:SetFadeAlpha(text)
    for _, t in ipairs(self.tabs) do
        t:SetFadeAlpha(back)
    end
    self.bar_back:SetFadeAlpha(back)
end

function Panel:UnderMouse()
    local px, x, y = self:Pixels()
    local m = TheInput:GetScreenPosition()
    local dx, dy = (m.x - x) / px, (y - m.y) / px
    return self.shown and dx >= -4 and dx <= self.w + 4 and dy >= -4 and dy <= self.h + 4
end

function Panel:OnControl(control, down)
    if Panel._base.OnControl(self, control, down) then
        return true
    end
    if self.active and self.focus and (control == CONTROL_SCROLLFWD or control == CONTROL_SCROLLBACK) then
        if down then
            self:Scroll(control == CONTROL_SCROLLFWD and 1 or -1)
        end
        return true
    end
    return false
end

-- o mouse está nela, com ela ativa
function Panel:Hot()
    return self.dragging ~= nil or self.writing ~= nil or self.active and self:UnderMouse()
end

function Panel:Update(dt)
    if self.dragging ~= nil then
        if TheInput:IsControlPressed(CONTROL_PRIMARY) then
            self:Drag()
        else
            self:Drop()
        end
    elseif self.t_click ~= nil then
        self.t_click = self.t_click > dt and self.t_click - dt or nil
    end

    self.t_built = (self.t_built or 1) + dt
    if self.rebuild and (self.dragging == nil or self.t_built > .12) then
        self.rebuild, self.t_built = nil, 0
        self:Build()
        if self.writing ~= nil then
            self.entry:SetEditing(true)
            self:HowTo()
        end
    end

    -- Esc fecha a caixa de texto sem avisar ninguém
    if self.writing ~= nil and self.entry ~= nil and not self.entry.editing then
        self.writing = nil
        self:Refresh()
    end

    local want = (self.active or self.dragging ~= nil) and not self.board:Previewing() and 1 or 0
    if self.glow ~= want then
        self.glow = want > self.glow and math.min(1, self.glow + dt * 7) or math.max(0, self.glow - dt * 4)
        self:Paint()
    end
end

-- o que foi cumprido só sai do lugar quando o mouse também saiu, para as linhas não pularem
function Panel:Slow(step)
    local gone, hot = false, self:Hot()
    for k, t in pairs(self.fresh) do
        if t > step then
            self.fresh[k] = t - step
        elseif not hot then
            self.fresh[k], gone = nil, true
        end
    end
    if self.party ~= nil then
        self.t_party = self.t_party - step
        if self.t_party <= 0 then
            self.party, gone = nil, true
        end
    end
    if gone and self.writing == nil then
        self:Refresh()
    end
end

return Panel
