package com.makeupar.makeup_engine

import android.speech.SpeechRecognizer
import kotlin.test.assertEquals
import kotlin.test.Test

class CoachListenerTest {
    @Test
    fun erroresDelReconocedorAEstados() {
        assertEquals(CoachListener.STATUS_NO_MATCH, CoachListener.statusForError(SpeechRecognizer.ERROR_NO_MATCH))
        assertEquals(CoachListener.STATUS_NO_MATCH, CoachListener.statusForError(SpeechRecognizer.ERROR_SPEECH_TIMEOUT))
        assertEquals(
            CoachListener.STATUS_NO_PERMISSION,
            CoachListener.statusForError(SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS),
        )
        assertEquals(CoachListener.STATUS_NETWORK, CoachListener.statusForError(SpeechRecognizer.ERROR_NETWORK))
        assertEquals(CoachListener.STATUS_NETWORK, CoachListener.statusForError(SpeechRecognizer.ERROR_SERVER))
        assertEquals(CoachListener.STATUS_BUSY, CoachListener.statusForError(SpeechRecognizer.ERROR_RECOGNIZER_BUSY))
        assertEquals(
            CoachListener.STATUS_UNAVAILABLE,
            CoachListener.statusForError(SpeechRecognizer.ERROR_LANGUAGE_UNAVAILABLE),
        )
        assertEquals(CoachListener.STATUS_CANCELED, CoachListener.statusForError(SpeechRecognizer.ERROR_CLIENT))
        assertEquals(CoachListener.STATUS_ERROR, CoachListener.statusForError(9999))
    }

    @Test
    fun resultadoConTexto() {
        assertEquals(mapOf("status" to "ok", "text" to "hola"), CoachListener.result(CoachListener.STATUS_OK, "hola"))
        assertEquals(mapOf("status" to "busy", "text" to null), CoachListener.result(CoachListener.STATUS_BUSY))
    }
}
