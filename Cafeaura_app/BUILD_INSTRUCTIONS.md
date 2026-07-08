# CafeAura Build Instructions

## Java Version Compatibility

This project has been configured to work with both newer and older Java versions. However, due to Gradle limitations, the project cannot directly run with Java 24 yet.

## Building the Project

### Option 1: Using Build Scripts (Recommended)

We've created wrapper scripts that automatically use the correct Java version:

#### For Android builds:
```bash
# From the android directory
cd android
./build.bat clean build

# Or for specific tasks
./build.bat assembleDebug
./build.bat assembleRelease
```

#### For Flutter commands:
```bash
# From the project root
./run.bat          # Runs flutter run
./run.bat build apk  # Builds APK
./run.bat test     # Runs tests
```

### Option 2: Manual Java Configuration

If you prefer to manually configure Java:

1. Set JAVA_HOME to Android Studio's JDK:
   ```powershell
   $env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
   ```

2. Then run your commands normally:
   ```bash
   cd android
   ./gradlew clean build
   ```

## What Was Changed

To make the project compatible with newer environments while maintaining UI consistency:

1. **Updated Gradle Configuration**:
   - Updated Android Gradle Plugin to 8.7.2
   - Updated Kotlin to 2.0.21
   - Updated Google Services to 4.4.2
   - Configured Java toolchain for Java 21

2. **Fixed NDK Version**:
   - Set NDK version to 27.0.12077973 for plugin compatibility

3. **Created Build Scripts**:
   - `android/build.bat` - For Android builds
   - `android/build.ps1` - PowerShell version (if execution policy allows)
   - `run.bat` - For Flutter commands

## Important Notes

- **UI remains unchanged**: All changes are build configuration only
- **No code changes**: The app functionality and design are exactly the same
- **Automatic Java selection**: The build scripts automatically use the correct Java version
- **Future compatibility**: When Gradle supports Java 24, you can update the wrapper version

## Troubleshooting

If you encounter issues:

1. Ensure Android Studio is installed at `C:\Program Files\Android\Android Studio`
2. Check that Android Studio's JBR (JetBrains Runtime) is present
3. Clear Gradle cache if needed: `./gradlew --stop` then delete `.gradle` folder
4. Run `flutter clean` before building

## Development Workflow

1. Make your code changes
2. Use `./run.bat` to test during development
3. Use `android/build.bat` for Android-specific builds
4. The app will work exactly as before with the same UI

The project is now configured to work in your environment without needing to downgrade Java!
