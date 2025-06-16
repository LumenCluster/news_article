allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Define a custom build directory only for subprojects inside the repo
val rootBuildDir = rootProject.layout.buildDirectory.dir("../../build").get()

subprojects {
    // Apply custom build directory only if the project lives inside the main project directory
    if (project.projectDir.absolutePath.startsWith(rootProject.projectDir.absolutePath)) {
        val customBuildDir = rootBuildDir.dir(project.name)
        project.layout.buildDirectory.value(customBuildDir)
    }

    // Ensure app is evaluated before other modules if needed
    project.evaluationDependsOn(":app")
}

// Clean task
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
