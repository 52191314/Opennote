// 🤖 Generated wholely or partially with Google Antigravity
import com.android.build.gradle.internal.api.ApkVariantOutputImpl
import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val fallbackKeystorePropertiesFile = rootProject.file("fallback-key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
} else if (fallbackKeystorePropertiesFile.exists()) {
    FileInputStream(fallbackKeystorePropertiesFile).use { keystoreProperties.load(it) }
}

android {
    namespace = "com.woaiyj1314.opennote"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.woaiyj1314.opennote"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        val targetPlatformAbiMap = mapOf(
            "android-arm" to "armeabi-v7a",
            "android-arm64" to "arm64-v8a",
            "android-x64" to "x86_64",
        )
        val requestedAbis = (project.findProperty("target-platform") as? String)
            ?.split(",")
            ?.mapNotNull { targetPlatformAbiMap[it.trim()] }
            ?.distinct()
            ?.takeIf { it.isNotEmpty() }
            ?: listOf("armeabi-v7a", "arm64-v8a", "x86_64")

        if (project.findProperty("split-per-abi")?.toString()?.toBoolean() != true) {
            ndk {
                abiFilters.clear()
                abiFilters += requestedAbis
            }
        }
    }

    androidResources {
        localeFilters += listOf(
            "en",
            "ar",
            "ca",
            "cs",
            "de",
            "eo",
            "es",
            "fa",
            "fr",
            "he",
            "hu",
            "it",
            "ja",
            "nl",
            "pl",
            "pt",
            "pt-rBR",
            "ru",
            "sl",
            "th",
            "tr",
            "uk",
            "vi",
            "b+zh+Hans+CN",
            "b+zh+Hant+TW",
        )
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            ndk {
                debugSymbolLevel = "SYMBOL_TABLE"
            }
        }
        debug {
            signingConfig = signingConfigs.getByName("release")
        }
    }

    packaging {
        jniLibs {
            useLegacyPackaging = true
            pickFirsts.add("lib/*/libc++_shared.so")
        }
        resources.excludes.addAll(
            listOf(
                "META-INF/{AL2.0,LGPL2.1}",
                "META-INF/*.kotlin_module",
                "META-INF/*.version",
                "META-INF/androidx.*",
                "META-INF/com.android.tools/**",
                "DebugProbesKt.bin",
                "kotlin/**",
                "kotlin-tooling-metadata.json",
            ),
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

dependencies {
    implementation("androidx.core:core-ktx:1.15.0")
    implementation("com.android.billingclient:billing-ktx:8.0.0")
}

base {
    archivesName.set("Opennote")
}

val abiCodes = mapOf("armeabi-v7a" to 1, "arm64-v8a" to 2, "x86_64" to 3)
android.applicationVariants.configureEach {
    val variant = this
    variant.outputs.forEach { output ->
        val impl = output as ApkVariantOutputImpl
        val abi = impl.filters.find { it.filterType == "ABI" }?.identifier
        val abiVersionCode = abiCodes[abi]
        if (abiVersionCode != null) {
            impl.versionCodeOverride = variant.versionCode * 10 + abiVersionCode
        }
        val abiSuffix = if (abi != null) "_$abi" else ""
        impl.outputFileName = "Opennote_v${variant.versionName}${abiSuffix}.apk"
    }
}
