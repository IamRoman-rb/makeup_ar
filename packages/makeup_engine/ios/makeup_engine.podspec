#
# Plugin makeup_engine para iOS (fase 4; docs/ar_engine/IOS.md).
#
# El C++ del motor es el mismo de Android (android/src/main/cpp): Classes/core
# tiene un .cpp por fuente que solo la incluye y Classes/generated el header de
# shaders; los genera tools/ios/gen_ios_sources.py (CocoaPods no compila
# archivos fuera de la carpeta del pod). Gráficos: OpenGL ES 3 de EAGL
# (deprecado por Apple pero soportado), así el núcleo y los shaders son los
# mismos. Inferencia: TensorFlowLiteSwift (LiteRT, Apache 2.0) con Metal.
#
require 'fileutils'

# Los modelos son los mismos .tflite de Android (Apache 2.0, ver
# third_party/mediapipe_face_landmarker). CocoaPods no toma recursos fuera de
# la carpeta del pod: se copian a Models/ (en .gitignore) cada vez que
# `pod install` evalúa este podspec, así no se duplican en el repo.
models_src = File.expand_path('../android/src/main/assets/makeup_engine/models', __dir__)
models_dst = File.expand_path('Models', __dir__)
FileUtils.mkdir_p(models_dst)
Dir.glob(File.join(models_src, '*.tflite')).each { |f| FileUtils.cp(f, models_dst) }

Pod::Spec.new do |s|
  s.name             = 'makeup_engine'
  s.version          = '0.1.0'
  s.summary          = 'Motor AR de maquillaje propio (cámara -> OpenGL ES 3 -> Texture).'
  s.homepage         = 'https://github.com/IamRoman-rb/makeup_ar'
  s.license          = { :type => 'Propietaria' }
  s.author           = { 'makeup_ar' => 'roman.borla2004@gmail.com' }
  s.source           = { :path => '.' }
  s.platform         = :ios, '15.0'
  s.swift_version    = '5.0'
  # TensorFlowLiteC es un binario estático: con use_frameworks! el pod tiene que ser estático.
  s.static_framework = true

  s.source_files        = 'Classes/**/*.{swift,h,cpp}'
  s.public_header_files = 'Classes/engine_c_api.h'
  s.dependency 'Flutter'
  s.dependency 'TensorFlowLiteSwift', '~> 2.17.0'
  s.dependency 'TensorFlowLiteSwift/Metal', '~> 2.17.0'
  s.frameworks = 'AVFoundation', 'CoreMedia', 'CoreVideo', 'OpenGLES', 'UIKit'
  s.libraries  = 'c++'

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'CLANG_CXX_LANGUAGE_STANDARD' => 'c++17',
    'GCC_PREPROCESSOR_DEFINITIONS' => '$(inherited) GLES_SILENCE_DEPRECATION=1',
    'OTHER_CPLUSPLUSFLAGS' => '$(inherited) -fno-exceptions -fno-rtti',
    'HEADER_SEARCH_PATHS' => '$(inherited) "${PODS_TARGET_SRCROOT}/../android/src/main/cpp" ' \
                             '"${PODS_TARGET_SRCROOT}/Classes/generated"',
    # Flutter no publica arm64 para el simulador en todas las versiones.
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386',
  }

  # Bundle de recursos: con static_framework el código queda en el binario de
  # la app y una copia al framework del pod no llegaría al .app.
  s.resource_bundles = {
    'makeup_engine_models' => ['Models/*.tflite'],
  }
end
