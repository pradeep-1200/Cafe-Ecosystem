# Set Java 21 for this project
$env:JAVA_HOME = "C:\Program Files\Java\jdk-21"
$env:Path = "$env:JAVA_HOME\bin;$env:Path"

Write-Host "JAVA_HOME set to: $env:JAVA_HOME"
Write-Host "Verifying Java version:"
java -version

Write-Host "`nNow you can run your build commands:"
Write-Host "  cd android"
Write-Host "  ./gradlew clean build"
