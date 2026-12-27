package com.makeupar.makeup_engine

import android.app.Activity
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.view.WindowManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Canal `makeup_engine`. Métodos: start, stop, setTint, setRecipe, setRenderOptions, setTrackerTuning,
 * sampleLiveLook, coachSpeak, coachStop, coachRelease, coachListen, coachListenCancel (guía de maquillaje),
 * estimateAge, hasAgeEstimator
 * (control de edad, AGE_GUARD.md), getStats,
 * resetStats, runBenchmark, analyzeFaceImage y extractPalette (Studio, F4: una foto, sin sesión).
 * Una sola sesión a la vez. Ver lib/makeup_engine.dart para el contrato.
 * Con la cámara activa la pantalla queda protegida (FLAG_SECURE: sin capturas
 * ni grabación), ver SecureScreen.
 */
class MakeupEnginePlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {
    private var channel: MethodChannel? = null
    private var context: Context? = null
    private var textures: TextureRegistry? = null
    private var session: EngineSession? = null
    // Un análisis de foto a la vez, en orden, fuera del hilo de UI (F4).
    private var stillExecutor: ExecutorService? = null
    // Voz de la guía de maquillaje (se crea al primer pedido).
    private var coachVoice: CoachVoice? = null
    // Preguntas por voz a la guía con IA (se crea al primer pedido).
    private var coachListener: CoachListener? = null
    // Muestras de la guía: su propio hilo (sin cara, cada una espera hasta
    // 1,5 s y no tiene que frenar los análisis del Studio).
    private var coachExecutor: ExecutorService? = null
    // Control de edad: se crea y se suelta en el hilo de plataforma; se usa y
    // se libera solo en coachExecutor (un hilo: las tareas quedan en orden).
    private var ageEstimator: LiteRtAgeEstimator? = null
    private val secureScreen = SecureScreen<Activity> { activity, secure ->
        if (secure) {
            activity.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        textures = binding.textureRegistry
        channel = MethodChannel(binding.binaryMessenger, CHANNEL).also { it.setMethodCallHandler(this) }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        session?.release()
        session = null
        stillExecutor?.shutdown()
        stillExecutor = null
        coachVoice?.shutdown()
        coachVoice = null
        coachListener?.shutdown()
        coachListener = null
        releaseAgeEstimator()
        coachExecutor?.shutdown()
        coachExecutor = null
        context = null
        textures = null
        secureScreen.set(false)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) = secureScreen.attach(binding.activity)

    override fun onDetachedFromActivityForConfigChanges() = secureScreen.detach()

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        secureScreen.attach(binding.activity)

    override fun onDetachedFromActivity() = secureScreen.detach()

    /** Suelta la sesión de cámara y saca la protección de pantalla. */
    private fun releaseSession() {
        session?.release()
        clearSession()
    }

    /** Olvida la sesión (ya liberada) y saca la protección de pantalla. */
    private fun clearSession() {
        session = null
        secureScreen.set(false)
        // Sin cámara no hay lecturas: el modelo no queda en memoria (2 GB).
        releaseAgeEstimator()
    }

    /** Hilo de plataforma. Libera el estimador de edad en su ejecutor. */
    private fun releaseAgeEstimator() {
        val estimator = ageEstimator ?: return
        ageEstimator = null
        coachExecutor?.execute { estimator.release() } ?: estimator.release()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> start(call, result)
            "stop" -> {
                releaseSession()
                result.success(null)
            }
            "setTint" -> {
                val r = call.argument<Double>("r") ?: 0.0
                val g = call.argument<Double>("g") ?: 0.0
                val b = call.argument<Double>("b") ?: 0.0
                val amount = call.argument<Double>("amount") ?: 0.0
                session?.setTint(r.toFloat(), g.toFloat(), b.toFloat(), amount.toFloat())
                result.success(null)
            }
            "setRecipe" -> {
                session?.setRecipe(call.argument<Map<*, *>>("recipe"))
                result.success(null)
            }
            "setRenderOptions" -> {
                val showLandmarks = call.argument<Boolean>("showLandmarks") ?: false
                val region = call.argument<Int>("region") ?: NativeBridge.REGION_FULL
                val lightAdaptation = call.argument<Boolean>("lightAdaptation") ?: true
                session?.setRenderOptions(showLandmarks, region, lightAdaptation)
                result.success(null)
            }
            "setTrackerTuning" -> {
                val minCutoff = call.argument<Double>("minCutoff") ?: Double.NaN
                val beta = call.argument<Double>("beta") ?: Double.NaN
                val smoothMesh = call.argument<Boolean>("smoothMesh") ?: false
                val lipEdge = call.argument<Boolean>("lipEdge") ?: false
                val lipContour = call.argument<Boolean>("lipContour") ?: false
                val skinSmooth = call.argument<Boolean>("skinSmooth") ?: true
                session?.setTrackerTuning(minCutoff.toFloat(), beta.toFloat(), smoothMesh, lipEdge, lipContour, skinSmooth)
                result.success(null)
            }
            "getStats" -> result.success(session?.stats())
            "resetStats" -> {
                session?.resetStats()
                result.success(null)
            }
            "runBenchmark" -> runBenchmark(result)
            "analyzeFaceImage" -> analyzeStill(call, result) { analyzer, bytes -> analyzer.analyzeFace(bytes) }
            "sampleLiveLook" -> sampleLiveLook(result)
            "estimateAge" -> estimateAge(result)
            "hasAgeEstimator" -> result.success(context?.let { LiteRtAgeEstimator.hasModel(it) } ?: false)
            "coachSpeak" -> {
                val text = call.argument<String>("text")
                val locale = call.argument<String>("locale") ?: "es"
                val currentContext = context
                if (text.isNullOrEmpty() || currentContext == null) {
                    result.success(false)
                } else {
                    val voice = coachVoice ?: CoachVoice(currentContext).also { coachVoice = it }
                    voice.speak(text, locale) { spoken -> result.success(spoken) }
                }
            }
            "coachStop" -> {
                coachVoice?.stop()
                result.success(null)
            }
            "coachRelease" -> {
                coachVoice?.shutdown()
                coachVoice = null
                coachListener?.shutdown()
                coachListener = null
                result.success(null)
            }
            "coachListen" -> {
                val locale = call.argument<String>("locale") ?: "es"
                val currentContext = context
                if (currentContext == null) {
                    result.success(CoachListener.result(CoachListener.STATUS_UNAVAILABLE))
                } else {
                    val listener = coachListener ?: CoachListener(currentContext).also { coachListener = it }
                    listener.listen(locale) { value -> result.success(value) }
                }
            }
            "coachListenCancel" -> {
                coachListener?.cancel()
                result.success(null)
            }
            "extractPalette" -> analyzeStill(call, result) { analyzer, bytes -> analyzer.palette(bytes) }
            else -> result.notImplemented()
        }
    }

    private fun start(call: MethodCall, result: MethodChannel.Result) {
        val currentContext = context
        val currentTextures = textures
        if (currentContext == null || currentTextures == null) {
            result.error("not_attached", "El plugin no está adjunto a un FlutterEngine", null)
            return
        }
        if (session != null) {
            result.error("already_started", "Ya hay una sesión activa: llamá a stop() primero", null)
            return
        }
        val newSession = EngineSession(currentContext, currentTextures)
        session = newSession
        // Antes de abrir la cámara: el primer frame ya sale protegido.
        secureScreen.set(true)
        try {
            startSession(newSession, call.argument<Int>("rotationDegrees"), result)
        } catch (e: Exception) {
            // CameraAccessException y similares salen de start() de forma síncrona:
            // sin esto la sesión quedaría huérfana y todo start() siguiente fallaría.
            newSession.release()
            if (session === newSession) clearSession()
            result.error("start_failed", e.message, null)
        }
    }

    private fun startSession(newSession: EngineSession, rotationDegrees: Int?, result: MethodChannel.Result) {
        newSession.start(rotationDegrees) { outcome ->
            outcome.fold(
                onSuccess = { info ->
                    result.success(
                        mapOf(
                            "textureId" to info.textureId,
                            "width" to info.output.width,
                            "height" to info.output.height,
                            "previewWidth" to info.preview.width,
                            "previewHeight" to info.preview.height,
                            "sensorOrientation" to info.sensorOrientation,
                            "rotationDegrees" to info.rotationDegrees,
                            "fpsMin" to info.fpsRange?.first,
                            "fpsMax" to info.fpsRange?.last,
                            "glInfo" to info.glInfo,
                        ),
                    )
                },
                onFailure = { error ->
                    newSession.release()
                    if (session === newSession) clearSession()
                    val code = (error as? EngineException)?.code ?: "start_failed"
                    result.error(code, error.message, null)
                },
            )
        }
    }

    /** Minutos de trabajo: en un hilo propio, nunca en el de UI. */
    private fun runBenchmark(result: MethodChannel.Result) {
        val currentContext = context
        if (currentContext == null) {
            result.error("not_attached", "El plugin no está adjunto a un FlutterEngine", null)
            return
        }
        val mainHandler = Handler(Looper.getMainLooper())
        Thread({
            val outcome = runCatching { ModelBenchmark.run(currentContext).map { it.toMap() } }
            mainHandler.post {
                outcome.fold(
                    onSuccess = { result.success(it) },
                    onFailure = { result.error("benchmark_failed", it.message, null) },
                )
            }
        }, "makeup-benchmark").start()
    }

    /**
     * Foto (bytes JPEG/PNG) -> números, en el executor del Studio. Responde
     * List<Double>; "bad_image" si no se pudo decodificar.
     */
    private fun analyzeStill(
        call: MethodCall,
        result: MethodChannel.Result,
        work: (StillImageAnalyzer, ByteArray) -> FloatArray?,
    ) {
        val currentContext = context
        val bytes = call.argument<ByteArray>("bytes")
        if (currentContext == null) {
            result.error("not_attached", "El plugin no está adjunto a un FlutterEngine", null)
            return
        }
        if (bytes == null || bytes.isEmpty()) {
            result.error("bad_image", "Faltan los bytes de la foto", null)
            return
        }
        val executor = backgroundExecutor()
        val mainHandler = Handler(Looper.getMainLooper())
        val cameraActive = session != null
        executor.execute {
            val outcome = runCatching { work(StillImageAnalyzer(currentContext, cameraActive), bytes) }
            mainHandler.post {
                outcome.fold(
                    onSuccess = { values ->
                        if (values == null) {
                            result.error("bad_image", "No se pudo leer la foto", null)
                        } else {
                            result.success(values.map { it.toDouble() })
                        }
                    },
                    onFailure = { result.error("analysis_failed", it.message, null) },
                )
            }
        }
    }

    /**
     * Guía de maquillaje: mide la cara de la sesión en vivo en el executor de
     * fondo del Studio. Responde List<Double>, o null sin sesión o sin cara.
     */
    private fun sampleLiveLook(result: MethodChannel.Result) {
        val current = session
        if (current == null) {
            result.success(null)
            return
        }
        val mainHandler = Handler(Looper.getMainLooper())
        val executor = coachExecutor ?: newBackgroundExecutor("makeup-coach").also { coachExecutor = it }
        executor.execute {
            val outcome = runCatching { current.sampleLiveLook() }
            mainHandler.post {
                outcome.fold(
                    onSuccess = { values -> result.success(values?.map { it.toDouble() }) },
                    onFailure = { result.error("analysis_failed", it.message, null) },
                )
            }
        }
    }

    /**
     * Control de edad (docs/ar_engine/AGE_GUARD.md): una lectura de la cara de
     * la sesión en vivo en el executor de la guía. Responde un mapa con status
     * (ok, no_model, no_face, throttled, failed, no_session) y, con ok,
     * minorProbability y threshold.
     */
    private fun estimateAge(result: MethodChannel.Result) {
        val current = session
        val currentContext = context
        if (current == null || currentContext == null) {
            result.success(mapOf("status" to "no_session"))
            return
        }
        val mainHandler = Handler(Looper.getMainLooper())
        val executor = coachExecutor ?: newBackgroundExecutor("makeup-coach").also { coachExecutor = it }
        val estimator = ageEstimator ?: LiteRtAgeEstimator(currentContext).also { ageEstimator = it }
        executor.execute {
            val outcome = runCatching { estimator.estimate(current).toMap() }
            mainHandler.post {
                result.success(outcome.getOrElse { mapOf("status" to LiteRtAgeEstimator.AgeEstimate.FAILED) })
            }
        }
    }

    // Prioridad de fondo: la sesión de cámara y el tracker en vivo van primero
    // (el pool de LiteRT del Studio se crea desde este hilo).
    private fun backgroundExecutor(): ExecutorService =
        stillExecutor ?: newBackgroundExecutor("makeup-still").also { stillExecutor = it }

    private fun newBackgroundExecutor(name: String): ExecutorService =
        Executors.newSingleThreadExecutor { runnable ->
            Thread({
                Process.setThreadPriority(Process.THREAD_PRIORITY_BACKGROUND)
                runnable.run()
            }, name)
        }

    private companion object {
        const val CHANNEL = "makeup_engine"
    }
}
