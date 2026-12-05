
plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.keepinventory"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.example.keepinventory"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }


    // Dos versiones desde el mismo código (ver lib/core/config/app_flavor.dart)
    flavorDimensions += "store"
    productFlavors {
        create("github") {
            dimension = "store"
            // No cambiar: el paquete y la firma de debug local son los de las
            // releases ya publicadas; si cambian, no se podría actualizar encima
            applicationId = "com.example.keepinventory"
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    buildTypes {
        release {
            // La firma la pone cada flavor
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }

    // ✅ TU BLOQUE RECUPERADO PARA RENOMBRAR EL APK AUTOMÁTICAMENTE
    applicationVariants.all {
        outputs.all {
            val outputImpl = this as? com.android.build.gradle.internal.api.ApkVariantOutputImpl
            if (outputImpl != null) {
                // GitHub mantiene el nombre de siempre; el resto lleva el flavor
                val store = productFlavors.firstOrNull()?.name ?: "github"
                val suffix = if (store == "github") "" else "-$store"
                outputImpl.outputFileName =
                    "KeepInventory$suffix-v${flutter.versionName}-${buildType.name}.apk"
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
