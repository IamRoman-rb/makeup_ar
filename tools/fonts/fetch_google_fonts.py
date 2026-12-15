"""Empaqueta en la app las fuentes de la marca (Inter y Playfair Display).

La app no las baja de Google al arrancar (GoogleFonts.config.allowRuntimeFetching
= false en main.dart): las lee de assets/google_fonts/. Este script baja los
mismos archivos que bajaría el paquete google_fonts, con la URL y el SHA-256
que trae su código (pub cache), y los verifica. Licencia SIL OFL 1.1: el texto
va al lado (OFL-Inter.txt, OFL-PlayfairDisplay.txt) y main.dart lo registra en
"Licencias de terceros".

Uso:
  python tools/fonts/fetch_google_fonts.py          # baja lo que falte
  python tools/fonts/fetch_google_fonts.py --check  # verifica lo versionado

Si se usa un peso nuevo (FontWeight) en la app, agregarlo a WEIGHTS.
"""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "google_fonts"
PUBSPEC_LOCK = ROOT / "pubspec.lock"

# Familia en google_fonts → (método Dart, parte del paquete, carpeta en google/fonts).
FAMILIES = {
    "Inter": ("inter", "part_i.dart", "inter"),
    "PlayfairDisplay": ("playfairDisplay", "part_p.dart", "playfairdisplay"),
}
# Pesos que usa la app (FontWeight.normal/w500/w600/bold y el TextTheme de Material).
WEIGHTS = {400: "Regular", 500: "Medium", 600: "SemiBold", 700: "Bold"}
OFL_URL = "https://raw.githubusercontent.com/google/fonts/main/ofl/{folder}/OFL.txt"


def google_fonts_dir() -> Path:
    lock = PUBSPEC_LOCK.read_text(encoding="utf-8")
    m = re.search(r"\n  google_fonts:\n(?:.*\n)*?    version: \"([^\"]+)\"", lock)
    if not m:
        sys.exit("google_fonts no está en pubspec.lock")
    version = m.group(1)
    cache = os.environ.get("PUB_CACHE") or (
        os.path.join(os.environ["LOCALAPPDATA"], "Pub", "Cache") if os.name == "nt" else os.path.expanduser("~/.pub-cache")
    )
    path = Path(cache) / "hosted" / "pub.dev" / f"google_fonts-{version}"
    if not path.is_dir():
        sys.exit(f"no está {path}: corré flutter pub get")
    return path


def variants(package: Path, method: str, part: str) -> dict[int, tuple[str, int]]:
    """Peso normal (no itálica) → (sha256, largo), leídos del método de la familia."""
    source = (package / "lib" / "src" / "google_fonts_parts" / part).read_text(encoding="utf-8")
    start = source.index(f"static TextStyle {method}(")
    end = source.index("static TextTheme", start)
    block = source[start:end]
    found: dict[int, tuple[str, int]] = {}
    pattern = re.compile(
        r"fontWeight: FontWeight\.w(\d+),\s*fontStyle: FontStyle\.normal,\s*\): GoogleFontsFile\(\s*'([0-9a-f]{64})',\s*(\d+),"
    )
    for weight, digest, length in pattern.findall(block):
        found[int(weight)] = (digest, int(length))
    return found


def fetch(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": "font-fetch"})
    with urllib.request.urlopen(request, timeout=60) as response:
        return response.read()


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="solo verificar, sin bajar nada")
    args = parser.parse_args()

    package = google_fonts_dir()
    OUT.mkdir(parents=True, exist_ok=True)
    problems = []
    for family, (method, part, folder) in FAMILIES.items():
        available = variants(package, method, part)
        for weight, name in WEIGHTS.items():
            if weight not in available:
                problems.append(f"{family} no tiene peso {weight} en google_fonts")
                continue
            digest, length = available[weight]
            target = OUT / f"{family}-{name}.ttf"
            if target.exists():
                data = target.read_bytes()
                if hashlib.sha256(data).hexdigest() == digest and len(data) == length:
                    continue
                if args.check:
                    problems.append(f"{target.name} no coincide con google_fonts")
                    continue
            elif args.check:
                problems.append(f"falta {target.name}")
                continue
            data = fetch(f"https://fonts.gstatic.com/s/a/{digest}.ttf")
            if hashlib.sha256(data).hexdigest() != digest or len(data) != length:
                problems.append(f"{target.name}: hash o largo distinto al esperado")
                continue
            target.write_bytes(data)
            print(f"bajado {target.name} ({length} bytes)")
        license_file = OUT / f"OFL-{family}.txt"
        if not license_file.exists():
            if args.check:
                problems.append(f"falta {license_file.name}")
            else:
                license_file.write_bytes(fetch(OFL_URL.format(folder=folder)))
                print(f"bajado {license_file.name}")

    if problems:
        print("\n".join(problems))
        return 1
    print(f"fuentes al día en {OUT.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
