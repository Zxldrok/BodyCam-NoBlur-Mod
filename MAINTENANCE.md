# Maintenance après une mise à jour du jeu

Ce mod dépend de deux choses : les **assets du jeu** (PAK) et les **noms de composants/paramètres** (Lua). Une mise à jour du jeu peut casser l'un ou l'autre. Procédure à suivre à chaque nouvelle build.

---

## 1. Vérifier ce qui a changé

1. Relancer le jeu **sans mod** une fois (ou temporairement retirer le PAK `pakchunk99-Mods_NoBlur_Updated_P.pak`).
2. Noter la nouvelle build et la version UE (ex. `17/11/2026`, UE `5.5.4`).
3. Regarder `repak info` sur un PAK officiel dans `Content\Paks` : version du PAK, compression, mount point, path hash seed.
   Si ces valeurs changent, il faut adapter les arguments de `repak pack` dans `build_updated_mod.py`.

## 2. Reconstruire le PAK

```powershell
$env:REPAK_EXE = "C:\path\to\repak.exe"
$env:BODYCAM_PAKS_DIR = "C:\...\Bodycam\Bodycam\Content\Paks"
python build_updated_mod.py
```

Le script cherche les paramètres **par leur nom** dans la table de noms des `.uasset`. Si un paramètre a été renommé, il s'arrête avec `Paramètre introuvable dans l'uexp : <nom>` :

1. Extraire le nouvel `.uasset` et lire sa table de noms.
2. Mettre à jour `MIPP_ZERO` / `MPC_ZERO` au début du script.
3. Relancer jusqu'à ce que les 13 valeurs soient patchées.

Contrôle attendu : `mount point: ../../../`, `version: V11`, `compression: Oodle`, `path hash seed: 8A388308`, 4 entrées.

## 3. Vérifier les noms de composants (Lua)

1. Copier `recon.lua` en `ue4ss\Mods\NoBlur\Scripts\main.lua`, lancer le jeu, faire un match.
2. Lire `comp_names.txt` / `NoBlur_recon.txt` dans `Binaries\Win64`.
3. Si `Censor Face` a changé de nom, mettre à jour `KEYWORDS` en tête de `no_blur.lua`.
4. Remettre le vrai `no_blur.lua` en place.

## 4. Tester

1. Redémarrer le jeu pour charger le nouveau Lua.
2. Enchaîner **deux matchs** sans quitter le jeu.
3. Vérifier `NoBlur_log.txt` : en-tête `v1.1`, lignes `masque: ... Censor Face`, aucune erreur dans `UE4SS.log`.

## 5. Régénérer les deux archives

Chaque release fournit **deux fichiers**. Incrémenter la version partout (`no_blur.lua`, `Installer.bat`, `INSTALL.txt`, `MANUAL_INSTALL.txt`, docs, notes de release).

```powershell
# Automatique : dossier NexusPackage (Installer.bat + Files\...)
Compress-Archive -Path "NexusPackage\*" -DestinationPath "NoBlur_Updated_vX_Y.zip" -CompressionLevel Optimal

# Manuel : uniquement PAK + main.lua + MANUAL_INSTALL.txt
Compress-Archive -Path "_manual_stage\*" -DestinationPath "NoBlur_Updated_vX_Y_Manual.zip" -CompressionLevel Optimal
```

Vérifier : `zipfile.testzip()`, aucune archive imbriquée, et calculer les SHA-256 pour les notes de release.

## 6. Publier

1. `git add --all && git commit -m "Support <nouvelle build>" && git push origin main`
2. `gh release create vX_Y --title "..." --notes-file RELEASE_NOTES.md <zip auto> <zip manuel>`
3. Nexus : uploader les fichiers, mettre la version et la game version, mettre à jour la description et le texte d'AI disclosure si le contenu généré change. Garder le tag `AI-Generated Content` et les permissions `Ask Me`.
4. Si le support Nexus demande une revue, le lien `BUILD.md` et la release GitHub sont déjà publics.

## Rappels

- Ne jamais repartir d'un PAK d'un autre mod (notamment UnBodycam) : toujours reconstruire depuis les assets officiels.
- Le PAK est client-side : aucun effet serveur.
- Les DLL UE4SS ne sont pas compilées ici : ce sont les fichiers officiels non modifiés de la release v4.0.0.
- Garder une copie des logs de la build précédente pour comparer en cas de régression.
