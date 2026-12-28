plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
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
        create("admin") { dimension = "client"; applicationIdSuffix = ""; resValue("string", "app_name", "Elvano Admin") }
        create("tv") { dimension = "client"; applicationIdSuffix = ".tv"; resValue("string", "app_name", "Elvano TV Client") }
    }
    compileOptions { sourceCompatibility = JavaVersion.VERSION_17; targetCompatibility = JavaVersion.VERSION_17 }
    kotlinOptions { jvmTarget = JavaVersion.VERSION_17.toString() }
}
flutter { source = "../.." }
