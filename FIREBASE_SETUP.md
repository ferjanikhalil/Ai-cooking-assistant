# Firebase Configuration Guide

## Current Status
✅ App ID configured: `1:206357018700:android:995499a35e61f9ddc4dce9`  
✅ Messaging Sender ID: `206357018700`  
✅ Package name: `com.example.ai_cooking_assisting`  

## Steps to Complete Configuration

### 1. Get Your Firebase Credentials

Go to your Firebase Console and find these values:

#### **Option A: From Firebase Console Web Interface**

1. Go to https://console.firebase.google.com/
2. Select your project
3. Click the gear icon ⚙️ → **Project settings**
4. Scroll down to **Your apps** section
5. Click on your Android app (`com.example.ai_cooking_assisting`)
6. You'll see a JSON config - note these values:
   - `project_id`
   - `storage_bucket`
   - `api_key` (under `client` → `api_key`)

#### **Option B: Download google-services.json**

1. In Firebase Console → Project settings → Your apps
2. Click **Download google-services.json**
3. Open the file and find:
   - `project_id` (top level)
   - `storage_bucket` (top level)
   - `api_key` (under `client[0].api_key[0].current_key`)

### 2. Update firebase_options.dart

Open `lib/firebase_options.dart` and replace these placeholders:

```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ANDROID_API_KEY',        // Replace with actual API key
  appId: '1:206357018700:android:995499a35e61f9ddc4dce9',  // ✅ Already set
  messagingSenderId: '206357018700',      // ✅ Already set
  projectId: 'YOUR_PROJECT_ID',           // Replace with actual project ID
  storageBucket: 'YOUR_STORAGE_BUCKET',   // Replace with actual storage bucket
);
```

**Example (with real values):**
```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'AIzaSyC1234567890abcdefghijklmnopqrstu',
  appId: '1:206357018700:android:995499a35e61f9ddc4dce9',
  messagingSenderId: '206357018700',
  projectId: 'ai-cooking-assistant-12345',
  storageBucket: 'ai-cooking-assistant-12345.appspot.com',
);
```

### 3. Add google-services.json to Android Project

1. Download `google-services.json` from Firebase Console
2. Place it in: `android/app/google-services.json`
3. This file is required for Android to work properly

### 4. Update Android build.gradle

Make sure your `android/build.gradle.kts` has:

```kotlin
dependencies {
    classpath("com.google.gms:google-services:4.4.0")
}
```

And `android/app/build.gradle.kts` has at the bottom:

```kotlin
apply(plugin = "com.google.gms.google-services")
```

### 5. Enable Authentication in Firebase Console

1. Go to Firebase Console → **Authentication**
2. Click **Get Started**
3. Go to **Sign-in method** tab
4. Click **Email/Password**
5. Enable the first option (Email/Password)
6. Click **Save**

### 6. (Optional) Set Up Firestore Database

1. Go to Firebase Console → **Firestore Database**
2. Click **Create database**
3. Choose **Start in test mode** (for development)
4. Select a location closest to you
5. Click **Enable**

### 7. Test the Configuration

After completing the above steps:

```bash
cd C:\flutterapps\my_app
flutter run
```

---

## Quick Checklist

- [ ] Get API Key from Firebase Console
- [ ] Get Project ID from Firebase Console  
- [ ] Get Storage Bucket from Firebase Console
- [ ] Update `lib/firebase_options.dart` with real values
- [ ] Download and place `google-services.json` in `android/app/`
- [ ] Verify `google-services` plugin in `android/app/build.gradle.kts`
- [ ] Enable Email/Password authentication in Firebase Console
- [ ] Run `flutter run` to test

---

## Troubleshooting

### Error: "No Firebase App"
- Make sure `google-services.json` is in `android/app/`
- Verify all values in `firebase_options.dart` are correct (no placeholders)

### Error: "API key not valid"
- Double-check the API key matches your Firebase Console
- Ensure you copied the Android API key, not Web API key

### Error: "Permission denied" (Firestore)
- Go to Firestore → Rules
- For testing, use:
  ```
  rules_version = '2';
  service cloud.firestore {
    match /databases/{database}/documents {
      match /{document=**} {
        allow read, write: if request.auth != null;
      }
    }
  }
  ```

---

## Important Files

```
my_app/
├── lib/
│   └── firebase_options.dart        ← Update this with real values
├── android/
│   └── app/
│       ├── google-services.json     ← Add this file
│       └── build.gradle.kts         ← Verify plugin applied
└── android/
    └── build.gradle.kts             ← Verify google-services dependency
```

---

## Example: Complete firebase_options.dart

```dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Platform not supported');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX',
    appId: '1:206357018700:web:xxxxxxxxxxxxx',
    messagingSenderId: '206357018700',
    projectId: 'your-project-id',
    authDomain: 'your-project-id.firebaseapp.com',
    storageBucket: 'your-project-id.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX',
    appId: '1:206357018700:android:995499a35e61f9ddc4dce9',
    messagingSenderId: '206357018700',
    projectId: 'your-project-id',
    storageBucket: 'your-project-id.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX',
    appId: '1:206357018700:ios:xxxxxxxxxxxxx',
    messagingSenderId: '206357018700',
    projectId: 'your-project-id',
    storageBucket: 'your-project-id.appspot.com',
    iosBundleId: 'com.example.myApp',
  );
}
```
