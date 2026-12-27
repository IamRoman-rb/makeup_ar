#include "face_style.h"

#include <algorithm>
#include <cmath>
#include <iterator>

#include "color_math.h"
#include "engine_config.h"
#include "mesh/face_maps.h"

namespace makeup {

namespace {

float unit(float value) { return std::isnan(value) ? 0.0f : std::clamp(value, 0.0f, 1.0f); }

// Intensidad efectiva: 0 si la capa está apagada.
float amountOf(const ColorLayer& layer) { return layer.enabled ? unit(layer.amount) : 0.0f; }

void toLab(const ColorLayer& layer, float out[3]) {
  const Vec3 lab = srgbToOklab(unit(layer.r), unit(layer.g), unit(layer.b));
  out[0] = lab.x;
  out[1] = lab.y;
  out[2] = lab.z;
}

}  // namespace

bool FaceUniforms::any() const {
  return effects() || concealerAmount > 0.0f ||
         std::any_of(std::begin(amount), std::end(amount), [](float a) { return a > 0.0f; });
}

void resolveColorLayer(const ColorLayer& layer, float lab[3], float* amount) {
  *amount = amountOf(layer);
  toLab(layer, lab);
}

bool FaceUniforms::effects() const {
  return std::any_of(std::begin(effectAmount), std::end(effectAmount), [](float a) { return a > 0.0f; });
}

bool irisEllipses(const float* points, float centers[4], float inverse[8]) {
  static_assert(EngineConfig::kIrisRingPoints == 4, "el anillo del iris tiene 4 puntos opuestos de a pares");
  const int first[2] = {EngineConfig::kIrisFirstCenter, EngineConfig::kIrisSecondCenter};
  for (int eye = 0; eye < 2; ++eye) {
    const float* c = points + first[eye] * 3;
    const float* p1 = points + (first[eye] + 1) * 3;
    const float* p2 = points + (first[eye] + 2) * 3;
    const float* p3 = points + (first[eye] + 3) * 3;
    const float* p4 = points + (first[eye] + 4) * 3;
    const float ux = 0.5f * (p1[0] - p3[0]);
    const float uy = 0.5f * (p1[1] - p3[1]);
    const float vx = 0.5f * (p2[0] - p4[0]);
    const float vy = 0.5f * (p2[1] - p4[1]);
    const float det = ux * vy - vx * uy;
    const float minArea = EngineConfig::kIrisMinRadiusPx * EngineConfig::kIrisMinRadiusPx;
    if (!std::isfinite(det) || !std::isfinite(c[0]) || !std::isfinite(c[1]) || std::fabs(det) < minArea) {
      return false;
    }
    centers[eye * 2] = c[0];
    centers[eye * 2 + 1] = c[1];
    float* m = inverse + eye * 4;
    m[0] = vy / det;
    m[1] = -uy / det;
    m[2] = -vx / det;
    m[3] = ux / det;
  }
  return true;
}

bool EyeUniforms::any() const {
  return linerAmount > 0.0f || lashAmount > 0.0f || browAmount > 0.0f || glitter > 0.0f || sheen > 0.0f ||
         std::any_of(std::begin(shadowAmount), std::end(shadowAmount), [](float a) { return a > 0.0f; });
}

bool EyeUniforms::usesMapD() const {
  return browAmount > 0.0f || std::any_of(std::begin(shadowSelectLowerLid), std::end(shadowSelectLowerLid),
                                          [](float s) { return s > 0.0f; });
}

FaceUniforms resolveFace(const ColorLayer skin[kSkinLayerCount], const CheekStyle& cheek) {
  FaceUniforms out;
  const ColorLayer* layers[kFaceLayerCount] = {};
  layers[kFaceFoundation] = &skin[static_cast<int>(SkinLayer::kFoundation)];
  layers[kFaceContour] = &skin[static_cast<int>(SkinLayer::kContour)];
  layers[kFaceCheek] = &cheek.color;
  layers[kFaceHighlight] = &skin[static_cast<int>(SkinLayer::kHighlight)];
  for (int i = 0; i < kFaceLayerCount; ++i) {
    out.amount[i] = amountOf(*layers[i]);
    toLab(*layers[i], out.lab[i]);
  }
  out.lumaFollow[kFaceHighlight] = EngineConfig::kHighlightLumaFollow;
  out.lumaFollow[kFaceFoundation] = EngineConfig::kFoundationLumaFollow;
  out.foundationEven = EngineConfig::kFoundationEvenness;
  out.foundationChroma = EngineConfig::kFoundationChromaFollow;
  out.highlightShine = EngineConfig::kHighlightShine;
  const ColorLayer& concealer = skin[static_cast<int>(SkinLayer::kConcealer)];
  out.concealerAmount = amountOf(concealer);
  toLab(concealer, out.concealerLab);
  out.concealerLift = EngineConfig::kConcealerShadingLift;

  // Gaussiana elíptica del rubor (mesh/face_maps.h): g = S⁻¹·Rᵀ·(uv - centro),
  // con los sigmas escalados por spread.
  int placement = static_cast<int>(cheek.placement);
  if (placement < 0 || placement >= mesh::kCheekPlacementCount) placement = 0;
  const float* p = mesh::kCheekPlacements[placement];
  const float scale = EngineConfig::kCheekSpreadScaleMin +
                      (EngineConfig::kCheekSpreadScaleMax - EngineConfig::kCheekSpreadScaleMin) * unit(cheek.spread);
  const float su = p[2] * scale;
  const float sv = p[3] * scale;
  const float c = std::cos(p[4]);
  const float s = std::sin(p[4]);
  const float m00 = c / su;
  const float m01 = s / su;
  const float m10 = -s / sv;
  const float m11 = c / sv;
  out.cheekMatrix[0] = m00;  // columna 0
  out.cheekMatrix[1] = m10;
  out.cheekMatrix[2] = m01;  // columna 1
  out.cheekMatrix[3] = m11;
  out.cheekOffset[0] = -(m00 * p[0] + m01 * p[1]);
  out.cheekOffset[1] = -(m10 * p[0] + m11 * p[1]);
  return out;
}

EyeUniforms resolveEyes(const EyeShadowStyle shadows[kMaxEyeShadows], const LinerStyle& liner,
                        const LashStyle& lashes, const ColorLayer& brows) {
  EyeUniforms out;
  for (int i = 0; i < kMaxEyeShadows; ++i) {
    const EyeShadowStyle& shadow = shadows[i];
    out.shadowAmount[i] = amountOf(shadow.color);
    toLab(shadow.color, out.shadowLab[i]);
    int region = static_cast<int>(shadow.region);
    if (region < 0 || region > static_cast<int>(EyeRegion::kLowerLid)) region = 0;
    // Mapa A: párpado, pliegue, V externa, lagrimal; el hueso de la ceja está
    // en el canal R del mapa B y el párpado inferior en su propio mapa.
    if (region == static_cast<int>(EyeRegion::kBrowBone)) {
      out.shadowSelectB[i] = 1.0f;
    } else if (region == static_cast<int>(EyeRegion::kLowerLid)) {
      // Solo con opacidad: así el shader no lee su mapa por un slot vacío.
      out.shadowSelectLowerLid[i] = out.shadowAmount[i] > 0.0f ? 1.0f : 0.0f;
    } else {
      out.shadowSelectA[i][region] = 1.0f;
    }
    switch (shadow.finish) {
      case ShadowFinish::kSatin:
        out.shadowShine[i] = EngineConfig::kShadowSatinShine;
        break;
      case ShadowFinish::kShimmer:
        out.shadowShine[i] = EngineConfig::kShadowSatinShine;
        out.shadowSparkle[i] = EngineConfig::kShadowShimmerSparkle;
        sparkleRgb(shadow.sparkle, out.shadowSparkleColor[i]);
        out.shimmer = out.shimmer || out.shadowAmount[i] > 0.0f;
        break;
      case ShadowFinish::kMatte:
      default:
        break;
    }
  }
  out.linerAmount = amountOf(liner.color);
  toLab(liner.color, out.linerLab);
  const float threshold = EngineConfig::kLinerThicknessMin +
                          (EngineConfig::kLinerThicknessMax - EngineConfig::kLinerThicknessMin) * unit(liner.thickness);
  out.linerEdge[0] = threshold;
  out.linerEdge[1] = threshold + EngineConfig::kLinerFeather;
  out.wing = unit(liner.wing);

  // Pestañas: color fijo de máscara (la receta no trae color); volumen = más
  // hebras, más gruesas y raíz más oscura.
  const float opacity = lashes.enabled ? unit(lashes.opacity) : 0.0f;
  const Vec3 lash = srgbToOklab(EngineConfig::kLashColor[0], EngineConfig::kLashColor[1], EngineConfig::kLashColor[2]);
  out.lashLab[0] = lash.x;
  out.lashLab[1] = lash.y;
  out.lashLab[2] = lash.z;
  out.lashAmount = opacity;
  out.lowerLashAmount = opacity * EngineConfig::kLowerLashOpacity;
  const float volume = unit(lashes.volume);
  const auto lerp = [](float a, float b, float t) { return a + (b - a) * t; };
  out.lashParams[0] = lerp(EngineConfig::kLashCountMin, EngineConfig::kLashCountMax, volume);
  out.lashParams[1] = lerp(EngineConfig::kLashLengthMin, EngineConfig::kLashLengthMax, unit(lashes.length));
  out.lashParams[2] = lerp(EngineConfig::kLashWidthMin, EngineConfig::kLashWidthMax, volume);
  out.lashParams[3] = EngineConfig::kLashCurl;
  out.lashRoot = volume * EngineConfig::kLashRootMax;

  resolveColorLayer(brows, out.browLab, &out.browAmount);
  out.browShadingMin = EngineConfig::kBrowShadingMin;
  return out;
}

void sparkleRgb(const ColorLayer& tint, float out[3]) {
  out[0] = out[1] = out[2] = 1.0f;
  if (!tint.enabled) return;
  const float linear[3] = {srgbToLinear(unit(tint.r)), srgbToLinear(unit(tint.g)), srgbToLinear(unit(tint.b))};
  const float peak = std::max({linear[0], linear[1], linear[2]});
  if (peak < EngineConfig::kSparkleColorMinPeak) return;
  for (int c = 0; c < 3; ++c) out[c] = linear[c] / peak;
}

void applyEffects(const EffectStyle effects[kMaxEffects], FaceUniforms* face, EyeUniforms* eyes, LipEffects* lips) {
  const auto lerp = [](float a, float b, float t) { return a + (b - a) * t; };
  for (int i = 0; i < kMaxEffects; ++i) {
    const EffectStyle& effect = effects[i];
    const float k = effect.enabled ? unit(effect.intensity) : 0.0f;
    if (k <= 0.0f) continue;
    const int type = static_cast<int>(effect.type);
    if (type < 0 || type >= kEffectTypeCount) continue;
    switch (effect.region) {
      case EffectRegion::kCheeksNose:
      case EffectRegion::kFullFace: {
        float value = 0.0f;
        switch (effect.type) {
          case EffectType::kFreckles:
            value = k * EngineConfig::kFreckleOpacity;
            face->freckleDensity = std::max(
                face->freckleDensity, lerp(EngineConfig::kFreckleDensityMin, EngineConfig::kFreckleDensityMax, k));
            break;
          case EffectType::kGlitter:
            value = k * EngineConfig::kGlitterSparkle;
            // Con varios glitter de cara gana el más brillante, y su color.
            if (value > face->effectAmount[type]) sparkleRgb(effect.sparkle, face->glitterColor);
            face->glitterDensity = std::max(
                face->glitterDensity, lerp(EngineConfig::kGlitterDensityMin, EngineConfig::kGlitterDensityMax, k));
            break;
          case EffectType::kSheen:
            value = k * EngineConfig::kSheenGain;
            break;
        }
        face->effectAmount[type] = std::max(face->effectAmount[type], value);
        if (effect.region == EffectRegion::kFullFace) face->effectOnSkin[type] = 1.0f;
        break;
      }
      case EffectRegion::kEyes:
        if (effect.type == EffectType::kGlitter) {
          const float sparkle = k * EngineConfig::kGlitterSparkle;
          if (sparkle > eyes->glitter) {
            eyes->glitter = sparkle;
            sparkleRgb(effect.sparkle, eyes->glitterColor);
          }
          eyes->shimmer = true;
        } else if (effect.type == EffectType::kSheen) {
          eyes->sheen = std::max(eyes->sheen, k * EngineConfig::kSheenGain);
        }
        break;
      case EffectRegion::kLips:
        if (effect.type == EffectType::kGlitter) {
          const float sparkle = k * EngineConfig::kGlitterSparkle;
          if (sparkle > lips->sparkle) {
            lips->sparkle = sparkle;
            sparkleRgb(effect.sparkle, lips->sparkleColor);
          }
        } else if (effect.type == EffectType::kSheen) {
          lips->gloss = std::max(lips->gloss, k * EngineConfig::kLipSheenGloss);
        }
        break;
    }
  }
}

}  // namespace makeup
