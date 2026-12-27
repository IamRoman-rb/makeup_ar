#version 300 es
// Blur gaussiano separable del suavizado de piel (SkinSmoothPass): una
// dirección por pasada sobre el recorte de la cara de kSkinSmoothSize²
// (horizontal y después vertical). La entrada se filtra con GL_LINEAR: 5
// lecturas dan 9 pesos binomiales (fila 12 de Pascal sin los dos términos de
// cada punta: 924, 792+495, 220+66 sobre 4070; sigma ~1,7 px), a 1,3846 y
// 3,2308 px del centro.
//
// Lecturas de textura por fragmento: 5 (textura chica del recorte, no la cámara).
// Uniforms:
//   uInput  sampler2D  recorte (o la pasada anterior) en sRGB, unidad 0.
//   uStep   vec2       un texel en la dirección del blur ((1/N, 0) o (0, 1/N)).
// El blur se hace en sRGB: el suavizado compara L de OKLab con la de la
// cámara y la diferencia de promediar en sRGB o en lineal es chica frente
// a kSkinSmoothSpot.
// Con TO_OKLAB (la última pasada) escribe OKLab empaquetado para que
// face.frag no convierta por píxel de pantalla lo que es un dato de 128²:
//   r = L, gb = ab · 1,25 + 0,5 (ab en ±0,4 -> [0,1]; textura RGB10_A2).

precision mediump float;

uniform mediump sampler2D uInput;
// highp: coordenadas de textura y offsets de fracción de texel.
uniform highp vec2 uStep;

in highp vec2 vUv;
out vec4 fragColor;

#define W0 0.2270270
#define W1 0.3162162
#define W2 0.0702703
#define O1 1.3846154
#define O2 3.2307692

#ifdef TO_OKLAB
// @include color.glsl
#endif

void main() {
  vec3 sum = texture(uInput, vUv).rgb * W0;
  sum += texture(uInput, vUv + uStep * O1).rgb * W1;
  sum += texture(uInput, vUv - uStep * O1).rgb * W1;
  sum += texture(uInput, vUv + uStep * O2).rgb * W2;
  sum += texture(uInput, vUv - uStep * O2).rgb * W2;
#ifdef TO_OKLAB
  highp vec3 lab = linearToOklab(srgbToLinear(sum));
  fragColor = vec4(lab.x, clamp(lab.yz * 1.25 + 0.5, 0.0, 1.0), 1.0);
#else
  fragColor = vec4(sum, 1.0);
#endif
}
