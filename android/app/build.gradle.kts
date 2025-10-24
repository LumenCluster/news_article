import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.example.article_news"
    compileSdk = flutter.compileSdkVersion
    // ---------------------- CHANGE 1: Override Flutter's default NDK version ----------------------
    ndkVersion = "29.0.14206865"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.news.updates.crescendo"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // ---------------------- CHANGE 2: This line is already set to the desired version. ----------------------
        // You can leave this as a double-check, but setting it in the main 'android' block is usually enough.
        ndkVersion = "29.0.14206865"  // KEEPING THIS LINE AS IT WAS ALREADY SET CORRECTLY.

        versionCode = 9
        versionName = "1.0.8"
    }


    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

flutter {
    source = "../.."
}