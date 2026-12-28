-- O que dá para pegar em volta do jogador: itens no chão, plantas prontas para colher,
-- árvores e pedras. O jogo não diz a um mod de cliente quanto cada coisa rende; os
-- números daqui são o que ela dá com certeza, então a conta nunca promete demais.

local N = { RADIUS = 30 }

local ONE = { "_inventoryitem", "pickable", "tree", "boulder" }
local NOT = { "INLIMBO", "FX", "NOCLICK", "burnt", "fire", "stump", "player" }

-- colher: só quando está pronta (etiqueta "pickable")
local PICK = {
    grass = { cutgrass = 1 }, sapling = { twigs = 1 }, sapling_moon = { twigs = 1 }, marsh_bush = { twigs = 1 },
    reeds = { cutreeds = 1 }, berrybush = { berries = 1 }, berrybush2 = { berries = 1 }, berrybush_juicy = { berries_juicy = 3 },
    carrot_planted = { carrot = 1 }, flower = { petals = 1 }, flower_evil = { petals_evil = 1 }, cactus = { cactus_meat = 1 },
    red_mushroom = { red_cap = 1 }, green_mushroom = { green_cap = 1 }, blue_mushroom = { blue_cap = 1 },
    flower_cave = { lightbulb = 1 }, flower_cave_double = { lightbulb = 2 }, flower_cave_triple = { lightbulb = 3 },
}

-- cortar e quebrar: só entra na conta se o jogador tem a ferramenta
local CHOP = { evergreen = { log = 1 }, evergreen_sparse = { log = 1 }, deciduoustree = { log = 1 } }
local MINE = {
    rock1 = { rocks = 3, nitre = 1, flint = 1 }, rock2 = { rocks = 3, goldnugget = 1, flint = 1 },
    rock_flintless = { rocks = 4 }, rock_flintless_med = { rocks = 3 }, rock_flintless_low = { rocks = 2 },
    rock_moon = { rocks = 1, flint = 1, moonrocknugget = 2 },
}

local function has_tool(owner, tag)
    local inventory = owner.replica.inventory
    return inventory ~= nil and ((inventory:HasItemWithTag(tag, 1)) or inventory:EquipHasTag(tag)) or false
end

-- prefab -> quantos há em volta
function N.scan(owner)
    local out = {}
    local chop, mine = has_tool(owner, "CHOP_tool") and CHOP or {}, has_tool(owner, "MINE_tool") and MINE or {}
    local x, _, z = owner.Transform:GetWorldPosition()
    for _, ent in ipairs(TheSim:FindEntities(x, 0, z, N.RADIUS, nil, NOT, ONE)) do
        local gives = ent:HasTag("pickable") and PICK[ent.prefab] or chop[ent.prefab] or mine[ent.prefab]
        if gives ~= nil then
            for prefab, n in pairs(gives) do
                out[prefab] = (out[prefab] or 0) + n
            end
        elseif ent.prefab ~= nil and ent:HasTag("_inventoryitem") then
            local stack = ent.replica.stackable
            out[ent.prefab] = (out[ent.prefab] or 0) + (stack ~= nil and stack:StackSize() or 1)
        end
    end
    return out
end

-- mudou alguma conta?
function N.same(a, b)
    for k, n in pairs(a) do
        if b[k] ~= n then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

return N
