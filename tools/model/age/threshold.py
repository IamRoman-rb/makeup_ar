"""Umbral del control de edad y reporte de errores por grupo (solo numpy).

El modelo da P(menor de 20). El umbral se elige para que al menos [recall]
de los menores de la validación queden bloqueados; el costo son los adultos
bloqueados por error, que se informan por rango de edad y por grupo
(FairFace viene balanceado por grupo: un sesgo se ve acá).
"""

from __future__ import annotations

import numpy as np

from fairface import AGE_BINS, MINOR_BINS


def choose_threshold(scores: np.ndarray, minor: np.ndarray, recall: float = 0.95) -> float:
    """El umbral más alto con el que se bloquea al menos [recall] de los
    menores (score >= umbral bloquea)."""
    scores = np.asarray(scores, dtype=float)
    minor = np.asarray(minor, dtype=bool)
    if not minor.any():
        raise ValueError("no hay menores en la validación")
    if not 0.0 < recall <= 1.0:
        raise ValueError("recall en (0, 1]")
    minor_scores = np.sort(scores[minor])
    # Hay que dejar pasar a lo sumo floor((1 - recall) · n) menores.
    allowed = int(np.floor((1.0 - recall) * len(minor_scores) + 1e-9))
    return float(minor_scores[allowed])


def report(scores: np.ndarray, age_bins: np.ndarray, groups: np.ndarray, threshold: float) -> dict:
    """Bloqueados por rango de edad, y menores dejados pasar y adultos
    bloqueados por grupo."""
    scores = np.asarray(scores, dtype=float)
    age_bins = np.asarray(age_bins, dtype=int)
    groups = np.asarray(groups)
    blocked = scores >= threshold
    minor = age_bins < MINOR_BINS

    def rate(mask: np.ndarray) -> float | None:
        return float(blocked[mask].mean()) if mask.any() else None

    by_age = {AGE_BINS[i]: rate(age_bins == i) for i in range(len(AGE_BINS))}
    by_group = {}
    for group in sorted(set(groups.tolist())):
        in_group = groups == group
        minors_blocked = rate(in_group & minor)
        by_group[group] = {
            "minors_missed": None if minors_blocked is None else 1.0 - minors_blocked,
            "adults_blocked": rate(in_group & ~minor),
            "adults_20_29_blocked": rate(in_group & (age_bins == MINOR_BINS)),
        }
    return {
        "threshold": threshold,
        "minors_blocked": rate(minor),
        "adults_blocked": rate(~minor),
        "blocked_by_age": by_age,
        "by_group": by_group,
    }
