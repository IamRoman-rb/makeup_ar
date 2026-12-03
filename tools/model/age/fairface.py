"""Etiquetas de FairFace (Kärkkäinen y Joo, 2021; CC BY 4.0) para el
estimador de edad del control de edad (docs/ar_engine/AGE_GUARD.md).

El dataset NO está en el repo: se descarga a mano (github.com/joojs/fairface,
versión "padding=0.25") en una carpeta fuera del repo, con esta forma:

  <raíz>/train/*.jpg  <raíz>/val/*.jpg
  <raíz>/fairface_label_train.csv  <raíz>/fairface_label_val.csv

Cada CSV: file,age,gender,race,service_test (la edad viene en rangos).
Atribución obligatoria (CC BY 4.0) en la pantalla de licencias de la app
cuando se publique un modelo entrenado con este set.
"""

from __future__ import annotations

import csv
from dataclasses import dataclass
from pathlib import Path

# Rangos de edad de FairFace, en orden.
AGE_BINS = ("0-2", "3-9", "10-19", "20-29", "30-39", "40-49", "50-59", "60-69", "more than 70")
# El corte del dataset más cercano a 18: "menor de 20" (los tres primeros
# rangos). Personas de 18 y 19 cuentan como menores: es el margen de
# seguridad del control (AGE_GUARD.md).
MINOR_BINS = 3
RACES = ("White", "Black", "Latino_Hispanic", "East Asian", "Southeast Asian", "Indian", "Middle Eastern")


class LabelError(ValueError):
    pass


@dataclass(frozen=True)
class FaceLabel:
    file: str
    age_bin: int  # índice en AGE_BINS
    race: str
    gender: str

    @property
    def minor(self) -> bool:
        return self.age_bin < MINOR_BINS


def parse_row(row: dict, line: int = 0) -> FaceLabel:
    try:
        file, age, race, gender = row["file"].strip(), row["age"].strip(), row["race"].strip(), row["gender"].strip()
    except (KeyError, AttributeError) as e:
        raise LabelError(f"línea {line}: falta la columna {e}") from e
    if not file or ".." in Path(file).parts or Path(file).is_absolute():
        raise LabelError(f"línea {line}: ruta inválida {file!r}")
    if age not in AGE_BINS:
        raise LabelError(f"línea {line}: edad desconocida {age!r}")
    if race not in RACES:
        raise LabelError(f"línea {line}: grupo desconocido {race!r}")
    return FaceLabel(file=file, age_bin=AGE_BINS.index(age), race=race, gender=gender)


def load_labels(csv_path: Path) -> list[FaceLabel]:
    with open(csv_path, newline="", encoding="utf-8") as f:
        return [parse_row(row, i + 2) for i, row in enumerate(csv.DictReader(f))]


def check_outside_repo(root: Path) -> None:
    """Los datos viven fuera del repo (tools/model/CONSENT.md, regla 4)."""
    repo = Path(__file__).resolve().parents[3]
    resolved = root.resolve()
    if resolved == repo or repo in resolved.parents:
        raise LabelError(f"{root} está dentro del repo: los datos van afuera")
