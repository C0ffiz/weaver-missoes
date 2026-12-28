-- O quadro: as quatro janelas de missões lado a lado e tudo o que elas dividem, como a
-- dica, o zoom, a opacidade, o que há em volta do jogador e os recados de fora do jogo.

local Widget = require("widgets/widget")
local Text = require("widgets/text")
local U = require("weaver_missoes/comum")
local Fontes = require("weaver_missoes/fontes")
local Perto = require("weaver_missoes/perto")
local Panel = require("weaver_missoes/painel")
local Sugestoes = require("weaver_missoes/sugestoes")
local tr = require("weaver_missoes/idioma").tr

local IDS = { "sobrevivencia", "base", "bosses", "meus" }
local W, H, GAP = 306, 300, 8       -- de cada janela, enquanto o jogador não escolhe
local LEFT = -570                   -- onde começa a fila: a direita do topo é do relógio e das barras
local MIN_LEFT = 120                 -- quanto sobra na tela da que ficou embaixo de outra
local FADES = { 1, .75, .5, .25, 0 } -- opacidade do fundo das janelas paradas
local ZOOM_MIN, ZOOM_MAX = .5, 1.6
local CRAFT_W = 545                 -- até onde vai a fabricação aberta

local Board = Class(Widget, function(self, owner, data, jornada, vigia)
    Widget._ctor(self, "weaver_missoes")
    self.owner, self.data, self.jornada, self.vigia = owner, data, jornada, vigia
    self.t_slow, self.t_inbox, self.t_near = 0, 0, 0
    self.panels = {}
    for i, id in ipairs(IDS) do
        local p = self:AddChild(Panel(self, id))
        self.panels[i], self.panels[id] = p, p
    end
    self.tip_back = U.rect(self, 0, 0, 1, 1, { .055, .044, .036, .95 })
    self.tip_back:Hide()
    self.tip = self:AddChild(Text(CHATFONT_OUTLINE, 18))
    self.tip:SetClickable(false)
    self.list = self:AddChild(Sugestoes()) -- de quem está escrevendo um objetivo

    local function dirty() self.dirty = true end
    for _, e in ipairs({ "itemget", "itemlose", "newactiveitem", "stacksizechange", "refreshinventory", "refreshcrafting", "unlockrecipe", "equip", "unequip" }) do
        self.inst:ListenForEvent(e, dirty, owner)
    end

    -- a roda em cima da janela ativa, mesmo onde não há linha nenhuma
    for control, by in pairs({ [CONTROL_SCROLLFWD] = 1, [CONTROL_SCROLLBACK] = -1 }) do
        local h = TheInput:AddControlHandler(control, function(down)
            local p = down and self:Hovered() or nil
            if p then
                p:Scroll(by)
            end
        end)
        self.inst:ListenForEvent("onremove", function() h:Remove() end)
    end
end)

-- Chame depois de pôr o quadro no lugar: antes disso ele não sabe onde está na tela.
function Board:Start()
    for _, p in ipairs(self.panels) do
        p:Build()
    end
    self:StartUpdating()
end

function Board:Refresh()
    for _, p in ipairs(self.panels) do
        p:Refresh()
    end
end

------------------------------------------------------------------
-- o que fica gravado
------------------------------------------------------------------

function Board:UI()
    return self.data.v.ui
end

-- { x, y, w, h, open } de uma janela
function Board:Window(id)
    local ui = self:UI()
    ui.win = ui.win or {}
    if ui.win[id] == nil then
        ui.win[id] = id == "meus" and { open = false } or {}
    end
    return ui.win[id]
end

function Board:Home()
    return { w = W, h = H }
end

function Board:ResetWindows()
    self:UI().win, self:UI().zoom, self:UI().fade = nil, nil, nil
    self.data:save()
    self:Refresh()
end

function Board:ZoomLevel()
    return self:UI().zoom or .8
end

function Board:Zoom(by)
    self:UI().zoom = math.clamp(math.floor(self:ZoomLevel() * 10 + by + .5) / 10, ZOOM_MIN, ZOOM_MAX)
    self.data:save()
    self:Refresh()
end

function Board:Fade()
    return self:UI().fade or .75
end

function Board:FadeText()
    return tr("Fundo com a janela parada: {1}% opaco. Clique para mudar.", math.floor(self:Fade() * 100 + .5))
end

-- cada clique passa para a próxima, e mostra por um instante como fica
function Board:NextFade()
    local at = 0
    for i, f in ipairs(FADES) do
        if math.abs(f - self:Fade()) < .01 then at = i end
    end
    self:UI().fade = FADES[at % #FADES + 1]
    self.data:save()
    self.t_preview = 1.6
    for _, p in ipairs(self.panels) do
        p:Paint()
    end
    self:Say(self:FadeText(), self.active)
end

function Board:Previewing()
    return self.t_preview ~= nil
end

------------------------------------------------------------------
-- quem está ativa
------------------------------------------------------------------

function Board:Activate(panel)
    self.active = panel
    for _, p in ipairs(self.panels) do
        if p.active ~= (p == panel) then
            p.active = p == panel
            p:Guard()
        end
    end
    if panel ~= nil then
        panel:MoveToFront()
        self.tip_back:MoveToFront()
        self.tip:MoveToFront()
    end
    self:Say()
end

-- A janela ativa com o mouse em cima, se nenhuma outra tela a cobre. O zoom do jogo também
-- responde à roda, por um controle só dele: modmain.lua pergunta aqui antes de deixar.
function Board:Hovered()
    local p = self.active
    return p ~= nil and p:IsOpen() and TheFrontEnd:GetActiveScreen() == self.owner.HUD and p:UnderMouse() and p or false
end

-- a tecla minimiza tudo, e depois devolve as que estavam abertas
function Board:Toggle()
    local ui, any = self:UI(), false
    for _, id in ipairs(IDS) do
        any = any or self.panels[id]:IsOpen()
    end
    local back = ui.back or {}
    if any then
        ui.back = {}
    end
    for _, id in ipairs(IDS) do
        local w = self:Window(id)
        if any then
            ui.back[id] = w.open ~= false
            w.open = false
        else
            w.open = back[id]
            if w.open == nil then
                w.open = id ~= "meus"
            end
        end
        self.panels[id].writing = nil
    end
    self:Activate(nil)
    self.data:save()
    self:Refresh()
end

------------------------------------------------------------------
-- dica, logo abaixo da janela de quem pediu
------------------------------------------------------------------

function Board:Say(str, panel)
    if str == nil or str == "" or panel == nil then
        self.tip:SetString("")
        self.tip_back:Hide()
        return
    end
    self.tip:SetMultilineTruncatedString(str, 8, math.max(panel.w, 300) - 20, nil, true)
    local tw, th = self.tip:GetRegionSize()
    local at, half = panel:GetPosition(), panel:Limits()
    -- embaixo, ou em cima quando a janela encosta no fim da tela
    local below = (panel.room or 0) - panel.h > th + 16
    local y = at.y + (below and -panel.h - th / 2 - 10 or th / 2 + 10)
    local x = math.clamp(at.x + (tw + 16) / 2, -half + (tw + 16) / 2, half - (tw + 16) / 2)
    self.tip:SetPosition(x, y)
    self.tip_back:SetSize(tw + 16, th + 10)
    self.tip_back:SetPosition(x, y)
    self.tip_back:Show()
end

------------------------------------------------------------------
-- fabricação aberta
------------------------------------------------------------------

-- As janelas que o jogador nunca arrastou ficam em fila no topo: minimizar uma puxa as
-- outras, e a que não cabe ao lado fica embaixo da vizinha. A fabricação cobre a esquerda da tela: as que ficariam embaixo dela se afastam, e
-- as que não cabem somem até ela fechar.
function Board:Arrange()
    local at, prev = LEFT, nil
    for _, p in ipairs(self.panels) do
        if p.w == 0 then
            return -- ainda montando a primeira vez
        end
        if self:Window(p.id).x == nil then
            local half, tall = p:Limits()
            if prev ~= nil and at + p.w > half then
                p.x, p.y = prev.x, math.max(prev.y - prev.h - GAP, -(tall - MIN_LEFT))
            else
                p.x, p.y = math.clamp(at, -half, half - p.w), 0
                at = p.x + p.w + GAP
            end
            p.room, prev = tall + p.y - 6, p
        end
    end
    local hud = self.owner.HUD
    local open = hud ~= nil and hud.IsCraftingOpen ~= nil and hud:IsCraftingOpen() or false
    local list = {}
    for i, p in ipairs(self.panels) do
        list[i] = p
        p.push = 0
        p:Show()
    end
    if open then
        table.sort(list, function(a, b) return a.x < b.x end)
        local half = list[1]:Limits()
        local edge = CRAFT_W * TheFrontEnd:GetCraftingMenuScale() / TheFrontEnd:GetHUDScale() - half
        for _, p in ipairs(list) do
            if p.x < edge then
                p.push = edge - p.x
                if edge + p.w > half then
                    p:Hide()
                else
                    edge = edge + p.w + GAP
                end
            end
        end
    end
    for _, p in ipairs(self.panels) do
        p:SetPosition(p.x + p.push, p.y)
    end
end

------------------------------------------------------------------
-- o que muda
------------------------------------------------------------------

function Board:StepChanged(e)
    if e.done then
        TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/research_available")
    end
    local lane = e.step.fase.trilha
    self.panels[lane ~= nil and lane.id or "sobrevivencia"]:StepChanged(e)
    if lane == nil then
        self:Refresh() -- o tronco abre ou tranca os outros caminhos
    end
end

function Board:Tick(item, done)
    self.panels.meus:Tick(item, done)
end

function Board:Numbers()
    for _, p in ipairs(self.panels) do
        p:Numbers()
    end
end

function Board:Path(id, p)
    local Path = require("weaver_missoes/tela")
    self:Say()
    self:Hide()
    TheFrontEnd:PushScreen(Path(self.owner, self.jornada, self, id, p))
end

------------------------------------------------------------------
-- relógio
------------------------------------------------------------------

function Board:OnUpdate(dt)
    if self.t_preview ~= nil then
        self.t_preview = self.t_preview > dt and self.t_preview - dt or nil
    end
    local built = false
    for _, p in ipairs(self.panels) do
        local before = p.rebuild
        p:Update(dt)
        built = built or before and not p.rebuild
    end
    if built then
        self:Arrange()
    end

    -- clicou fora: volta a ficar parada
    local pressed = TheInput:IsControlPressed(CONTROL_PRIMARY) or TheInput:IsControlPressed(CONTROL_SECONDARY)
    local p = self.active
    if pressed and not self.pressed and p ~= nil and p.dragging == nil and not p:UnderMouse() and self.list.over == nil
        and TheFrontEnd:GetActiveScreen() == self.owner.HUD then
        self:Activate(nil)
    end
    self.pressed = pressed

    self.t_slow = self.t_slow + dt
    if self.t_slow >= .25 then
        local step = self.t_slow
        self.t_slow = 0
        self:Slow(step)
    end
end

function Board:Slow(step)
    local dirty = self.dirty
    if self.vigia ~= nil then
        self.vigia:update(step, dirty)
    end
    for _, p in ipairs(self.panels) do
        p:Slow(step)
    end

    -- o que está em volta, uma vez por segundo
    self.t_near = self.t_near + step
    if self.t_near >= 1 then
        self.t_near = 0
        local near = Perto.scan(self.owner)
        if not Perto.same(near, Fontes.near) then
            Fontes.near, dirty = near, true
        end
    end

    local hud = self.owner.HUD
    local crafting = hud ~= nil and hud.IsCraftingOpen ~= nil and hud:IsCraftingOpen() or false
    if crafting ~= self.crafting then
        self.crafting = crafting
        self:Arrange()
    end
    if dirty then
        self.dirty = false
        self:Numbers()
    end

    self.t_inbox = self.t_inbox + step
    if self.t_inbox >= 4 then
        self.t_inbox = 0
        self.data.io.read(self.data.INBOX, function(text)
            local added = self.data:inbox(text)
            if added ~= nil then
                local p = self.panels.meus
                for _, it in ipairs(added) do
                    p.fresh[it] = 12
                end
                TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/research_available")
                if p.writing == nil then
                    p:Refresh()
                end
            end
        end)
    end
end

return Board
