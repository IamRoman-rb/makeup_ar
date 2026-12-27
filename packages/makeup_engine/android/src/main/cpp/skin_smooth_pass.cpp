#include "skin_smooth_pass.h"

#include "gl_program.h"
#include "shader_sources.h"

namespace makeup {

namespace {

// El recuadro de la cara (~400-750 px de imagen) se reduce a 128: 2×2
// lecturas por píxel no alcanzan para promediar todo, pero el blur de
// después tapa el aliasing que quede.
constexpr char kCropDefines[] = "#define TAPS 2\n#define CLAMP_OUTSIDE 1\n";
constexpr char kOklabDefines[] = "#define TO_OKLAB 1\n";

}  // namespace

bool SkinSmoothPass::buildTarget(GlTexture& texture, GlFramebuffer& framebuffer, std::string* error) {
  GLuint id = 0;
  glGenTextures(1, &id);
  texture.reset(id);
  glBindTexture(GL_TEXTURE_2D, id);
  // RGB10_A2 (mismos 4 bytes que RGBA8): la última pasada guarda ab de OKLab
  // y con 8 bits el croma quedaría escalonado.
  glTexStorage2D(GL_TEXTURE_2D, 1, GL_RGB10_A2, kSize, kSize);
  // LINEAR: el blur usa lecturas entre texels y face.frag lee con UV continuas.
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
  glBindTexture(GL_TEXTURE_2D, 0);

  GLuint fbo = 0;
  glGenFramebuffers(1, &fbo);
  framebuffer.reset(fbo);
  glBindFramebuffer(GL_FRAMEBUFFER, fbo);
  glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, id, 0);
  const GLenum status = glCheckFramebufferStatus(GL_FRAMEBUFFER);
  glBindFramebuffer(GL_FRAMEBUFFER, 0);
  if (status != GL_FRAMEBUFFER_COMPLETE) {
    *error = "FBO del suavizado de piel incompleto: " + std::to_string(status);
    return false;
  }
  return true;
}

bool SkinSmoothPass::init(std::string* error) {
  const char* attributes[] = {"aPosition"};
  crop_ = buildGlProgram(shaders::k_crop_roi_vert, shaders::k_crop_roi_frag, attributes, 1, error, kCropDefines);
  if (!crop_) return false;
  cropMatrix_ = glGetUniformLocation(crop_.get(), "uCropMatrix");
  displayMatrix_ = glGetUniformLocation(crop_.get(), "uDisplayMatrix");
  texMatrix_ = glGetUniformLocation(crop_.get(), "uTexMatrix");
  glUseProgram(crop_.get());
  glUniform1i(glGetUniformLocation(crop_.get(), "uCamera"), 0);

  blur_ = buildGlProgram(shaders::k_skin_blur_vert, shaders::k_skin_blur_frag, attributes, 1, error, nullptr);
  blurOklab_ =
      blur_ ? buildGlProgram(shaders::k_skin_blur_vert, shaders::k_skin_blur_frag, attributes, 1, error, kOklabDefines)
            : GlProgram();
  if (!blur_ || !blurOklab_) {
    glUseProgram(0);
    return false;
  }
  blurStep_ = glGetUniformLocation(blur_.get(), "uStep");
  blurOklabStep_ = glGetUniformLocation(blurOklab_.get(), "uStep");
  glUseProgram(blur_.get());
  glUniform1i(glGetUniformLocation(blur_.get(), "uInput"), 0);
  glUseProgram(blurOklab_.get());
  glUniform1i(glGetUniformLocation(blurOklab_.get(), "uInput"), 0);
  glUseProgram(0);

  if (!buildTarget(textureA_, framebufferA_, error) || !buildTarget(textureB_, framebufferB_, error)) return false;
  MAKEUP_GL_CHECK("SkinSmoothPass::init");
  return true;
}

void SkinSmoothPass::blur(GLint stepLocation, GLuint quadVao, GLuint source, GLuint target, float stepX,
                          float stepY) {
  glBindFramebuffer(GL_FRAMEBUFFER, target);
  const GLenum attachment = GL_COLOR_ATTACHMENT0;
  glInvalidateFramebuffer(GL_FRAMEBUFFER, 1, &attachment);
  glBindTexture(GL_TEXTURE_2D, source);
  glUniform2f(stepLocation, stepX, stepY);
  glBindVertexArray(quadVao);
  glDrawArrays(GL_TRIANGLE_STRIP, 0, 4);
}

void SkinSmoothPass::render(const Roi& roi, GLuint quadVao, GLuint cameraTexture, const float* texMatrix,
                            const float* displayMatrix, int imageWidth, int imageHeight) {
  float cropMatrix[9];
  roiCropMatrix(roi, static_cast<float>(imageWidth), static_cast<float>(imageHeight), cropMatrix);

  glViewport(0, 0, kSize, kSize);
  glBindFramebuffer(GL_FRAMEBUFFER, framebufferA_.get());
  const GLenum attachment = GL_COLOR_ATTACHMENT0;
  glInvalidateFramebuffer(GL_FRAMEBUFFER, 1, &attachment);
  glUseProgram(crop_.get());
  glUniformMatrix3fv(cropMatrix_, 1, GL_FALSE, cropMatrix);
  glUniformMatrix4fv(displayMatrix_, 1, GL_FALSE, displayMatrix);
  glUniformMatrix4fv(texMatrix_, 1, GL_FALSE, texMatrix);
  glActiveTexture(GL_TEXTURE0);
  glBindTexture(MAKEUP_CAMERA_TEXTURE, cameraTexture);
  glBindVertexArray(quadVao);
  glDrawArrays(GL_TRIANGLE_STRIP, 0, 4);

  const float texel = 1.0f / static_cast<float>(kSize);
  glUseProgram(blur_.get());
  blur(blurStep_, quadVao, textureA_.get(), framebufferB_.get(), texel, 0.0f);
  glUseProgram(blurOklab_.get());
  blur(blurOklabStep_, quadVao, textureB_.get(), framebufferA_.get(), 0.0f, texel);

  glBindVertexArray(0);
  glBindTexture(GL_TEXTURE_2D, 0);
  glBindFramebuffer(GL_FRAMEBUFFER, 0);
  MAKEUP_GL_CHECK("SkinSmoothPass::render");
}

void SkinSmoothPass::release() {
  crop_.reset();
  blur_.reset();
  blurOklab_.reset();
  framebufferA_.reset();
  textureA_.reset();
  framebufferB_.reset();
  textureB_.reset();
}

}  // namespace makeup
