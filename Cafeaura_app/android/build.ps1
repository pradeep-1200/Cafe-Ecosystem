# Build wrapper script for cafeaura Android project
# This script automatically uses Android Studio's Java 21 to avoid Java 24 compatibility issues

# Set JAVA_HOME to Android Studio's embedded JDK
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
$env:Path = "$env:JAVA_HOME\bin;$env:Path"

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "CafeAura Android Build Script" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Using Java from: $env:JAVA_HOME" -ForegroundColor Yellow

# Check Java version
Write-Host ""
Write-Host "Java version:" -ForegroundColor Green
& java -version 2>&1 | ForEach-Object { Write-Host $_ }

Write-Host ""
Write-Host "Starting build..." -ForegroundColor Green
Write-Host ""

# Pass all arguments to gradlew
if ($args.Count -eq 0) {
    # Default to clean build if no arguments
    & ./gradlew clean build
} else {
    & ./gradlew @args
}

$exitCode = $LASTEXITCODE

if ($exitCode -eq 0) {
    Write-Host ""
    Write-Host "================================================" -ForegroundColor Green
    Write-Host "Build completed successfully!" -ForegroundColor Green
    Write-Host "================================================" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "================================================" -ForegroundColor Red
    Write-Host "Build failed with exit code: $exitCode" -ForegroundColor Red
    Write-Host "================================================" -ForegroundColor Red
}

exit $exitCode
