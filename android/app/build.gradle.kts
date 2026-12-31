import groovy.json.JsonOutput
import groovy.json.JsonSlurper
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// android/key.properties holds the release key and stays out of git. See the README.
val releaseKey = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "com.bipmunk.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.bipmunk.app"
        minSdk = 26 // Android 8, for sending passes by sound
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (!releaseKey.isEmpty) {
            create("release") {
                storeFile = rootProject.file(releaseKey.getProperty("storeFile"))
                storePassword = releaseKey.getProperty("storePassword")
                keyAlias = releaseKey.getProperty("keyAlias")
                keyPassword = releaseKey.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Without a release key the build is signed for testing only.
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }
}

androidComponents {
    onVariants(selector().withBuildType("release")) {
        it.packaging.jniLibs.apply {
            // Compressed, so that the download is half the size. The phone unpacks it once.
            useLegacyPackaging.set(true)
            // 64-bit phones only. Without these the app does not install on others, where it could not start.
            excludes.addAll("lib/armeabi-v7a/**", "lib/x86/**", "lib/x86_64/**")
        }
    }
}

// The icons in use are in lucide.ttf. These are six other weights of all of them.
tasks.matching { it.name == "copyFlutterAssetsRelease" }.configureEach {
    doLast {
        val assets = outputs.files.asFileTree
        assets.matching { include("**/LucideVariable-*.ttf") }.forEach { it.delete() }
        assets.matching { include("**/FontManifest.json") }.forEach { list ->
            val fonts = JsonSlurper().parse(list) as List<*>
            list.writeText(JsonOutput.toJson(fonts.filterNot { "LucideVariable-" in it.toString() }))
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
