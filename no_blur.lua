-- BodyCam - NoBlur (RE-UE4SS v4)
-- Retire le carre / flou de censure devant le visage des personnages.
-- Installation : Binaries/Win64/ue4ss/Mods/NoBlur/Scripts/main.lua

local KEYWORDS = { "censor", "censorface", "facecensor", "faceblur", "facemosaic" }
local SCAN_DELAY_MS = 3000
local LOG_FILE = "NoBlur_log.txt"

local hidden = {}
local loopHandle

local function log(fmt, ...)
    local ok, line = pcall(string.format, fmt, ...)
    if not ok then line = tostring(fmt) end
    print("[NoBlur] " .. line .. "\n")
    local f = io.open(LOG_FILE, "a")
    if f then
        f:write("[NoBlur] " .. line .. "\n")
        f:close()
    end
end

local function matches(name)
    if not name then return false end
    local lower = string.lower(name)
    for _, word in ipairs(KEYWORDS) do
        if string.find(lower, word, 1, true) then return true end
    end
    return false
end

local function shortName(obj)
    local ok, n = pcall(function() return obj:GetFName():ToString() end)
    if ok and n and n ~= "" then return n end
    local ok2, full = pcall(function() return obj:GetFullName() end)
    if ok2 and full then return full end
    return ""
end

local function fullName(obj)
    local ok, n = pcall(function() return obj:GetFullName() end)
    if ok and n then return n end
    return shortName(obj)
end

-- Ne masque QUE le composant (ou un acteur lui-meme appele "censor").
-- Ne touche jamais au proprietaire du composant : ce serait le personnage entier.
local function hideObject(obj)
    if not obj or not obj:IsValid() then return end

    local name = shortName(obj)
    if not matches(name) then return end

    local key = fullName(obj)
    if hidden[key] then return end

    local okVis = pcall(function() obj:SetVisibility(false, false) end)
    local okHide = pcall(function() obj:SetHiddenInGame(true, false) end)
    local okActor = false

    local okOwner, owner = pcall(function() return obj:GetOwner() end)
    if okOwner and owner and owner:IsValid() and matches(shortName(owner)) then
        okActor = pcall(function() owner:SetActorHiddenInGame(true) end)
    end

    if okVis or okHide or okActor then
        hidden[key] = true
        log("masque: %s (%s)", key, name)
    else
        log("trouve mais non masque: %s (%s)", key, name)
    end
end

local function scan(firstPass)
    local components = FindAllOf("SceneComponent")
    if not components then
        if firstPass then log("aucun SceneComponent trouve") end
        return
    end

    local found = 0
    for _, comp in ipairs(components) do
        local ok, name = pcall(shortName, comp)
        if ok and matches(name) then
            found = found + 1
            hideObject(comp)
            -- Les acteurs de censure ne sont pas des SceneComponent.
            local okOwner, owner = pcall(function() return comp:GetOwner() end)
            if okOwner and owner and owner:IsValid() and matches(shortName(owner)) then
                hideObject(owner)
            end
        end
    end

    if firstPass then
        log("scan initial: %d SceneComponent, %d correspondance(s)", #components, found)
        if found == 0 then
            -- Diagnostic : on ecrit les noms utiles pour ajuster les mots-cles.
            local f = io.open("NoBlur_recon.txt", "w")
            if f then
                f:write("Composants contenant face/censor/mosaic/blur :\n")
                for _, comp in ipairs(components) do
                    local ok, n = pcall(fullName, comp)
                    if ok and n then
                        local lower = string.lower(n)
                        if string.find(lower, "face", 1, true)
                            or string.find(lower, "censor", 1, true)
                            or string.find(lower, "mosaic", 1, true)
                            or string.find(lower, "blur", 1, true) then
                            f:write(n, "\n")
                        end
                    end
                end
                f:close()
                log("diagnostic ecrit dans NoBlur_recon.txt")
            end
        end
    end
end

-- Cree le journal des la charge du mod.
local f = io.open(LOG_FILE, "w")
if f then f:write("BodyCam NoBlur - RE-UE4SS v4\n") f:close() end

-- Passage initial (les personnages deja presents).
scan(true)

-- Les personnages apparaissant plus tard sont traites a chaque passage.
-- Le handle est conserve dans une variable globale au mod, sinon la boucle
-- peut etre annulee par le ramasse-miettes.
loopHandle = LoopInGameThreadWithDelay(SCAN_DELAY_MS, function() scan(false) end)

-- Les nouveaux composants sont caches des leur construction.
pcall(function()
    NotifyOnNewObject("SceneComponent", function(obj)
        ExecuteInGameThread(function() hideObject(obj) end)
    end)
end)

log("mod charge (scan toutes les %d ms)", SCAN_DELAY_MS)
