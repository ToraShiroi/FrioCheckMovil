package com.example.FrioCheck

import android.nfc.NfcAdapter
import android.nfc.Tag
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * MainActivity actúa como el puente nativo para manejar el hardware de Android.
 * Aquí implementamos el lector NFC usando el modo "ReaderMode" para mayor velocidad y precisión.
 */
class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.FrioCheck.app/nfc"
    private var nfcAdapter: NfcAdapter? = null
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        nfcAdapter = NfcAdapter.getDefaultAdapter(this)

        // Configuración del canal de comunicación con Flutter
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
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
                "stopNfcScan" -> {
                    disableNfcReaderMode()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun enableNfcReaderMode() {
        val options = Bundle()
        // Flags para leer casi cualquier tipo de etiqueta NFC industrial
        val flags = NfcAdapter.FLAG_READER_NFC_A or NfcAdapter.FLAG_READER_NFC_B or
                NfcAdapter.FLAG_READER_NFC_F or NfcAdapter.FLAG_READER_NFC_V

        nfcAdapter?.enableReaderMode(this, { tag: Tag ->
            val tagId = bytesToHex(tag.id)
            // Regresar al hilo principal para enviar el resultado a Flutter
            runOnUiThread {
                pendingResult?.success(tagId)
                pendingResult = null
                disableNfcReaderMode() // Apagamos el lector tras la lectura exitosa
            }
        }, flags, options)
    }

    private fun disableNfcReaderMode() {
        nfcAdapter?.disableReaderMode(this)
    }

    // Función auxiliar para convertir el ID binario del Tag a formato Hexadecimal legible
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
}
