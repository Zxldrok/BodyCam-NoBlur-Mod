# No Blur / Face Censor Removal — v1.1

**Latest supported game version:** Bodycam build **17 Nov 2026** (Unreal Engine **5.5.4**).
Tested in-game on **29 Nov 2026** against that build. No support for older or newer builds is claimed.

Each release ships **two assets**: an automatic (one-click) version and a manual version containing only the mod files.

| Asset | Contents | SHA-256 |
|---|---|---|
| `NoBlur_Updated_v1_1.zip` | Automatic: `Installer.bat`, RE-UE4SS v4.0.0 included, PAK, Lua, licenses, `SOURCE_AND_BUILD.txt` | `4c4310eb9fe5f1ada9616788345f224be959502c7c91afaf77861b53788ff7d4` |
| `NoBlur_Updated_v1_1_Manual.zip` | Manual: **only the mod files** — PAK + `main.lua` + `MANUAL_INSTALL.txt` (no UE4SS, no installer) | `fe29a165ecde2c5d24d0cf91e28ad75bd1798d7d8292a47b40d4fa1c4da41594` |

---

## What it does

Bodycam censors faces in two separate ways. This mod removes both:

1. **Post-process mosaic / blur** — driven by `MIPP_BodycamMosaicEffect` and
   `MPC_PostProcessMaterialSettings`.
2. **The `Censor Face` StaticMeshComponent** attached to player and showcase characters.

A V11/Oodle PAK patches **13 float parameters to `0.0`** using the game's **own current assets**:

- `MIPP_BodycamMosaicEffect.uexp` (8 values): `Begin Fade Out`, `End Fade Out`, `Max Distance`,
  `Near Pixel Scale`, `Distant Pixel Scale`, `End Pixel Distance Effect`,
  `Dilation for Distance check`, `Stencil Value`
- `MPC_PostProcessMaterialSettings.uexp` (5 values): `BlurFadeExponent`, `BlurRadius`,
  `BlurRadiusConstant`, `LensDistortionIntensity`, `LensDistortionDensity`

A small RE-UE4SS Lua mod hides **only** the `Censor Face` component — never the whole character.

## Changelog

### v1.1 (current)

The game can re-show the `Censor Face` component and re-write post-process parameters after a
respawn or a map change, which made the blur come back after the first match in v1.0.

- The hiding is now **re-applied on every 2.5 s scan** and immediately on every map load.
- Runtime material parameters are **re-zeroed on every scan**.
- Verified over **two consecutive matches / two map changes**: no blur coming back, no Lua errors.
  Logs showed **84 `Censor Face` components re-hidden** across the session.

### v1.0

First build: PAK patch + initial Lua scan. Had the regression described above.

## Two versions — which one to choose

- **Automatic (`NoBlur_Updated_v1_1.zip`)** — recommended. Double-click `Installer.bat`: it finds the game, installs RE-UE4SS if needed, adds the mod and disables the stale UnBodycam PAK. Full details below.
- **Manual (`NoBlur_Updated_v1_1_Manual.zip`)** — for users who already have RE-UE4SS and want **only the mod files**. It contains exactly three files: `pakchunk99-Mods_NoBlur_Updated_P.pak`, `main.lua` and `MANUAL_INSTALL.txt`. No DLLs, no installer, no licenses folder.

### Manual installation (already have RE-UE4SS)

1. Close the game.
2. Copy `pakchunk99-Mods_NoBlur_Updated_P.pak` to `<game>\Content\Paks\`.
3. Rename any old `pakchunk99-Mods_UnBodycam_P.pak` to `...disabled`.
4. Copy `main.lua` to `<game>\Binaries\Win64\ue4ss\Mods\NoBlur\Scripts\main.lua`.
5. Add the line `NoBlur : 1` to `<game>\Binaries\Win64\ue4ss\Mods\mods.txt` (keep the other lines).
6. Launch the game. Check `NoBlur_log.txt` for `v1.1` and `masque: ... Censor Face`.

Full bilingual instructions are inside the manual ZIP (`MANUAL_INSTALL.txt`) and in the repository.

### Automatic installation (3 steps)

1. **Close the game.**
2. Extract `NoBlur_Updated_v1_1.zip` anywhere and double-click **`Installer.bat`**.
3. Launch the game. The blur on faces should be gone.

The installer finds the game automatically, installs RE-UE4SS v4.0.0 if needed, adds the
`NoBlur` Lua mod, and renames the stale UnBodycam PAK to `.disabled`.

If the game is in an unusual folder, the installer asks for it — you can also drag the game
folder onto `Installer.bat`. If you already use UE4SS, your `UE4SS.dll` and settings are kept;
only `ue4ss\Mods\NoBlur` is added and `NoBlur : 1` is appended to your existing `mods.txt`.

## Requirements

- Bodycam, build **17 Nov 2026** (UE 5.5.4), Windows PC.
- **RE-UE4SS v4.0.0 is included** in the archive (MIT license, `LICENSE-UE4SS.txt`).
  Nothing else to download.
- Client-side only. No server-side effect.

## Verification / troubleshooting

- `Bodycam\Binaries\Win64\ue4ss\UE4SS.log` must be fresh and show `Starting Lua mod 'NoBlur'`.
- `Bodycam\Binaries\Win64\NoBlur_log.txt` must start with
  `BodyCam NoBlur - RE-UE4SS v4 - v1.1` and contain lines like
  `[NoBlur] masque: .../Bodycam_Player_C_....Censor Face`.
- `NoBlur_recon.txt` lists candidate components if the first scan finds no match; add the real
  name to `KEYWORDS` in `main.lua` if a future build renames it.
- `NoBlur_materials.txt` lists material instances found at startup (it can be empty because the
  match materials are not loaded yet).

## Scope and compatibility

- Client-side only. Other players need the mod to see the effect on your face.
- The PAK is built from the **current official game files**. It must be rebuilt after a game
  update that renames or changes those parameters. The rebuild script is public here.
- This is **not** a derivative of UnBodycam. None of its files were used as a base.
- AnkerGames assets are not included; the PAK only contains small patched copies of two current
  game assets. Unofficial mod, not affiliated with AnkerGames.
- Injection mods (UE4SS / `dwmapi.dll`) can be blocked or kick you on some servers.

## Source and build steps

- Repository: https://github.com/Zxldrok/BodyCam-NoBlur-Mod
- Step-by-step build: https://github.com/Zxldrok/BodyCam-NoBlur-Mod/blob/main/BUILD.md
- `Installer.bat`, `no_blur.lua`, `MANUAL_INSTALL.txt` and `build_updated_mod.py` are plain-text sources in this repo.
- The manual ZIP is rebuilt from the same PAK and the same `no_blur.lua` as the automatic ZIP; only the delivery method differs.
- The PAK is a data-only file generated from the game's own assets; it contains no executable code.
- The only compiled binaries in the ZIP are the **unmodified official RE-UE4SS v4.0.0**
  release files: https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0
- No code was compiled for this project, and the ZIP contains no nested archives.

## AI disclosure (Nexus Mods policy, 03/11/2026)

- **AI tools used:** OpenCode harness with the `Big Pickle` model.
- **AI output present in the final files:** `Installer.bat`, `main.lua`, `INSTALL.txt`,
  `build_updated_mod.py` and the mod page text. The PAK was generated by running the script
  against the game's own assets.
- **Third-party code:** RE-UE4SS and `repak` are open-source tools, not AI-generated.
- **Human contribution:** the author chose the approach, installed and launched the mod,
  inspected the logs, reported the regression and confirmed the fix across two consecutive matches.
- Development date: 29/11/2026, against game build 17/11/2026.

## Credits

- RE-UE4SS v4.0.0 by Narknon — MIT — https://github.com/UE4SS-RE/RE-UE4SS
- `repak` v0.2.3 by trumank — MIT / Apache-2.0 — https://github.com/trumank/repak
- Thanks to the tester who confirmed the result in-game.
