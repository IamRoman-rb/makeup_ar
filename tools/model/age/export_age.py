"""Exporta el estimador de edad a LiteRT (age_estimator.tflite).

Uso:  python tools/model/age/export_age.py --weights <age_float.pt> --out age_estimator.tflite

Entrada NHWC [0,1] de 112² (la que arma el motor); salidas: [1] P(menor de
20) y [9] probabilidades de los rangos. Usa ai-edge-torch (Apache 2.0),
como export.py. El .tflite y el age_estimator.json de evaluate_age.py van a
packages/makeup_engine/android/src/main/assets/makeup_engine/models/.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

import torch
from torch import nn

sys.path.insert(0, str(Path(__file__).resolve().parent))
from age_model import INPUT_SIZE, AgeNet  # noqa: E402
from fairface import MINOR_BINS  # noqa: E402


class WrappedForEngine(nn.Module):
    def __init__(self, model: AgeNet):
        super().__init__()
        self.model = model

    def forward(self, image_nhwc: torch.Tensor):
        probabilities = torch.softmax(self.model(image_nhwc.permute(0, 3, 1, 2)), dim=-1)
        return probabilities[:, :MINOR_BINS].sum(dim=-1, keepdim=True), probabilities


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--weights", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    import ai_edge_torch  # noqa: PLC0415 (solo para exportar)

    model = AgeNet()
    model.load_state_dict(torch.load(args.weights, map_location="cpu"))
    wrapped = WrappedForEngine(model.eval())
    sample = (torch.rand(1, INPUT_SIZE, INPUT_SIZE, 3),)
    ai_edge_torch.convert(wrapped, sample).export(str(args.out))
    print(f"escrito {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
