import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    kotlin("android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.example.article_news"
    compileSdk = flutter.compileSdkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.news.updates.crescendo"
        minSdk = maxOf(flutter.minSdkVersion, 21)   // Firebase needs 21+
        targetSdk = flutter.targetSdkVersion
        versionCode = 14
        versionName = "1.0.13"

        // If you really need a specific NDK, keep it; otherwise consider removing to avoid mismatch
        ndkVersion = "29.0.14206865"
    }

    signingConfigs {
        // Only create the release signing config if properties are loaded
        if (keystorePropertiesFile.exists()) {
            create("release") {
                val alias = keystoreProperties["keyAlias"]?.toString()
                val keyPass = keystoreProperties["keyPassword"]?.toString()
                val storePath = keystoreProperties["storeFile"]?.toString()
                val storePass = keystoreProperties["storePassword"]?.toString()

                require(!alias.isNullOrBlank()) { "key.properties missing keyAlias" }
                require(!keyPass.isNullOrBlank()) { "key.properties missing keyPassword" }
                require(!storePath.isNullOrBlank()) { "key.properties missing storeFile" }
                require(!storePass.isNullOrBlank()) { "key.properties missing storePassword" }

                keyAlias = alias
                keyPassword = keyPass
                storeFile = file(storePath)
                storePassword = storePass
            }
        }
    }

    buildTypes {
        getByName("release") {
            // Only set signingConfig if it exists
            signingConfigs.findByName("release")?.let { signingConfig = it }

            isMinifyEnabled = false
            isShrinkResources = false
            ndk.debugSymbolLevel = "FULL"
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        getByName("debug") {
            // Debug builds don't need signing
        }
    }

    packagingOptions {
        jniLibs {
            useLegacyPackaging = false
        }
    }
}

dependencies {
    implementation(kotlin("stdlib-jdk7"))
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")

    implementation(platform("com.google.firebase:firebase-bom:33.5.1"))
    implementation("com.google.firebase:firebase-analytics-ktx")
    implementation("com.google.firebase:firebase-messaging-ktx")

    implementation("com.google.android.gms:play-services-base:18.3.0")
}

flutter {
    source = "../.."
}