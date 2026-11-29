# No Blur / Face Censor Removal — Updated (build 17 Nov 2026)

## Short description
Removes the face mosaic/blur and the `Censor Face` mesh on player characters in the current Bodycam build (UE 5.5.4, 17/11/2026). Built from the game's own assets, not from UnBodycam.

---

## About this mod

Bodycam censors faces in two separate ways:

1. a **post-process mosaic/blur** driven by `MIPP_BodycamMosaicEffect` and `MPC_PostProcessMaterialSettings`;
2. a small **static mesh component named `Censor Face`** attached to player/showcase characters.

This mod removes both:

- a V11/Oodle PAK patches **13 float parameters to `0.0`** in two current assets:
  - `MIPP_BodycamMosaicEffect.uexp`: `Begin Fade Out`, `End Fade Out`, `Max Distance`, `Near Pixel Scale`, `Distant Pixel Scale`, `End Pixel Distance Effect`, `Dilation for Distance check`, `Stencil Value`
  - `MPC_PostProcessMaterialSettings.uexp`: `BlurFadeExponent`, `BlurRadius`, `BlurRadiusConstant`, `LensDistortionIntensity`, `LensDistortionDensity`
- a small **RE-UE4SS Lua mod** hides the `Censor Face` `StaticMeshComponent` on characters (initial scan + 3 s scan + `NotifyOnNewObject` hook). It never hides the whole character.

Verified in-game on 29/11/2026: no more blur on faces.

Related Nexus mods exist (`Faces Uncensored`, `FaceBlurRemoval`). This upload is an
**independent rebuild** for the current game build; it does not reuse or modify their files.

## Requirements

- Bodycam — game build **17/11/2026** (UE 5.5.4)
- **RE-UE4SS v4.0.0 is included** in the archive (MIT license: `LICENSE-UE4SS.txt`).
  Nothing else to download.

## Installation (3 steps)

1. **Close the game.**
2. Extract the archive anywhere, then double-click **`Installer.bat`**.
   It automatically finds the game, installs UE4SS if needed, adds the `NoBlur` mod,
   and disables the old UnBodycam PAK.
3. Launch the game. The blur on faces should be gone.

If the game is in an unusual folder, the installer asks you for it — or you can simply
drag the game folder onto `Installer.bat`.

Already using UE4SS? The installer keeps your `UE4SS.dll` and settings; it only adds
`ue4ss\Mods\NoBlur` and appends `NoBlur : 1` to your existing `mods.txt`.

## Verification / troubleshooting

- `Bodycam\Binaries\Win64\ue4ss\UE4SS.log` — must be fresh and show `Starting Lua mod 'NoBlur'`.
- `Bodycam\Binaries\Win64\NoBlur_log.txt` — must contain lines like:
  ```
  [NoBlur] masque: .../BP_BC_ShowCase_C_0.Censor Face
  [NoBlur] masque: .../Bodycam_Player_C_2147480839.Censor Face
  ```
- If nothing is hidden, open `NoBlur_recon.txt` (written in `Binaries\Win64` on the first scan when no match is found) and add the real component name to `KEYWORDS` at the top of `main.lua`.
- The line `aucun SceneComponent trouve` in `NoBlur_log.txt` at startup is normal: the mod loads before the map is populated; the periodic scan and the new-object hook take over.

## Scope and compatibility

- Client-side only. No server-side effect.
- The PAK is built from the **current** official game files. It will need rebuilding after a game update that renames/changes those parameters. The rebuild script is not bundled in this download; contact me if a future game build breaks it.
- This is **not** a derivative of UnBodycam. None of its files were used as a base.

## Credits and permissions

- RE-UE4SS v4.0.0 by Narknon — MIT License — https://github.com/UE4SS-RE/RE-UE4SS (included; license in `LICENSE-UE4SS.txt`)
- The PAK was generated with `repak` v0.2.3 by trumank — https://github.com/trumank/repak (tool not bundled with this download).
- Game assets belong to AnkerGames. This mod is unofficial and not affiliated with them.

## AI disclosure (required on Nexus Mods since 03/11/2026)

- **AI tools used:** OpenCode harness with the `Big Pickle` model.
- **AI output present in the final files:** `Installer.bat`, `main.lua` and `INSTALL.txt`. The PAK and this page description were also produced with AI assistance during development; the rebuild script itself is not bundled in the download. RE-UE4SS is third-party MIT code, not AI-generated.
- **Human/developer contribution:** the user chose the approach, installed and launched the mod, and confirmed in-game that the face blur was removed. Iteration was based on real game logs and asset inspection.
- **Development history:** the PAK patch and Lua script were iterated on 29/11/2026 against build 17/11/2026; version 1.0 is the first published result.

---

## Version française

Retire la mosaïque/flou post-process **et** le petit mesh `Censor Face` collé au visage des personnages.

**Installation :** fermer le jeu → extraire l'archive → double-cliquer sur `Installer.bat` → lancer le jeu. UE4SS v4.0.0 est inclus dans l'archive. Si le jeu est dans un dossier inhabituel, le script le demande (ou glisse le dossier du jeu sur le .bat).

**Vérification :** `NoBlur_log.txt` doit contenir `masque: ... Censor Face`.

**Attention :** mod client-side, à refaire après une mise à jour du jeu. Pas de fichiers d'UnBodycam utilisés.
