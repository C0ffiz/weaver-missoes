-- De onde vêm os recursos. "Com você" já vem pronta; outros mods acrescentam as suas
-- (baús da base, outros jogadores) pela porta, sem este mod saber como elas contam.

-- near: o que há no chão e para colher em volta (perto.lua), prefab -> quantos
local F = { list = {}, owner = nil, near = {} }

-- count(prefab) -> quantos existem ali. Sem count, a fonte sai.
function F.set(id, name, count)
    for i = #F.list, 1, -1 do
        if F.list[i].id == id then
            table.remove(F.list, i)
        end
    end
    if type(count) == "function" then
        table.insert(F.list, { id = id, name = tostring(name or id), count = count })
    end
end

-- na mão, na mochila e no que está aberto: o mesmo que a fabricação do jogo enxerga
function F.hand(prefab, need)
    local inventory = F.owner ~= nil and F.owner.replica.inventory or nil
    if inventory == nil then
        return 0, false
    end
    local has, n = inventory:Has(prefab, math.max(1, need or 1), true)
    return n or 0, has
end

-- soma das outras fontes e a parte de cada uma
function F.elsewhere(prefab)
    local total, parts = 0, {}
    for _, s in ipairs(F.list) do
        local ok, n = pcall(s.count, prefab)
        n = ok and type(n) == "number" and n or 0
        if n > 0 then
            total = total + n
            parts[#parts + 1] = { name = s.name, n = n }
        end
    end
    return total, parts
end

return F
