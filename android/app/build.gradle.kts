import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}

val signingProperties = Properties()
val signingPropertiesFile = rootProject.file("key.properties")
val hasReleaseSigning = signingPropertiesFile.exists()
if (hasReleaseSigning) signingPropertiesFile.inputStream().use(signingProperties::load)
val requireReleaseSigning = providers.gradleProperty("requireReleaseSigning")
    .map(String::toBoolean)
    .getOrElse(false)

if (requireReleaseSigning && !hasReleaseSigning) {
    throw GradleException("Release signing is required, but android/key.properties was not found.")
}

android {
    namespace = "id.elvanostation"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    defaultConfig {
        applicationId = "id.elvanostation"
        minSdk = 23
        targetSdk = flutter.targetSdkVersion
        versionCode = 1
        versionName = "1.0.0"
    }

    flavorDimensions += "client"
    productFlavors {
        create("admin") {
            dimension = "client"
            applicationIdSuffix = ""
            resValue("string", "app_name", "Elvano Admin")
        }
        create("tv") {
            dimension = "client"
            applicationIdSuffix = ".tv"
            resValue("string", "app_name", "Elvano TV Client")
        }
    }

    signingConfigs {
        create("release") {
            if (hasReleaseSigning) {
                val requiredKeys = listOf("storePassword", "keyPassword", "keyAlias", "storeFile")
                val missingKeys = requiredKeys.filter { signingProperties.getProperty(it).isNullOrBlank() }
                if (missingKeys.isNotEmpty()) {
                    throw GradleException("android/key.properties is missing: ${missingKeys.joinToString()}")
                }
                storeFile = file(signingProperties.getProperty("storeFile"))
                storePassword = signingProperties.getProperty("storePassword")
                keyPassword = signingProperties.getProperty("keyPassword")
                keyAlias = signingProperties.getProperty("keyAlias")
            }
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                logger.warn("WARNING: Using debug signing because android/key.properties was not found")
                signingConfigs.getByName("debug")
            }
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = JavaVersion.VERSION_17.toString() }
}

flutter { source = "../.." }

// Current Firebase initialization uses Dart-defined FirebaseOptions. The
// Google Services plugin is optional and only enabled when a config exists.
val sharedGoogleServices = file("google-services.json").exists()
val adminGoogleServices = file("src/admin/google-services.json").exists()
val tvGoogleServices = file("src/tv/google-services.json").exists()
if (sharedGoogleServices || adminGoogleServices || tvGoogleServices) {
    pluginManager.apply("com.google.gms.google-services")
}
