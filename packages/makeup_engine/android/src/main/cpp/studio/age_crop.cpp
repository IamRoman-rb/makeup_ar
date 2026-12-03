#include "studio/age_crop.h"

#include <algorithm>
#include <cmath>

namespace makeup {

bool ageCropFromSample(const uint8_t* rgba, int size, const float* points, float* out) {
  if (rgba == nullptr || points == nullptr || out == nullptr || size <= 1) return false;
  float minX = INFINITY, minY = INFINITY, maxX = -INFINITY, maxY = -INFINITY;
  for (int i = 0; i < EngineConfig::kLandmarkCount; ++i) {
    const float x = points[i * 3];
    const float y = points[i * 3 + 1];
    if (!std::isfinite(x) || !std::isfinite(y)) return false;
    minX = std::min(minX, x);
    maxX = std::max(maxX, x);
    minY = std::min(minY, y);
    maxY = std::max(maxY, y);
  }
  const float face = std::max(maxX - minX, maxY - minY);
  if (face < EngineConfig::kAgeMinFacePx) return false;
  const float side = face * (1.0f + 2.0f * EngineConfig::kAgeCropMargin);
  const float x0 = 0.5f * (minX + maxX) - 0.5f * side;
  const float y0 = 0.5f * (minY + maxY) - 0.5f * side;
  constexpr int kOut = EngineConfig::kAgeInputSize;
  const float step = side / static_cast<float>(kOut);
  const float last = static_cast<float>(size - 1);
  for (int row = 0; row < kOut; ++row) {
    const float y = std::clamp(y0 + (static_cast<float>(row) + 0.5f) * step - 0.5f, 0.0f, last);
    const int r0 = static_cast<int>(y);
    const int r1 = std::min(r0 + 1, size - 1);
    const float fy = y - static_cast<float>(r0);
    for (int col = 0; col < kOut; ++col) {
      const float x = std::clamp(x0 + (static_cast<float>(col) + 0.5f) * step - 0.5f, 0.0f, last);
      const int c0 = static_cast<int>(x);
      const int c1 = std::min(c0 + 1, size - 1);
      const float fx = x - static_cast<float>(c0);
      const uint8_t* p00 = rgba + (static_cast<size_t>(r0) * size + c0) * 4;
      const uint8_t* p01 = rgba + (static_cast<size_t>(r0) * size + c1) * 4;
      const uint8_t* p10 = rgba + (static_cast<size_t>(r1) * size + c0) * 4;
      const uint8_t* p11 = rgba + (static_cast<size_t>(r1) * size + c1) * 4;
      float* dst = out + (static_cast<size_t>(row) * kOut + col) * 3;
      for (int c = 0; c < 3; ++c) {
        const float top = p00[c] + (p01[c] - p00[c]) * fx;
        const float bottom = p10[c] + (p11[c] - p10[c]) * fx;
        dst[c] = (top + (bottom - top) * fy) / 255.0f;
      }
    }
  }
  return true;
}

}  // namespace makeup
