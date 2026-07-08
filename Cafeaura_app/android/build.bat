@echo off
REM Build wrapper script for cafeaura Android project
REM This script automatically uses Android Studio's Java 21 to avoid Java 24 compatibility issues

echo ================================================
echo CafeAura Android Build Script
echo ================================================
echo.

REM Set JAVA_HOME to Android Studio's embedded JDK
set "JAVA_HOME=C:\Program Files\Android\Android Studio\jbr"
set "PATH=%JAVA_HOME%\bin;%PATH%"

echo Using Java from: %JAVA_HOME%
echo.
echo Java version:
java -version 2>&1
echo.

echo Starting build...
echo.

REM Check if arguments were provided
if "%~1"=="" (
    REM Default to clean build if no arguments
    call gradlew.bat clean build
) else (
    REM Pass all arguments to gradlew
    call gradlew.bat %*
)

REM Check the exit code
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ================================================
    echo Build completed successfully!
    echo ================================================
) else (
    echo.
    echo ================================================
    echo Build failed with exit code: %ERRORLEVEL%
    echo ================================================
    exit /b %ERRORLEVEL%
)
