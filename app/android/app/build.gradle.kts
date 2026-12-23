plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "dev.quietlight.glowlog"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    val internalKey = System.getenv("GLOWLOG_KEYSTORE")
    if (!internalKey.isNullOrBlank()) {
        val internalTest = signingConfigs.create("internalTest") {
            storeFile = file(internalKey)
            storePassword = System.getenv("GLOWLOG_STORE_PASSWORD")
            keyAlias = "internal"
            keyPassword = storePassword
        }
        buildTypes.getByName("release").signingConfig = internalTest
    }
    packaging.resources.excludes.add("META-INF/versions/9/OSGI-INF/MANIFEST.MF")

    defaultConfig {
        // Preview builds have their own signer and install alongside the original journal.
        applicationId = "dev.quietlight.glowlog.preview"
        // Every advertised ABI needs both the Flutter engine and the AOT app.
        // CameraX and SQLCipher also ship 32-bit binaries in their AARs.
        ndk {
            abiFilters.clear()
            abiFilters.addAll(listOf("arm64-v8a", "x86_64"))
        }
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }


}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    for (module in listOf("core", "camera2", "lifecycle", "view")) {
        implementation("androidx.camera:camera-$module:1.5.3")
    }
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")
    implementation("androidx.biometric:biometric:1.1.0")
    implementation("androidx.exifinterface:exifinterface:1.4.1")
    implementation("org.bouncycastle:bcprov-jdk18on:1.87")
    implementation("com.google.crypto.tink:tink-android:1.24.0")
    implementation("net.zetetic:sqlcipher-android:4.11.0")
    implementation("androidx.sqlite:sqlite:2.5.2")
    testImplementation("junit:junit:4.13.2")
}

flutter {
    source = "../.."
}
