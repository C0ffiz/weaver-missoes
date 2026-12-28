-- Textos do mod no idioma do jogo. A chave é o texto em português; as traduções ficam em
-- textos/<código>.lua, e o que faltar numa delas aparece em inglês.

local L = { LANGS = { "en", "es", "fr", "de", "it", "pl", "ru", "ko", "zh", "zht" } }

-- códigos do jogo e os que mods de tradução costumam usar
local ALIAS = { mex = "es", br = "pt", zhr = "zh", cn = "zh", chs = "zh", sc = "zh", tw = "zht", cht = "zht", tc = "zht", kr = "ko", ger = "de", sp = "es" }
local KNOWN = { pt = true }
for _, c in ipairs(L.LANGS) do
    KNOWN[c] = true
end

function L.detect()
    local loc = rawget(_G, "LOC")
    local ok, code = pcall(function() return loc.GetLocaleCode() end)
    if not ok or code == nil or code == "en" then
        local mod = rawget(_G, "LanguageTranslator")
        code = type(mod) == "table" and mod.defaultlang or "en"
    end
    code = tostring(code):match("^[A-Za-z]+") or "en"
    code = ALIAS[code] or code
    return KNOWN[code] and code or "en"
end

function L.load(code)
    return code == "pt" and {} or require("weaver_missoes/textos/" .. code)
end

L.code = L.detect()
local texts, english = L.load(L.code), L.load("en")

-- {1}, {2}… viram os outros argumentos; [prefab], o nome que o jogo dá àquilo
function L.tr(key, ...)
    local s = L.code == "pt" and key or texts[key] or english[key] or key
    local args = { ... }
    s = s:gsub("%[([a-z0-9_]+)%]", function(id) return STRINGS.NAMES[id:upper()] end)
    return (s:gsub("{([1-9])}", function(i) return args[tonumber(i)] ~= nil and tostring(args[tonumber(i)]) or nil end))
end

return L
