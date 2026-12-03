// Medidas de un look sobre una foto ya con landmarks (F4; docs/ar_engine/F4_PLAN.md).
//
// Rectifica la foto a los tres mapas del motor (labios, cara y ojos) y mide
// con sus máscaras: piel base, labios, delineado de labios, rubor (el
// placement que más se aparta de la piel), sombras por región, delineado de
// ojos (grosor), wing (largo), contorno, iluminador y cejas. En los mapas espejados (cara, ojos) cada
// región sale del lado con más maquillaje que se vea (fotos de 3/4, looks de
// un solo lado); un labio de dos colores se queda con uno (P8). Solo
// números: la receta la arma Dart
// (lib/features/studio/domain/image_recipe.dart).
//
// Salida: un arreglo plano de kLookValueCount floats (para JNI) con los
// índices de abajo. Mismo orden que FaceImageAnalysis en makeup_engine.dart.
#pragma once

#include "studio/region_sampling.h"
#include "studio/still_image.h"

namespace makeup {

// Bloque de una región: válida (0/1), L, a, b OKLab, gloss_score, muestras y
// cobertura (fracción de los texels de la máscara que se vieron en la foto).
inline constexpr int kRegionValid = 0;
inline constexpr int kRegionL = 1;
inline constexpr int kRegionA = 2;
inline constexpr int kRegionB = 3;
inline constexpr int kRegionGloss = 4;
inline constexpr int kRegionSamples = 5;
inline constexpr int kRegionCoverage = 6;
inline constexpr int kRegionFloats = 7;

// Regiones de sombra, en el orden de EyeRegion (face_style.h).
inline constexpr int kLookEyeRegionCount = 5;

inline constexpr int kLookStatus = 0;          // StillFaceStatus
inline constexpr int kLookEyeDistancePx = 1;   // entre ángulos externos de los ojos
inline constexpr int kLookYawRatio = 2;        // nariz respecto del medio de los ojos
inline constexpr int kLookSkin = 3;            // piel base (frente, nariz, mentón)
inline constexpr int kLookLips = kLookSkin + kRegionFloats;
inline constexpr int kLookLipLiner = kLookLips + kRegionFloats;     // mitad interna del anillo del delineado
inline constexpr int kLookLipInterior = kLookLipLiner + kRegionFloats;  // centro del labio
inline constexpr int kLookCheeks = kLookLipInterior + kRegionFloats;    // mejor placement
inline constexpr int kLookCheekPlacement = kLookCheeks + kRegionFloats;  // CheekPlacement
inline constexpr int kLookEyeRegions = kLookCheekPlacement + 1;          // 5 bloques
inline constexpr int kLookLiner = kLookEyeRegions + kLookEyeRegionCount * kRegionFloats;  // texels oscuros
inline constexpr int kLookLinerExtent = kLookLiner + kRegionFloats;  // distancia normalizada (B.g) [0, 1]
inline constexpr int kLookWingExtent = kLookLinerExtent + 1;         // avance del wing (B.a) [0, 1]
inline constexpr int kLookLipsSplit = kLookWingExtent + 1;           // 1 = labio de dos colores (se usó uno)
inline constexpr int kLookSideMask = kLookLipsSplit + 1;             // lados usados: bit 0 rubor, 1 párpado, 2 delineado
// Piel con la misma luz que la región (P10): la de la frente y la nariz en una
// foto de estudio tiene el brillo del iluminador y deformaba los colores.
inline constexpr int kLookCheekSkin = kLookSideMask + 1;             // anillo alrededor del rubor elegido
inline constexpr int kLookEyeSkin = kLookCheekSkin + kRegionFloats;  // ojera del lado del párpado elegido
// Guía de maquillaje (COACH.md), cada una del lado con más maquillaje:
inline constexpr int kLookContour = kLookEyeSkin + kRegionFloats;    // máscara G del mapa de cara
inline constexpr int kLookHighlight = kLookContour + kRegionFloats;  // máscara B del mapa de cara
inline constexpr int kLookBrows = kLookHighlight + kRegionFloats;    // polígono de la ceja (landmarks)
// El otro lado de cada región espejada (la guía compara izquierda y derecha:
// docs/ar_engine/COACH.md). Al final, para no mover los índices de arriba.
inline constexpr int kLookCheeksOther = kLookBrows + kRegionFloats;        // mismo placement que kLookCheeks
inline constexpr int kLookLidOther = kLookCheeksOther + kRegionFloats;
inline constexpr int kLookContourOther = kLookLidOther + kRegionFloats;
inline constexpr int kLookHighlightOther = kLookContourOther + kRegionFloats;
inline constexpr int kLookBrowsOther = kLookHighlightOther + kRegionFloats;
// Lado elegido (el de arriba; el "otro" es el contrario): bit 0 rubor,
// 1 párpado, 2 contorno, 3 iluminador, 4 cejas, 5 párpado inferior.
inline constexpr int kLookBestSides = kLookBrowsOther + kRegionFloats;
// Párpado inferior (mapa propio, mesh/eye_maps.h) y su otro lado. Al final,
// para no mover los índices de arriba.
inline constexpr int kLookLowerLid = kLookBestSides + 1;
inline constexpr int kLookLowerLidOther = kLookLowerLid + kRegionFloats;
// Degradé de labios (canal A del mapa, profundidad hacia la boca): el centro
// y el borde externo, para "Desde foto" (lips.gradient). Al final.
inline constexpr int kLookLipCenter = kLookLowerLidOther + kRegionFloats;
inline constexpr int kLookLipEdge = kLookLipCenter + kRegionFloats;
inline constexpr int kLookValueCount = kLookLipEdge + kRegionFloats;

// Llena [out] (kLookValueCount floats) con las medidas de [image] y sus
// [landmarks] (px de la foto). No toca status, distancia entre ojos ni yaw
// (los pone quien llama). Devuelve false si no hay piel base: sin
// referencia no se puede medir nada.
bool analyzeLook(const StillImage& image, const float* landmarks, float* out);

// true si (u, v) del espacio espejado (u = min(u, 1 - u)) cae dentro de la
// ceja: el polígono de sus bordes superior e inferior (tools/uv_masks/face.json,
// browUpper y browLower) en el UV canónico.
bool insideBrowUv(float mirroredU, float v);

// Escribe un bloque de región en out[offset..offset + kRegionFloats).
void writeRegion(const RegionColor& color, float coverage, float* out, int offset);

}  // namespace makeup
