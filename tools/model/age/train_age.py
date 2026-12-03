"""Entrena el estimador de edad con FairFace (fuera del repo).

Uso:  python tools/model/age/train_age.py --data <fairface> --out <carpeta fuera del repo> [--epochs 30]

Pérdida: entropía cruzada de los rangos más un término binario sobre
P(menor de 20) (lo que decide el bloqueo). Aumentos: espejo, recorte y
escala leves, brillo/contraste/temperatura de color (las luces de un
celular). Guarda age_float.pt con el mejor error binario de validación.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np
import torch
from torch import nn

sys.path.insert(0, str(Path(__file__).resolve().parent))
from age_model import INPUT_SIZE, AgeNet, minor_probability  # noqa: E402
from fairface import MINOR_BINS, FaceLabel, check_outside_repo, load_labels  # noqa: E402

BINARY_WEIGHT = 1.0


def load_image(path: Path, rng: np.random.Generator | None) -> np.ndarray:
    """(3, INPUT_SIZE, INPUT_SIZE) float32 [0,1]. Con [rng], aumentos."""
    import cv2  # opencv-python (requirements.txt)

    bgr = cv2.imread(str(path), cv2.IMREAD_COLOR)
    if bgr is None:
        raise FileNotFoundError(path)
    image = cv2.cvtColor(bgr, cv2.COLOR_BGR2RGB).astype(np.float32) / 255.0
    h, w = image.shape[:2]
    if rng is not None:
        scale = rng.uniform(0.9, 1.05)
        side = int(min(h, w) * scale)
        x0 = int(np.clip((w - side) / 2 + rng.uniform(-0.05, 0.05) * w, 0, max(w - side, 0)))
        y0 = int(np.clip((h - side) / 2 + rng.uniform(-0.05, 0.05) * h, 0, max(h - side, 0)))
        image = image[y0:y0 + side, x0:x0 + side]
        if rng.uniform() < 0.5:
            image = image[:, ::-1]
        gain = rng.uniform(0.7, 1.3) * np.array([rng.uniform(0.9, 1.1), 1.0, rng.uniform(0.9, 1.1)], np.float32)
        image = np.clip((image - 0.5) * rng.uniform(0.8, 1.2) + 0.5, 0, 1) * gain
    image = cv2.resize(np.ascontiguousarray(image), (INPUT_SIZE, INPUT_SIZE), interpolation=cv2.INTER_AREA)
    return np.clip(image, 0, 1).transpose(2, 0, 1).astype(np.float32)


class FairFaceDataset(torch.utils.data.Dataset):
    def __init__(self, root: Path, labels: list[FaceLabel], train: bool, seed: int = 0):
        self.root, self.labels, self.train, self.seed = root, labels, train, seed

    def __len__(self) -> int:
        return len(self.labels)

    def __getitem__(self, index: int):
        label = self.labels[index]
        rng = np.random.default_rng((self.seed, index, torch.initial_seed() % 2**31)) if self.train else None
        image = load_image(self.root / label.file, rng)
        return torch.from_numpy(image), torch.tensor(label.age_bin), torch.tensor(float(label.minor))


def loss_fn(logits: torch.Tensor, age_bin: torch.Tensor, minor: torch.Tensor) -> torch.Tensor:
    p = minor_probability(logits).clamp(1e-6, 1 - 1e-6)
    binary = nn.functional.binary_cross_entropy(p, minor)
    return nn.functional.cross_entropy(logits, age_bin) + BINARY_WEIGHT * binary


def run(data: Path, out: Path, epochs: int, batch_size: int, lr: float, workers: int) -> None:
    check_outside_repo(data)
    check_outside_repo(out)
    out.mkdir(parents=True, exist_ok=True)
    train_labels = load_labels(data / "fairface_label_train.csv")
    val_labels = load_labels(data / "fairface_label_val.csv")
    model = AgeNet()
    optimizer = torch.optim.AdamW(model.parameters(), lr=lr, weight_decay=1e-4)
    schedule = torch.optim.lr_scheduler.OneCycleLR(optimizer, lr, total_steps=epochs * (len(train_labels) // batch_size + 1))
    train = torch.utils.data.DataLoader(FairFaceDataset(data, train_labels, True), batch_size, shuffle=True,
                                        num_workers=workers, drop_last=True)
    val = torch.utils.data.DataLoader(FairFaceDataset(data, val_labels, False), batch_size, num_workers=workers)
    best = float("inf")
    for epoch in range(epochs):
        model.train()
        for image, age_bin, minor in train:
            optimizer.zero_grad()
            loss = loss_fn(model(image), age_bin, minor)
            loss.backward()
            optimizer.step()
            schedule.step()
        model.eval()
        errors, count = 0.0, 0
        with torch.no_grad():
            for image, _, minor in val:
                p = minor_probability(model(image))
                errors += float(((p >= 0.5).float() != minor).sum())
                count += len(minor)
        error = errors / max(count, 1)
        print(f"época {epoch + 1}/{epochs}: error binario de validación {error:.3f}")
        if error < best:
            best = error
            torch.save(model.state_dict(), out / "age_float.pt")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--data", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--epochs", type=int, default=30)
    parser.add_argument("--batch-size", type=int, default=128)
    parser.add_argument("--lr", type=float, default=2e-3)
    parser.add_argument("--workers", type=int, default=4)
    args = parser.parse_args()
    run(args.data, args.out, args.epochs, args.batch_size, args.lr, args.workers)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
