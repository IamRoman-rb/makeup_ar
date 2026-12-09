package com.example.ar_makeup_app

import android.os.Handler
import android.os.Looper
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.KeyStore
import java.security.SecureRandom
import java.util.concurrent.Executors
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

// FragmentActivity: local_auth muestra el BiometricPrompt del sistema (bloqueo
// de la app con huella, patrón o PIN; feature app_lock).
class MainActivity : FlutterFragmentActivity() {
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val keys = DatabaseKeyStore(File(noBackupFilesDir, "db_key.bin"))
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "makeup/db_key").setMethodCallHandler { call, result ->
            // Keystore puede tardar decenas de ms: fuera del hilo de UI.
            when (call.method) {
                "loadOrCreate" -> worker.execute {
                    try {
                        val key = keys.loadOrCreate()
                        main.post { result.success(key) }
                    } catch (e: DatabaseKeyStore.KeyLost) {
                        main.post { result.error("key_lost", "el Keystore ya no descifra la clave", null) }
                    } catch (e: Exception) {
                        main.post { result.error("db_key", e.javaClass.simpleName, null) }
                    }
                }
                "reset" -> worker.execute {
                    keys.reset()
                    main.post { result.success(null) }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        worker.shutdown()
        super.onDestroy()
    }
}

/**
 * Clave de la base local (docs/ar_engine/LOCAL_DB.md §Cifrado): 32 bytes
 * aleatorios cifrados con AES-GCM por una clave del Android Keystore que no
 * sale del sistema. El archivo va en noBackupFilesDir: no viaja en los backups.
 */
private class DatabaseKeyStore(private val file: File) {
    class KeyLost : Exception()

    @Synchronized
    fun loadOrCreate(): String {
        if (file.exists()) {
            val blob = file.readBytes()
            val wrap = wrappingKey(create = false) ?: throw KeyLost()
            return try {
                val cipher = Cipher.getInstance(TRANSFORMATION)
                cipher.init(Cipher.DECRYPT_MODE, wrap, GCMParameterSpec(128, blob, 0, IV_BYTES))
                val raw = cipher.doFinal(blob, IV_BYTES, blob.size - IV_BYTES)
                if (raw.size != KEY_BYTES) throw KeyLost()
                hex(raw)
            } catch (e: KeyLost) {
                throw e
            } catch (e: Exception) {
                throw KeyLost()
            }
        }
        val raw = ByteArray(KEY_BYTES).also { SecureRandom().nextBytes(it) }
        val wrap = wrappingKey(create = true) ?: throw IllegalStateException("sin Keystore")
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, wrap)
        val sealed = cipher.iv + cipher.doFinal(raw)
        val tmp = File(file.path + ".tmp")
        tmp.writeBytes(sealed)
        if (!tmp.renameTo(file)) throw IllegalStateException("no se pudo guardar la clave")
        return hex(raw)
    }

    @Synchronized
    fun reset() {
        file.delete()
        val ks = KeyStore.getInstance(KEYSTORE).apply { load(null) }
        if (ks.containsAlias(ALIAS)) ks.deleteEntry(ALIAS)
    }

    private fun wrappingKey(create: Boolean): SecretKey? {
        val ks = KeyStore.getInstance(KEYSTORE).apply { load(null) }
        (ks.getKey(ALIAS, null) as? SecretKey)?.let { return it }
        if (!create) return null
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, KEYSTORE)
        generator.init(
            KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build(),
        )
        return generator.generateKey()
    }

    private fun hex(bytes: ByteArray): String = bytes.joinToString("") { "%02x".format(it) }

    companion object {
        const val KEYSTORE = "AndroidKeyStore"
        const val ALIAS = "makeup_db_key_wrap"
        const val TRANSFORMATION = "AES/GCM/NoPadding"
        const val IV_BYTES = 12
        const val KEY_BYTES = 32
    }
}
