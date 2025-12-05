# AI Cooking Assistant - Setup Guide

## Project Structure

The project has been set up with the following folder structure:

```
my_app/
├── lib/
│   ├── main.dart              # Entry point with Firebase initialization
│   ├── firebase_options.dart  # Firebase configuration
│   ├── screens/               # UI screens
│   ├── models/                # Data models
│   ├── services/              # Business logic and API services
│   └── widgets/               # Reusable widgets
```

## Dependencies Installed

The following packages have been added to `pubspec.yaml`:

1. **firebase_core** - Core Firebase SDK for Flutter
2. **firebase_auth** - Firebase authentication services
3. **cloud_firestore** - Cloud Firestore database
4. **http** - HTTP client for making API requests
5. **speech_to_text** - Speech recognition functionality

## Firebase Configuration

### What Was Done:

1. **Created firebase_options.dart**: This file contains platform-specific Firebase configuration.
   - Currently contains placeholder values
   - Will be replaced with actual values from Firebase Console

2. **Updated main.dart**: 
   - Added `WidgetsFlutterBinding.ensureInitialized()` - Required before any async operations in main()
   - Added `await Firebase.initializeApp()` - Initializes Firebase with platform-specific options
   - Made `main()` function async to support Firebase initialization

### Next Steps:

To complete Firebase setup, you need to:

1. **Create a Firebase project**:
   - Go to https://console.firebase.google.com/
   - Create a new project or use an existing one

2. **Install FlutterFire CLI**:
   ```bash
   dart pub global activate flutterfire_cli
   ```

3. **Configure Firebase for your app**:
   ```bash
   flutterfire configure
   ```
   This will:
   - Connect to your Firebase project
   - Generate the correct `firebase_options.dart` with real API keys
   - Register your app for Android, iOS, and Web

4. **For Android**: The project is already configured to use Java only (no Kotlin)

## Android Configuration

The Android part has been configured to use **Java only**:

- Removed `kotlin-android` plugin from `android/app/build.gradle.kts`
- Removed `kotlinOptions` configuration
- MainActivity is already in Java at: `android/app/src/main/java/com/example/my_app/MainActivity.java`

## Running the App

1. Ensure you have completed the Firebase configuration steps above
2. Connect a device or start an emulator
3. Run the app:
   ```bash
   flutter run
   ```

## Important Notes

- The `firebase_options.dart` file contains placeholder values and must be regenerated using `flutterfire configure`
- Speech-to-text requires microphone permissions - you'll need to add these to Android and iOS manifests
- Firebase Auth and Firestore rules need to be configured in the Firebase Console for production use
