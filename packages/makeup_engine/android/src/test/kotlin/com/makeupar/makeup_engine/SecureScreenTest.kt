package com.makeupar.makeup_engine

import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import kotlin.test.Test

class SecureScreenTest {
    private val calls = mutableListOf<Pair<String, Boolean>>()
    private val screen = SecureScreen<String> { activity, secure -> calls += activity to secure }

    @Test
    fun `prende y apaga el flag en la Activity adjunta`() {
        screen.attach("a")
        screen.set(true)
        screen.set(true)  // sin cambios no vuelve a llamar
        screen.set(false)
        assertEquals(listOf("a" to true, "a" to false), calls)
    }

    @Test
    fun `una Activity nueva hereda la pantalla protegida y la vieja la suelta`() {
        screen.attach("a")
        screen.set(true)
        screen.detach()
        screen.attach("b")
        assertEquals(listOf("a" to true, "a" to false, "b" to true), calls)
        assertTrue(screen.secure)
    }

    @Test
    fun `sin Activity recuerda el estado y lo aplica al adjuntarse`() {
        screen.set(true)
        assertTrue(calls.isEmpty())
        screen.attach("a")
        assertEquals(listOf("a" to true), calls)
        screen.set(false)
        assertFalse(screen.secure)
    }
}
