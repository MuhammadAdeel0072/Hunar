import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val localProperties = Properties().apply {
    val propertiesFile = rootProject.file("local.properties")
    if (propertiesFile.exists()) {
        propertiesFile.inputStream().use { load(it) }
    }
}

android {
    namespace = "pk.hunarnearme.hunar_near_me"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "pk.hunarnearme.hunar_near_me"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Fallback label; each flavour below overrides it.
        manifestPlaceholders["appLabel"] = "Hunar"
    }

    // v5.1.2: one codebase, two APKs.
    //   public — for everyone:  flutter build apk --flavor public
    //   admin  — owner only:    flutter build apk --flavor admin \
    //                               --dart-define=ADMIN_BUILD=true
    // Both flavours keep the SAME applicationId so the one
    // google-services.json / Firebase project / SHA fingerprints serve
    // both; only the launcher label differs. Installing the admin APK
    // over the public one (or the reverse) replaces it — that is
    // expected, they are the same app with/without the admin code.
    flavorDimensions += "app"
    productFlavors {
        create("public") {
            dimension = "app"
            applicationId = "pk.hunarnearme.hunar_near_me"
            manifestPlaceholders["appLabel"] = "Hunar"
        }
        create("admin") {
            dimension = "app"
            applicationId = "pk.hunarnearme.hunar_near_me"
            manifestPlaceholders["appLabel"] = "Hunar Admin"
        }
    }

    // Release signing (Stage 5). Real signing comes from
    // android/key.properties (gitignored) pointing at the owner's
    // upload keystore:
    //   storeFile=upload-keystore.jks
    //   storePassword=...  keyAlias=...  keyPassword=...
    // CI writes that file from ANDROID_KEYSTORE_* secrets.
    // Fail-closed: when HUNAR_REQUIRE_RELEASE_SIGNING=true (CI with
    // secrets, or a Play Store build) a missing/incomplete
    // key.properties FAILS the build instead of silently shipping
    // a debug-signed APK. Without that flag (local dev, current
    // pilot APK workflow) it falls back to debug signing with a
    // loud warning, exactly as before. No credentials are invented
    // or committed; Anti must provide the keystore.
    val keyPropertiesFile = rootProject.file("key.properties")
    val requireReleaseSigning =
        System.getenv("HUNAR_REQUIRE_RELEASE_SIGNING") == "true"
    val keyProperties = Properties()
    if (keyPropertiesFile.exists()) {
        keyPropertiesFile.inputStream().use { keyProperties.load(it) }
    }
    val hasReleaseSigning = listOf(
        "storeFile", "storePassword", "keyAlias", "keyPassword"
    ).all { !keyProperties.getProperty(it).isNullOrBlank() } &&
        file(keyProperties.getProperty("storeFile") ?: "").exists()
    if (requireReleaseSigning && !hasReleaseSigning) {
        throw GradleException(
            "HUNAR_REQUIRE_RELEASE_SIGNING=true but android/key.properties " +
                "or the keystore file is missing/incomplete. Refusing to " +
                "build a debug-signed release. See README Android signing."
        )
    }
    if (!hasReleaseSigning) {
        logger.warn(
            "WARNING: no release keystore configured - release build " +
                "will be DEBUG-SIGNED (pilot only, not Play Store)."
        )
    }
    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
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
