package com.example.FrioCheck

import android.annotation.TargetApi
import android.content.Intent
import android.nfc.NdefMessage
import android.nfc.NdefRecord
import android.nfc.NfcAdapter
import android.nfc.Tag
import android.nfc.tech.Ndef
import android.os.Bundle
import android.util.Log
import android.view.KeyEvent
import android.window.OnBackInvokedCallback
import android.window.OnBackInvokedDispatcher
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.nio.charset.Charset

/**
 * MainActivity actúa como el puente nativo para manejar el hardware de Android.
 */
class MainActivity: FlutterFragmentActivity() {
    private val TAG = "DEBUG NAV NATIVE"
    private val NAV_CHANNEL = "com.FrioCheck.app/nav_blocker"
    private var navChannel: MethodChannel? = null
    private var isBackBlocked: Boolean = false
    private var isAllowingExit: Boolean = false
    private var nfcAdapter: NfcAdapter? = null
    private var pendingResult: MethodChannel.Result? = null
    private var pendingWriteData: String? = null
    private var pendingReadNdef: Boolean = false
    private var isAppActive: Boolean = false

    // Callback para Android 13+ (Predictive Back) con PRIORIDAD MÁXIMA
    private val backCallback = if (android.os.Build.VERSION.SDK_INT >= 33) {
        OnBackInvokedCallback {
            Log.d(TAG, "Intercepción detectada por OnBackInvokedCallback. Bloqueo: $isBackBlocked")
            if (isBackBlocked) {
                navChannel?.invokeMethod("onNativeBackAttempt", null)
            }
        }
    } else null

    override fun onResume() {
        super.onResume()
        isAppActive = true
    }

    override fun onPause() {
        super.onPause()
        isAppActive = false
        disableNfcReaderMode()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (isAppActive && (NfcAdapter.ACTION_NDEF_DISCOVERED == intent.action || 
            NfcAdapter.ACTION_TAG_DISCOVERED == intent.action)) {
            // Ignorar duplicados
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        nfcAdapter = NfcAdapter.getDefaultAdapter(this)

        // Canal de navegación (Bloqueador de hardware)
        navChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, NAV_CHANNEL)
        navChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "setBackBlocked" -> {
                    isBackBlocked = call.arguments as? Boolean ?: false
                    isAllowingExit = false // Resetear permiso al cambiar estado
                    Log.d(TAG, "Estado de bloqueo actualizado: $isBackBlocked")
                    updateBackInvokedCallback()
                    result.success(null)
                }
                "allowExit" -> {
                    isAllowingExit = true
                    Log.d(TAG, "Permiso de salida OTORGADO por Flutter")
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        // Canal NFC
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.FrioCheck.app/nfc").setMethodCallHandler { call, result ->
            when (call.method) {
                "startNfcScan" -> {
                    if (nfcAdapter == null) {
                        result.error("UNAVAILABLE", "El dispositivo no tiene hardware NFC.", null)
                    } else if (!nfcAdapter!!.isEnabled) {
                        result.error("DISABLED", "El NFC está apagado. Por favor, actívalo.", null)
                    } else {
                        pendingResult = result
                        enableNfcReaderMode()
                    }
                }
                "readNdef" -> {
                    if (nfcAdapter == null) {
                        result.error("UNAVAILABLE", "El dispositivo no tiene hardware NFC.", null)
                    } else if (!nfcAdapter!!.isEnabled) {
                        result.error("DISABLED", "El NFC está apagado.", null)
                    } else {
                        pendingResult = result
                        pendingReadNdef = true
                        enableNfcReaderMode()
                    }
                }
                "writeNdef" -> {
                    val data = call.argument<String>("data")
                    if (nfcAdapter == null) {
                        result.error("UNAVAILABLE", "El dispositivo no tiene hardware NFC.", null)
                    } else if (!nfcAdapter!!.isEnabled) {
                        result.error("DISABLED", "El NFC está apagado.", null)
                    } else if (data == null) {
                        result.error("INVALID_ARGUMENT", "No se proporcionaron datos.", null)
                    } else {
                        pendingResult = result
                        pendingWriteData = data
                        enableNfcReaderMode()
                    }
                }
                "stopNfcScan" -> {
                    disableNfcReaderMode()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    /**
     * BLINDAJE DE TITANIO: Bloqueamos el intento de cerrar la actividad si el escudo está activo.
     */
    override fun finish() {
        if (isBackBlocked && !isAllowingExit) {
            Log.w(TAG, "¡ALERTA! Intento de finish() detectado y BLOQUEADO por el Escudo de Titanio.")
            return // Impedimos el cierre físico de la actividad
        }
        Log.d(TAG, "Ejecutando finish() normal (Salida autorizada o no bloqueada)")
        super.finish()
    }

    /**
     * Interceptación de bajísimo nivel para capturar la tecla BACK.
     */
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (isBackBlocked && event.keyCode == KeyEvent.KEYCODE_BACK) {
            if (event.action == KeyEvent.ACTION_UP) {
                Log.d(TAG, "Tecla BACK capturada en dispatchKeyEvent. Reenviando a Flutter.")
                navChannel?.invokeMethod("onNativeBackAttempt", null)
            }
            return true // Consumimos el evento para que nadie más lo use
        }
        return super.dispatchKeyEvent(event)
    }

    private fun updateBackInvokedCallback() {
        if (android.os.Build.VERSION.SDK_INT >= 33 && backCallback != null) {
            try {
                onBackInvokedDispatcher.unregisterOnBackInvokedCallback(backCallback)
                if (isBackBlocked) {
                    onBackInvokedDispatcher.registerOnBackInvokedCallback(1000000, backCallback)
                    Log.d(TAG, "Callback de hardware registrado (Escudo Activo)")
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error en registro de callback: ${e.message}")
            }
        }
    }

    private fun enableNfcReaderMode() {
        val flags = NfcAdapter.FLAG_READER_NFC_A or NfcAdapter.FLAG_READER_NFC_B or
                NfcAdapter.FLAG_READER_NFC_F or NfcAdapter.FLAG_READER_NFC_V or
                NfcAdapter.FLAG_READER_NO_PLATFORM_SOUNDS

        nfcAdapter?.enableReaderMode(this, { tag: Tag ->
            if (pendingWriteData != null) {
                val success = writeNdefToTag(tag, pendingWriteData!!)
                runOnUiThread {
                    if (success) pendingResult?.success(true) else pendingResult?.error("WRITE_ERROR", "Error escritor.", null)
                    pendingResult = null; pendingWriteData = null
                }
            } else if (pendingReadNdef) {
                val content = readNdefMessage(tag)
                runOnUiThread {
                    pendingResult?.success(content); pendingResult = null; pendingReadNdef = false
                }
            } else {
                val tagId = bytesToHex(tag.id)
                runOnUiThread {
                    pendingResult?.success(tagId); pendingResult = null
                }
            }
        }, flags, null)
    }

    private fun readNdefMessage(tag: Tag): String? {
        try {
            val ndef = Ndef.get(tag) ?: return null
            ndef.connect()
            val message = ndef.ndefMessage ?: ndef.cachedNdefMessage
            ndef.close()
            if (message == null) return null
            for (record in message.records) {
                if (record.tnf == NdefRecord.TNF_WELL_KNOWN && java.util.Arrays.equals(record.type, NdefRecord.RTD_TEXT)) {
                    val payload = record.payload
                    val langCodeLength = (payload[0].toInt() and 0x3F)
                    return String(payload, langCodeLength + 1, payload.size - langCodeLength - 1, Charset.forName("UTF-8"))
                }
                if (record.tnf == NdefRecord.TNF_MIME_MEDIA) return String(record.payload, Charset.forName("UTF-8"))
                if (record.tnf == NdefRecord.TNF_EXTERNAL_TYPE) return String(record.payload, Charset.forName("UTF-8"))
            }
            return null
        } catch (e: Exception) { return null }
    }

    private fun writeNdefToTag(tag: Tag, data: String): Boolean {
        try {
            val ndef = Ndef.get(tag) ?: return false
            ndef.connect()
            if (!ndef.isWritable) { ndef.close(); return false }
            val langBytes = "en".toByteArray(Charset.forName("US-ASCII"))
            val textBytes = data.toByteArray(Charset.forName("UTF-8"))
            val payload = ByteArray(1 + langBytes.size + textBytes.size)
            payload[0] = langBytes.size.toByte()
            System.arraycopy(langBytes, 0, payload, 1, langBytes.size)
            System.arraycopy(textBytes, 0, payload, 1 + langBytes.size, textBytes.size)
            val record = NdefRecord(NdefRecord.TNF_WELL_KNOWN, NdefRecord.RTD_TEXT, ByteArray(0), payload)
            val message = NdefMessage(arrayOf(record))
            if (ndef.maxSize < message.byteArrayLength) { ndef.close(); return false }
            ndef.writeNdefMessage(message)
            ndef.close()
            return true
        } catch (e: Exception) { return false }
    }

    private fun disableNfcReaderMode() {
        nfcAdapter?.disableReaderMode(this)
    }

    private fun bytesToHex(bytes: ByteArray): String {
        val hexArray = "0123456789ABCDEF".toCharArray()
        val hexChars = CharArray(bytes.size * 2)
        for (j in bytes.indices) {
            val v = bytes[j].toInt() and 0xFF
            hexChars[j * 2] = hexArray[v ushr 4]
            hexChars[j * 2 + 1] = hexArray[v and 0x0F]
        }
        return String(hexChars)
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        if (isBackBlocked) {
            Log.d(TAG, "onBackPressed interceptado (Titanio)")
            navChannel?.invokeMethod("onNativeBackAttempt", null)
            return
        }
        super.onBackPressed()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        updateBackInvokedCallback()
    }
}