-- A versão nova: a consulta do jogo não traz este mod, então ele pergunta à Steam por si mesmo, no menu.
T.test("pergunta uma vez, e só a cópia da Oficina", function()
    boot_game({ enabled = { weaver_missoes = true } })
    open_menu()
    ENGINE.advance(8)
    T.eq(#ENGINE.updated, 0, "uma cópia local não tem o que perguntar")
    IsWorkshopMod = function(nome) return nome == "weaver_missoes" end
    open_menu()
    ENGINE.advance(4)
    T.eq(#ENGINE.updated, 0, "espera o menu assentar")
    ENGINE.advance(3)
    T.eq(table.concat(ENGINE.updated, " "), "weaver_missoes")
    for nome in pairs(package.loaded) do -- se passar a ler algo no menu, tem de ler antes de perguntar
        T.ok(tostring(nome):find("weaver_missoes/", 1, true) == nil, "lido no menu: " .. tostring(nome))
    end
    T.eq(T.logged("[Missoes] ERRO"), nil)
end)
