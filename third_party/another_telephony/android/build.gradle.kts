// Vendored from another_telephony 0.4.1 with a modernized Gradle setup.
//
// The published package pins Kotlin Gradle Plugin 1.9.22 in its buildscript
// and applies it, which crashes under Gradle 9 / AGP 9 (Gradle 9 removed
// APIs that KGP < 2.x depends on). This file mirrors the structure of
// shared_preferences_android, which builds cleanly on current Flutter:
// no KGP application — the Flutter tooling drives Kotlin compilation.
group = "com.shounakmulay.telephony"
version = "1.0-SNAPSHOT"

buildscript {
    val kotlinVersion = "2.3.0"
    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("com.android.tools.build:gradle:8.13.1")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

plugins {
    id("com.android.library")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

android {
    namespace = "com.shounakmulay.telephony"
    compileSdk = flutter.compileSdkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    sourceSets {
        getByName("main") {
            java.srcDirs("src/main/kotlin")
        }
    }

    defaultConfig {
        minSdk = 23
    }

    lint {
        disable.add("InvalidPackage")
    }

    dependencies {
        implementation("androidx.annotation:annotation:1.7.1")
    }
}
