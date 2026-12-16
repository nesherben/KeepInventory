package com.example.keepinventory

import android.app.Activity
import android.content.Intent
import android.content.pm.ActivityInfo
import android.content.res.Configuration
import android.net.Uri
import android.os.Bundle
import androidx.annotation.NonNull
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.keepinventory/database"
    private var pendingResult: MethodChannel.Result? = null
    
    private val PICK_FILE_REQUEST_CODE = 1001

    // Sincronización por punto de acceso (ver HotspotChannel.kt)
    private var hotspotChannel: HotspotChannel? = null
    private var feedbackSounds: FeedbackSounds? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        lockPhoneToPortrait(resources.configuration)
        super.onCreate(savedInstanceState)
    }

    // Plegables: al abrirse o cerrarse pasan de móvil a tablet y al revés
    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        lockPhoneToPortrait(newConfig)
    }

    /** El móvil no gira (CORE-029); la tablet (lado corto ≥ 600 dp) sí. */
    private fun lockPhoneToPortrait(config: Configuration) {
        requestedOrientation = if (config.smallestScreenWidthDp < 600) {
            ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
        } else {
            ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED
        }
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        hotspotChannel = HotspotChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        feedbackSounds = FeedbackSounds(this, flutterEngine.dartExecutor.binaryMessenger)
        HapticsChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        // Instalar actualizaciones de GitHub (en Play no hace nada)
        UpdateInstaller.register(this, flutterEngine.dartExecutor.binaryMessenger)
        // Datos del dispositivo para «Informar de un problema» (CORE-022)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.example.keepinventory/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "deviceInfo" -> result.success(mapOf(
                        "manufacturer" to android.os.Build.MANUFACTURER,
                        "model" to android.os.Build.MODEL,
                        "release" to android.os.Build.VERSION.RELEASE,
                        "sdk" to android.os.Build.VERSION.SDK_INT,
                    ))
                    // ¿Frena Android la copia de las 00:00? (BKP-016)
                    "backgroundRestricted" -> result.success(isBackgroundRestricted())
                    "openAppSettings" -> result.success(openAppSettings())
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            pendingResult = result
            when (call.method) {
                "restoreDatabase" -> {
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "*/*"
                    }
                    startActivityForResult(intent, PICK_FILE_REQUEST_CODE)
                }
                "shareDatabase" -> {
                    val sourcePath = call.argument<String>("sourcePath")
                    if (sourcePath != null) {
                        shareFile(sourcePath)
                        result.success(true)
                    } else {
                        result.success(false)
                    }
                }
                // Abre un archivo exportado con otra app (EXP-006)
                "openFile" -> {
                    val path = call.argument<String>("path")
                    val mime = call.argument<String>("mime") ?: "*/*"
                    result.success(path != null && openFile(path, mime))
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun isBackgroundRestricted(): Boolean {
        if (android.os.Build.VERSION.SDK_INT < android.os.Build.VERSION_CODES.P) return false
        val manager = getSystemService(ACTIVITY_SERVICE) as android.app.ActivityManager
        return manager.isBackgroundRestricted
    }

    /** Ficha de la app en los ajustes de Android (batería incluida). */
    private fun openAppSettings(): Boolean = try {
        startActivity(
            Intent(
                android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", packageName, null),
            )
        )
        true
    } catch (e: android.content.ActivityNotFoundException) {
        false
    }

    /** Abre [filePath] con la app que elija el usuario; false si no hay ninguna. */
    private fun openFile(filePath: String, mime: String): Boolean {
        return try {
            val uri = FileProvider.getUriForFile(
                context,
                "${context.packageName}.fileprovider",
                File(filePath)
            )
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, mime)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            context.startActivity(intent)
            true
        } catch (e: android.content.ActivityNotFoundException) {
            false
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    private fun shareFile(filePath: String) {
        try {
            val file = File(filePath)
            val uri = FileProvider.getUriForFile(
                context,
                "${context.packageName}.fileprovider",
                file
            )

            val intent = Intent(Intent.ACTION_SEND).apply {
                type = "application/octet-stream"
                putExtra(Intent.EXTRA_STREAM, uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }

            val chooser = Intent.createChooser(intent, "Compartir base de datos")
            chooser.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(chooser)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        if (hotspotChannel?.onPermissionsResult(requestCode, grantResults) == true) return
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onDestroy() {
        hotspotChannel?.dispose()
        hotspotChannel = null
        feedbackSounds?.dispose()
        feedbackSounds = null
        super.onDestroy()
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        
        if (resultCode == Activity.RESULT_OK && data != null) {
            val uri: Uri? = data.data
            when (requestCode) {
               PICK_FILE_REQUEST_CODE -> { // Restaurar
                    if (uri != null) {
                        try {
                            val databasesPath = getDatabasePath("keepinventory.db").absolutePath
                            val dbFile = File(databasesPath)
                            val walFile = File("$databasesPath-wal")
                            val shmFile = File("$databasesPath-shm")

                            if (dbFile.exists()) dbFile.delete()
                            if (walFile.exists()) walFile.delete()
                            if (shmFile.exists()) shmFile.delete()

                            dbFile.parentFile?.mkdirs()

                            contentResolver.openInputStream(uri)?.use { inputStream ->
                                FileOutputStream(dbFile).use { outputStream ->
                                    inputStream.copyTo(outputStream)
                                }
                            }

                            pendingResult?.success(true)
                        } catch (e: Exception) {
                            pendingResult?.success(false)
                        }
                    } else {
                        pendingResult?.success(false)
                    }
                }
            }
        } else {
            pendingResult?.success(false)
        }
    }
}