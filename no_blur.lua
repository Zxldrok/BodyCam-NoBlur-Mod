-- BodyCam - NoBlur (RE-UE4SS v4) - v1.1
-- Retire le carre / flou de censure devant le visage des personnages.
-- v1.1 : re-applique le masquage a chaque scan et remet a zero les parametres
--        post-process apres chaque changement de map / respawn.
-- Installation : Binaries/Win64/ue4ss/Mods/NoBlur/Scripts/main.lua

local KEYWORDS = { "censor", "censorface", "facecensor", "faceblur", "facemosaic" }
local SCAN_DELAY_MS = 2500
local LOG_FILE = "NoBlur_log.txt"

local MIPP_ZERO = {
    "Begin Fade Out", "End Fade Out", "Max Distance", "Near Pixel Scale",
    "Distant Pixel Scale", "End Pixel Distance Effect",
    "Dilation for Distance check", "Stencil Value",
}
local MPC_ZERO = {
    "BlurFadeExponent", "BlurRadius", "BlurRadiusConstant",
    "LensDistortionIntensity", "LensDistortionDensity",
}

local hidden = {}
local logged = {}
local runtimeLogged = false
local loopHandle

local okUE, UEHelpers = pcall(require, "UEHelpers")
local function fname(name)
    if okUE and UEHelpers and UEHelpers.FindOrAddFName then
        return UEHelpers.FindOrAddFName(name)
    end
    return name
end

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
-- v1.1 : on re-applique a chaque scan, car le jeu peut re-afficher le composant.
local function hideObject(obj)
    if not obj or not obj:IsValid() then return end

    local name = shortName(obj)
    if not matches(name) then return end

    local key = fullName(obj)
    local wasHidden = hidden[key] == true

    local okVis = pcall(function() obj:SetVisibility(false, false) end)
    local okHide = pcall(function() obj:SetHiddenInGame(true, false) end)
    local okActor = false

    local okOwner, owner = pcall(function() return obj:GetOwner() end)
    if okOwner and owner and owner:IsValid() and matches(shortName(owner)) then
        okActor = pcall(function() owner:SetActorHiddenInGame(true) end)
    end

    if okVis or okHide or okActor then
        hidden[key] = true
        if not wasHidden then
            logged[key] = true
            log("masque: %s (%s)", key, name)
        end
    elseif not wasHidden then
        log("trouve mais non masque: %s (%s)", key, name)
    end
end

-- v1.1 : les valeurs des materiaux peuvent etre re-ecrites par le jeu au
-- chargement d'une map. On les remet a 0 sur les instances runtime.
local function zeroPostProcess()
    local mpc = FindAllOf("MaterialParameterCollectionInstance")
    local mid = FindAllOf("MaterialInstanceDynamic")
    local nmpc = mpc and #mpc or 0
    local nmid = mid and #mid or 0
    local applied = 0

    if mpc then
        for _, inst in ipairs(mpc) do
            for _, param in ipairs(MPC_ZERO) do
                local ok = pcall(function()
                    inst:SetScalarParameterValue(fname(param), 0.0)
                end)
                if ok then applied = applied + 1 end
            end
        end
    end

    if mid then
        for _, mat in ipairs(mid) do
            for _, param in ipairs(MIPP_ZERO) do
                local ok = pcall(function()
                    mat:SetScalarParameterValue(fname(param), 0.0)
                end)
                if ok then applied = applied + 1 end
            end
        end
    end

    if not runtimeLogged then
        log("post-process: %d collection(s), %d instance(s), %d parametre(s) re-appliques",
            nmpc, nmid, applied)
        local f = io.open("NoBlur_materials.txt", "w")
        if f then
            f:write("MaterialParameterCollectionInstance:\n")
            if mpc then
                for _, inst in ipairs(mpc) do
                    local ok, n = pcall(fullName, inst)
                    if ok then f:write(n, "\n") end
                end
            end
            f:write("\nMaterialInstanceDynamic:\n")
            if mid then
                for _, mat in ipairs(mid) do
                    local ok, n = pcall(fullName, mat)
                    if ok then f:write(n, "\n") end
                end
            end
            f:close()
            log("diagnostic materiaux ecrit dans NoBlur_materials.txt")
        end
        runtimeLogged = true
    end
end

local function scan(firstPass)
    local components = FindAllOf("SceneComponent")
    if not components then
        if firstPass then log("aucun SceneComponent trouve") end
    else
        local found = 0
        for _, comp in ipairs(components) do
            local ok, name = pcall(shortName, comp)
            if ok and matches(name) then
                found = found + 1
                hideObject(comp)
                local okOwner, owner = pcall(function() return comp:GetOwner() end)
                if okOwner and owner and owner:IsValid() and matches(shortName(owner)) then
                    hideObject(owner)
                end
            end
        end
        if firstPass then
            log("scan initial: %d SceneComponent, %d correspondance(s)", #components, found)
            if found == 0 then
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

    zeroPostProcess()
end

local f = io.open(LOG_FILE, "w")
if f then f:write("BodyCam NoBlur - RE-UE4SS v4 - v1.1\n") f:close() end

scan(true)
loopHandle = LoopInGameThreadWithDelay(SCAN_DELAY_MS, function() scan(false) end)

pcall(function()
    NotifyOnNewObject("SceneComponent", function(obj)
        ExecuteInGameThread(function() hideObject(obj) end)
    end)
end)

-- Re-scan des que la map change, sans attendre le prochain tick du timer.
pcall(function()
    RegisterLoadMapPostHook(function(_Engine, _World)
        ExecuteInGameThread(function() scan(true) end)
    end)
end)

log("mod charge v1.1 (scan toutes les %d ms)", SCAN_DELAY_MS)
