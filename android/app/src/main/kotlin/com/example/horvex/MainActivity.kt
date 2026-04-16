package com.example.FrioCheck

import android.content.Intent
import android.nfc.NdefMessage
import android.nfc.NdefRecord
import android.nfc.NfcAdapter
import android.nfc.Tag
import android.nfc.tech.Ndef
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.nio.charset.Charset

/**
 * MainActivity actúa como el puente nativo para manejar el hardware de Android.
 * Aquí implementamos el lector NFC usando el modo "ReaderMode" para mayor velocidad y precisión.
 */
class MainActivity: FlutterFragmentActivity() {
    private val CHANNEL = "com.FrioCheck.app/nfc"
    private var nfcAdapter: NfcAdapter? = null
    private var pendingResult: MethodChannel.Result? = null
    private var pendingWriteData: String? = null
    private var pendingReadNdef: Boolean = false
    private var isAppActive: Boolean = false

    override fun onResume() {
        super.onResume()
        isAppActive = true
    }

    override fun onPause() {
        super.onPause()
        isAppActive = false
        disableNfcReaderMode()
    }

    /**
     * Captura intents del sistema cuando la App ya está abierta (singleTask).
     * Evita que Android intente abrir una nueva instancia si detecta un tag.
     */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        // Si recibimos un intent de NFC mientras la App está activa, lo ignoramos
        // porque ya lo estamos manejando mediante ReaderMode.
        if (isAppActive && (NfcAdapter.ACTION_NDEF_DISCOVERED == intent.action || 
            NfcAdapter.ACTION_TAG_DISCOVERED == intent.action)) {
            // Log silencioso o simplemente ignorar
        }
    }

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
                        pendingWriteData = null
                        pendingReadNdef = false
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
                        pendingWriteData = null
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
                        result.error("INVALID_ARGUMENT", "No se proporcionaron datos para grabar.", null)
                    } else {
                        pendingResult = result
                        pendingWriteData = data
                        pendingReadNdef = false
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
        val flags = NfcAdapter.FLAG_READER_NFC_A or NfcAdapter.FLAG_READER_NFC_B or
                NfcAdapter.FLAG_READER_NFC_F or NfcAdapter.FLAG_READER_NFC_V or
                NfcAdapter.FLAG_READER_NO_PLATFORM_SOUNDS

        nfcAdapter?.enableReaderMode(this, { tag: Tag ->
            if (pendingWriteData != null) {
                // Modo Escritura
                val success = writeNdefToTag(tag, pendingWriteData!!)
                runOnUiThread {
                    if (success) {
                        pendingResult?.success(true)
                    } else {
                        pendingResult?.error("WRITE_ERROR", "Error al escribir en el tag.", null)
                    }
                    pendingResult = null
                    pendingWriteData = null
                }
            } else if (pendingReadNdef) {
                // Modo Lectura de Contenido NDEF
                val content = readNdefMessage(tag)
                runOnUiThread {
                    pendingResult?.success(content)
                    pendingResult = null
                    pendingReadNdef = false
                }
            } else {
                // Modo Lectura de ID (UID)
                val tagId = bytesToHex(tag.id)
                runOnUiThread {
                    pendingResult?.success(tagId)
                    pendingResult = null
                }
            }
        }, flags, options)
    }

    private fun readNdefMessage(tag: Tag): String? {
        try {
            val ndef = Ndef.get(tag) ?: return null
            ndef.connect()
            val message = ndef.ndefMessage ?: ndef.cachedNdefMessage
            ndef.close()
            
            if (message == null) return null

            for (record in message.records) {
                // 1. SOPORTE PARA TEXTO (RTD_TEXT)
                if (record.tnf == NdefRecord.TNF_WELL_KNOWN && 
                    java.util.Arrays.equals(record.type, NdefRecord.RTD_TEXT)) {
                    val payload = record.payload
                    val langCodeLength = (payload[0].toInt() and 0x3F)
                    return String(payload, langCodeLength + 1, payload.size - langCodeLength - 1, Charset.forName("UTF-8"))
                }
                
                // 2. SOPORTE PARA MIME (JSON u otros formatos de datos)
                if (record.tnf == NdefRecord.TNF_MIME_MEDIA) {
                    return String(record.payload, Charset.forName("UTF-8"))
                }

                // 3. RESPALDO PARA EXTERNAL TYPES
                if (record.tnf == NdefRecord.TNF_EXTERNAL_TYPE) {
                    return String(record.payload, Charset.forName("UTF-8"))
                }
            }
            return null
        } catch (e: Exception) {
            return null
        }
    }

    private fun writeNdefToTag(tag: Tag, data: String): Boolean {
        try {
            val ndef = Ndef.get(tag) ?: return false
            ndef.connect()
            if (!ndef.isWritable) {
                ndef.close()
                return false
            }

            val langBytes = "en".toByteArray(Charset.forName("US-ASCII"))
            val textBytes = data.toByteArray(Charset.forName("UTF-8"))
            val payload = ByteArray(1 + langBytes.size + textBytes.size)
            payload[0] = langBytes.size.toByte()
            System.arraycopy(langBytes, 0, payload, 1, langBytes.size)
            System.arraycopy(textBytes, 0, payload, 1 + langBytes.size, textBytes.size)

            val record = NdefRecord(NdefRecord.TNF_WELL_KNOWN, NdefRecord.RTD_TEXT, ByteArray(0), payload)
            val message = NdefMessage(arrayOf(record))

            if (ndef.maxSize < message.byteArrayLength) {
                ndef.close()
                return false
            }

            ndef.writeNdefMessage(message)
            ndef.close()
            return true
        } catch (e: Exception) {
            return false
        }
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
}