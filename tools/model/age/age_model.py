"""Estimador de edad: MobileNetV3-Small (el mismo de student.py, sin pesos
preentrenados) con un cabezal de rangos de edad de FairFace.

Entrada: recorte RGB [0,1] de INPUT_SIZE² centrado en la cara (el que arma
el motor: studio/age_crop.cpp). Salida: logits de los 9 rangos (AGE_BINS).
P(menor de 20) = suma del softmax de los MINOR_BINS primeros.
"""

from __future__ import annotations

import sys
from pathlib import Path

import torch
from torch import nn

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from student import SMALL_BLOCKS, ConvBnAct, InvertedResidual, _divisible  # noqa: E402

from fairface import AGE_BINS, MINOR_BINS  # noqa: E402

INPUT_SIZE = 112  # engine_config.h: kAgeInputSize


class AgeNet(nn.Module):
    def __init__(self, width: float = 0.75, dropout: float = 0.2):
        super().__init__()
        channels = _divisible(16 * width)
        layers: list[nn.Module] = [ConvBnAct(3, channels, 3, 2, act="hswish")]
        for kernel, expanded, out, se, act, stride in SMALL_BLOCKS:
            next_channels = _divisible(out * width)
            layers.append(InvertedResidual(channels, kernel, _divisible(expanded * width), next_channels, se, act,
                                           stride))
            channels = next_channels
        last = _divisible(576 * width)
        layers.append(ConvBnAct(channels, last, 1, act="hswish"))
        self.features = nn.Sequential(*layers)
        self.pool = nn.AdaptiveAvgPool2d(1)
        self.head = nn.Sequential(nn.Flatten(), nn.Linear(last, 256), nn.Hardswish(inplace=True),
                                  nn.Dropout(dropout), nn.Linear(256, len(AGE_BINS)))

    def forward(self, image: torch.Tensor) -> torch.Tensor:
        return self.head(self.pool(self.features(image)))


def minor_probability(logits: torch.Tensor) -> torch.Tensor:
    return torch.softmax(logits, dim=-1)[..., :MINOR_BINS].sum(dim=-1)
