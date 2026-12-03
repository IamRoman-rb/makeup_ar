package com.makeupar.makeup_engine

import android.content.Context
import android.os.SystemClock
import android.util.Log
import com.google.ai.edge.litert.Accelerator
import com.google.ai.edge.litert.CompiledModel
import com.google.ai.edge.litert.Environment
import com.google.ai.edge.litert.TensorBuffer
import org.json.JSONObject

/**
 * Control de edad (docs/ar_engine/AGE_GUARD.md): P(menor de 20) de la cara de
 * la sesión en vivo, con el modelo propio entrenado con FairFace
 * (tools/model/age). Corre en el ejecutor de la guía (un hilo de fondo), en
 * CPU: el modelo es chico y la GPU es del tracker.
 *
 * Sin el modelo en los assets (todavía no se entrenó) responde
 * [AgeEstimate.NO_MODEL] y la app usa solo la fecha de nacimiento. No guarda
 * nada: el recorte vive en [input] hasta la próxima lectura.
 */
internal class LiteRtAgeEstimator(private val context: Context) {
    data class AgeEstimate(val status: String, val minorProbability: Float = Float.NaN, val threshold: Float = Float.NaN) {
        fun toMap(): Map<String, Any?> = mapOf(
            "status" to status,
            "minorProbability" to minorProbability.takeIf { it.isFinite() }?.toDouble(),
            "threshold" to threshold.takeIf { it.isFinite() }?.toDouble(),
        )

        companion object {
            const val OK = "ok"
            const val NO_MODEL = "no_model"
            const val NO_FACE = "no_face"
            const val THROTTLED = "throttled"
            const val FAILED = "failed"
        }
    }

    private val config = NativeBridge.nativeGetConfig()
    private val inputSize = config[NativeBridge.CONFIG_AGE_INPUT_SIZE]
    private val minIntervalMs = config[NativeBridge.CONFIG_AGE_MIN_INTERVAL_MS].toLong()

    // Solo el hilo del ejecutor.
    private val input = FloatArray(inputSize * inputSize * 3)
    private var environment: Environment? = null
    private var model: CompiledModel? = null
    private var inputs: List<TensorBuffer> = emptyList()
    private var outputs: List<TensorBuffer> = emptyList()
    private var threshold = Float.NaN
    private var loadTried = false
    private var lastRunMs = Long.MIN_VALUE / 2

    /** Hilo del ejecutor. Una lectura; nunca más seguido que kAgeMinIntervalMs. */
    fun estimate(session: EngineSession): AgeEstimate {
        if (!ensureLoaded()) return AgeEstimate(AgeEstimate.NO_MODEL)
        val now = SystemClock.uptimeMillis()
        if (now - lastRunMs < minIntervalMs) return AgeEstimate(AgeEstimate.THROTTLED)
        if (!session.sampleAgeInput(input)) return AgeEstimate(AgeEstimate.NO_FACE)
        // Solo las lecturas con cara cuentan para el intervalo mínimo.
        lastRunMs = now
        val loaded = model ?: return AgeEstimate(AgeEstimate.NO_MODEL)
        return try {
            inputs[0].writeFloat(input)
            loaded.run(inputs, outputs)
            // Salidas de export_age.py: [1] P(menor) y [9] rangos.
            val probability = outputs.map { it.readFloat() }.firstOrNull { it.size == 1 }?.get(0) ?: Float.NaN
            if (!probability.isFinite()) {
                AgeEstimate(AgeEstimate.FAILED)
            } else {
                AgeEstimate(AgeEstimate.OK, probability.coerceIn(0f, 1f), threshold)
            }
        } catch (e: Exception) {
            Log.w(TAG, "estimador de edad: ${e.message}")
            AgeEstimate(AgeEstimate.FAILED)
        } finally {
            input.fill(0f)
        }
    }

    /** Hilo del ejecutor (o el de plataforma si el ejecutor ya no existe). */
    fun release() {
        inputs.forEach { it.close() }
        outputs.forEach { it.close() }
        model?.close()
        environment?.close()
        inputs = emptyList()
        outputs = emptyList()
        model = null
        environment = null
    }

    private fun ensureLoaded(): Boolean {
        if (model != null) return true
        if (loadTried) return false
        loadTried = true
        if (!hasModel(context)) {
            Log.i(TAG, "sin estimador de edad en los assets: rige solo la fecha de nacimiento")
            return false
        }
        return try {
            val json = context.assets.open("${ModelAssets.ASSET_DIR}/${ModelAssets.AGE_THRESHOLD}").use {
                JSONObject(it.bufferedReader().readText())
            }
            threshold = json.getDouble("threshold").toFloat()
            require(threshold in 0f..1f) { "umbral fuera de rango" }
            val env = Environment.create()
            environment = env
            val options = CompiledModel.Options(Accelerator.CPU).apply {
                cpuOptions = CompiledModel.CpuOptions(numThreads = CPU_THREADS)
            }
            val created = CompiledModel.create(ModelAssets.file(context, ModelAssets.AGE_ESTIMATOR), options, env)
            model = created
            inputs = created.createInputBuffers()
            outputs = created.createOutputBuffers()
            true
        } catch (e: Exception) {
            Log.w(TAG, "no se pudo cargar el estimador de edad: ${e.message}")
            release()
            false
        }
    }

    companion object {
        /** El modelo y su umbral están en los assets (sin cargarlos). */
        fun hasModel(context: Context): Boolean {
            val assets = context.assets.list(ModelAssets.ASSET_DIR).orEmpty()
            return ModelAssets.AGE_ESTIMATOR in assets && ModelAssets.AGE_THRESHOLD in assets
        }

        private const val TAG = "makeup_age"
        private const val CPU_THREADS = 1
    }
}
