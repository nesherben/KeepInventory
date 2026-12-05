package com.example.keepinventory

import android.app.Activity
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Versión de GitHub: abre el instalador de Android con el APK descargado de
 * GitHub Releases (ver github_update_service.dart). La versión de Play tiene
 * una copia vacía de esta clase: allí solo actualiza la tienda.
 */
object UpdateInstaller {
    private const val CHANNEL = "com.example.keepinventory/update"

    fun register(activity: Activity, messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method != "installApk") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val path = call.argument<String>("path")
            if (path == null) {
                result.success(false)
                return@setMethodCallHandler
            }
            try {
                val uri = FileProvider.getUriForFile(
                    activity, "${activity.packageName}.fileprovider", File(path)
                )
                val intent = Intent(Intent.ACTION_VIEW).apply {
                    setDataAndType(uri, "application/vnd.android.package-archive")
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                activity.startActivity(intent)
                result.success(true)
            } catch (e: Exception) {
                result.success(false)
            }
        }
    }
}
