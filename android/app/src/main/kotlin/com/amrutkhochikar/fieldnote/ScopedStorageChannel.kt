package com.amrutkhochikar.fieldnote

import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.InputStream
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Writes files into the public Downloads collection through MediaStore.
 *
 * Every file lands under Download/Fieldnote/<subDir>. Writes happen on a background
 * executor and use IS_PENDING, so other apps never see a half-written file.
 * If the copy fails, the pending row is deleted so no empty entries are left behind.
 */
class ScopedStorageChannel(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, CHANNEL)
    private val io: ExecutorService = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        io.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "saveFile" -> runIo(result) {
                val source = File(call.requireArg<String>("sourcePath"))
                if (!source.exists()) throw StorageError("SOURCE_MISSING", "File not found: ${source.path}")
                source.inputStream().use { input ->
                    insert(
                        input = input,
                        displayName = call.requireArg("displayName"),
                        mimeType = call.requireArg("mimeType"),
                        subDir = call.requireArg("subDir"),
                    )
                }
            }

            "saveBytes" -> runIo(result) {
                val bytes = call.requireArg<ByteArray>("bytes")
                bytes.inputStream().use { input ->
                    insert(
                        input = input,
                        displayName = call.requireArg("displayName"),
                        mimeType = call.requireArg("mimeType"),
                        subDir = call.requireArg("subDir"),
                    )
                }
            }

            "deleteFile" -> runIo(result) {
                context.contentResolver.delete(Uri.parse(call.requireArg<String>("uri")), null, null) > 0
            }

            "openFile" -> {
                val uri = Uri.parse(call.requireArg<String>("uri"))
                val intent = Intent(Intent.ACTION_VIEW).apply {
                    setDataAndType(uri, call.requireArg<String>("mimeType"))
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                try {
                    context.startActivity(Intent.createChooser(intent, null).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                    result.success(true)
                } catch (e: ActivityNotFoundException) {
                    result.success(false)
                }
            }

            else -> result.notImplemented()
        }
    }

    private fun insert(input: InputStream, displayName: String, mimeType: String, subDir: String): Map<String, Any> {
        val resolver = context.contentResolver
        val relativePath = "${Environment.DIRECTORY_DOWNLOADS}/$ROOT_DIR/$subDir".trimEnd('/')

        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, displayName)
            put(MediaStore.Downloads.MIME_TYPE, mimeType)
            put(MediaStore.Downloads.RELATIVE_PATH, relativePath)
            put(MediaStore.Downloads.IS_PENDING, 1)
        }

        val collection = MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        val uri = resolver.insert(collection, values)
            ?: throw StorageError("INSERT_FAILED", "MediaStore refused to create $displayName")

        try {
            val written = resolver.openOutputStream(uri)?.use { output -> input.copyTo(output) }
                ?: throw StorageError("WRITE_FAILED", "Could not open output stream for $displayName")

            resolver.update(uri, ContentValues().apply { put(MediaStore.Downloads.IS_PENDING, 0) }, null, null)

            // MediaStore renames on collision ("report (1).jpg"), so read the real name back.
            val finalName = resolver.query(uri, arrayOf(MediaStore.Downloads.DISPLAY_NAME), null, null, null)
                ?.use { c -> if (c.moveToFirst()) c.getString(0) else null } ?: displayName

            return mapOf(
                "uri" to uri.toString(),
                "relativePath" to "$relativePath/$finalName",
                "displayName" to finalName,
                "sizeBytes" to written,
            )
        } catch (t: Throwable) {
            resolver.delete(uri, null, null)
            throw t
        }
    }

    private fun runIo(result: MethodChannel.Result, block: () -> Any?) {
        io.execute {
            try {
                val value = block()
                main.post { result.success(value) }
            } catch (e: StorageError) {
                main.post { result.error(e.code, e.message, null) }
            } catch (t: Throwable) {
                main.post { result.error("IO_ERROR", t.message ?: t.javaClass.simpleName, null) }
            }
        }
    }

    private fun <T> MethodCall.requireArg(key: String): T =
        argument<T>(key) ?: throw StorageError("BAD_ARGS", "Missing argument '$key'")

    private class StorageError(val code: String, message: String) : Exception(message)

    companion object {
        const val CHANNEL = "com.amrutkhochikar.fieldnote/scoped_storage"
        const val ROOT_DIR = "Fieldnote"
    }
}
