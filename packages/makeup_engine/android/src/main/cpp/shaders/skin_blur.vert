#version 300 es
// Blur del suavizado de piel (skin_blur.frag): quad que cubre el FBO chico.
//
// Atributos:
//   aPosition  vec2  posición en clip space, [-1, 1] (quad del Renderer).
// Salidas:
//   vUv        vec2  coordenada en la textura de entrada, [0,1].

precision highp float;

in vec2 aPosition;
out vec2 vUv;

void main() {
  gl_Position = vec4(aPosition, 0.0, 1.0);
  vUv = aPosition * 0.5 + 0.5;
}
