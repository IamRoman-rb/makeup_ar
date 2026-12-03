"""Referencia (Python) del sombreado de labios del motor (P4).

Es la especificación de lo que hacen shaders/lips.frag y shaders/color.glsl
(oklabToLinearInGamut): si cambia una, cambia la otra. Sirve para los tests y para la
grilla de calibración (calibration_grid.py); el motor no la usa.

Todo opera sobre arrays de numpy con forma (..., 3) o (...), por píxel.
"""

from __future__ import annotations

import sys
from dataclasses import dataclass
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "studio"))
from sample_region_reference import from_ok, lin_to_srgb, srgb_to_lin, to_ok  # noqa: E402


GAMUT_STEPS = 6  # color.glsl: GAMUT_STEPS
GAMUT_EPSILON = 1e-5  # color.glsl: GAMUT_EPSILON
# lips.frag: SHADING_MAX, LIP_LIGHTNESS_MIN, GLOSS_SHADING_LOW/HIGH.
SHADING_MAX = 1.6
LIP_LIGHTNESS_MIN = 0.1
# Degradé (lips.frag: GRADIENT_CORE; engine_config.h: kLipGradientSpreadMin).
GRADIENT_CORE = 0.35
GRADIENT_SPREAD_MIN = 0.05
GLOSS_SHADING_LOW = 0.75
GLOSS_SHADING_HIGH = 1.05
# Oclusión (lips.frag: OCCLUSION_*).
OCCLUSION_LOW = 0.3
OCCLUSION_HIGH = 0.6
OCCLUSION_MIN_LIGHTNESS = 0.05
# Luz quemada (P8): canal sRGB máximo en que el píxel deja de contar para la
# oclusión (lips.frag: OCCLUSION_CLIP_LOW/HIGH).
OCCLUSION_CLIP_LOW = 0.9
OCCLUSION_CLIP_HIGH = 0.97
# Borde que sigue al labio real (lips.frag: EDGE_*): franja alrededor del
# contorno externo (canal B, distancia normalizada por maxDistance de
# lips.json: 0,5 ≈ 0,85 mm), p (0 piel, 1 labio) en que el píxel pasa a
# contar como labio, y sombreado bajo el que la croma no se usa (la boca
# abierta y las sombras de la comisura: oscuras y rojizas).
EDGE_BAND = 0.5
EDGE_LOW = 0.35
EDGE_HIGH = 0.65
EDGE_MIN_SHADING = 0.55
EDGE_SHADING_FEATHER = 0.1
# Contraste piel-labio en que el borde real empieza a actuar (renderer.cpp;
# engine_config.h: kOcclusionMinContrast); llega a pleno con el doble.
EDGE_MIN_CONTRAST = 0.03


def _in_gamut(rgb_lin: np.ndarray) -> np.ndarray:
    return np.all((rgb_lin >= -GAMUT_EPSILON) & (rgb_lin <= 1.0 + GAMUT_EPSILON), axis=-1)


def oklab_to_linear_in_gamut(lab: np.ndarray) -> np.ndarray:
    """OKLab -> RGB lineal en [0,1]³ bajando solo la croma, con L y tono fijos
    (color.glsl: oklabToLinearInGamut). lab[..., 0] tiene que estar en [0,1]."""
    lab = np.asarray(lab, dtype=float)
    direct = from_ok(lab)
    lo = np.zeros(lab.shape[:-1])
    hi = np.ones(lab.shape[:-1])
    for _ in range(GAMUT_STEPS):
        mid = 0.5 * (lo + hi)
        trial = np.concatenate([lab[..., :1], lab[..., 1:] * mid[..., None]], axis=-1)
        inside = _in_gamut(from_ok(trial))
        lo = np.where(inside, mid, lo)
        hi = np.where(inside, hi, mid)
    reduced = np.concatenate([lab[..., :1], lab[..., 1:] * lo[..., None]], axis=-1)
    clipped = np.clip(from_ok(reduced), 0.0, 1.0)
    return np.where(_in_gamut(direct)[..., None], np.clip(direct, 0.0, 1.0), clipped)


@dataclass(frozen=True)
class LipParams:
    """Uniforms de lips.frag ya resueltos en CPU."""

    target_lab: np.ndarray  # OKLab del color de la receta
    opacity: float  # opacidad de la receta × fundido del tracker, [0, 1]
    luma_follow: float  # [0, 1]
    lip_lightness: float  # L OKLab medido del labio (o el de respaldo)
    gloss: float  # intensidad del brillo [0, 1]; 0 en mate
    sharpness: float  # exponente sobre el mapa de brillo, [1, 8]
    light: float  # atenuación por luz de la escena, [0, 1]


@dataclass(frozen=True)
class LipGradient:
    """Degradé hacia el centro de la boca (uGradientLab, uGradientSpread)."""

    target_lab: np.ndarray  # OKLab del color del centro
    spread: float  # [0, 1]; 0 = sin degradé


SPARKLE_COLOR_MIN_PEAK = 1.0e-3  # engine_config.h: kSparkleColorMinPeak


def sparkle_rgb(hex_color: str | None) -> np.ndarray:
    """Color de los destellos (face_style.cpp: sparkleRgb): sRGB -> lineal con
    canal máximo 1; sin color o negro, blanco."""
    if not hex_color:
        return np.ones(3)
    linear = np.power(hex_to_srgb(hex_color), 2.2)
    peak = float(linear.max())
    return np.ones(3) if peak < SPARKLE_COLOR_MIN_PEAK else linear / peak


def gradient_spread(spread: float) -> float:
    """uGradientSpread que manda la CPU (renderer.cpp, commitRecipe): con piso
    si hay degradé, 0 si no."""
    spread = float(np.clip(spread, 0.0, 1.0))
    return max(spread, GRADIENT_SPREAD_MIN) if spread > 0.0 else 0.0


def gradient_target(base_lab: np.ndarray, depth: np.ndarray, gradient: LipGradient | None) -> np.ndarray:
    """Color OKLab del labial por píxel con degradé (lips.frag): canal A del
    mapa (profundidad, 0 borde, 1 centro). La transición va de 1 - spread a
    1 - spread · GRADIENT_CORE; sin degradé, el color de la receta."""
    depth = np.asarray(depth, dtype=float)
    base = np.broadcast_to(base_lab, depth.shape + (3,))
    if gradient is None:
        return base
    spread = gradient_spread(gradient.spread)
    if spread <= 0.0:
        return base
    g = _smoothstep(1.0 - spread, 1.0 - spread * GRADIENT_CORE, depth)
    return base + (gradient.target_lab - base) * g[..., None]


@dataclass(frozen=True)
class LipLiner:
    """Delineado de labios (uLinerLab, uLinerAmount, uLinerEdge)."""

    target_lab: np.ndarray
    amount: float  # opacidad [0, 1]; 0 = sin delineado
    edge: float = 0.22  # tiene que coincidir con engine_config.h: kLipLinerEdge


@dataclass(frozen=True)
class LipOcclusion:
    """Oclusión del labial (uOcclusionGate, uOcclusion; tracking/lip_occlusion.h)."""

    gate: float  # [0, 1]; 0 = sin oclusión
    skin: np.ndarray  # cromaticidad (a, b) / L de la piel
    axis: np.ndarray  # (labio − piel) / |labio − piel|²


@dataclass(frozen=True)
class LipEdge:
    """Borde que sigue al labio real (uEdgeRefine; cromaticidad de la piel y
    eje piel->labio de uOcclusion, los mismos de la oclusión)."""

    strength: float  # [0, 1]; 0 = máscara del mapa tal cual
    skin: np.ndarray
    axis: np.ndarray


def refined_mask(camera_srgb: np.ndarray, mask: np.ndarray, distance: np.ndarray, edge: LipEdge | None,
                 lip_lightness: float) -> np.ndarray:
    """Máscara del labial con el borde corregido por el color real del píxel.

    Cerca del contorno externo (distance < EDGE_BAND) la máscara del mapa se
    mezcla con "cuánto se parece este píxel al labio": donde la malla se pasa
    sobre la piel el labial se retira, donde el labio real asoma fuera de la
    malla el labial llega. Los píxeles oscuros (sombreado < EDGE_MIN_SHADING)
    conservan la máscara: su croma es ruido y ahí está la boca abierta; los
    quemados también (croma lavada: un reflejo en el borde). Sin eje
    piel->labio la máscara queda tal cual (la CPU manda uEdgeRefine = 0)."""
    mask = np.asarray(mask, dtype=float)
    if edge is None or edge.strength <= 0.0 or not np.any(edge.axis):
        return mask
    band = (1.0 - _smoothstep(0.0, EDGE_BAND, np.asarray(distance, dtype=float))) * edge.strength
    lab = to_ok(srgb_to_lin(camera_srgb))
    chroma = lab[..., 1:] / np.maximum(lab[..., :1], OCCLUSION_MIN_LIGHTNESS)
    lip_like = _smoothstep(EDGE_LOW, EDGE_HIGH, ((chroma - edge.skin) * edge.axis).sum(axis=-1))
    shading = np.clip(lab[..., 0] / max(lip_lightness, LIP_LIGHTNESS_MIN), 0.0, SHADING_MAX)
    clipped = _smoothstep(OCCLUSION_CLIP_LOW, OCCLUSION_CLIP_HIGH, np.max(camera_srgb, axis=-1))
    trust = _smoothstep(EDGE_MIN_SHADING - EDGE_SHADING_FEATHER, EDGE_MIN_SHADING, shading) * (1.0 - clipped)
    target = mask + (lip_like - mask) * trust
    return mask + (target - mask) * band


def edge_strength(axis: np.ndarray, enabled: bool = True, strength: float = 1.0) -> float:
    """uEdgeRefine que manda la CPU (renderer.cpp, drawLips): sube de 0 a
    [strength] con el contraste piel-labio |labio − piel| = 1 / |eje|, entre
    kOcclusionMinContrast y el doble. Sin eje (sin contraste), 0."""
    norm = float(np.hypot(*axis))
    if not enabled or norm <= 0.0:
        return 0.0
    return strength * float(_smoothstep(EDGE_MIN_CONTRAST, 2.0 * EDGE_MIN_CONTRAST, np.array(1.0 / norm)))


def occlusion_visibility(camera_srgb: np.ndarray, occlusion: LipOcclusion | None) -> np.ndarray:
    """Factor [0, 1] que multiplica la cobertura del labial y del delineado:
    con la compuerta prendida, 0 en los píxeles con color de piel (la mano)."""
    shape = np.shape(camera_srgb)[:-1]
    if occlusion is None or occlusion.gate <= 0.0:
        return np.ones(shape)
    lab = to_ok(srgb_to_lin(camera_srgb))
    chroma = lab[..., 1:] / np.maximum(lab[..., :1], OCCLUSION_MIN_LIGHTNESS)
    p = ((chroma - occlusion.skin) * occlusion.axis).sum(axis=-1)
    lip_like = _smoothstep(OCCLUSION_LOW, OCCLUSION_HIGH, p)
    # Un píxel quemado tiene la croma lavada (parece piel): nunca pierde el labial.
    clipped = _smoothstep(OCCLUSION_CLIP_LOW, OCCLUSION_CLIP_HIGH, np.max(camera_srgb, axis=-1))
    return 1.0 + (np.maximum(lip_like, clipped) - 1.0) * occlusion.gate


def liner_alpha(distance: np.ndarray, liner: LipLiner, aa: np.ndarray | float) -> np.ndarray:
    """Cobertura del delineado sobre el canal B del mapa (distancia al borde)."""
    if liner.amount <= 0.0:
        return np.zeros_like(distance)
    aa = np.clip(aa, 1e-3, 0.5)
    t = np.clip((distance - liner.edge) / aa, 0.0, 1.0)
    return (1.0 - t * t * (3.0 - 2.0 * t)) * liner.amount


def shade(camera_srgb: np.ndarray, mask: np.ndarray, gloss_map: np.ndarray, p: LipParams,
          sparkle: np.ndarray | float = 0.0, liner: np.ndarray | float = 0.0,
          liner_lab: np.ndarray | None = None, occlusion: LipOcclusion | None = None,
          edge: LipEdge | None = None, distance: np.ndarray | float = 1.0,
          gradient: LipGradient | None = None, depth: np.ndarray | float = 0.0,
          sparkle_color: np.ndarray | None = None) -> np.ndarray:
    """Color sRGB de salida por píxel (lips.frag).

    camera_srgb (..., 3) en [0,1]; mask y gloss_map (...) en [0,1] (canales R
    y G del mapa de labios; gloss_map ya leído en la posición desplazada por
    la pose). sparkle (...) son los destellos ya multiplicados por uSparkle
    (el hash de celdas del shader no se reproduce). La orientación (vFacing
    de lips.vert) no está: equivale a 1, el labio de frente. liner (...) es la
    cobertura del delineado (liner_alpha) con su color OKLab liner_lab.
    occlusion: la mano delante de la boca (occlusion_visibility).
    edge, distance: borde que sigue al labio real (refined_mask) con el canal B
    del mapa (distancia al contorno externo).
    gradient, depth: degradé hacia el centro (gradient_target) con el canal A
    del mapa (profundidad).
    sparkle_color: color lineal de los destellos (sparkle_rgb); None = blanco.
    El brillo del labial (gloss) sigue blanco.
    """
    visible = occlusion_visibility(camera_srgb, occlusion)
    mask = refined_mask(camera_srgb, mask, np.broadcast_to(np.asarray(distance, dtype=float), np.shape(mask)), edge,
                        p.lip_lightness)
    w = np.clip(mask * p.opacity, 0.0, 1.0) * visible
    lab = to_ok(srgb_to_lin(camera_srgb))
    # Sombreado del píxel relativo al labio medio. OKLab es homogéneo: escalar
    # la luz lineal por k escala (L, a, b) por k^(1/3), así que el labial bajo
    # la misma luz es target · shading (sombras menos saturadas, como en un
    # labio real; el color plano parece una calcomanía).
    shading = np.clip(lab[..., 0] / max(p.lip_lightness, LIP_LIGHTNESS_MIN), 0.0, SHADING_MAX)
    target = gradient_target(p.target_lab, np.broadcast_to(np.asarray(depth, dtype=float), shading.shape), gradient)
    lit = target * shading[..., None]
    lightness = np.clip(lab[..., 0] + (lit[..., 0] - lab[..., 0]) * w * p.luma_follow, 0.0, 1.0)
    ab = lab[..., 1:] + (lit[..., 1:] - lab[..., 1:]) * w[..., None]
    liner = np.broadcast_to(np.asarray(liner, dtype=float), w.shape) * visible
    if liner_lab is not None:
        # Tope 1: la mitad exterior del anillo cae sobre piel más clara (lips.frag).
        liner_lit = liner_lab * np.minimum(shading, 1.0)[..., None]
        lightness = np.clip(lightness + (liner_lit[..., 0] - lightness) * liner, 0.0, 1.0)
        ab = ab + (liner_lit[..., 1:] - ab) * liner[..., None]
    out = oklab_to_linear_in_gamut(np.concatenate([lightness[..., None], ab], axis=-1))
    # El brillo necesita luz: no aparece en las sombras y pliegues del labio.
    lit_gate = _smoothstep(GLOSS_SHADING_LOW, GLOSS_SHADING_HIGH, shading)
    # Los destellos ya vienen con su brillo (uSparkle): no se multiplican por gloss.
    gate = p.light * w * (1.0 - liner) * lit_gate
    tint = np.ones(3) if sparkle_color is None else np.asarray(sparkle_color, dtype=float)
    sparkle = np.broadcast_to(np.asarray(sparkle, dtype=float), gate.shape)
    spec = (np.power(gloss_map, p.sharpness) * p.gloss)[..., None] + sparkle[..., None] * tint
    out = np.minimum(out + spec * gate[..., None], 1.0)
    # Fuera de la máscara y del delineado el shader no toca el píxel.
    return np.where(((w > 0.0) | (liner > 0.0))[..., None], lin_to_srgb(out), camera_srgb)


def _smoothstep(edge0: float, edge1: float, x: np.ndarray) -> np.ndarray:
    t = np.clip((x - edge0) / (edge1 - edge0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def hex_to_srgb(value: str) -> np.ndarray:
    value = value.lstrip("#")
    return np.array([int(value[i:i + 2], 16) / 255.0 for i in (0, 2, 4)])


def srgb_to_oklab(srgb: np.ndarray) -> np.ndarray:
    return to_ok(srgb_to_lin(srgb))
