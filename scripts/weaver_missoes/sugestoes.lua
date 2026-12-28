-- A lista que abre embaixo da caixa de texto enquanto o jogador escreve um objetivo. Mostra o
-- que o texto pode ser, no nome que o jogo dá; a linha acesa é o que o Enter guarda.

local Widget = require("widgets/widget")
local U = require("weaver_missoes/comum")
local Leitura = require("weaver_missoes/leitura")
local tr = require("weaver_missoes/idioma").tr

local ROW, FOOT = 27, 21

local List = Class(Widget, function(self)
    Widget._ctor(self, "sugestoes")
    self:Clear()
end)

function List:Clear()
    self:KillAllChildren()
    self.options, self.backs = {}, {}
    self.at, self.over, self.moved = nil, nil, false
    self:Hide()
end

local function what(o)
    return o.kind == "kill" and tr("matar") or o.kind == "item" and tr("juntar") or tr("fabricar")
end

local function picture(o)
    if o.kind == "kill" then
        return U.creature_icon(o.prefab)
    elseif o.kind == "craft" then
        return U.step_icon({ craft = o.prefab })
    end
    return GetInventoryItemAtlas(o.prefab .. ".tex"), o.prefab .. ".tex"
end

-- Refaz a lista para o texto; devolve se há o que mostrar. x, y: o canto de cima à esquerda, na
-- medida do quadro; room: quanto há de tela para baixo; up: onde ela termina se abrir para cima.
function List:Fill(text, x, y, w, room, up, theme)
    self:Clear()
    self.options = text ~= "" and Leitura.options(text) or {}
    local n = #self.options
    if n == 0 then
        return false
    end
    self.theme, self.at = theme, self.options[1].sure and 1 or n + 1
    local h = (n + 1) * ROW + FOOT + 4
    U.rect(self, w / 2, -h / 2, w + 4, h + 4, theme.accent)
    U.rect(self, w / 2, -h / 2, w, h, { .055, .044, .036, 1 })
    for i = 1, n + 1 do
        local o, mid = self.options[i], -2 - (i - .5) * ROW
        self.backs[i] = U.rect(self, w / 2, mid, w - 4, ROW - 2, theme.card)
        if o ~= nil then
            local atlas, tex = picture(o)
            U.icon(self, atlas, tex, 18, mid, 22)
            local kind = U.label(self, what(o), 0, 0, 90, 14, U.DIM)
            kind:SetPosition(w - 8 - kind.w / 2, mid)
            local name = U.label(self, (o.n ~= nil and o.n .. " × " or "") .. o.name, 0, 0, w - 50 - kind.w, 17, U.TEXT)
            name:SetPosition(36 + (name.w + 6) / 2, mid)
        else
            local name = U.label(self, tr("Só um lembrete"), 0, 0, w - 44, 16, U.DIM)
            name:SetPosition(36 + (name.w + 6) / 2, mid)
        end
        local b = U.hit(self, 2, mid + ROW / 2, w - 4, ROW, function() end)
        b:SetOnGainFocus(function()
            self.over = i
            self:Paint()
        end)
        b:SetOnLoseFocus(function()
            self.over = self.over ~= i and self.over or nil
            self:Paint()
        end)
    end
    local foot = U.label(self, tr("Setas escolhem, Enter guarda, Esc sai."), 0, 0, w - 16, 13, U.DIM)
    foot:SetPosition(10 + (foot.w + 6) / 2, -h + FOOT / 2 + 2)
    self:SetPosition(x, h > room and up + h or y)
    self.h = h
    self:Paint()
    self:Show()
    self:MoveToFront()
    return true
end

function List:Paint()
    local c = self.theme.card
    for i, b in ipairs(self.backs) do
        b:SetTint(c[1], c[2], c[3], i == self.at and 1 or i == self.over and .5 or 0)
    end
end

function List:Move(by)
    local n = #self.backs
    if n > 0 then
        self.at, self.moved = (self.at - 1 + by) % n + 1, true
        self:Paint()
    end
end

-- O que guardar para este texto, no formato de missoes.lua, e se foi o jogador que escolheu.
-- clicked: valeu a linha debaixo do mouse; no Enter vale a acesa, porque o mouse pode só estar
-- parado ali, onde o jogador clicou para começar a escrever.
function List:Choice(text, clicked)
    local over = clicked and self.over or nil
    local i = over or self.at
    if i == nil then
        return { text = text }, false -- a lista nem abriu
    end
    local o, picked = self.options[i], over ~= nil or self.moved
    if o == nil then
        return { text = text, plain = true }, picked
    elseif o.kind == "craft" then
        return { recipe = o.prefab }, picked
    end
    -- escolhido na lista, fica com o nome do jogo; entendido de primeira, com as palavras dele
    if picked then
        text = o.kind == "kill" and tr("matar {1} {2}", o.n, o.name) or o.n .. " " .. o.name
    end
    return { text = text, item = o.kind == "item" and o.prefab or nil, kill = o.kind == "kill" and o.prefab or nil, n = o.n }, picked
end

return List
