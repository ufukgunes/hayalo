import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The Play upload key lives outside the repository (made once by
// tools/android_signing/upload_key.py): %USERPROFILE%\.hayalo\android\, or
// wherever HAYALO_KEY_PROPERTIES points.
val keyPropertiesFile = file(
    System.getenv("HAYALO_KEY_PROPERTIES")
        ?: "${System.getProperty("user.home")}/.hayalo/android/key.properties"
)
val keyProperties = Properties().apply {
    if (keyPropertiesFile.exists()) keyPropertiesFile.inputStream().use { load(it) }
}

android {
    namespace = "com.guneslabs.hayalo"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.guneslabs.hayalo"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // From pubspec.yaml's version, or --build-number / --build-name.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyPropertiesFile.exists()) {
            create("release") {
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // Without the upload key (another machine) the debug key signs, so
            // `flutter run --release` still works; Play refuses such a build.
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
            // The store bundle is arm64 only for now (`flutter build appbundle
            // --target-platform android-arm64`): every other ABI needs its own
            // OpenCV build. Plugins bring small libraries for all ABIs; left in,
            // Play would offer the app to 32-bit and x86 devices, where it has
            // no engine and cannot start.
            ndk { abiFilters += listOf("arm64-v8a") }
        }
    }
}

// abiFilters alone did not keep them out: Flutter adds its own filters and the
// lists merge, so the bundle still carried armeabi-v7a and x86_64 plugin
// libraries. Dropped from release packaging only; debug builds keep x86_64
// for the emulator.
androidComponents {
    onVariants(selector().withBuildType("release")) { variant ->
        variant.packaging.jniLibs.excludes.addAll(
            listOf("lib/armeabi-v7a/**", "lib/armeabi/**", "lib/x86/**", "lib/x86_64/**")
        )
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
