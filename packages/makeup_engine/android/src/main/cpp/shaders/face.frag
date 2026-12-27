#version 300 es
#extension GL_OES_EGL_image_external_essl3 : require
// Capa de cara (P5): base, contorno, rubor e iluminador en una sola pasada.
// Especificación y tests: tools/makeup/face_shading.py (compose); si cambia
// uno, cambia el otro.
//
//   a_i   = máscara_i · intensidad_i · orientación   (máscaras: mapa de cara;
//           el rubor es piel · gaussiana analítica)
//   s     = L_píxel / L_piel_medida                  (sombreado de la piel real)
//   corrector (después de la base, a_c = mapa del corrector · intensidad ·
//           orientación): su color se sombrea con
//           s_c = mix(s, max(s, 1), a_c · levante), así tapa la ojera (más
//           oscura que la piel media) sin oscurecer la piel ya iluminada
//   base: antes de su color empareja el tono. Con d = s - 1,
//           e = uFoundationEven · a_base · exp(-(d / FOUNDATION_SPOT)²)
//           s' = 1 + d · (1 - e); L += L_piel · (s' - s); ab escala con L
//           (croma conservado). Achica pecas, manchas y brillitos; el relieve
//           grande (sombras de la cara) casi no cambia. Las capas siguientes
//           usan s' (si no, ab · s grisaba las pecas bajo el rubor).
//   suavizado de piel (antes de todo, solo con base: uSmoothAmount > 0):
//           d² = ΔL² + SMOOTH_CHROMA_WEIGHT · |Δab|²   (píxel - blur de la cara)
//           w = uSmoothAmount · piel · orientación · exp(-d² / uSmoothSpot²)
//           lab = mix(lab, lab_blur, w)
//           El detalle chico (poros, pecas, manchas) se va hacia el blur; los
//           bordes grandes (ojos, nariz, boca: |d| >> spot) quedan.
//   por capa, en orden (base, corrector, contorno, rubor, iluminador):
//           L     = mix(L, (color_i · s).L, a_i · lumaFollow_i)
//           ab    = mix(ab, (color_i · s).ab, a_i · croma_i)
//           (croma_i = 1 salvo la base: uFoundationChroma)
//           brillo = mix(brillo, brillo_i, a_i)       (solo el iluminador tiene)
//   color = OKLab -> lineal bajando croma si sale de gamut (color.glsl)
//   + brillo · iluminado(s), aditivo en lineal
//   salida: layerOver(color, cámara, 1 - Π(1 - a_i)) (blending premultiplicado)
//
// Lecturas de textura por fragmento: 4 (mapa de cara RGBA8 de ~115 KB; mapa
// del corrector R8 de ~29 KB, solo si la receta tiene corrector: rama por
// uniform; y, solo donde hay alguna capa, la cámara y, si hay suavizado, el
// recorte suavizado RGBA8 de 64 KB).
// Uniforms:
//   uCamera        samplerExternalOES  frame de cámara (sRGB), unidad 0.
//   uFaceMap       sampler2D  mapa de cara RGBA8 (mesh/face_maps.h), unidad 2:
//                             .r piel, .g contorno, .b iluminador, .a zona de
//                             efectos mejillas + nariz, [0,1].
//   uConcealerMap  sampler2D  mapa del corrector R8 (mesh/face_maps.h),
//                             unidad 6: máscara de la ojera (generada ya
//                             multiplicada por el canal de piel), [0,1].
//   uConcealerLab  vec3   OKLab del corrector (L en [0,1], a/b en ±0,4).
//   uConcealerAmount float opacidad del corrector × fundido, [0,1]; 0 = sin
//                         corrector (no se lee su mapa).
//   uConcealerLift float  cuánto levanta el sombreado de la ojera con
//                         opacidad 1, [0,1] (engine_config.h).
//   uSkinLightness float  L OKLab medida de la piel, [0,1] (o 0,55 si no hay);
//                         Renderer la limita a >= 0,1.
//   uLayerLab[4]   vec3   OKLab de cada capa (L en [0,1], a/b en ±0,4), en el
//                         orden de mezcla (face_style.h: kFace*).
//   uLayerAmount   vec4   intensidad de cada capa × fundido del tracker, [0,1];
//                         0 = capa apagada.
//   uLayerLumaFollow vec4 cuánto sigue la L de cada capa a la de su color,
//                         [0,1] (1 salvo la base y el iluminador).
//   uFoundationEven float cuánto empareja la base el tono con cobertura 1,
//                         [0,1] (engine_config.h: kFoundationEvenness).
//   uSkinSmooth    sampler2D  recorte suavizado de la cara en OKLab empaquetado
//                             (r = L, gb = ab·1,25+0,5; RGB10_A2, GL_LINEAR),
//                             unidad 8 (SkinSmoothPass).
//   uSmoothAmount  float  intensidad del suavizado × fundido, [0,1]; 0 = sin
//                         suavizado (no se lee el recorte).
//   uSmoothSpot    float  diferencia de L en que el suavizado casi no actúa,
//                         (0, ~0,2] (kSkinSmoothSpot).
//   uFoundationChroma float cuánto toma la base el croma de su color con
//                         cobertura 1, [0,1] (kFoundationChromaFollow).
//   uHighlightShine float brillo aditivo máximo del iluminador, [0, ~0,3]
//                         (lineal).
//   uEffectAmount  vec3   (EFFECTS) pecas (opacidad [0,1]), glitter (brillo de
//                         cada destello [0,1]) y sheen (ganancia relativa de la
//                         luz [0, ~0,4]),
//                         × fundido; 0 = apagado.
//   uEffectOnSkin  vec3   (EFFECTS) por efecto: 1 = región full_face (canal de
//                         piel), 0 = cheeks_nose (canal A).
//   uEffectDensity vec2   (EFFECTS) probabilidad por celda de glitter y pecas, [0,1].
//   uGlitterColor  vec3   (EFFECTS) color de los destellos del glitter, lineal con
//                         canal máximo 1 (blanco sin sparkleColor; face_style.h:
//                         sparkleRgb).
//   uTime          float  (EFFECTS) segundos, módulo 1000.
//
// Variante EFFECTS (Renderer la usa si la receta tiene efectos de cara):
//   pecas    puntos por celda (hash: presencia, centro, radio), color = la piel
//            del píxel más oscura y cálida (proporcional: vale en todo tono);
//            capa después de la base.
//   glitter  destellos por celda que cambian con el tiempo, aditivos.
//   sheen    aclarado relativo donde la piel ya está más iluminada.

precision mediump float;

// @include color.glsl

uniform mediump samplerExternalOES uCamera;
// mediump explícito: el default de sampler2D en ES 3.00 es lowp.
uniform mediump sampler2D uFaceMap;
uniform mediump sampler2D uConcealerMap;
uniform highp float uSkinLightness;
uniform highp vec3 uLayerLab[4];
uniform vec4 uLayerAmount;
uniform vec4 uLayerLumaFollow;
uniform float uHighlightShine;
uniform highp vec3 uConcealerLab;
uniform float uConcealerAmount;
uniform float uConcealerLift;
uniform float uFoundationEven;
uniform float uFoundationChroma;
uniform mediump sampler2D uSkinSmooth;
// Peso del croma en la compuerta del suavizado (tools/makeup: skin_smooth).
#define SMOOTH_CHROMA_WEIGHT 4.0
uniform float uSmoothAmount;
// highp: se eleva al cuadrado y divide diferencias chicas.
uniform highp float uSmoothSpot;
// Ancho de la gaussiana de la base sobre s - 1: pecas y manchas (±0,3) se
// emparejan, las sombras del relieve (s ~ 0,6) casi no.
#define FOUNDATION_SPOT 0.3

#ifdef EFFECTS
uniform vec3 uEffectAmount;
uniform vec3 uEffectOnSkin;
uniform vec2 uEffectDensity;
uniform vec3 uGlitterColor;
uniform highp float uTime;

// Celdas sobre el mapa de media cara (~1,5 mm las pecas, ~1 mm el glitter).
#define FRECKLE_CELLS vec2(80.0, 140.0)
#define GLITTER_CELLS vec2(120.0, 210.0)
#define GLITTER_RATE 5.0
#define TICK_PERIOD 256.0
// Pecas: L × 0,74 y croma × 1,2 / 1,35 (más oscuras y más cálidas que la piel).
#define FRECKLE_SCALE vec3(0.74, 1.2, 1.35)
#endif


// highp: coordenadas de textura (ver camera_quad.vert).
in highp vec2 vTexCoord;
in highp vec2 vMapUv;
in highp vec2 vCheek;
in highp vec2 vSmoothUv;
in float vFacing;
flat in float vSide;
out vec4 fragColor;

// Mezcla una capa en OKLab, su brillo y acumula lo que queda sin cubrir.
void mixLayer(inout highp vec3 lab, inout highp float keep, inout float shine, highp vec3 lit, float a,
              float lumaFollow, float chroma, float layerShine) {
  lab = vec3(clamp(mix(lab.x, lit.x, a * lumaFollow), 0.0, 1.0), mix(lab.yz, lit.yz, a * chroma));
  shine = mix(shine, layerShine, a);  // una capa encima tapa el brillo de abajo
  keep *= 1.0 - a;
}

void main() {
  vec4 map = texture(uFaceMap, vMapUv);
  // Rubor analítico: la coordenada ya viene escalada por los sigmas.
  float cheek = exp(-0.5 * dot(vCheek, vCheek));
  vec4 a = clamp(vec4(map.r, map.g, map.r * cheek, map.b) * uLayerAmount * vFacing, 0.0, 1.0);
  // Rama por uniform: una receta sin corrector no lee su mapa.
  float concealer = 0.0;
  if (uConcealerAmount > 0.0) {
    concealer = clamp(texture(uConcealerMap, vMapUv).r * uConcealerAmount * vFacing, 0.0, 1.0);
  }
  vec3 effect = vec3(0.0);  // pecas, glitter, sheen ya por máscara
  float freckle = 0.0;
#ifdef EFFECTS
  effect = mix(vec3(map.a), vec3(map.r), uEffectOnSkin) * uEffectAmount * vFacing;
  // Pecas: un punto por celda (si toca), con centro y radio propios. fwidth
  // antes de cualquier rama.
  highp vec2 fc = vMapUv * FRECKLE_CELLS;
  // Piso: con aa 0 smoothstep tendría bordes iguales (indefinido); techo: de
  // lejos el punto se vuelve un promedio gris en vez de desaparecer.
  highp float faa = clamp(fwidth(fc.x), 1.0e-3, 0.5);
  // Rama por uniform: una receta sin pecas no paga los hash.
  if (uEffectAmount.x > 0.0) {
    highp vec2 fcell = floor(fc) + vec2(vSide * 613.0, 0.0);
    vec2 center = vec2(hash12(fcell + 17.0), hash12(fcell + 41.0)) * 0.6 + 0.2;
    float radius = mix(0.1, 0.26, hash12(fcell + 73.0));
    float present = step(hash12(fcell), uEffectDensity.y);
    freckle = present * (1.0 - smoothstep(radius - faa, radius + faa, length(fract(fc) - center))) * effect.x;
  }
#endif
  // Sin ninguna capa en el píxel (fuera de la piel o receta sin cara): no
  // cambia nada. Coherente por zonas grandes.
  if (a.x + a.y + a.z + a.w + concealer + freckle + effect.y + effect.z <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }
  // La cámara se lee después de la salida temprana: la textura externa es la
  // lectura cara (el driver convierte YUV) y la pasada cubre toda la cara
  // aunque la receta tenga solo algunas regiones. Sin mipmaps (OES), leerla
  // dentro de la rama no depende de derivadas: el resultado es el mismo.
  vec3 camera = texture(uCamera, vTexCoord).rgb;

  // highp: entrada de oklabToLinearInGamut (ver color.glsl).
  highp vec3 lab = linearToOklab(srgbToLinear(camera));
  // Suavizado de piel (ver encabezado). Rama por uniform: sin base no se lee
  // el recorte. map.r ya excluye ojos, cejas y labios.
  // El recorte ya viene en OKLab (skin_blur.frag, TO_OKLAB). La compuerta
  // mira también el croma: en un borde de L parecida (labio, pelo, fondo) el
  // croma distinto frena el suavizado y no se corre el color.
  if (uSmoothAmount > 0.0 && map.r > 0.0) {
    vec3 packed = texture(uSkinSmooth, vSmoothUv).rgb;
    // highp: d² / spot² con diferencias chicas (spot 0,08).
    highp vec3 smoothLab = vec3(packed.r, (packed.gb - 0.5) * 0.8);
    highp vec3 delta = lab - smoothLab;
    highp float d2 = delta.x * delta.x + SMOOTH_CHROMA_WEIGHT * dot(delta.yz, delta.yz);
    float w = uSmoothAmount * map.r * vFacing * exp(-d2 / (uSmoothSpot * uSmoothSpot));
    lab = mix(lab, smoothLab, w);
  }
  // max: la CPU ya la limita a >= 0,1; esto cubre un uniform sin cargar (0).
  highp float shading = clamp(lab.x / max(uSkinLightness, 0.1), 0.0, SHADING_MAX);
  // El brillo del iluminador mira la luz real, no la emparejada por la base.
  highp float lightShading = shading;
  // Base: empareja el tono (ver encabezado). Sin base (a.x 0) no cambia nada.
  if (uFoundationEven > 0.0 && a.x > 0.0) {
    highp float d = shading - 1.0;
    highp float e = uFoundationEven * a.x * exp(-(d * d) / (FOUNDATION_SPOT * FOUNDATION_SPOT));
    highp float evenShading = 1.0 + d * (1.0 - e);
    highp float evenL = clamp(lab.x + max(uSkinLightness, 0.1) * (evenShading - shading), 0.0, 1.0);
    lab = vec3(evenL, lab.yz * (evenL / max(lab.x, 1.0e-3)));
    shading = evenShading;
  }
  // highp: con fp16, 1 - a para a < ~2e-4 da 1 y el borde de las máscaras
  // quedaba sin cobertura.
  highp float keep = 1.0;
  float shine = 0.0;
  mixLayer(lab, keep, shine, uLayerLab[0] * shading, a.x, uLayerLumaFollow.x, uFoundationChroma, 0.0);
  highp float concealerShading = mix(shading, max(shading, 1.0), concealer * uConcealerLift);
  mixLayer(lab, keep, shine, uConcealerLab * concealerShading, concealer, 1.0, 1.0, 0.0);
#ifdef EFFECTS
  // Color de las pecas: la piel (ya con la base) más oscura y más cálida.
  highp vec3 freckleLab = lab * FRECKLE_SCALE;
  mixLayer(lab, keep, shine, freckleLab, freckle, 1.0, 1.0, 0.0);
#endif
  mixLayer(lab, keep, shine, uLayerLab[1] * shading, a.y, uLayerLumaFollow.y, 1.0, 0.0);
  mixLayer(lab, keep, shine, uLayerLab[2] * shading, a.z, uLayerLumaFollow.z, 1.0, 0.0);
  mixLayer(lab, keep, shine, uLayerLab[3] * shading, a.w, uLayerLumaFollow.w, 1.0, uHighlightShine);
  vec3 outLinear = oklabToLinearInGamut(lab);
  // Brillo del iluminador (blanco) y destellos del glitter con su color.
  vec3 shineRgb = vec3(shine);

#ifdef EFFECTS
  if (uEffectAmount.y > 0.0) {
    highp vec2 gcell = floor(vMapUv * GLITTER_CELLS) + vec2(vSide * 997.0, 0.0);
    highp float tick = mod(floor(uTime * GLITTER_RATE), TICK_PERIOD);
    float sparkle = step(1.0 - uEffectDensity.x, hash12(gcell + vec2(tick * 17.0, tick * 31.0)));
    shineRgb += (sparkle * effect.y) * uGlitterColor;
  }
  outLinear *= 1.0 + effect.z * smoothstep(SHEEN_SHADING_LOW, SHEEN_SHADING_HIGH, lightShading);
#endif
  shineRgb *= smoothstep(SHINE_SHADING_LOW, SHINE_SHADING_HIGH, lightShading);
  outLinear = min(outLinear + shineRgb, vec3(1.0));
  fragColor = layerOver(linearToSrgb(outLinear), camera, 1.0 - keep);
}
