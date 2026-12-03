package com.makeupar.makeup_engine

/**
 * Pantalla protegida mientras la cámara está activa: con FLAG_SECURE Android no
 * deja sacar capturas ni grabar la pantalla, la tapa al espejarla y no muestra
 * su miniatura en "recientes". El plugin la prende al pedir start y la apaga
 * al soltar la sesión.
 *
 * La Activity puede cambiar (rotación, volver de segundo plano) con la sesión
 * abierta: al adjuntarse una nueva se le aplica el estado actual, y la que se
 * suelta queda sin el flag. [apply] pone o saca el flag en una Activity
 * (en la app, `window.addFlags/clearFlags`); se llama en el hilo de UI.
 */
internal class SecureScreen<A : Any>(private val apply: (A, Boolean) -> Unit) {
    private var activity: A? = null
    var secure: Boolean = false
        private set

    fun attach(newActivity: A) {
        activity = newActivity
        if (secure) apply(newActivity, true)
    }

    fun detach() {
        activity?.let { if (secure) apply(it, false) }
        activity = null
    }

    fun set(value: Boolean) {
        if (value == secure) return
        secure = value
        activity?.let { apply(it, value) }
    }
}
