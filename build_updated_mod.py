"""Reconstruit le pak no-blur à partir des assets ACTUELS du jeu.

Aucun fichier d'UnBodycam n'est utilisé : les 4 fichiers sont extraits des PAK
officiels puis seules les valeurs numériques sont remplacées par 0.0.
"""

import os
import re
import shutil
import struct
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
REPAK = os.environ.get("REPAK_EXE", os.path.join(HERE, "repak.exe"))
# Set BODYCAM_PAKS_DIR to "<game folder>\Content\Paks" on your machine.
PAKS_DIR = os.environ.get("BODYCAM_PAKS_DIR", "")
OUT_PAK = os.path.join(HERE, "pakchunk99-Mods_NoBlur_Updated_P.pak")
WORK = os.path.join(HERE, "_build_work")
STAGE = os.path.join(WORK, "input")
PATH_HASH_SEED = 2318959368  # 0x8A388308, identique aux paks V11 du jeu

ENTRIES = {
    "mipp_ua": "Bodycam/Content/Mosaic_Pixelization_Material_Pack/Mosaic_Pixelization_Materials/MIPP_BodycamMosaicEffect.uasset",
    "mipp_ue": "Bodycam/Content/Mosaic_Pixelization_Material_Pack/Mosaic_Pixelization_Materials/MIPP_BodycamMosaicEffect.uexp",
    "mpc_ua": "Bodycam/Content/PostProcess/Materials/MPC_PostProcessMaterialSettings.uasset",
    "mpc_ue": "Bodycam/Content/PostProcess/Materials/MPC_PostProcessMaterialSettings.uexp",
}

MIPP_ZERO = [
    "Begin Fade Out",
    "Dilation for Distance check",
    "Distant Pixel Scale",
    "End Fade Out",
    "End Pixel Distance Effect",
    "Max Distance",
    "Near Pixel Scale",
    "Stencil Value",
]
MPC_ZERO = [
    "BlurFadeExponent",
    "BlurRadius",
    "BlurRadiusConstant",
    "LensDistortionDensity",
    "LensDistortionIntensity",
]


def run(cmd):
    return subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)


def find_source_pak(entry):
    for name in sorted(os.listdir(PAKS_DIR)):
        if not name.endswith(".pak") or name.startswith("pakchunk99"):
            continue
        path = os.path.join(PAKS_DIR, name)
        listing = run([REPAK, "list", path]).stdout.decode("utf-8", "ignore").splitlines()
        if entry in listing:
            return path
    raise RuntimeError("Entry introuvable dans les paks du jeu : " + entry)


def extract_all():
    if os.path.isdir(WORK):
        shutil.rmtree(WORK)
    os.makedirs(STAGE, exist_ok=True)
    for key, entry in ENTRIES.items():
        pak = find_source_pak(entry)
        data = run([REPAK, "get", pak, entry]).stdout
        dst = os.path.join(STAGE, *entry.split("/"))
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        with open(dst, "wb") as f:
            f.write(data)
        print(f"extrait  {os.path.basename(entry):45s} <- {os.path.basename(pak)}")


def parse_name_indices(uasset_path, anchor):
    b = open(uasset_path, "rb").read()
    pos = b.find(anchor.encode("ascii"))
    if pos < 0:
        raise RuntimeError("Anchor introuvable : " + anchor)
    p = pos - 4
    names = {}
    i = 0
    while p + 8 < len(b):
        n = struct.unpack_from("<i", b, p)[0]
        if not (1 <= n <= 300) or p + 4 + n + 4 > len(b):
            break
        s = b[p + 4:p + 4 + n]
        if s[-1:] != b"\x00" or not all(32 <= c < 127 for c in s[:-1]):
            break
        names[s[:-1].decode("ascii")] = i
        i += 1
        p += 4 + n + 4
    return names


def patch_floats(uexp_path, indices, names, kind):
    b = bytearray(open(uexp_path, "rb").read())
    print(f"patch    {os.path.basename(uexp_path)}")
    for name in names:
        pat = struct.pack("<i", indices[name])
        off = None
        for m in re.finditer(re.escape(pat), b):
            pos = m.start()
            if kind == "mipp":
                if pos + 13 <= len(b) and b[pos + 8] == 2 and b[pos + 9:pos + 13] == b"\xff\xff\xff\xff":
                    off = pos + 13
                    break
            else:
                if pos >= 6 and b[pos - 6:pos - 4] == b"\x00\x07":
                    off = pos - 4
                    break
        if off is None:
            raise RuntimeError("Paramètre introuvable dans l'uexp : " + name)
        old = struct.unpack_from("<f", b, off)[0]
        struct.pack_into("<f", b, off, 0.0)
        print(f"  {name:30s} @{off:5d}  {old:12g} -> 0")
    with open(uexp_path, "wb") as f:
        f.write(b)


def main():
    if not PAKS_DIR or not os.path.isdir(PAKS_DIR):
        raise RuntimeError("Set BODYCAM_PAKS_DIR to the game's Content\\Paks folder")
    if not os.path.isfile(REPAK):
        raise RuntimeError("repak.exe manquant à côté du script")

    extract_all()

    mipp_ua = os.path.join(STAGE, *ENTRIES["mipp_ua"].split("/"))
    mipp_ue = os.path.join(STAGE, *ENTRIES["mipp_ue"].split("/"))
    mpc_ua = os.path.join(STAGE, *ENTRIES["mpc_ua"].split("/"))
    mpc_ue = os.path.join(STAGE, *ENTRIES["mpc_ue"].split("/"))

    patch_floats(mipp_ue, parse_name_indices(mipp_ua, "Begin Fade Out"), MIPP_ZERO, "mipp")
    patch_floats(mpc_ue, parse_name_indices(mpc_ua, "BlurFadeExponent"), MPC_ZERO, "mpc")

    built = run([
        REPAK, "pack",
        "-m", "../../../",
        "--version", "V11",
        "--compression", "Oodle",
        "-p", str(PATH_HASH_SEED),
        STAGE,
    ]).stdout.decode("utf-8", "ignore").strip()
    print(built)

    packed = os.path.join(WORK, "input.pak")
    shutil.copy2(packed, OUT_PAK)
    print("\nPAK prêt :", OUT_PAK)
    print(run([REPAK, "info", OUT_PAK]).stdout.decode("utf-8", "ignore"))


if __name__ == "__main__":
    main()
