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

// File android/app/upload-keystore.jks + android/key.properties
// harus ada di repo. Kalau tidak ada, fallback ke debug (tanda tangan
// beda tiap run dan APK tidak bisa menimpa tanpa uninstall).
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
        // Ambil dari pubspec.yaml (1.2.0+3 -> versionName 1.2.0, versionCode 3).
        // Sebelumnya hardcoded 1 / 1.0.0, jadi Android selalu menolak timpa.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Pakai keystore tetap hanya kalau file .jks-nya benar-benar ada.
            // Kalau belum di-upload ke repo, fallback ke debug supaya build tetap jalan.
            val keystoreFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
            signingConfig = if (keystoreFile != null && keystoreFile.exists()) {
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
