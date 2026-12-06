import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// ---------------------------------------------------------------------------
// Uygulama kimliği ve SDK sürümleri: değiştirmek için yalnızca burayı düzenle.
// (Kimliği değiştirirsen MainActivity.kt'nin paket yolunu da taşı.)
// ---------------------------------------------------------------------------
val appId = "com.nisgame.numbermerge"
val appCompileSdk = 36 // Android 16
val appTargetSdk = 36 // Google Play: 31.08.2026'dan itibaren en az API 36
val appMinSdk = 24 // google_mobile_ads ve Flutter için yeterli

// Yükleme (upload) imzası: android/key.properties (git'e girmez).
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKey = keystorePropertiesFile.exists()
if (hasReleaseKey) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = appId
    compileSdk = appCompileSdk
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = appId
        minSdk = appMinSdk
        targetSdk = appTargetSdk
        // Sürüm pubspec.yaml'daki "version: x.y.z+kod" satırından gelir.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = rootProject.file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // key.properties yoksa (ör. başka bir bilgisayarda) debug anahtarıyla
            // imzalanır; böyle bir derleme Play'e yüklenemez.
            signingConfig =
                if (hasReleaseKey) signingConfigs.getByName("release")
                else signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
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
