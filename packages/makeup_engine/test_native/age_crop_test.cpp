// Control de edad (studio/age_crop.h): el recorte cubre la cara con su margen
// y rechaza caras chicas o puntos inválidos.
#include <cmath>
#include <cstdint>
#include <vector>

#include "engine_config.h"
#include "studio/age_crop.h"
#include "test_harness.h"

namespace {

constexpr int kSize = makeup::EngineConfig::kLookSampleSize;
constexpr int kOut = makeup::EngineConfig::kAgeInputSize;

// Muestra gris con un cuadrado rojo en [x0, x1) × [y0, y1) y puntos en sus bordes.
std::vector<uint8_t> redSquare(int x0, int y0, int x1, int y1) {
  std::vector<uint8_t> rgba(static_cast<size_t>(kSize) * kSize * 4, 128);
  for (int y = y0; y < y1; ++y) {
    for (int x = x0; x < x1; ++x) {
      uint8_t* p = rgba.data() + (static_cast<size_t>(y) * kSize + x) * 4;
      p[0] = 255;
      p[1] = 0;
      p[2] = 0;
    }
  }
  return rgba;
}

std::vector<float> pointsOn(float x0, float y0, float x1, float y1) {
  std::vector<float> points(makeup::EngineConfig::kLandmarkCount * 3, 0.0f);
  for (int i = 0; i < makeup::EngineConfig::kLandmarkCount; ++i) {
    const float t = static_cast<float>(i) / (makeup::EngineConfig::kLandmarkCount - 1);
    points[i * 3] = i % 2 == 0 ? x0 + (x1 - x0) * t : (i % 4 == 1 ? x0 : x1);
    points[i * 3 + 1] = i % 2 == 0 ? (i % 4 == 0 ? y0 : y1) : y0 + (y1 - y0) * t;
  }
  return points;
}

const float* at(const std::vector<float>& out, int col, int row) {
  return out.data() + (static_cast<size_t>(row) * kOut + col) * 3;
}

}  // namespace

TEST(edad_recorteCentradoConMargen) {
  const std::vector<uint8_t> rgba = redSquare(156, 156, 356, 356);
  const std::vector<float> points = pointsOn(156.0f, 156.0f, 356.0f, 356.0f);
  std::vector<float> out(makeup::kAgeInputFloats, -1.0f);
  CHECK(makeup::ageCropFromSample(rgba.data(), kSize, points.data(), out.data()));
  // La cara ocupa el centro: 1 / (1 + 2 · margen) del lado.
  const float* center = at(out, kOut / 2, kOut / 2);
  CHECK_NEAR(center[0], 1.0, 1e-3);
  CHECK_NEAR(center[1], 0.0, 1e-3);
  const float* corner = at(out, 2, 2);  // en el margen: gris
  CHECK_NEAR(corner[0], 128.0 / 255.0, 1e-3);
  const int edge = static_cast<int>(kOut * makeup::EngineConfig::kAgeCropMargin /
                                    (1.0f + 2.0f * makeup::EngineConfig::kAgeCropMargin));
  CHECK(at(out, edge - 2, kOut / 2)[1] > 0.4f);  // justo afuera de la cara
  CHECK(at(out, edge + 2, kOut / 2)[1] < 0.1f);  // justo adentro
}

TEST(edad_caraChicaOPuntosInvalidosNoRecortan) {
  const std::vector<uint8_t> rgba = redSquare(0, 0, 1, 1);
  std::vector<float> out(makeup::kAgeInputFloats, -1.0f);
  const std::vector<float> tiny = pointsOn(200.0f, 200.0f, 240.0f, 240.0f);
  CHECK(!makeup::ageCropFromSample(rgba.data(), kSize, tiny.data(), out.data()));
  std::vector<float> broken = pointsOn(100.0f, 100.0f, 400.0f, 400.0f);
  broken[7] = NAN;
  CHECK(!makeup::ageCropFromSample(rgba.data(), kSize, broken.data(), out.data()));
  CHECK_NEAR(out[0], -1.0, 0.0);  // sin tocar
  // Cara pegada al borde: repite el borde, sin leer fuera de la muestra.
  const std::vector<float> corner = pointsOn(0.0f, 0.0f, 200.0f, 200.0f);
  CHECK(makeup::ageCropFromSample(rgba.data(), kSize, corner.data(), out.data()));
  for (float v : out) CHECK(v >= 0.0f && v <= 1.0f);
}
