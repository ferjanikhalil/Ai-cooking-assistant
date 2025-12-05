# Android Architecture Guide - AI Cooking Assistant

## 📁 Project Structure

```
android/
├── app/
│   ├── src/
│   │   └── main/
│   │       ├── java/com/example/ai_cooking_assisting/
│   │       │   └── MainActivity.java          ← Main entry point
│   │       ├── AndroidManifest.xml            ← Permissions & config
│   │       └── res/                           ← Resources (icons, strings)
│   ├── build.gradle.kts                       ← App-level dependencies
│   └── google-services.json                   ← Firebase configuration
├── build.gradle.kts                           ← Project-level config
└── gradle.properties                          ← Build properties
```

---

## 🔧 MainActivity.java - Java Implementation

### **Current Setup:**
```java
public class MainActivity extends FlutterActivity {
    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        GeneratedPluginRegistrant.registerWith(flutterEngine);
    }
}
```

### **What It Does:**
1. **Extends FlutterActivity** - Base class that manages Flutter engine lifecycle
2. **Registers Plugins** - Connects all Flutter packages to Android native code
3. **Configures Engine** - Sets up communication between Dart and Java

---

## 🔥 Firebase Integration

### **How Firebase Works with Java:**

1. **Automatic Initialization** - FlutterFire plugin handles Firebase setup
2. **google-services.json** - Provides Firebase configuration
3. **No Manual Init Needed** - `FirebaseApp.initializeApp()` called by plugin

### **What Gets Registered:**
```java
GeneratedPluginRegistrant.registerWith(flutterEngine);
```
This single line registers:
- ✅ firebase_core (base Firebase SDK)
- ✅ firebase_auth (authentication)
- ✅ cloud_firestore (database)
- ✅ speech_to_text (voice recognition)
- ✅ permission_handler (runtime permissions)
- ✅ http (network requests)

---

## 📱 Where to Add Android-Specific Code

### **1. Platform Channels (Dart ↔ Java Communication)**

Add inside `configureFlutterEngine()`:

```java
@Override
public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
    super.configureFlutterEngine(flutterEngine);
    GeneratedPluginRegistrant.registerWith(flutterEngine);
    
    // Create a method channel
    new MethodChannel(
        flutterEngine.getDartExecutor().getBinaryMessenger(),
        "com.example.ai_cooking_assisting/native"
    ).setMethodCallHandler((call, result) -> {
        if (call.method.equals("getBatteryLevel")) {
            int batteryLevel = getBatteryLevel();
            result.success(batteryLevel);
        } else {
            result.notImplemented();
        }
    });
}

// Native Android method
private int getBatteryLevel() {
    BatteryManager batteryManager = (BatteryManager) 
        getSystemService(BATTERY_SERVICE);
    return batteryManager.getIntProperty(
        BatteryManager.BATTERY_PROPERTY_CAPACITY
    );
}
```

**Flutter Side:**
```dart
static const platform = MethodChannel('com.example.ai_cooking_assisting/native');

Future<int> getBatteryLevel() async {
  final int result = await platform.invokeMethod('getBatteryLevel');
  return result;
}
```

---

### **2. Lifecycle Methods**

Override for custom behavior:

```java
@Override
protected void onCreate(Bundle savedInstanceState) {
    super.onCreate(savedInstanceState);
    // Initialize third-party SDKs
    // Set up analytics
    // Configure notifications
}

@Override
protected void onResume() {
    super.onResume();
    // Resume sensors
    // Refresh data
    // Update UI
}

@Override
protected void onPause() {
    super.onPause();
    // Pause sensors
    // Save state
    // Stop background tasks
}

@Override
protected void onDestroy() {
    super.onDestroy();
    // Cleanup resources
    // Close connections
    // Unregister receivers
}
```

---

### **3. Intent Handling (Deep Links)**

```java
@Override
protected void onNewIntent(Intent intent) {
    super.onNewIntent(intent);
    
    // Handle deep links
    String action = intent.getAction();
    Uri data = intent.getData();
    
    if (Intent.ACTION_VIEW.equals(action) && data != null) {
        // Pass to Flutter
        new MethodChannel(getFlutterEngine().getDartExecutor().getBinaryMessenger(),
            "deeplink")
            .invokeMethod("handleDeepLink", data.toString());
    }
}
```

**AndroidManifest.xml:**
```xml
<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="myapp" android:host="recipe" />
</intent-filter>
```

---

### **4. Custom Native Views**

For embedding Android views in Flutter:

```java
// Create PlatformViewFactory
public class NativeViewFactory extends PlatformViewFactory {
    public NativeViewFactory() {
        super(StandardMessageCodec.INSTANCE);
    }

    @Override
    public PlatformView create(Context context, int viewId, Object args) {
        return new NativeView(context, viewId, args);
    }
}

// Register in configureFlutterEngine()
flutterEngine
    .getPlatformViewsController()
    .getRegistry()
    .registerViewFactory("native-view", new NativeViewFactory());
```

**Flutter Side:**
```dart
AndroidView(
  viewType: 'native-view',
  creationParams: {'param': 'value'},
  creationParamsCodec: const StandardMessageCodec(),
)
```

---

## 🔐 Permissions Configuration

**Already configured in AndroidManifest.xml:**

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.BLUETOOTH"/>
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN"/>
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT"/>
```

**Runtime Permissions (handled by permission_handler plugin):**
- Microphone (speech_to_text)
- Camera (if adding image upload)
- Storage (if caching recipes)

---

## 🧪 Build Configuration

### **build.gradle.kts (app-level):**

```kotlin
android {
    namespace = "com.example.ai_cooking_assisting"
    compileSdk = 34  // Target Android 14
    
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    
    defaultConfig {
        applicationId = "com.example.ai_cooking_assisting"
        minSdk = 21      // Android 5.0
        targetSdk = 34   // Android 14
    }
}
```

### **Plugins Applied:**
```kotlin
plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")  // Firebase
}
```

---

## 📊 Communication Flow

```
Flutter (Dart)
      ↓
Platform Channel
      ↓
MainActivity.java
      ↓
Android Native APIs
      ↓
Response back to Flutter
```

**Example Flow - Voice Search:**
```
1. User taps mic button (Flutter UI)
2. speech_to_text plugin sends request
3. MethodChannel calls Java code
4. Android Speech API starts listening
5. Audio data processed
6. Text result sent back to Flutter
7. UI updates with transcription
```

---

## ✅ Current Configuration Status

| Component | Status | Notes |
|-----------|--------|-------|
| Java MainActivity | ✅ Configured | Extends FlutterActivity |
| Firebase Integration | ✅ Active | google-services.json present |
| Plugin Registration | ✅ Auto | GeneratedPluginRegistrant |
| Permissions | ✅ Configured | AndroidManifest.xml updated |
| Build Config | ✅ Java 17 | No Kotlin dependencies |
| Google Services | ✅ Applied | Firebase SDK integrated |

---

## 🚀 Testing Native Integration

Run on device:
```bash
flutter run
```

Check logs:
```bash
flutter logs
adb logcat | grep Flutter
```

Build release APK:
```bash
flutter build apk --release
```

---

## 📝 Best Practices

1. **Keep MainActivity.java lean** - Use platform channels for complex logic
2. **Handle permissions properly** - Use permission_handler plugin
3. **Test on real devices** - Emulators may not support all features
4. **Use Proguard rules** - For release builds to prevent code minification issues
5. **Monitor Firebase usage** - Check Firebase Console for quota limits
6. **Version compatibility** - Ensure Firebase SDK versions match FlutterFire

---

## 🔍 Debugging Tips

**Check Plugin Registration:**
```bash
flutter doctor -v
```

**View Generated Code:**
```bash
build/app/intermediates/flutter/debug/
```

**Firebase Debug:**
```bash
adb shell setprop log.tag.FA VERBOSE
adb logcat -v time -s FA
```

---

Your app is now fully configured with Java-only Android implementation, Firebase integration, and Flutter engine compatibility! 🎉
