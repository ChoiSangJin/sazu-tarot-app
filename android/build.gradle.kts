allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val appBuildDirectory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(appBuildDirectory)
subprojects {
    layout.buildDirectory.value(appBuildDirectory.dir(name))
    evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
