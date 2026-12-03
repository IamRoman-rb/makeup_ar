// Control de edad (docs/ar_engine/AGE_GUARD.md): recorte de la cara para el
// estimador de edad, desde la muestra de la guía (LookSamplePass, 512² RGBA)
// y sus landmarks. Hilo del analizador; nunca por frame.
#pragma once

#include <cstdint>

#include "engine_config.h"

namespace makeup {

inline constexpr int kAgeInputFloats = EngineConfig::kAgeInputSize * EngineConfig::kAgeInputSize * 3;

// Cuadrado centrado en la caja de los landmarks [points] (kLandmarkCount × 3,
// px de la muestra), agrandado kAgeCropMargin por lado, remuestreado bilineal
// a kAgeInputSize² RGB [0,1] (NHWC) en [out] (kAgeInputFloats). Fuera de la
// muestra repite el borde. false (y [out] sin tocar) si los puntos no son
// finitos o la cara mide menos de kAgeMinFacePx.
bool ageCropFromSample(const uint8_t* rgba, int size, const float* points, float* out);

}  // namespace makeup
