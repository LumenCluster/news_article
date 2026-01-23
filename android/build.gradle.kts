// -------------------- PLUGINS (REQUIRED FOR KTS) --------------------
plugins {
    // Google Services plugin (used in app module)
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
val rootBuildDir = rootProject.layout.buildDirectory.dir("../../build")

subprojects {
    if (project.projectDir.absolutePath.startsWith(rootProject.projectDir.absolutePath)) {
        project.layout.buildDirectory.set(rootBuildDir.map { it.dir(project.name) })
    }
}

// -------------------- CLEAN TASK --------------------
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
