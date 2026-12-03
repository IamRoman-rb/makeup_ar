"""Elige el umbral del control de edad con la validación de FairFace y
escribe age_estimator.json (va junto al .tflite en los assets del plugin).

Uso:  python tools/model/age/evaluate_age.py --data <fairface> --weights <age_float.pt> --out <age_estimator.json>

Bloquea al menos --recall (0,95) de los menores de 20 e informa los adultos
bloqueados por rango y por grupo. Revisar el reporte antes de publicar: si
un grupo tiene muchos más adultos bloqueados, el modelo hereda un sesgo.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from age_model import AgeNet, minor_probability  # noqa: E402
from fairface import MINOR_BINS, check_outside_repo, load_labels  # noqa: E402
from threshold import choose_threshold, report  # noqa: E402
from train_age import FairFaceDataset  # noqa: E402


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--data", type=Path, required=True)
    parser.add_argument("--weights", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--recall", type=float, default=0.95)
    args = parser.parse_args()
    check_outside_repo(args.data)
    labels = load_labels(args.data / "fairface_label_val.csv")
    model = AgeNet()
    model.load_state_dict(torch.load(args.weights, map_location="cpu"))
    model.eval()
    loader = torch.utils.data.DataLoader(FairFaceDataset(args.data, labels, False), batch_size=256)
    scores = []
    with torch.no_grad():
        for image, _, _ in loader:
            scores.append(minor_probability(model(image)).numpy())
    scores = np.concatenate(scores)
    bins = np.array([label.age_bin for label in labels])
    groups = np.array([label.race for label in labels])
    threshold = choose_threshold(scores, bins < MINOR_BINS, args.recall)
    result = report(scores, bins, groups, threshold)
    result["recall_target"] = args.recall
    args.out.write_text(json.dumps(result, indent=2, ensure_ascii=False), encoding="utf-8")
    print(json.dumps(result, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
