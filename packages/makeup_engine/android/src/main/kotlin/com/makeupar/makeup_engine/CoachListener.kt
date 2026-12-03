package com.makeupar.makeup_engine

import android.content.Context
import android.content.Intent
import android.os.Bundle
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
 */
internal class CoachListener(private val context: Context) {
    private var recognizer: SpeechRecognizer? = null
    private var pending: ((Map<String, Any?>) -> Unit)? = null

    fun listen(locale: String, onResult: (Map<String, Any?>) -> Unit) {
        answer(result(STATUS_CANCELED))
        if (!SpeechRecognizer.isRecognitionAvailable(context)) {
            onResult(result(STATUS_UNAVAILABLE))
            return
        }
        val current = recognizer ?: SpeechRecognizer.createSpeechRecognizer(context).also { recognizer = it }
        pending = onResult
        current.setRecognitionListener(object : RecognitionListener {
            override fun onResults(results: Bundle?) {
                val text = results
                    ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                    ?.firstOrNull()
                    ?.trim()
                answer(if (text.isNullOrEmpty()) result(STATUS_NO_MATCH) else result(STATUS_OK, text))
            }

            override fun onError(error: Int) = answer(result(statusForError(error)))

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
        current.startListening(intent)
    }

    /** Corta la escucha (botón o salida de la guía): responde "canceled". */
    fun cancel() {
        recognizer?.cancel()
        answer(result(STATUS_CANCELED))
    }

    fun shutdown() {
        cancel()
        recognizer?.destroy()
        recognizer = null
    }

    private fun answer(value: Map<String, Any?>) {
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
