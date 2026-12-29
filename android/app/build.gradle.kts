import com.android.build.gradle.internal.tasks.L8DexDesugarLibTask
import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing — credentials live in android/key.properties (gitignored).
// Contributors can build using debug signing if that file is absent.
val keystoreProperties = Properties().apply {
    val keystoreFile = rootProject.file("key.properties")
    if (keystoreFile.exists()) {
        load(FileInputStream(keystoreFile))
    }
}

val fossBuild = providers.gradleProperty("fdroid").isPresent

// Which app a build installs as, so test builds never replace the store app:
// debug is Dev, profile is QA and release is production. To choose another:
//   ORG_GRADLE_PROJECT_buildIdentity=qa flutter build apk --release
// Google Play does not know the Dev and QA IDs, so purchases are unavailable
// there. buildIdentity=production gives a debug build the store ID.
fun com.android.build.api.dsl.ApplicationBuildType.installAs(defaultIdentity: String) {
    val identity = providers.gradleProperty("buildIdentity").getOrElse(defaultIdentity)
    require(identity in listOf("dev", "qa", "production")) { "Unknown buildIdentity: $identity" }
    if (identity == "production") return
    applicationIdSuffix = if (identity == "dev") ".debug" else ".qa"
    manifestPlaceholders["appLabel"] = if (identity == "qa") "Trayzero QA" else "Trayzero Dev"
    // The same launcher icon with a TEST badge.
    manifestPlaceholders["appAuthRedirectScheme"] = "app.cleartray.microsoft.debug"
    android.sourceSets.getByName(name).res.srcDir("src/nonproduction/res")
}

android {
    namespace = "app.cleartray"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    sourceSets.named("main") {
        java.srcDir(if (fossBuild) "src/foss/kotlin" else "src/play/kotlin")
    }

    androidResources {
        // Keep Polish drafts out of packaged widget and shortcut resources.
        localeFilters += listOf("en", "de", "es", "fr", "ja", "ko", "pt", "ru", "zh", "zh-rHK", "zh-rTW")
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications requires core library desugaring.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "app.cleartray"
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
        testProguardFiles("native-test-proguard-rules.pro")
        // flutter_local_notifications + permission_handler need 21+; we bump to 23 for safety.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
        // Launcher / widget-picker name. Overridden per build type so the
        // debug build is distinguishable from the internal-testing release
        // when both are installed side by side.
        manifestPlaceholders["appLabel"] = "Trayzero"
        manifestPlaceholders["appAuthRedirectScheme"] = "app.cleartray.microsoft"
    }

    signingConfigs {
        create("release") {
            val storePath = keystoreProperties["storeFile"] as String?
            if (storePath != null) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(storePath)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        // Separate packages, so these builds coexist with the store app on one
        // device, each with its own data and independent uninstall.
        debug {
            installAs("dev")
            versionNameSuffix = "-debug"
        }
        getByName("profile") {
            installAs("qa")
            versionNameSuffix = "-qa"
        }
        release {
            installAs("production")
            if (providers.gradleProperty("nativeTestBuildType").orNull == "release") {
                proguardFiles("native-test-proguard-rules.pro")
            }
            // Use release keystore when key.properties exists, else fall back to
            // debug so contributors without the keystore can still build.
            signingConfig = if (keystoreProperties.containsKey("storeFile")) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }

    // Native CI opts into the minified release variant to catch R8 failures.
    // Ordinary builds/tests retain Gradle's debug test variant.
    testBuildType = providers.gradleProperty("nativeTestBuildType").getOrElse("debug")

    // F-Droid only: drop AGP's Google "Dependency Info" block so F-Droid's
    // source scanner passes. Gated on -Pfdroid; ABSENT by default so Play (AAB)
    // and App Store builds keep AGP defaults (true/true) and are byte-identical.
    dependenciesInfo {
        includeInApk = !fossBuild
        includeInBundle = !fossBuild
    }

    // Per-ABI split builds (`flutter build apk --split-per-abi`, used by F-Droid)
    // embed versionCode * 10 + {1,2,3} so each ABI gets a distinct, ordered code.
    // Outputs without an ABI filter — the universal APK and the Play AAB — have
    // no matching filter here, so they keep the plain versionCode untouched.
    // Uses the legacy variant API: the modern androidComponents.onVariants hook
    // runs before Flutter's split versionCode composition and loses to it.
    // Starts from the configured versionCode, not variant.versionCode: since
    // Flutter 3.50 that already has Flutter's own ABI offset (1080 for 80).
    val baseVersionCode = requireNotNull(defaultConfig.versionCode)
    applicationVariants.configureEach {
        outputs.forEach { output ->
            val abiCode = mapOf("armeabi-v7a" to 1, "arm64-v8a" to 2, "x86_64" to 3)[
                output.filters.find { it.filterType == "ABI" }?.identifier
            ]
            if (abiCode != null) {
                (output as com.android.build.gradle.internal.api.ApkVariantOutputImpl)
                    .versionCodeOverride = baseVersionCode * 10 + abiCode
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    if (!fossBuild) implementation("com.android.billingclient:billing-ktx:9.1.0")
    implementation("androidx.core:core-splashscreen:1.2.0")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // AGP requires the tested APK and instrumentation APK to resolve the same
    // AndroidX test libraries. Override the SDK bridge's older versions only
    // in an explicitly selected test variant; ordinary builds are unchanged.
    val nativeTestVariant = providers.gradleProperty("nativeTestBuildType").orNull
    if (nativeTestVariant != null) {
        require(nativeTestVariant in listOf("debug", "release"))
        add("${nativeTestVariant}Implementation", "androidx.test:runner:1.6.2")
        add("${nativeTestVariant}Implementation", "androidx.test:rules:1.6.1")
    }
    androidTestImplementation("androidx.test:runner:1.6.2")
    androidTestImplementation("androidx.test:rules:1.6.1")
}

// AGP generates independently optimized desugared libraries in both APKs.
// Instrumentation can load the test APK's j$ classes first, so both copies
// must expose the same methods. Keep only this library intact for native CI;
// R8 still shrinks the app and its plugins under the production rules.
if (providers.gradleProperty("nativeTestBuildType").orNull == "release") {
    tasks.withType<L8DexDesugarLibTask>().configureEach {
        keepRulesConfigurations.addAll(
            "-keep class j$.** { *; }",
            "-dontobfuscate",
            "-dontoptimize",
        )
    }
}

flutter {
    source = "../.."
}
