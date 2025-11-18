// This file should be named build.gradle.kts

buildscript {
    // 1. Define the Kotlin version using correct Kotlin syntax
    val kotlin_version = "1.9.10" 
    
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // 2. Use the variable correctly
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlin_version")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.buildDir = File("../build")
subprojects {
    project.buildDir = File("${rootProject.buildDir}/${project.name}")
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.buildDir)
}