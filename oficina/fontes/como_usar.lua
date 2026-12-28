-- Gera imagens da página da Oficina. Para refazer: copie para tests/spec_idioma.lua de uma cópia do
-- mod e rode, no Workshop Weaver, tests/game/run.py idioma --lang en --render <pasta> --mod <cópia>.
local MOD = "weaver_missoes"
local H = assert(loadstring(HOST.read("../mods/" .. MOD .. "/tests/apoio.lua"), "@apoio.lua"))()
local function thing(prefab, n)
    local e = H.ent(prefab, { "_inventoryitem", "_stackable" })
    rawset(e, "replica", { stackable = { StackSize = function() return n end } })
    return e
end
T.test("guia", function()
    boot_game({ enabled = { [MOD] = true } })
    H.use_mouse()
    local main = open_menu()
    TheFrontEnd:PopScreen(main)
    H.loot()
    H.enter("wilson")
    local U, Widget = require("weaver_missoes/comum"), require("widgets/widget")
    local board, J = H.board, H.board.jornada
    H.mouse.x, H.mouse.y = 5, 5
    J:mark_phase(J.tronco, true)
    local function mark(id) for _, f in ipairs(J.fases) do for _, p in ipairs(f.passos) do if p.id == id then J:mark(p, true) end end end end
    for id in ("trap healingsalve flowerhat razor researchlab2 treasurechest shovel spear"):gmatch("%S+") do mark(id) end
    H.bag = { log = 6, twigs = 7, cutgrass = 2, rope = 1, flint = 3, rocks = 5, charcoal = 6, goldnugget = 2, pigskin = 1 }
    H.around = { thing("log", 5), thing("rocks", 4), thing("cutgrass", 3) }
    H.step(16)
    local function badge(r, n, x, y)
        U.own(r, "bola", x, y, 34):SetTint(1, .8, .3, 1)
        local t = U.label(r, tostring(n), 0, 0, 40, 24, { .1, .07, .04, 1 }, 1, HEADERFONT)
        t:SetPosition(x + 3, y)
    end
    local function legend(r, rows, x, y, w, gap)
        for i, v in ipairs(rows) do
            badge(r, i, x, y - 14)
            local a = U.label(r, v[1], x + 28, y, w, 27, U.GOLD, 2)
            local b = U.label(r, v[2], x + 28, y - a.h - 2, w, 21, U.TEXT, 4)
            y = y - a.h - b.h - gap
        end
    end

    -- 1: a janela de sobrevivência grande, com números
    local ui = board:UI()
    ui.zoom = 1.25
    local p = board.panels.sobrevivencia
    for _, o in ipairs(board.panels) do o:UI().open = o == p end
    p:UI().w, p:UI().h, p:UI().x, p:UI().y = 500, 560, nil, nil
    board:Refresh() H.step(1)
    p.x, p.y = -575, -110
    board:Window("sobrevivencia").x, board:Window("sobrevivencia").y = -575, -110
    board:Refresh() H.step(1)
    board:Activate(p) H.step(1)
    for _, o in ipairs(board.panels) do if o ~= p then o:Hide() end end
    local over = board:AddChild(Widget("guia"))
    local back = U.rect(over, 0, -360, 1280, 720, { .05, .04, .032, 1 })
    back:MoveToBack() over:MoveToBack()
    local top = board:AddChild(Widget("numeros"))
    local title = U.label(top, "How to use the windows", -575, -24, 700, 50, U.GOLD, 1, HEADERFONT)
    legend(top, {
        { "Click the box", "Marks the quest as done. Click again to undo." },
        { "Click the quest", "Opens that item in the crafting menu." },
        { "What you have / what you need", "In your hands and backpack." },
        { "Orange: it is right there", "Lying around you, ready to pick up." },
        { "Arrows", "Go through the other phases." },
        { "Open the full map", "Every quest until the end of the game." },
    }, 25, -122, 560, 24)
    local function find(str)
        for _, r in ipairs(p.rows) do for _, t in ipairs(H.texts(r)) do if t:find(str, 1, true) then return r end end end
    end
    H.where = p.rows
    local z, px, py = 1.25, -575, -110
    local r1 = find("Log Suit")
    local ry = py - p.top + r1:GetPosition().y * z
    badge(top, 1, px - 2, ry - 21)
    badge(top, 2, px + 285, ry - 19)
    badge(top, 3, px + 262, ry - 58)
    badge(top, 4, px - 2, ry - 62)
    badge(top, 5, px + 522, py - 37)
    badge(top, 6, px + 522, py - 543)
    H.step(.2)
    shot("guia-janela")
    top:Kill() over:Kill()
    for _, o in ipairs(board.panels) do o:Show() end
    board:ResetWindows() H.step(1)

    -- 2: a tela cheia menor, com a legenda embaixo
    board:Path("bosses") H.step()
    local s = TheFrontEnd:GetActiveScreen()
    for _, n in ipairs(s.nodes) do if n.p.kill == "dragonfly" then s:GoTo(n.p, true) s:Describe(n) end end
    H.step(.5)
    s.root:SetScale(.78)
    s.root:SetPosition(0, 40)
    local t = s:AddChild(Widget("guia"))
    t:SetVAnchor(ANCHOR_MIDDLE) t:SetHAnchor(ANCHOR_MIDDLE) t:SetScaleMode(SCALEMODE_PROPORTIONAL)
    U.label(t, "How to use the full map", -480, 356, 700, 40, U.GOLD, 1, HEADERFONT)
    legend(t, { { "Click a picture", "Marks it as done, or unmarks it." } }, -480, -262, 270, 0)
    local function one(n, a, b, x) badge(t, n, x, -276) local l = U.label(t, a, x + 28, -262, 280, 27, U.GOLD, 1) U.label(t, b, x + 28, -262 - l.h - 2, 270, 21, U.TEXT, 3) end
    one(2, "Hover a picture", "Why, how, and what a boss drops.", -145)
    one(3, "Click a title", "Shows that phase in the window. Mark all checks it whole.", 185)
    local k = .78
    for _, n in ipairs(s.nodes) do
        if n.p.kill == "beequeen" then badge(t, 1, (n.x - 616) * k - 25, (288 + n.y + s.y) * k + 40 - 12) end
        if n.p.kill == "dragonfly" then badge(t, 2, (n.x - 616) * k - 25, (288 + n.y + s.y) * k + 40 - 12) end
    end
    for _, l in ipairs(J.trilhas) do for _, f in ipairs(J:rota(l).fases) do if f.id == "gemas" then badge(t, 3, (f.card.block.w:GetPosition().x - 616 + 215) * k, (288 + f.card.block.top + s.y - 18) * k + 40) end end end
    H.step(.2)
    shot("guia-mapa")
    t:Kill() s.root:SetScale(1) s.root:SetPosition(0, 0)
    s:Close() H.step()

    -- 3: os objetivos com a lista
    local g = board.panels.meus
    for _, o in ipairs(board.panels) do o:UI().open = o == g end
    ui.zoom = 1.25
    g:UI().w, g:UI().h = 500, 560
    H.bag = { log = 12 }
    board.data:add("40 wood") board.data:add("kill 5 hounds") board.data:toggle_recipe("icebox") board.data:add("Move the chests next to the pond")
    board:Window("meus").x, board:Window("meus").y = -575, -110
    board:Refresh() H.step(1)
    board:Activate(g) H.step(1)
    for _, o in ipairs(board.panels) do if o ~= g then o:Hide() o.Show = function() end end end
    g:Write() H.step()
    g.entry:SetString("kill 3 pigs")
    H.step(.5)
    local bk = board:AddChild(Widget("fundo"))
    U.rect(bk, 0, -360, 1280, 720, { .05, .04, .032, 1 }) bk:MoveToBack()
    U.label(bk, "Your own goals: just type", -575, -24, 700, 50, U.GOLD, 1, HEADERFONT)
    local y = -122
    for _, v in ipairs({ { "40 wood", "Counts what you carry." }, { "kill 5 spiders", "Counts the ones that die near you." },
        { "ice box", "Pick \"craft\" to see the materials." }, { "Move the chests next to the pond", "Anything else is a reminder." },
        { "While you type", "The list shows what your text means. Plurals and common names work, in the 11 languages of the game." } }) do
        local a = U.label(bk, v[1], 25, y, 580, 27, U.GOLD, 1)
        local b = U.label(bk, v[2], 25, y - a.h - 2, 520, 21, U.TEXT, 4)
        y = y - a.h - b.h - 26
    end
    H.step(.2)
    shot("guia-objetivos")
end)
