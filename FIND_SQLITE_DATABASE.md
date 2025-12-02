# How to Find Your SQLite Database File

## For Android Emulator/Device

### Method 1: Using Android Studio Device File Explorer (Easiest)

1. **Open Android Studio**
2. **Open Device File Explorer:**
   - View → Tool Windows → Device File Explorer
   - Or click the Device File Explorer icon in the bottom toolbar

3. **Navigate to your app's database folder:**
   ```
   /data/data/com.your.package.name/databases/
   ```
   
   **Note:** Replace `com.your.package.name` with your actual package name.
   - Check `android/app/build.gradle.kts` → `applicationId` to find your package name
   - Or check `AndroidManifest.xml` → `package` attribute

4. **Find `filmtrail.db` file**
5. **Right-click → Save As**
6. **Save it to your project directory** (e.g., `C:\Users\Sameer\AndroidStudioProjects\Filmtrail\filmtrail.db`)

### Method 2: Using ADB (Command Line)

1. **Open Command Prompt or PowerShell**
2. **List connected devices:**
   ```bash
   adb devices
   ```

3. **Pull the database file:**
   ```bash
   adb pull /data/data/com.your.package.name/databases/filmtrail.db ./
   ```
   
   Replace `com.your.package.name` with your actual package name.

4. **The file will be saved in your current directory**

### Method 3: Find Package Name

To find your package name, check:

**Option A: Check `android/app/build.gradle.kts`**
```kotlin
android {
    namespace = "com.your.package.name"  // This is your package name
    // OR
    defaultConfig {
        applicationId = "com.your.package.name"  // This is your package name
    }
}
```

**Option B: Check `AndroidManifest.xml`**
```xml
<manifest package="com.your.package.name">
```

## Quick Steps Summary

1. **Find your package name** (from `build.gradle.kts` or `AndroidManifest.xml`)
2. **Open Device File Explorer in Android Studio**
3. **Navigate to:** `/data/data/YOUR_PACKAGE_NAME/databases/`
4. **Download `filmtrail.db`**
5. **Save it to:** `C:\Users\Sameer\AndroidStudioProjects\Filmtrail\filmtrail.db`
6. **Enter this path in the migration script**

## Example Paths

Once you've downloaded the file, use one of these formats:

**Full path:**
```
C:\Users\Sameer\AndroidStudioProjects\Filmtrail\filmtrail.db
```

**Relative path (if in project directory):**
```
.\filmtrail.db
```

**Or just:**
```
filmtrail.db
```

## Troubleshooting

### "Permission denied" error
- Make sure your device/emulator is rooted OR
- Use ADB with proper permissions
- Try running Android Studio as Administrator

### "File not found"
- Make sure you've run your Flutter app at least once (to create the database)
- Check that the database file actually exists
- Verify the package name is correct

### "Database is locked"
- Close your Flutter app completely
- Stop the app in Android Studio
- Try again

