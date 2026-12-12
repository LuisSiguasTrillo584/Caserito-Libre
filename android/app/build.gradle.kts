import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Llave propia para firmar la versión final. Vive FUERA del repositorio, en
// %USERPROFILE%\.caserito\firma_android.properties (con las contraseñas) y
// la llave .jks en la misma carpeta. Sin ese archivo la versión final no se
// compila: así nunca sale un APK firmado con la llave de depuración.
val firmaFile = File(System.getProperty("user.home"), ".caserito/firma_android.properties")
val firma = Properties().apply {
    if (firmaFile.exists()) FileInputStream(firmaFile).use { load(it) }
}

android {
    namespace = "pe.caserito.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // No cambiar nunca después de publicar en Play Store.
        // Identificador propio de esta app.
        applicationId = "pe.caserito.libre"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (firmaFile.exists()) {
                storeFile = File(firmaFile.parentFile, firma.getProperty("storeFile"))
                storePassword = firma.getProperty("storePassword")
                keyAlias = firma.getProperty("keyAlias")
                keyPassword = firma.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

// Detiene la versión final (APK o AAB) si falta la llave propia.
tasks.configureEach {
    if (name == "preReleaseBuild") {
        doFirst {
            if (!firmaFile.exists()) {
                throw GradleException(
                    "Falta la llave propia de Caserito: ${firmaFile.path}. " +
                        "Ver las notas privadas del dueño.",
                )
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
