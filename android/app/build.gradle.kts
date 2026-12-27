import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val uploadProperties = Properties()
val signingFile = rootProject.file("key.properties")
if (signingFile.isFile) signingFile.inputStream().use { uploadProperties.load(it) }
val localTestApk = providers.gradleProperty("localTestApk").orNull == "true"

android {
    namespace = "org.aushadh.aushadh_mitra"
    compileSdk = maxOf(flutter.compileSdkVersion, 36)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "org.aushadh.aushadh_mitra"
        minSdk = flutter.minSdkVersion
        targetSdk = maxOf(flutter.targetSdkVersion, 36)
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (signingFile.isFile && !localTestApk) {
            create("upload") {
                storeFile = rootProject.file(uploadProperties.getProperty("storeFile"))
                storePassword = uploadProperties.getProperty("storePassword")
                keyAlias = uploadProperties.getProperty("keyAlias")
                keyPassword = uploadProperties.getProperty("keyPassword")
                require(keyAlias != "androiddebugkey" && storeFile?.name != "debug.keystore") {
                    "Use a dedicated upload key for distribution."
                }
            }
        }
    }
    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            signingConfig = when {
                localTestApk -> signingConfigs.getByName("debug")
                signingFile.isFile -> signingConfigs.getByName("upload")
                else -> null
            }
        }
    }
}

// Allow a local test APK only by explicit opt-in. Never ship it as a Play bundle.
gradle.taskGraph.whenReady {
    val releaseTasks = allTasks.filter { it.project.path == ":app" && it.name.contains("Release") }
    if (localTestApk && releaseTasks.any { it.name == "bundleRelease" || it.name == "signReleaseBundle" }) {
        throw GradleException("Unset localTestApk before building an Android App Bundle.")
    }
    if (!localTestApk && !signingFile.isFile && releaseTasks.any {
        it.name in listOf("assembleRelease", "bundleRelease", "packageRelease", "packageReleaseBundle", "signReleaseBundle")
    }) {
        throw GradleException("Missing android/key.properties. See docs/deployment.md for upload signing or a local test APK.")
    }
}

flutter {
    source = "../.."
}


dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
