// -------------------- PLUGINS (REQUIRED FOR KTS) --------------------
plugins {
    // MUST include version for Google Services plugin in Kotlin DSL
    id("com.google.gms.google-services") version "4.4.2" apply false
}

// -------------------- REPOSITORIES --------------------
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// -------------------- CUSTOM BUILD DIRECTORY --------------------
val rootBuildDir = rootProject.layout.buildDirectory.dir("../../build").get()

subprojects {
    if (project.projectDir.absolutePath.startsWith(rootProject.projectDir.absolutePath)) {
        val customBuildDir = rootBuildDir.dir(project.name)
        project.layout.buildDirectory.value(customBuildDir)
    }

    project.evaluationDependsOn(":app")
}

// -------------------- CLEAN TASK --------------------
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
