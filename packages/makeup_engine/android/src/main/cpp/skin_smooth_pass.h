// Suavizado de piel (plan de calidad 1.1; docs/ar_engine/motor_ar_propio.md).
//
// render(): copia el recuadro de la cara de la cámara a un FBO RGBA8 de
// kSkinSmoothSize² (shaders crop_roi, 2×2 lecturas por píxel) y le aplica un
// blur gaussiano separable (skin_blur, 2 pasadas con un FBO intermedio; la
// segunda escribe OKLab empaquetado en RGB10_A2). El resultado queda en
// texture() para que face.frag lo lea con GL_LINEAR.
// Se llama antes de enlazar el framebuffer de salida: en una GPU de tiles
// (Mali) cada pasada es un render pass chico propio y no corta el principal.
// Todos los objetos GL se crean en init(): cero allocations por frame.
#pragma once

#include <string>

#include "engine_config.h"
#include "gl_utils.h"
#include "tracking/roi.h"

namespace makeup {

class SkinSmoothPass {
 public:
  static constexpr int kSize = EngineConfig::kSkinSmoothSize;

  bool init(std::string* error);
  void release();

  // [displayMatrix]: UV de salida -> UV de cámara SIN espejo (como CropPass).
  // Deja enlazado el framebuffer 0 y la unidad de textura 0 activa.
  void render(const Roi& roi, GLuint quadVao, GLuint cameraTexture, const float* texMatrix,
              const float* displayMatrix, int imageWidth, int imageHeight);

  // Recorte suavizado (OKLab empaquetado, ver skin_blur.frag) del último render().
  GLuint texture() const { return textureA_.get(); }

 private:
  bool buildTarget(GlTexture& texture, GlFramebuffer& framebuffer, std::string* error);
  void blur(GLint stepLocation, GLuint quadVao, GLuint source, GLuint target, float stepX, float stepY);

  GlProgram crop_;
  GLint cropMatrix_ = -1;
  GLint displayMatrix_ = -1;
  GLint texMatrix_ = -1;
  GlProgram blur_;
  GLint blurStep_ = -1;
  // Última pasada: escribe OKLab empaquetado (skin_blur.frag, TO_OKLAB).
  GlProgram blurOklab_;
  GLint blurOklabStep_ = -1;
  // A: recorte y resultado final; B: intermedio (blur horizontal).
  GlTexture textureA_;
  GlFramebuffer framebufferA_;
  GlTexture textureB_;
  GlFramebuffer framebufferB_;
};

}  // namespace makeup
