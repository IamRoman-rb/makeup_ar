package com.makeupar.makeup_engine

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer

/**
 * Pregunta por voz a la guía con IA (docs/ar_engine/AI_SERVER.md): el
 * reconocedor de voz que trae Android pasa lo dicho a texto y solo el texto
 * vuelve a Dart. La app no graba ni guarda audio; según el teléfono, el
 * reconocedor del sistema puede procesarlo en el teléfono o en sus servidores
 * (se pide sin conexión con EXTRA_PREFER_OFFLINE cuando hay paquete de idioma).
 *
 * Hilo de plataforma (SpeechRecognizer lo exige). Una escucha a la vez: un
 * pedido nuevo cancela el anterior, que responde "canceled".
 *
 * Memoria (E20, 2 GB): el reconocedor se crea por escucha y se destruye al
 * responder, así no queda ligado el servicio de voz (otro proceso) durante
 * toda la guía. Cada escucha lleva un número: una respuesta tardía de una
 * escucha vieja (p. ej. ERROR_CLIENT después de cancel) se ignora. Si el
 * servicio nunca responde, a los [TIMEOUT_MS] se contesta "error".
 */
internal class CoachListener(private val context: Context) {
    private val handler = Handler(Looper.getMainLooper())
    private var recognizer: SpeechRecognizer? = null
    private var pending: ((Map<String, Any?>) -> Unit)? = null
    private var generation = 0
    private val timeout = Runnable { finish(generation, result(STATUS_ERROR)) }

    fun listen(locale: String, onResult: (Map<String, Any?>) -> Unit) {
        cancel()
        if (!SpeechRecognizer.isRecognitionAvailable(context)) {
            onResult(result(STATUS_UNAVAILABLE))
            return
        }
        val id = ++generation
        val current = SpeechRecognizer.createSpeechRecognizer(context)
        recognizer = current
        pending = onResult
        current.setRecognitionListener(object : RecognitionListener {
            override fun onResults(results: Bundle?) {
                val text = results
                    ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                    ?.firstOrNull()
                    ?.trim()
                finish(id, if (text.isNullOrEmpty()) result(STATUS_NO_MATCH) else result(STATUS_OK, text))
            }

            override fun onError(error: Int) = finish(id, result(statusForError(error)))

            override fun onReadyForSpeech(params: Bundle?) = Unit
            override fun onBeginningOfSpeech() = Unit
            override fun onRmsChanged(rmsdB: Float) = Unit
            override fun onBufferReceived(buffer: ByteArray?) = Unit
            override fun onEndOfSpeech() = Unit
            override fun onPartialResults(partialResults: Bundle?) = Unit
            override fun onEvent(eventType: Int, params: Bundle?) = Unit
        })
        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            putExtra(RecognizerIntent.EXTRA_LANGUAGE, locale)
            putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
            putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, false)
            putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
        }
        handler.postDelayed(timeout, TIMEOUT_MS)
        current.startListening(intent)
    }

    /** Corta la escucha (botón, segundo plano o salida de la guía): responde "canceled". */
    fun cancel() = finish(generation, result(STATUS_CANCELED))

    fun shutdown() = cancel()

    /** Responde la escucha [id] (si sigue siendo la actual) y libera el reconocedor. */
    private fun finish(id: Int, value: Map<String, Any?>) {
        if (id != generation) return
        handler.removeCallbacks(timeout)
        recognizer?.let { old ->
            recognizer = null
            old.cancel()
            // No se destruye dentro de su propio callback: se deja para después.
            handler.post { old.destroy() }
        }
        val callback = pending ?: return
        pending = null
        callback(value)
    }

    companion object {
        const val STATUS_OK = "ok"
        const val STATUS_NO_MATCH = "no_match"
        const val STATUS_NO_PERMISSION = "no_permission"
        const val STATUS_UNAVAILABLE = "unavailable"
        const val STATUS_NETWORK = "network"
        const val STATUS_BUSY = "busy"
        const val STATUS_CANCELED = "canceled"
        const val STATUS_ERROR = "error"

        /** Si el servicio de voz nunca contesta, el panel no queda "escuchando". */
        const val TIMEOUT_MS = 20_000L

        fun result(status: String, text: String? = null): Map<String, Any?> = mapOf("status" to status, "text" to text)

        /** Error de SpeechRecognizer -> estado para Dart (puro: tests de JVM). */
        fun statusForError(error: Int): String = when (error) {
            SpeechRecognizer.ERROR_NO_MATCH, SpeechRecognizer.ERROR_SPEECH_TIMEOUT -> STATUS_NO_MATCH
            SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS -> STATUS_NO_PERMISSION
            SpeechRecognizer.ERROR_NETWORK, SpeechRecognizer.ERROR_NETWORK_TIMEOUT,
            SpeechRecognizer.ERROR_SERVER -> STATUS_NETWORK
            SpeechRecognizer.ERROR_RECOGNIZER_BUSY -> STATUS_BUSY
            SpeechRecognizer.ERROR_LANGUAGE_NOT_SUPPORTED, SpeechRecognizer.ERROR_LANGUAGE_UNAVAILABLE,
            SpeechRecognizer.ERROR_SERVER_DISCONNECTED -> STATUS_UNAVAILABLE
            SpeechRecognizer.ERROR_CLIENT -> STATUS_CANCELED
            else -> STATUS_ERROR
        }
    }
}
