# BodyCam — No Blur / Face Censor Removal (Updated)

Source repository for the Nexus Mods upload **"No Blur / Face Censor Removal - Updated (17 Nov 2026)"**.

Repository URL: https://github.com/Zxldrok/BodyCam-NoBlur-Mod

This mod removes both face-censoring mechanisms in Bodycam build 17/11/2026 (UE 5.5.4):

1. the post-process mosaic/blur (`MIPP_BodycamMosaicEffect`, `MPC_PostProcessMaterialSettings`);
2. the `Censor Face` `StaticMeshComponent` attached to characters.

It is built from the game's **own current assets**. No files from UnBodycam or other face-censor mods were used.

## Downloads

Every release provides **two assets**:

- `NoBlur_Updated_vX_Y.zip` — **automatic**: one-click `Installer.bat` with RE-UE4SS included.
- `NoBlur_Updated_vX_Y_Manual.zip` — **manual**: only the mod files (PAK + `main.lua` + `MANUAL_INSTALL.txt`), for users who already have RE-UE4SS.

Latest release: https://github.com/Zxldrok/BodyCam-NoBlur-Mod/releases/tag/v1.1

## Changelog

- **v1.1** — the game can re-show the `Censor Face` component and re-write post-process
  parameters after a respawn or a map change. The Lua mod now re-applies the hiding every
  2.5 s and on every map load, and re-zeroes runtime material parameters. Verified over two
  consecutive matches with no errors.
- **v1.0** — first build (PAK patch + initial Lua scan).

## Repository contents

| File | Role |
|---|---|
| `Installer.bat` | Plain-text Windows installer script shipped in the Nexus archive. No compiler needed. |
| `no_blur.lua` | Source of the RE-UE4SS Lua mod (shipped as `ue4ss/Mods/NoBlur/Scripts/main.lua`). |
| `recon.lua` | Optional diagnostic script to list component names. |
| `build_updated_mod.py` | Rebuilds the PAK from the current official game files. |
| `INSTALL.txt` | Short user-facing installation notes. |
| `MANUAL_INSTALL.txt` | Instructions for the manual ZIP (mod files only, no UE4SS). |
| `NEXUS_DESCRIPTION.md` | Exact text used on the Nexus mod page. |
| `LICENSE-UE4SS.txt` | MIT license of the bundled RE-UE4SS v4.0.0. |
| `LICENSE-repak-MIT.txt`, `LICENSE-repak-APACHE.txt` | Licenses of `repak` v0.2.3, used at build time. |
| `BUILD.md` | Step-by-step build instructions. |

## Third-party binaries in the Nexus archive

The uploaded ZIP contains:

- `Files/dwmapi.dll` and `Files/UE4SS/UE4SS.dll` — **RE-UE4SS v4.0.0**, MIT licensed,
  built by the upstream project. Source and release: https://github.com/UE4SS-RE/RE-UE4SS
  (tag `v4.0.0`). These are not compiled here; the archive simply redistributes the
  official release zip, unmodified, with its license.
- `Files/pakchunk99-Mods_NoBlur_Updated_P.pak` — generated data file, produced by
  `build_updated_mod.py` (see `BUILD.md`). It contains no executable code.
- `Installer.bat` and the Lua script — plain text, sources included in this repo.

There is no nested archive in the ZIP.


## Credits

- RE-UE4SS by Narknon — MIT — https://github.com/UE4SS-RE/RE-UE4SS
- `repak` by trumank — MIT / Apache-2.0 — https://github.com/trumank/repak

See `BUILD.md` for rebuild steps, `MAINTENANCE.md` for the procedure after a game update, and `INSTALL.txt` for user installation steps.
