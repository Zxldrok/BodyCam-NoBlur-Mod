-- BodyCam - reconnaissance des composants (RE-UE4SS)
-- Écrit comp_names.txt dans le dossier d'exécution du jeu.
-- Objectif : trouver le nom exact du composant qui masque le visage.

local seen = {}
local f = io.open("comp_names.txt", "w")

if f then
    f:write("BodyCam component recon\n")
    local components = FindAllOf("SceneComponent")
    if components then
        for _, comp in ipairs(components) do
            local ok, name = pcall(function() return comp:GetFullName() end)
            if ok and name and not seen[name] then
                seen[name] = true
                f:write(name, "\n")
            end
        end
    end
    f:close()
    print(string.format("[Recon] %d components written to comp_names.txt\n", #seen))
else
    print("[Recon] cannot open comp_names.txt\n")
end
