plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

// Keystore tetap supaya tanda tangan APK sama di setiap build.
// Keystore disimpan sebagai teks base64 (upload-keystore.jks.b64)
// karena konektor GitHub tidak bisa push file biner.
// Saat build, file .b64 ini diubah kembali jadi .jks kalau .jks belum ada.
val keystoreJksFile = file("upload-keystore.jks")
val keystoreB64File = file("upload-keystore.jks.b64")
if (!keystoreJksFile.exists() && keystoreB64File.exists()) {
    val bytes = java.util.Base64.getDecoder().decode(keystoreB64File.readText().trim())
    keystoreJksFile.writeBytes(bytes)
}

val keystoreProperties = java.util.Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(java.io.FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "id.takterbatas.berkassiswa"
    compileSdk = 34
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    signingConfigs {
        create("release") {
            val storeFilePath = keystoreProperties.getProperty("storeFile")
            if (storeFilePath != null) {
                storeFile = file(storeFilePath)
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    defaultConfig {
        applicationId = "id.takterbatas.berkassiswa"
        minSdk = 21
        targetSdk = 34
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Pakai keystore tetap hanya kalau file .jks-nya benar-benar ada.
            // Kalau belum ada, fallback ke debug supaya build tetap jalan.
            signingConfig = if (keystoreJksFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}
