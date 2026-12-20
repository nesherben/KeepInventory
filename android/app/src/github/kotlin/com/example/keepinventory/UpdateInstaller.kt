package com.example.keepinventory

import android.app.Activity
import android.app.DownloadManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Environment
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Versión de GitHub: descarga el APK de GitHub Releases con el gestor de
 * descargas de Android (sigue aunque se cierre la app) y abre el instalador
 * (ver update_download_service.dart). La versión de Play tiene una copia vacía
 * de esta clase: allí solo actualiza la tienda.
 */
object UpdateInstaller {
    private const val CHANNEL = "com.example.keepinventory/update"
    private const val APK_MIME = "application/vnd.android.package-archive"

    fun register(activity: Activity, messenger: BinaryMessenger) {
        val context = activity.applicationContext
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "startDownload" -> result.success(
                        start(
                            context,
                            call.argument<String>("url")!!,
                            call.argument<String>("fileName")!!,
                            call.argument<String>("title")!!
                        )
                    )
                    "downloadStatus" -> result.success(
                        status(context, call.argument<Number>("id")!!.toLong())
                    )
                    "removeDownload" -> {
                        manager(context).remove(call.argument<Number>("id")!!.toLong())
                        result.success(null)
                    }
                    "installApk" -> {
                        install(activity, call.argument<String>("path")!!)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("update", e.message, null)
            }
        }
    }

    private fun manager(context: Context) =
        context.getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager

    private fun apkFile(context: Context, fileName: String) =
        File(context.getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS), fileName)

    private fun start(context: Context, url: String, fileName: String, title: String): Long {
        // Si ya existe, Android guardaría la nueva con otro nombre
        apkFile(context, fileName).delete()
        val request = DownloadManager.Request(Uri.parse(url))
            .setTitle(title)
            .setMimeType(APK_MIME)
            .setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED)
            .setDestinationInExternalFilesDir(context, Environment.DIRECTORY_DOWNLOADS, fileName)
        return manager(context).enqueue(request)
    }

    /** Null si la descarga ya no existe (cancelada desde la notificación). */
    private fun status(context: Context, id: Long): Map<String, Any?>? {
        manager(context).query(DownloadManager.Query().setFilterById(id))?.use { c ->
            if (!c.moveToFirst()) return null
            fun long(column: String) = c.getLong(c.getColumnIndexOrThrow(column))
            val uri = c.getString(c.getColumnIndexOrThrow(DownloadManager.COLUMN_LOCAL_URI))
            val state = when (long(DownloadManager.COLUMN_STATUS).toInt()) {
                DownloadManager.STATUS_SUCCESSFUL -> "done"
                DownloadManager.STATUS_FAILED -> "failed"
                else -> "running"
            }
            val path = uri?.let { Uri.parse(it).path }
            return mapOf(
                "state" to if (state == "done" && !isOurApk(context, path)) "failed" else state,
                "downloaded" to long(DownloadManager.COLUMN_BYTES_DOWNLOADED_SO_FAR),
                "total" to long(DownloadManager.COLUMN_TOTAL_SIZE_BYTES),
                "path" to path
            )
        }
        return null
    }

    /** Una descarga cortada o una página web no se ofrecen para instalar. */
    private fun isOurApk(context: Context, path: String?): Boolean =
        path != null &&
            context.packageManager.getPackageArchiveInfo(path, 0)?.packageName == context.packageName

    private fun install(activity: Activity, path: String) {
        val uri = FileProvider.getUriForFile(
            activity, "${activity.packageName}.fileprovider", File(path)
        )
        activity.startActivity(
            Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, APK_MIME)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
            }
        )
    }
}
