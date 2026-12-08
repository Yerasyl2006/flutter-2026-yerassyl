import java.util.Properties
plugins {
 id("com.android.application")
 id("kotlin-android")
 id("dev.flutter.flutter-gradle-plugin")
}
val keys = Properties()
val keyFile = rootProject.file("key.properties")
if (keyFile.exists()) keyFile.inputStream().use { keys.load(it) }
android {
 namespace = "kz.erasyl.campusscreen"
 compileSdk = flutter.compileSdkVersion
 ndkVersion = "27.0.12077973"
 compileOptions { sourceCompatibility = JavaVersion.VERSION_11; targetCompatibility = JavaVersion.VERSION_11 }
 kotlinOptions { jvmTarget = JavaVersion.VERSION_11.toString() }
 defaultConfig {
  applicationId = "kz.erasyl.campusscreen"
  minSdk = flutter.minSdkVersion
  targetSdk = flutter.targetSdkVersion
  versionCode = flutter.versionCode
  versionName = flutter.versionName
 }
 signingConfigs { create("release") {
  if (keyFile.exists()) {
   keyAlias = keys.getProperty("keyAlias")
   keyPassword = keys.getProperty("keyPassword")
   storeFile = file(keys.getProperty("storeFile"))
   storePassword = keys.getProperty("storePassword")
  }
 } }
 buildTypes { release { signingConfig = signingConfigs.getByName("release") } }
}
flutter { source = "../.." }
