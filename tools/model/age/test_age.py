"""Tests del estimador de edad (sin FairFace: datos sintéticos).

Uso:  python -m unittest discover -s tools/model/age
Los de la red se saltean si no está torch (tools/model/requirements.txt).
"""

from __future__ import annotations

import csv
import sys
import tempfile
import unittest
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fairface import AGE_BINS, MINOR_BINS, LabelError, check_outside_repo, load_labels, parse_row  # noqa: E402
from threshold import choose_threshold, report  # noqa: E402

try:
    import torch  # noqa: F401
    HAS_TORCH = True
except ImportError:
    HAS_TORCH = False


class FairFaceTest(unittest.TestCase):
    def test_parsea_rangos_y_menores(self):
        label = parse_row({"file": "val/1.jpg", "age": "10-19", "gender": "Female", "race": "Indian"})
        self.assertEqual(label.age_bin, 2)
        self.assertTrue(label.minor)
        self.assertFalse(parse_row({"file": "val/2.jpg", "age": "20-29", "gender": "Male", "race": "White"}).minor)
        self.assertEqual(MINOR_BINS, AGE_BINS.index("20-29"))

    def test_rechaza_filas_invalidas(self):
        for row in (
            {"file": "../x.jpg", "age": "3-9", "gender": "Male", "race": "White"},
            {"file": "a.jpg", "age": "17", "gender": "Male", "race": "White"},
            {"file": "a.jpg", "age": "3-9", "gender": "Male", "race": "Martian"},
            {"file": "a.jpg", "age": "3-9"},
        ):
            with self.assertRaises(LabelError):
                parse_row(row)

    def test_lee_el_csv(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "labels.csv"
            with open(path, "w", newline="", encoding="utf-8") as f:
                writer = csv.writer(f)
                writer.writerow(["file", "age", "gender", "race", "service_test"])
                writer.writerow(["train/1.jpg", "50-59", "Male", "East Asian", "True"])
                writer.writerow(["train/2.jpg", "3-9", "Female", "Black", "False"])
            labels = load_labels(path)
        self.assertEqual([label.minor for label in labels], [False, True])

    def test_los_datos_van_fuera_del_repo(self):
        with self.assertRaises(LabelError):
            check_outside_repo(Path(__file__).resolve().parent)
        check_outside_repo(Path(tempfile.gettempdir()))


class ThresholdTest(unittest.TestCase):
    def test_bloquea_al_menos_el_recall_de_los_menores(self):
        rng = np.random.default_rng(1)
        minors = rng.beta(5, 2, 400)  # puntajes altos
        adults = rng.beta(2, 5, 1600)
        scores = np.concatenate([minors, adults])
        minor = np.concatenate([np.ones(400, bool), np.zeros(1600, bool)])
        threshold = choose_threshold(scores, minor, 0.95)
        self.assertGreaterEqual((minors >= threshold).mean(), 0.95)
        # Es el más alto posible: subirlo un poco deja pasar a más del 5 %.
        self.assertLess((minors >= np.nextafter(threshold, 2.0)).mean(), 0.95)
        self.assertEqual(choose_threshold(scores, minor, 1.0), float(minors.min()))

    def test_reporte_por_rango_y_por_grupo(self):
        scores = np.array([0.9, 0.8, 0.2, 0.6, 0.1, 0.7])
        bins = np.array([1, 2, 3, 3, 5, 6])
        groups = np.array(["White", "Black", "White", "Black", "White", "Black"])
        result = report(scores, bins, groups, 0.5)
        self.assertEqual(result["minors_blocked"], 1.0)
        self.assertAlmostEqual(result["adults_blocked"], 0.5)
        self.assertEqual(result["blocked_by_age"]["20-29"], 0.5)
        self.assertIsNone(result["blocked_by_age"]["0-2"])
        self.assertEqual(result["by_group"]["Black"]["adults_blocked"], 1.0)
        self.assertEqual(result["by_group"]["White"]["adults_blocked"], 0.0)
        self.assertEqual(result["by_group"]["White"]["minors_missed"], 0.0)

    def test_sin_menores_falla(self):
        with self.assertRaises(ValueError):
            choose_threshold(np.array([0.1]), np.array([False]))


@unittest.skipUnless(HAS_TORCH, "sin torch")
class AgeNetTest(unittest.TestCase):
    def test_formas_y_probabilidad_de_menor(self):
        import torch
        from age_model import INPUT_SIZE, AgeNet, minor_probability
        from train_age import loss_fn

        model = AgeNet().eval()
        logits = model(torch.rand(2, 3, INPUT_SIZE, INPUT_SIZE))
        self.assertEqual(tuple(logits.shape), (2, len(AGE_BINS)))
        p = minor_probability(logits)
        self.assertTrue(bool(((p >= 0) & (p <= 1)).all()))
        loss = loss_fn(logits, torch.tensor([1, 5]), torch.tensor([1.0, 0.0]))
        self.assertTrue(bool(torch.isfinite(loss)))


if __name__ == "__main__":
    unittest.main()
