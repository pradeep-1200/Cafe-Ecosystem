@echo off
REM Flutter run wrapper script for cafeaura project
REM This script automatically uses Android Studio's Java 21 to avoid Java 24 compatibility issues

echo ================================================
echo CafeAura Flutter Run Script
echo ================================================
echo.

REM Set JAVA_HOME to Android Studio's embedded JDK
set "JAVA_HOME=C:\Program Files\Android\Android Studio\jbr"
set "PATH=%JAVA_HOME%\bin;%PATH%"

echo Using Java from: %JAVA_HOME%
echo.

REM Check if arguments were provided
if "%~1"=="" (
    REM Default to flutter run if no arguments
    flutter run
) else (
    REM Pass all arguments to flutter
    flutter %*
)

REM Check the exit code
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ================================================
    echo Flutter command completed successfully!
    echo ================================================
) else (
    echo.
    echo ================================================
    echo Flutter command failed with exit code: %ERRORLEVEL%
    echo ================================================
    exit /b %ERRORLEVEL%
)
