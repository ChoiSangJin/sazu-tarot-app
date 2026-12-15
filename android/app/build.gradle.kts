import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}

val signingFile = rootProject.file("key.properties")
val signingProperties = Properties()
if (signingFile.isFile) {
    signingFile.inputStream().use(signingProperties::load)
}
val signingEnvironment = mapOf(
    "storePassword" to "ANDROID_KEYSTORE_PASSWORD",
    "keyPassword" to "ANDROID_KEY_PASSWORD",
    "keyAlias" to "ANDROID_KEY_ALIAS",
)
fun signingValue(name: String): String? =
    signingEnvironment[name]?.let(System::getenv)?.takeIf { it.isNotEmpty() }
        ?: signingProperties.getProperty(name)?.takeIf { it.isNotEmpty() }

val signingReady = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
    .all { signingValue(it) != null }
if (gradle.startParameter.taskNames.any { it.contains("release", ignoreCase = true) }) {
    require(signingReady) { "Configure release signing in android/key.properties or CI." }
}

android {
    namespace = "com.choisangjin.sazutarot"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.choisangjin.sazutarot"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    if (signingReady) {
        signingConfigs.create("release") {
            storeFile = file(signingValue("storeFile")!!)
            storePassword = signingValue("storePassword")
            keyAlias = signingValue("keyAlias")
            keyPassword = signingValue("keyPassword")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release")
            ndk {
                abiFilters.clear()
                abiFilters.add("arm64-v8a")
            }
        }
    }
}

flutter {
    source = "../.."
}
