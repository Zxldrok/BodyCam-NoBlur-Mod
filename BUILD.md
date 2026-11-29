# Build instructions

Everything needed to rebuild the mod from source is described here. Nothing is compiled by this repository.

## 1. RE-UE4SS v4.0.0 (bundled DLLs)

The Nexus archive contains the **official, unmodified** RE-UE4SS v4.0.0 release files:

- `Files/dwmapi.dll`
- `Files/UE4SS/` (`UE4SS.dll`, `UE4SS-settings.ini`, default mods, `UE4SS_SDK_Backends/`, `LICENSE`)

To obtain or verify them:

1. Go to https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0
2. Download `UE4SS_v4.0.0.zip` (8 758 673 bytes).
3. Extract it. It already contains `dwmapi.dll` and a `ue4ss/` folder — this is exactly what is shipped in `Files/`.
4. Upstream source code: https://github.com/UE4SS-RE/RE-UE4SS/tree/v4.0.0
5. Upstream build instructions: the `README.md` / `docs` in that repository (CMake + C++ toolchain).

The Lua mod source is `no_blur.lua` here. To deploy it manually, copy it to:

```
<game>\Binaries\Win64\ue4ss\Mods\NoBlur\Scripts\main.lua
```

and add `NoBlur : 1` to `<game>\Binaries\Win64\ue4ss\Mods\mods.txt`.

## 2. The PAK data file

`build_updated_mod.py` does **not** patch UnBodycam files. It:

1. reads the current official Bodycam PAKs;
2. extracts four assets;
3. finds the parameters by name in the UE name table (not fixed offsets);
4. writes `0.0` into 13 float values;
5. repacks with repak v0.2.3 as V11 / Oodle, mount `../../../`, path hash seed `0x8A388308`.

### Requirements

- Python 3 (tested with 3.11)
- `repak.exe` v0.2.3 from https://github.com/trumank/repak/releases/tag/v0.2.3
  (licenses: `LICENSE-repak-MIT.txt`, `LICENSE-repak-APACHE.txt`)
- the game installed, with `Content\Paks` readable

### Steps

```powershell
cd <this repository>

# Put repak.exe next to build_updated_mod.py, or point to it:
$env:REPAK_EXE = "C:\path\to\repak.exe"

# Point to your game's Paks folder:
$env:BODYCAM_PAKS_DIR = "C:\...\Bodycam\Bodycam\Content\Paks"

python build_updated_mod.py
```

Output: `pakchunk99-Mods_NoBlur_Updated_P.pak` next to the script, with `repak info` printed at the end.

Expected result:

```
mount point: ../../../
version: V11
compression: Oodle
path hash seed: 8A388308
4 file entries
```

## 3. The installer script

`Installer.bat` is plain text with no build step. It locates the game, copies `dwmapi.dll`,
the `ue4ss\` folder and the PAK, then appends `NoBlur : 1` to an existing `mods.txt`
without replacing other mods. It was tested both on a fresh install and over an
existing UE4SS installation.

## 4. Reassemble the Nexus ZIP

From the prepared staging folder:

```
Installer.bat
INSTALL.txt
LICENSE-UE4SS.txt
Files/
  dwmapi.dll
  pakchunk99-Mods_NoBlur_Updated_P.pak
  UE4SS/...          (official RE-UE4SS v4.0.0 contents, plus Mods/NoBlur/Scripts/main.lua)
```

Compress the **contents** of that folder into `NoBlur_Updated_v1_1.zip`. Do not nest a ZIP inside the ZIP.
